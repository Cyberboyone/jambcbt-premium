# -*- coding: utf-8 -*-
"""Convert pure-text JAMB syllabus volume PDFs into structured JSON.

Scans assets/materials/volumes/, audits every PDF (pages, text chars, images,
vector drawings) and converts only the pure-text ones (0 images AND 0 vector
drawings) into reflowable JSON at assets/materials/content/<slug>.json plus a
manifest.json. Idempotent: re-running regenerates identical output.

Extraction rules:
  * lines inside a PDF text block merge into one paragraph (space-joined,
    de-hyphenated when a line breaks after "-")
  * a vertical gap > 1.6x the page's normal line height starts a new paragraph
  * running headers/footers (top/bottom 6% zone, repeated document-wide, or
    bare page numbers) are dropped document-wide
  * headings are classified from font size relative to the document's modal
    body size plus bold/capitalisation guards; multi-line bold prose (e.g. the
    Lekki guide's 13pt blocks) stays a paragraph
  * bullet/numbered/lettered lines become list items
  * every PDF page appears in "pages" in order, even when empty
  * toc comes from PDF bookmarks when present, else is synthesised from h1s
"""
from __future__ import annotations

import json
import os
import re
import sys
from collections import Counter

import pymupdf

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MATERIALS_DIR = os.path.join(ROOT, "assets", "materials")
VOLUMES_DIR = os.path.join(MATERIALS_DIR, "volumes")
OUT_DIR = os.path.join(MATERIALS_DIR, "content")

# Header/footer zones as a fraction of page height.
TOP_ZONE = 0.06
BOT_ZONE = 0.94
# A zone line repeated on at least this many pages is a running header/footer.
MIN_REPEAT_PAGES = 5
# Gap multiplier over the page's normal line height that starts a new paragraph.
GAP_FACTOR = 1.6

LI_RE = re.compile(
    r"^(?:[\u2022\u25cb\u25aa\u25aa\u25e6\u00b7\u2043\u2044]"
    r"|[-\u2013\u2014]\s"
    r"|\([0-9A-Za-z]{1,4}\)"
    r"|[0-9]{1,3}[.)]\s"
    r"|[A-Za-z][.)]\s)"
)
ENUM_RE = re.compile(r"^[0-9]{1,3}[.)]\s+|^[A-Za-z][.)]\s+")
CHAPTERISH_RE = re.compile(
    r"^(CHAPTER|SECTION|UNIT|PART|VOLUME)\s+[0-9IVXLC]+\s*[:.\u2013\u2014-]?\s*$", re.I
)
BARE_NUM_RE = re.compile(r"^[0-9]{1,4}$")
ROMAN = "IVXLC"


def slugify(name: str) -> str:
    base = re.sub(r"\.pdf$", "", name, flags=re.I)
    base = base.replace("&", " and ")
    slug = re.sub(r"[^a-z0-9]+", "_", base.lower()).strip("_")
    return slug


def title_from_filename(name: str) -> str:
    base = re.sub(r"\.pdf$", "", name, flags=re.I)
    words = [w for w in re.split(r"[_\-]+", base) if w]
    text = " ".join(words)
    # "JAMB Use of English Volume I Comprehension ..." ->
    # "JAMB Use of English Volume I - Comprehension ..."
    m = re.search(r"\bVolume\s+([0-9IVXLC]+)\b(.*)$", text, flags=re.I)
    if m:
        rest = m.group(2).strip()
        if rest:
            text = f"{text[: m.start(2)].rstrip()} \u2014 {rest}"
    return text


def audit_pdf(path: str) -> dict:
    doc = pymupdf.open(path)
    pages = doc.page_count
    chars = 0
    images = 0
    drawings = 0
    for page in doc:
        chars += len(page.get_text("text").strip())
        images += len(page.get_images(full=True))
        drawings += len(page.get_drawings())
    toc = doc.get_toc()
    doc.close()
    return {
        "file": os.path.basename(path),
        "pages": pages,
        "chars": chars,
        "chars_per_page": round(chars / pages) if pages else 0,
        "images": images,
        "drawings": drawings,
        "bookmarks": len(toc),
        "bytes": os.path.getsize(path),
    }


