# Reading materials: how they're delivered and maintained

Two delivery paths ship side by side, chosen per file:

| Path | Used for | Reader |
|------|----------|--------|
| **Native reader** | Pure-text syllabus volumes (no figures) | `lib/screens/material_reader_screen.dart` |
| **PDF viewer** | Everything with figures, past questions, Post-UTME scans | `lib/screens/pdf_viewer_screen.dart` (pdfrx) |

`StudyMaterialsService` decides: an entry with a `contentPath` opens the native
reader, everything else opens the PDF viewer.

```dart
const StudyMaterial(
  id: 'che_vol_1',
  ...
  assetPath: 'assets/materials/volumes/JAMB_Chemistry_Volume_I_Foundations_of_Chemistry.pdf',
  contentPath: 'assets/materials/content/jamb_chemistry_volume_i_foundations_of_chemistry.json',
),
```

## Why two paths

The old viewer used `printing`'s `PdfPreview` — a *print preview* widget. It pushed the whole
PDF through the print pipeline, had no continuous scroll, no search and no pinch zoom, and it
was the source of the "PDF view is bad" complaint. It was replaced with **pdfrx 2.4.8**, which
gives continuous scrolling, pinch zoom, in-document search, a page slider, jump-to-page and
"resume where you left off".

Text-only volumes are still better than PDF on a phone: they reflow to any font size, search
instantly, weigh a fraction of the file and never show a white page while a raster renders.
Volumes that contain *any* figure, diagram or equation (the four Physics volumes, 1,534–3,449
vector drawings each) must stay PDF — converting them would throw the drawings away.

> `pdfrx` is pinned to **2.4.8**: 2.5.0 started requiring the separate `material_ui` package.
> If you bump it, re-read `PdfViewerParams` — it is compared with `==`, so callback lists must
> be cached instances, never inline closures, or the viewer re-lays out on every rebuild.

## Converting a volume to native content

```bash
python tools/convert_materials.py     # from the repo root; idempotent
```

Output: `assets/materials/content/<slug>.json` plus `manifest.json`.

**Selection rule** — a volume is converted only when it has `images == 0` **and**
`vector drawings == 0`, with at least 400 characters per page. Anything else stays a PDF.
The script prints, for every file, why it converted or skipped.

**Schema**

```json
{
  "id": "jamb_chemistry_volume_i_foundations_of_chemistry",
  "title": "JAMB Chemistry Volume I Foundations of Chemistry",
  "sourcePdf": "assets/materials/volumes/JAMB_Chemistry_Volume_I_Foundations_of_Chemistry.pdf",
  "pageCount": 393,
  "toc": [{ "page": 12, "title": "CHAPTER 3: Chemical Equations" }],
  "pages": [
    { "page": 1, "blocks": [
      { "type": "h1", "text": "CHAPTER 1: FOUNDATIONS" },
      { "type": "p",  "text": "Paragraph text..." },
      { "type": "li", "text": "• a bullet item" }
    ] }
  ]
}
```

* `type` ∈ `h1 | h2 | h3 | p | li`; unknown values fall back to `p`.
* `pages` is dense and strictly `1..pageCount` — the reader's page→scroll maths depends on it.
* Extraction joins lines into paragraphs (de-hyphenating `exam-`/`ple`), drops running
  headers/footers detected document-wide, classifies headings from font size/bold/numbering,
  and keeps ≥97% of the source characters on every file.

`tools/materials_report.md` holds the full audit (every volume: pages, chars/page, images,
drawings, decision) plus before/after sizes and quality samples.

### Current coverage

The library was replaced on 2026-11-04 with **37 "Course-Style Study Note" volumes**
across 14 subjects (Use of English, Mathematics, Biology, Chemistry, Physics,
Literature, Economics, Government, Commerce, Financial Accounting, Agricultural
Science, Geography, Computer Studies, Physical & Health Education). All 37 are
digital-born PDFs with healthy text layers (1,700–2,000 chars/page) but thousands of
vector drawings per file (styled rules, boxes and diagrams), so **none meet the
0-images/0-vector-drawings bar and all 37 open in the pdfrx PDF viewer**. The
previous 18-volume set (14 converted to native JSON) was removed together with the
old past-question books; past questions await a new drop.

