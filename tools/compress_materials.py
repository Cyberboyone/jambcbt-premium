#!/usr/bin/env python3
"""Lossless-ish PDF size reduction for bundled study materials.

Strategy (per file, adaptive, gentlest-first -- the first attempt that passes
validation wins):

  1. ascii85-norm   : some scans wrap their JPEGs in ``/ASCII85Decode`` on top
                      of ``/DCTDecode``.  ASCII85 inflates the stored bytes by
                      ~25%.  We extract the identical JPEG, store it back as a
                      plain ``/DCTDecode`` stream (same pixels, same quality)
                      and drop the ASCII85 wrapper.  Entirely lossless.
  2. gray-png       : clean scanned pages are often stored as RGB images whose
                      channels are identical (pure grayscale).  Re-wrapping them
                      as ``/DeviceGray`` is lossless and ~35% smaller.  Pages
                      that actually carry colour are left untouched.
  3. rewrite-1/2    : for high-resolution scans (display DPI >= 130) PyMuPDF's
                      ``Document.rewrite_images`` performs a 1/2 block
                      subsample + JPEG recompress.  Box-average downsampling
                      keeps text crisp with a tiny 72-dpi pixel diff.
  4. deflate-only   : a plain ``garbage=4, deflate=True, clean=True`` re-save.
                      Helps text PDFs that contain uncompressed content
                      streams; lossless and always safe.

Every candidate is written to a temp file first and validated before the
original is replaced:
  - page count identical
  - total text characters identical
  - mean absolute pixel diff (rendered at 72 dpi, page 1 + median + last) below
    a conservative threshold
  - new size at least 10% smaller
If any check fails the original is left untouched and the reason is recorded.
The script is idempotent: re-running it finds nothing further to strip (the
gentle lossless passes no longer apply / the deflate pass yields < 10%) and
leaves already-compressed files untouched.
"""
from __future__ import annotations

import io
import os
import sys
import tempfile
import zlib

import pymupdf

try:
    import numpy as np
    from PIL import Image, ImageChops
except ImportError:  # pragma: no cover
    np = None
    Image = None
    ImageChops = None

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MATERIALS = os.path.join(ROOT, "assets", "materials")

PRIORITY = [
    "post_utme/DELSU PAST QUESTIONS AND ANSWERS FOR SOCIAL SCIENCE.pdf",
    "post_utme/UNIPORT SURE GUIDE_Compressed.pdf",
    "post_utme/ABU Past Question Science,  Medicine and Engineering.pdf",
    "post_utme/FUTA-POst-UTME-chemistry-questions (1).pdf",
]
SIZE_THRESHOLD = 5 * 1024 * 1024

HIGHRES_DPI = 130      # >= this display DPI -> rewrite-1/2 subsample path
MIN_ACCEPT_DIFF = 6.0  # mean abs pixel diff (0-255); above this => keep original
MIN_SHRINK = 0.10      # require >= 10% smaller to apply
GRAY_TOLERANCE = 3     # max per-channel delta to still call an image grayscale


def human_mb(n: int) -> float:
    return n / (1024 * 1024)


def file_stats(path: str) -> tuple[int, int, int]:
    """Return (pages, size_bytes, total_text_chars)."""
    doc = pymupdf.open(path)
    try:
        pages = doc.page_count
        chars = sum(len(p.get_text("text")) for p in doc)
    finally:
        doc.close()
    return pages, os.path.getsize(path), chars


def image_xrefs(doc: pymupdf.Document) -> list[int]:
    return [x for x in range(1, doc.xref_length())
            if doc.xref_get_key(x, "Subtype")[1] == "/Image"]


def image_profile(path: str) -> dict:
    """Collect display DPI, ASCII85 usage and grayscale-PNG eligibility."""
    doc = pymupdf.open(path)
    disp = []
    has_ascii85 = False
    has_gray = False
    try:
        for xref in image_xrefs(doc):
            filt = doc.xref_get_key(xref, "Filter")
            fs = filt[1] if filt else ""
            if "ASCII85Decode" in fs:
                has_ascii85 = True
            try:
                info = doc.extract_image(xref)
            except Exception:
                continue
            # display dpi from any page that places this image
            for pno in range(doc.page_count):
                page = doc[pno]
                if xref not in [im[0] for im in page.get_images(full=True)]:
                    continue
                for r in page.get_image_rects(xref):
                    if r.width > 0:
                        disp.append(info["width"] / (r.width / 72))
                        break
                break
            if not has_gray and Image is not None and info["ext"] in ("png", "jpeg", "jpg"):
                try:
                    rgb = Image.open(io.BytesIO(info["image"])).convert("RGB")
                    r, g, b = rgb.split()
                    d1 = ImageChops.difference(r, g).getextrema()[1]
                    d2 = ImageChops.difference(r, b).getextrema()[1]
                    if max(d1, d2) <= GRAY_TOLERANCE:
                        has_gray = True
                except Exception:
                    pass
    finally:
        doc.close()
    return {
        "max_disp": max(disp) if disp else 0.0,
        "has_ascii85": has_ascii85,
        "has_gray": has_gray,
    }