def line_is_bold(span_list) -> bool:
    return all(("Bold" in s["font"]) or (s["flags"] & 16) for s in span_list)


def collect_page_lines(page) -> tuple[list, int]:
    """Return (blocks of line dicts, raw get_text('text') char count)."""
    raw = len(page.get_text("text"))
    d = page.get_text("dict")
    h = page.rect.height
    blocks = []
    for b in d["blocks"]:
        if b.get("type") != 0:
            continue
        lines = []
        for ln in b.get("lines", []):
            spans = [s for s in ln["spans"] if s["text"].strip()]
            if not spans:
                continue
            text = "".join(s["text"] for s in spans)
            text = re.sub(r"[ \t\xa0]+", " ", text).strip()
            if not text:
                continue
            cy = (ln["bbox"][1] + ln["bbox"][3]) / 2.0
            zone = (cy < TOP_ZONE * h) or (cy > BOT_ZONE * h)
            lines.append(
                {
                    "text": text,
                    "size": max(s["size"] for s in spans),
                    "bold": line_is_bold(spans),
                    "y0": ln["bbox"][1],
                    "zone": zone,
                }
            )
        if lines:
            blocks.append(lines)
    return blocks, raw


def modal_body_size(doc, sample_pages: int = 100) -> float:
    counter: Counter = Counter()
    for pno in range(min(doc.page_count, sample_pages)):
        d = doc[pno].get_text("dict")
        for b in d["blocks"]:
            if b.get("type") != 0:
                continue
            for ln in b.get("lines", []):
                for s in ln["spans"]:
                    if s["text"].strip():
                        counter[round(s["size"], 1)] += len(s["text"])
    if not counter:
        return 8.3
    return counter.most_common(1)[0][0]


def looks_like_sentence(text: str) -> bool:
    stripped = ENUM_RE.sub("", text)
    if re.search(r"[.!?]\s", stripped):
        return True
    return stripped.endswith((".", ",", ";"))


def classify_block(lines: list, body_size: float) -> str | None:
    """Return 'h1'/'h2'/'h3' or None (paragraph/list)."""
    n = len(lines)
    if n > 3:
        return None
    if not all(l["bold"] for l in lines):
        return None
    if any(len(l["text"]) > 120 for l in lines):
        return None
    joined = " ".join(l["text"].strip() for l in lines)
    if looks_like_sentence(joined):
        return None
    size = max(l["size"] for l in lines)
    ratio = size / body_size if body_size else 0
    if ratio >= 1.7:
        return "h1"
    if ratio >= 1.35:
        return "h2"
    if n == 1 and ratio >= 1.25:
        return "h3"
    return None


def join_lines(lines: list) -> str:
    out = ""
    for l in lines:
        t = l["text"].strip()
        if not t:
            continue
        if not out:
            out = t
        elif out.endswith("-") and t[:1].islower():
            out = out[:-1] + t
        else:
            out = out + " " + t
    return re.sub(r"\s+", " ", out).strip()


def page_line_gaps(blocks: list) -> list:
    gaps = []
    for blk in blocks:
        for prev, cur in zip(blk, blk[1:]):
            gaps.append(cur["y0"] - prev["y0"])
    return gaps


def merge_h1(blocks: list, is_cover: bool) -> list:
    out = []
    for b in blocks:
        prev = out[-1] if out else None
        if prev and prev["type"] == "h1" and b["type"] == "h1":
            if CHAPTERISH_RE.match(prev["text"]) or is_cover:
                if prev["text"].endswith(","):
                    sep = " "
                elif CHAPTERISH_RE.match(prev["text"]):
                    sep = ": "
                else:
                    sep = " \u2014 "
                out[-1] = {
                    "type": "h1",
                    "text": (prev["text"] + sep + b["text"]).strip(),
                }
                continue
        out.append(dict(b))
    return out