Conversion is automatic for future pure-text volumes: drop the PDF in
`assets/materials/volumes/`, run `python tools/convert_materials.py`, and copy
`contentPath` from `assets/materials/content/manifest.json` when it converts.

## Shrinking the PDFs

```bash
python tools/compress_materials.py    # idempotent; writes tools/compression_report.md
```

Only replaces a file when the result is **≥10% smaller, page count identical, text layer
byte-identical, and the 72-dpi pixel diff of two sample pages stays under 6/255** — otherwise
the original is kept and the reason recorded. High-DPI scans get block-downsampled +
JPEG-recompressed; already-tight scans and text PDFs only get content-stream/garbage
recompression (lossless).

Measured against `git HEAD`:

| File | Before | After |
|------|-------:|------:|
| Physics Volume I | 14.85 MB | 1.67 MB |
| Physics Volume II | 7.77 MB | 0.94 MB |
| Physics Volume III | 13.54 MB | 1.57 MB |
| DELSU Post-UTME (scan) | 26.29 MB | 11.03 MB |
| UNIPORT Sure Guide (scan) | 15.41 MB | 12.35 MB |
| ABU Science/Medicine/Eng. (scan) | 1.40 MB | 0.93 MB |
| **All 51 bundled PDFs** | **126.7 MB** | **75.9 MB** |

Packaged effect, measured inside the two CI-built APKs (every zip entry inspected):
the materials payload went **85.49 → 68.32 MB** compressed (126.70 → 96.14 MB raw),
i.e. −17.17 MB, while the build gained pdfrx's `libpdfium.so` (+16.40 MB across the
3 ABIs) and the 15 reader JSONs cost only ≈1.0 MB compressed. Net APK size:
**147.13 → 148.70 MB (+1.6 MB, ≈1%)** — the compression paid entirely for the native
PDF engine. (The "115.1 MB" figure quoted for older builds is GitHub's artifact
archive size, not the APK file.)

Two files are already at their lossless floor and were deliberately left alone: the
Use-of-English past questions (10.66 MB — content streams already Flate-compressed ~10:1,
only 3.4% left to squeeze) and the FUTA chemistry scan (0.66 MB, JPEG2000). Going further
there means re-encoding visible quality away.

The 37 course-style volumes added in 2026-11 are also at their floor: a direct run of
`tools/compress_materials.py`'s `process()` over every one of them applied **0 of 37**
(each was already ≥10% beyond what a further lossless re-save could win).

## Adding a new material

1. Drop the PDF into `assets/materials/volumes|past_questions|post_utme/`.
2. Run `python tools/convert_materials.py` (skip if it has figures or is a scan).
3. Add a `StudyMaterial` in `lib/services/study_materials_service.dart`, copying
   `contentPath` from `assets/materials/content/manifest.json` when it converted.
4. `python tools/compress_materials.py`.
5. ```bash
   flutter test test/study_content_test.dart test/study_materials_test.dart
   flutter analyze
   ```
   The tests assert that every `assetPath` and every `contentPath` exists on disk and that
   every content file parses with pages in strict order — so a broken catalog entry fails CI
   instead of surfacing as an error screen.

## Reader behaviour worth knowing

* **Resume** uses the shared Hive key `material_page_<id>`, so it works identically in the
  native reader and the PDF viewer.
* **Font size / line spacing / theme** (app, dark, sepia) persist across sessions
  (`reader_font_size`, `reader_line_height`, `reader_theme`).
* Page jumps work in a lazily built list via a measured-height map: heights are collected as
  pages are built, corrected against the scrollable's real total, then swept by viewport-sized
  steps until the target widget exists. No background warm-up pass — that pinned low-end CPUs.
* Search is debounced 350 ms and only jumps once typing pauses.
* Materials are free in-app and decrypted only in memory; no sharing/export/device-folder writes.