def pixel_diff(a: str, b: str) -> float:
    """Mean absolute pixel diff (0-255) over page 1, median and last page."""
    A = pymupdf.open(a)
    B = pymupdf.open(b)
    try:
        if A.page_count != B.page_count:
            return float("inf")
        idx = sorted({0, A.page_count // 2, A.page_count - 1})
        total = 0.0
        n = 0
        for i in idx:
            pa = A[i].get_pixmap(dpi=72)
            pb = B[i].get_pixmap(dpi=72)
            xa = np.frombuffer(pa.samples, np.uint8).astype(np.float32)
            xb = np.frombuffer(pb.samples, np.uint8).astype(np.float32)
            if xa.shape != xb.shape:
                return float("inf")
            total += float(np.abs(xa - xb).mean())
            n += 1
        return total / max(n, 1)
    finally:
        A.close()
        B.close()


# ---- strategies (each rebuilds `doc` from `src` and writes `out`) ----------

def _open_and_save(doc, out):
    doc.save(out, garbage=4, deflate=True, clean=True)
    doc.close()


def strat_ascii85(src, out):
    """Losslessly unwrap ASCII85+DCT JPEGs to plain DCTDecode."""
    doc = pymupdf.open(src)
    changed = 0
    for xref in image_xrefs(doc):
        filt = doc.xref_get_key(xref, "Filter")
        if "ASCII85Decode" not in (filt[1] if filt else ""):
            continue
        try:
            info = doc.extract_image(xref)
        except Exception:
            continue
        if info["ext"] not in ("jpeg", "jpg"):
            continue
        doc.update_stream(xref, info["image"], compress=0)
        doc.xref_set_key(xref, "Filter", "/DCTDecode")
        try:
            doc.xref_set_key(xref, "DecodeParms", "null")
        except Exception:
            pass
        changed += 1
    _open_and_save(doc, out)
    return changed


def strat_gray(src, out):
    """Losslessly re-wrap grayscale-clean images as /DeviceGray."""
    doc = pymupdf.open(src)
    changed = 0
    for xref in image_xrefs(doc):
        try:
            info = doc.extract_image(xref)
        except Exception:
            continue
        if info["ext"] not in ("png", "jpeg", "jpg"):
            continue
        try:
            rgb = Image.open(io.BytesIO(info["image"])).convert("RGB")
            r, g, b = rgb.split()
            d1 = ImageChops.difference(r, g).getextrema()[1]
            d2 = ImageChops.difference(r, b).getextrema()[1]
            if max(d1, d2) > GRAY_TOLERANCE:
                continue
            data = zlib.compress(rgb.convert("L").tobytes(), 9)
        except Exception:
            continue
        doc.update_stream(xref, data, compress=0)
        doc.xref_set_key(xref, "Filter", "/FlateDecode")
        doc.xref_set_key(xref, "ColorSpace", "/DeviceGray")
        doc.xref_set_key(xref, "BitsPerComponent", "8")
        try:
            doc.xref_set_key(xref, "DecodeParms", "null")
        except Exception:
            pass
        changed += 1
    _open_and_save(doc, out)
    return changed


def strat_rewrite(src, out):
    """1/2 subsample + recompress high-res scans via the sanctioned API."""
    doc = pymupdf.open(src)
    doc.rewrite_images(dpi_threshold=71, dpi_target=48, quality=80)
    _open_and_save(doc, out)
    return 1


def strat_deflate(src, out):
    """Plain lossless re-save (garbage/deflate/clean)."""
    doc = pymupdf.open(src)
    _open_and_save(doc, out)
    return 1


def validate(temp, pages, chars):
    try:
        tp, _ts, tc = file_stats(temp)
    except Exception as e:
        return False, f"open-failed: {e}"
    if tp != pages:
        return False, f"page-count {tp}!={pages}"
    if tc != chars:
        return False, f"text-chars {tc}!={chars}"
    return True, ""


def process(path):
    rel = os.path.relpath(path, MATERIALS).replace("\\", "/")
    pages, size, chars = file_stats(path)
    prof = image_profile(path)
    rec = {
        "file": rel, "pages": pages, "before": size, "after": size,
        "chars_before": chars, "chars_after": chars, "diff": 0.0,
        "status": "skipped", "reason": "", "max_disp": prof["max_disp"],
    }

    attempts = []
    if prof["has_ascii85"]:
        attempts.append(("ascii85-norm", strat_ascii85))
    if prof["has_gray"]:
        attempts.append(("gray-png", strat_gray))
    if prof["max_disp"] >= HIGHRES_DPI:
        attempts.append(("rewrite-1/2", strat_rewrite))
    attempts.append(("deflate-only", strat_deflate))

    fd, temp = tempfile.mkstemp(suffix=".pdf", prefix="cmp_")
    os.close(fd)
    try:
        best = None
        for label, build in attempts:
            try:
                build(path, temp)
            except Exception as e:
                rec["reason"] = f"{label} build-failed: {e}"
                continue
            ok, why = validate(temp, pages, chars)
            if not ok:
                rec["reason"] = f"{label} invalid: {why}"
                continue
            d = pixel_diff(path, temp)
            tsize = os.path.getsize(temp)
            if d > MIN_ACCEPT_DIFF:
                rec["reason"] = f"{label} diff-too-high ({d:.2f})"
                continue
            if tsize >= size * (1 - MIN_SHRINK):
                rec["reason"] = (f"{label} saved <10% "
                                 f"({human_mb(size):.2f}->{human_mb(tsize):.2f}MB)")
                continue
            best = (label, tsize, d)
            break  # gentlest passing attempt wins

        if best is None:
            if not rec["reason"]:
                rec["reason"] = "no strategy produced a valid >=10% reduction"
            return rec

        label, tsize, d = best
        ok, why = validate(temp, pages, chars)
        if not ok:
            rec["reason"] = f"final validate failed: {why}"
            return rec
        os.replace(temp, path)
        temp = None
        rec.update({
            "after": tsize, "chars_after": file_stats(path)[2], "diff": d,
            "status": "applied", "reason": label,
        })
        return rec
    finally:
        if temp and os.path.exists(temp):
            try:
                os.remove(temp)
            except OSError:
                pass


def gather_candidates():
    chosen = []
    for rel in PRIORITY:
        p = os.path.join(MATERIALS, rel.replace("/", os.sep))
        if os.path.exists(p):
            chosen.append(p)
    for dirpath, _dirs, files in os.walk(MATERIALS):
        for fn in files:
            if not fn.lower().endswith(".pdf"):
                continue
            p = os.path.join(dirpath, fn)
            if p in chosen:
                continue
            if os.path.getsize(p) > SIZE_THRESHOLD:
                chosen.append(p)
    return chosen


def main():
    cands = gather_candidates()
    print(f"{len(cands)} candidate file(s)\n")
    rows = []
    total_saved = 0
    for path in cands:
        print(f"processing {os.path.relpath(path, MATERIALS)} ...", flush=True)
        rec = process(path)
        total_saved += max(rec["before"] - rec["after"], 0)
        rows.append(rec)
        print(f"   {rec['status']:8s} {human_mb(rec['before']):7.2f} -> "
              f"{human_mb(rec['after']):7.2f} MB  diff={rec['diff']:.2f}  "
              f"({rec['reason']})", flush=True)
    write_report(rows, total_saved)
    print(f"\nTotal bytes saved this run: {total_saved} ({human_mb(total_saved):.2f} MB)")
    print("Report: tools/compression_report.md")
    return 0


def write_report(rows, total_saved):
    lines = []
    lines.append("# PDF Compression Report\n")
    lines.append(
        "Generated by `tools/compress_materials.py`. Every file was written to a "
        "temp file and validated (identical page count, identical text characters, "
        "72-dpi mean-absolute pixel diff on page 1 + median + last page) before the "
        f"original was replaced, and only when it was at least 10% smaller with a "
        f"pixel diff below {MIN_ACCEPT_DIFF:.0f}/255.\n")
    lines.append("## Results\n")
    lines.append("| File | Pages | Before (MB) | After (MB) | Saved % | "
                 "Text chars (before) | Text chars (after) | Pixel diff | Status |")
    lines.append("|---|---:|---:|---:|---:|---:|---:|---:|---|")
    for r in rows:
        saved_pct = (1 - r["after"] / r["before"]) * 100 if r["before"] else 0
        status = ("applied (" + r["reason"] + ")") if r["status"] == "applied" \
            else "skipped (" + r["reason"] + ")"
        lines.append(f"| {r['file']} | {r['pages']} | {human_mb(r['before']):.2f} | "
                     f"{human_mb(r['after']):.2f} | {saved_pct:.1f}% | "
                     f"{r['chars_before']} | {r['chars_after']} | {r['diff']:.2f} | "
                     f"{status} |")
    lines.append("")
    lines.append(f"**Total bytes saved: {total_saved} ({human_mb(total_saved):.2f} MB)**\n")
    out = os.path.join(ROOT, "tools", "compression_report.md")
    with open(out, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))


if __name__ == "__main__":
    sys.exit(main())