def assemble_page(page_lines, body_size, page_gap, drop_norms, is_cover):
    blocks = []
    for blk in page_lines:
        kept = [
            l
            for l in blk
            if not (l["zone"] and (re.sub(r"\s+", " ", l["text"]).strip().lower() in drop_norms
                                   or BARE_NUM_RE.match(l["text"].strip())))
        ]
        if not kept:
            continue
        btype = classify_block(kept, body_size)
        if btype:
            text = join_lines(kept)
            if text:
                blocks.append({"type": btype, "text": text})
            continue
        # Paragraph(s): split on clearly-larger vertical gaps.
        segs, cur = [], [kept[0]]
        for prev, l in zip(kept, kept[1:]):
            if page_gap and (l["y0"] - prev["y0"]) > GAP_FACTOR * page_gap:
                segs.append(cur)
                cur = [l]
            else:
                cur.append(l)
        segs.append(cur)
        for seg in segs:
            text = join_lines(seg)
            if not text:
                continue
            blocks.append({"type": "li" if LI_RE.match(text) else "p", "text": text})
    return merge_h1(blocks, is_cover)


def convert_pdf(path: str, slug: str, title: str, rel_source: str) -> tuple[dict, dict]:
    doc = pymupdf.open(path)
    npages = doc.page_count
    body_size = modal_body_size(doc)

    # Pass 1: extract every page's lines; find repeated zone lines document-wide.
    all_pages = []
    raw_counts = []
    zone_pages: dict = Counter()
    zone_seen: dict = {}
    all_gaps = []
    for pno in range(npages):
        blocks, raw = collect_page_lines(doc[pno])
        raw_counts.append(raw)
        all_gaps.extend(page_line_gaps(blocks))
        seen = set()
        for blk in blocks:
            for l in blk:
                if l["zone"]:
                    norm = re.sub(r"\s+", " ", l["text"]).strip().lower()
                    seen.add(norm)
        for norm in seen:
            zone_pages[norm] += 1
        all_pages.append(blocks)
    doc.close()

    repeat_threshold = max(MIN_REPEAT_PAGES, int(npages * 0.01))
    drop_norms = {n for n, c in zone_pages.items() if c >= repeat_threshold}
    med_gap = sorted(all_gaps)[len(all_gaps) // 2] if all_gaps else 12.0

    # Pass 2: classify and assemble.
    pages_out = []
    extracted_chars = 0
    flagged = []
    for pno, page_lines in enumerate(all_pages):
        kept_zone_chars = 0
        for blk in page_lines:
            for l in blk:
                if l["zone"] and (
                    re.sub(r"\s+", " ", l["text"]).strip().lower() in drop_norms
                    or BARE_NUM_RE.match(l["text"].strip())
                ):
                    kept_zone_chars += len(l["text"]) + 1
        blocks = assemble_page(page_lines, body_size, med_gap, drop_norms, pno == 0)
        page_chars = sum(len(b["text"]) for b in blocks)
        extracted_chars += page_chars
        baseline = raw_counts[pno] - kept_zone_chars
        if baseline > 200 and page_chars < 0.85 * baseline:
            flagged.append(
                {
                    "page": pno + 1,
                    "raw": raw_counts[pno],
                    "baseline": baseline,
                    "extracted": page_chars,
                }
            )
        pages_out.append({"page": pno + 1, "blocks": blocks})

    # TOC: bookmarks when usable, else synthesised from h1 blocks.
    toc = []
    doc = pymupdf.open(path)
    for level, text, pageno in doc.get_toc():
        text = re.sub(r"\s+", " ", text).strip()
        if text and 1 <= pageno <= npages:
            toc.append({"page": pageno, "title": text})
    doc.close()
    if not toc:
        toc.append({"page": 1, "title": title})
        for pg in pages_out:
            if pg["page"] == 1:
                continue
            for b in pg["blocks"]:
                if b["type"] == "h1":
                    entry = {"page": pg["page"], "title": b["text"]}
                    if toc[-1]["title"] != b["text"]:
                        toc.append(entry)

    payload = {
        "id": slug,
        "title": title,
        "sourcePdf": rel_source,
        "pageCount": npages,
        "toc": toc,
        "pages": pages_out,
    }
    stats = {
        "id": slug,
        "pages": npages,
        "blocks": sum(len(p["blocks"]) for p in pages_out),
        "types": Counter(b["type"] for p in pages_out for b in p["blocks"]),
        "raw_chars": sum(raw_counts),
        "extracted_chars": extracted_chars,
        "flagged": flagged,
        "toc_entries": len(toc),
    }
    return payload, stats


def main() -> None:
    only = set(a.lower() for a in sys.argv[1:])

    names = sorted(
        n for n in os.listdir(VOLUMES_DIR) if n.lower().endswith(".pdf")
    )
    audits = []
    for name in names:
        a = audit_pdf(os.path.join(VOLUMES_DIR, name))
        audits.append(a)
        print(
            f"AUDIT {name}: pages={a['pages']} chars={a['chars']} "
            f"chars/page={a['chars_per_page']} images={a['images']} "
            f"drawings={a['drawings']} bookmarks={a['bookmarks']}"
        )

    os.makedirs(OUT_DIR, exist_ok=True)
    for n in os.listdir(OUT_DIR):
        if n.lower().endswith(".json"):
            os.remove(os.path.join(OUT_DIR, n))

    manifest = []
    for a in audits:
        name = a["file"]
        if only and name.lower() not in only:
            continue
        if a["images"] != 0 or a["drawings"] != 0:
            print(f"SKIP (images={a['images']}, drawings={a['drawings']}): {name}")
            continue
        slug = slugify(name)
        title = title_from_filename(name)
        rel_source = f"assets/materials/volumes/{name}".replace(os.sep, "/")
        payload, stats = convert_pdf(
            os.path.join(VOLUMES_DIR, name), slug, title, rel_source
        )
        out_path = os.path.join(OUT_DIR, f"{slug}.json")
        with open(out_path, "w", encoding="utf-8", newline="\n") as f:
            json.dump(payload, f, ensure_ascii=False, separators=(",", ":"))
        # Verify it loads cleanly.
        with open(out_path, "r", encoding="utf-8") as f:
            json.load(f)
        content_bytes = os.path.getsize(out_path)
        manifest.append(
            {
                "id": slug,
                "title": title,
                "file": f"assets/materials/content/{slug}.json",
                "pageCount": stats["pages"],
                "sourcePdf": rel_source,
                "sourceBytes": a["bytes"],
                "contentBytes": content_bytes,
            }
        )
        t = stats["types"]
        ratio = (
            stats["extracted_chars"] / stats["raw_chars"]
            if stats["raw_chars"]
            else 0
        )
        print(
            f"CONVERTED {slug}.json: pages={stats['pages']} blocks={stats['blocks']} "
            f"h1={t.get('h1', 0)} h2={t.get('h2', 0)} h3={t.get('h3', 0)} "
            f"p={t.get('p', 0)} li={t.get('li', 0)} "
            f"kb={round(content_bytes / 1024, 1)} ratio={ratio:.3f} "
            f"toc={stats['toc_entries']} flagged_pages={len(stats['flagged'])}"
        )
        for fl in stats["flagged"][:10]:
            print(
                f"  FLAG page {fl['page']}: raw={fl['raw']} baseline={fl['baseline']} "
                f"extracted={fl['extracted']}"
            )

    manifest.sort(key=lambda m: m["id"])
    with open(os.path.join(OUT_DIR, "manifest.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(manifest, f, ensure_ascii=False, separators=(",", ":"))
    with open(os.path.join(OUT_DIR, "manifest.json"), "r", encoding="utf-8") as f:
        json.load(f)

    total = sum(
        os.path.getsize(os.path.join(OUT_DIR, n))
        for n in os.listdir(OUT_DIR)
        if n.lower().endswith(".json")
    )
    print(f"MANIFEST entries={len(manifest)}")
    print(f"TOTAL content bytes={total} ({round(total / 1024 / 1024, 2)} MB)")


if __name__ == "__main__":
    main()
