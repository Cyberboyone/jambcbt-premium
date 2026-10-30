# JAMB CBT PREMIUM — Materials → JSON conversion report

**Pipeline:** `tools/convert_materials.py` (idempotent; SHA-256 verified byte-identical on re-run)
**Library:** PyMuPDF 1.28.2 · **Run date:** 2026-10-30
**Output:** `assets/materials/content/` — 14 volume JSONs + `manifest.json` (15 files, 20.21 MB)

## What the pipeline does

1. **Audits** every PDF in `assets/materials/volumes/` (pages, text chars, chars/page,
   `len(get_images(full=True))`, `len(get_drawings())`, bookmarks).
2. **Converts** only volumes with `images == 0 AND drawings == 0` (pure text).
3. **Extracts** with `page.get_text("dict")`:
   - lines inside a PDF text block merge into one paragraph (space-joined; de-hyphenation
     when a line ends `-` and the next starts lowercase);
   - a vertical gap > 1.6× the document's normal line height starts a new paragraph;
   - running footers (top/bottom 6% zone) that repeat on ≥ max(5, 1% of pages) document-wide,
     plus bare page numbers in those zones, are dropped;
   - headings: font size vs. the document's modal body size (8.1–8.4 pt) + bold + short/sentence
     guards → `h1` ≥1.7× body (18–24 pt bold: `CHAPTER N`, chapter titles, cover lines,
     Lekki `1. Orientation`-style sections), `h2` 1.35–1.7× body (12.2–12.5 pt bold:
     `QUESTION n — …`), `h3` 1.25–1.35× body (none exist in these sources);
   - bullet / dash / `(1)` / `a)` / `A.` / `1.`-leading lines → `li` (marker kept);
   - `h1` runs merge: `CHAPTER 1` + title → `CHAPTER 1: Comprehension`; cover lines →
     `JAMB CHEMISTRY — VOLUME I — Foundations of Chemistry`.
   - Every PDF page appears in `pages` in order with its 1-based number (0 empty pages produced).
4. **TOC:** none of the 14 pure-text PDFs has bookmarks, so TOCs are synthesised from `h1`
   headings (page-1 title entry + chapters/sections). `QUESTION n` `h2`s are deliberately
   excluded — including them would add 5,000+ unusable entries (126–747 per volume).

## Audit — all 18 files in `assets/materials/volumes/`

> The brief expected 20 volumes (Chemistry ×5). The directory actually contains **18**:
> Chemistry has only **3** volumes (I–III). Nothing is missing on our side; recorded here
> so the discrepancy is explicit.

| # | File | Pages | Chars | Chars/page | Images | Drawings | Bookmarks | Decision |
|---|------|------:|------:|-----------:|-------:|---------:|----------:|----------|
| 1 | JAMB_Biology_Volume_I_Cell_Biology_and_Diversity_of_Life.pdf | 192 | 856,160 | 4,459 | 0 | 0 | 0 | **CONVERT** |
| 2 | JAMB_Biology_Volume_II_Animal_Diversity_Nutrition_and_Digestion.pdf | 205 | 923,277 | 4,504 | 0 | 0 | 0 | **CONVERT** |
| 3 | JAMB_Biology_Volume_III_Support_Transport_Excretion_Respiration_and_Plant_Reproduction.pdf | 247 | 1,130,551 | 4,577 | 0 | 0 | 0 | **CONVERT** |
| 4 | JAMB_Biology_Volume_IV_Animal_Reproduction_Coordination_Agriculture_and_Health.pdf | 197 | 901,501 | 4,576 | 0 | 0 | 0 | **CONVERT** |
| 5 | JAMB_Biology_Volume_V_Ecology_Heredity_and_Evolution.pdf | 277 | 1,317,326 | 4,756 | 0 | 0 | 0 | **CONVERT** |
| 6 | JAMB_Chemistry_Volume_I_Foundations_of_Chemistry.pdf | 393 | 1,681,225 | 4,278 | 0 | 0 | 0 | **CONVERT** |
| 7 | JAMB_Chemistry_Volume_II_Reactions_Quantitative_and_Physical_Chemistry.pdf | 347 | 1,527,308 | 4,401 | 0 | 0 | 0 | **CONVERT** |
| 8 | JAMB_Chemistry_Volume_III_Inorganic_and_Organic_Chemistry.pdf | 498 | 2,307,453 | 4,633 | 0 | 0 | 0 | **CONVERT** |
| 9 | JAMB_Physics_Volume_I_Measurement_and_Mechanics.pdf | 566 | 945,645 | 1,671 | 17 | 3,449 | 14 | **SKIP** — vector diagrams/equations (3,449 drawings, 17 images); stays PDF |
| 10 | JAMB_Physics_Volume_II_Thermal_Physics_and_Matter.pdf | 271 | 497,491 | 1,836 | 25 | 1,534 | 7 | **SKIP** — vector diagrams (1,534 drawings, 25 images); stays PDF |
| 11 | JAMB_Physics_Volume_III_Waves_Sound_Light_and_Optics.pdf | 462 | 966,395 | 2,092 | 49 | 2,944 | 9 | **SKIP** — vector diagrams (2,944 drawings, 49 images); stays PDF |
| 12 | JAMB_Physics_Volume_IV_Electricity_Magnetism_and_Modern_Physics.pdf | 536 | 1,357,914 | 2,533 | 7 | 2,772 | 0 | **SKIP** — vector diagrams (2,772 drawings, 7 images); stays PDF |
| 13 | JAMB_The_Lekki_Headmaster_Complete_Literature_Guide.pdf | 89 | 420,407 | 4,724 | 0 | 0 | 0 | **CONVERT** |
| 14 | JAMB_Use_of_English_Volume_I_Comprehension_Cloze_and_Register.pdf | 493 | 2,240,380 | 4,544 | 0 | 0 | 0 | **CONVERT** |
| 15 | JAMB_Use_of_English_Volume_II_Lexis_and_Interpretation.pdf | 473 | 2,218,750 | 4,691 | 0 | 0 | 0 | **CONVERT** |
| 16 | JAMB_Use_of_English_Volume_III_Idioms_Phrasal_Verbs_and_Grammar.pdf | 409 | 1,883,070 | 4,604 | 0 | 0 | 0 | **CONVERT** |
| 17 | JAMB_Use_of_English_Volume_IV_Structure_Concord_and_Reported_Speech.pdf | 232 | 1,070,856 | 4,616 | 0 | 0 | 0 | **CONVERT** |
| 18 | JAMB_Use_of_English_Volume_V_Spelling_Usage_and_Oral_English.pdf | 191 | 870,143 | 4,556 | 0 | 0 | 0 | **CONVERT** |

**Result: 14 converted, 4 skipped (Physics — every Physics volume has both vector drawings
and raster images, i.e. it is not pure text; they remain PDFs, as required).**

### Out of scope (never converted, no files touched)

| Directory | PDFs | Note |
|-----------|-----:|------|
| `assets/materials/past_questions/` | 18 | Out of scope per brief — skipped entirely |
| `assets/materials/post_utme/` | 15 | Out of scope per brief — skipped entirely |

No PDF anywhere under `assets/materials/` was deleted, moved or modified.

## Conversion results

One JSON per converted volume at `assets/materials/content/<slug>.json`.
`Ratio` = extracted block chars ÷ raw `page.get_text("text")` chars (target 0.85–1.15).
All files `json.load()` cleanly; page arrays are exactly `1..pageCount` in order;
every `type` ∈ {h1,h2,h3,p,li}; every `toc` non-empty and in-range.

| File (`.json`) | Pages | Blocks | h1 | h2 | h3 | p | li | KB | Ratio | TOC |
|----------------|------:|-------:|---:|---:|---:|--:|---:|---:|------:|----:|
| jamb_biology_volume_i_cell_biology_and_diversity_of_life | 192 | 3,824 | 9 | 285 | 0 | 2,363 | 1,167 | 914.3 | 0.980 | 9 |
| jamb_biology_volume_ii_animal_diversity_nutrition_and_digestion | 205 | 4,028 | 8 | 297 | 0 | 2,473 | 1,250 | 984.2 | 0.980 | 8 |
| jamb_biology_volume_iii_support_transport_excretion_respiration_and_plant_reproduction | 247 | 4,974 | 8 | 367 | 0 | 3,032 | 1,567 | 1,197.5 | 0.974 | 8 |
| jamb_biology_volume_iv_animal_reproduction_coordination_agriculture_and_health | 197 | 3,882 | 9 | 286 | 0 | 2,378 | 1,209 | 955.2 | 0.976 | 8 |
| jamb_biology_volume_v_ecology_heredity_and_evolution | 277 | 5,325 | 6 | 395 | 0 | 3,275 | 1,649 | 1,396.5 | 0.983 | 6 |
| jamb_chemistry_volume_i_foundations_of_chemistry | 393 | 8,179 | 10 | 598 | 0 | 5,046 | 2,525 | 1,826.7 | 0.981 | 10 |
| jamb_chemistry_volume_ii_reactions_quantitative_and_physical_chemistry | 347 | 6,823 | 11 | 506 | 0 | 4,181 | 2,125 | 1,642.5 | 0.977 | 11 |
| jamb_chemistry_volume_iii_inorganic_and_organic_chemistry | 498 | 9,565 | 7 | 713 | 0 | 5,900 | 2,945 | 2,455.2 | 0.982 | 7 |
| jamb_the_lekki_headmaster_complete_literature_guide | 89 | 1,723 | 11 | 126 | 0 | 1,076 | 510 | 448.4 | 0.983 | 11 |
| jamb_use_of_english_volume_i_comprehension_cloze_and_register | 493 | 7,363 | 5 | 515 | 0 | 4,680 | 2,163 | 2,339.5 | 0.981 | 5 |
| jamb_use_of_english_volume_ii_lexis_and_interpretation | 473 | 9,999 | 6 | 747 | 0 | 6,142 | 3,104 | 2,405.2 | 0.982 | 6 |
| jamb_use_of_english_volume_iii_idioms_phrasal_verbs_and_grammar | 409 | 8,692 | 7 | 638 | 0 | 5,247 | 2,800 | 2,030.9 | 0.980 | 7 |
| jamb_use_of_english_volume_iv_structure_concord_and_reported_speech | 232 | 4,837 | 8 | 356 | 0 | 2,944 | 1,529 | 1,153.1 | 0.979 | 8 |
| jamb_use_of_english_volume_v_spelling_usage_and_oral_english | 191 | 4,009 | 6 | 299 | 0 | 2,423 | 1,281 | 937.0 | 0.979 | 6 |
| **TOTAL** | **4,243** | **83,223** | **111** | **6,128** | **0** | **51,160** | **25,824** | **20,686.2** | 0.974–0.983 | **110** |

- Pages below the 0.85 per-page ratio floor: **0** (checked on every page of every file,
  after excluding the footer characters the rules require us to drop).
- Footer leakage into content: **0 blocks**. Empty pages: **0**. `h3`: 0 (see caveats).

## Sizes: before vs. after

| Group | Bytes | Size |
|-------|------:|-----:|
| All 18 volume PDFs at audit time (the brief's "52 MB" corpus) | 53,319,708 | 50.85 MiB |
| — 14 converted sources | 13,762,791 | 13.12 MiB |
| — 4 skipped Physics PDFs (stay PDF) at audit time | 39,556,917 | 37.72 MiB |
| Generated `assets/materials/content/` (14 JSON + manifest) | 21,188,462 | 20.21 MiB |

**External change observed during this task (not made by this pipeline):** at
10/30/2026 09:18–09:19, concurrently with this pipeline's run, another session's
`tools/compress_materials.py` recompressed Physics volumes I–III **in place**
(15.57→1.76 MB, 8.15→0.99 MB, 14.20→1.65 MB; Physics IV unchanged at 1.64 MB).
Re-auditing confirms the recompression changed no conversion decisions: page, image
and drawing counts are identical to the audit table (566/17/3449, 271/25/1534,
462/49/2944, 536/7/2772), and `manifest.sourceBytes` still matches disk for all 14
converted PDFs — those were never touched, and no JSON output changed. Current
on-disk totals:

| Group | Bytes | Size |
|-------|------:|-----:|
| All 18 volume PDFs on disk now (Physics recompressed) | 19,797,103 | 18.88 MiB |
| — 14 converted sources (unchanged) | 13,762,791 | 13.12 MiB |
| — 4 Physics PDFs now | 6,034,312 | 5.75 MiB |

Against the original 50.85 MiB corpus the content directory is **60% smaller**.
Against today's post-recompression 18.88 MiB volumes directory it is slightly larger —
because the PDFs store text Flate-compressed (~50% ratio) while JSON must store it
verbatim: ~19.0 MB of the 20.2 MB is the extracted text itself; structure/JSON overhead
is only ~1.2 MB. (The brief's "far smaller than 52 MB" expectation mostly counted the
37.72 MiB of Physics PDFs, which are never converted.) Gzipping at app build time would
shrink it well under 5 MB.

## Quality samples (first 40 blocks)

### 1) Use of English Vol I — `jamb_use_of_english_volume_i_comprehension_cloze_and_register.json`

```
TOC: [{"page":1,"title":"JAMB Use of English Volume I — Comprehension Cloze and Register"},
      {"page":2,"title":"How to Use This Volume"}, {"page":2,"title":"Contents"},
      {"page":3,"title":"CHAPTER 1: Comprehension"},
      {"page":304,"title":"CHAPTER 2: Cloze Test and Language Register"}]

  p  1 [h1] JAMB USE OF ENGLISH — VOLUME I — Comprehension Cloze and Register
  p  1 [ p] Complete worked past-question textbook · Chapters 1–2
  p  1 [ p] Each treatment preserves a semantic question and option set, independently establishes the answer, explains every distractor, teaches the governing la ...
  p  1 [ p] principle and discloses source reconstruction.
  p  2 [h1] How to Use This Volume
  p  2 [ p] Attempt every item before reading the disposition. For comprehension and cloze work, use the supplied context. For lexis, grammar and oral forms, iden ...
  p  2 [h1] Contents
  p  2 [ p] Chapter 1: Comprehension
  p  2 [ p] Chapter 2: Cloze Test and Language Register
  p  3 [h1] CHAPTER 1: Comprehension
  p  3 [ p] JAMB syllabus-aligned worked questions, distractor analysis and transferable language lessons.
  p  3 [h2] QUESTION 1 · 1978 Passage 1, Q1
  p  3 [ p] Passage evidence (source-normalized excerpt). 1978: PASSAGE A All over the world till lately, and in most of the world still today, Jamb Remix Series  ...
  p  3 [ p] Question. The author observes that
  p  3 [ p] Options — source-normalized.
  p  3 [li] A. war; pestilence and famine were caused by the extravagance of nature
  p  3 [li] B. nature was heartless and senseless
  p  3 [li] C. there was a time when uncontrolled birth made sense
  p  3 [li] D. it was wise at a time when mankind did not interfere with normal reproduction
  p  3 [li] E. nature was heartless in its reproductive process. Which of the these statements does not express the opinion of the author?
  p  3 [ p] Correct answer/editorial disposition. C. there was a time when uncontrolled birth made sense
  p  3 [ p] Independent reasoning. Classify the task, locate the decisive sentence and compare the scope of each option. The wording and contextual logic support  ...
  p  3 [ p] Why every option succeeds or fails. A (war; pestilence and famine were caused by the extravagance of nature) is rejected because it is unsupported, di ...
  p  3 [ p] Broad comprehension lesson. Comprehension is evidence-based interpretation, not memory or personal opinion. Read the question first for its task: main ...
  p  3 [ p] Exam method, assumptions and traps. Use elimination systematically. Reject an option that contradicts the passage, imports outside knowledge, exaggera ...
  p  3 [ p] Further verification and application. A strong answer survives three checks. First, scope: it is neither narrower nor broader than the question. Secon ...
  p  4 [ p] corrupt, preserve recoverable wording, avoid inventing unsupported facts, and disclose reconstruction. The examination shortcut is not guessing quickl ...
  p  4 [h2] QUESTION 2 · 1978 Passage 1, Q2
  p  4 [ p] Passage evidence (source-normalized excerpt). 1978: PASSAGE A All over the world till lately, and in most of the world still today, Jamb Remix Series  ...
  p  4 [ p] Question. Which interpretation is best supported by the passage?
  p  4 [ p] Options — source-normalized.
  p  4 [li] A. the stated central idea
  p  4 [li] B. an unrelated claim
  p  4 [li] C. a contradiction of the writer
  p  4 [li] D. a detail absent from the passage
  p  4 [ p] Correct answer/editorial disposition. A. the stated central idea
  p  4 [ p] Independent reasoning. Classify the task, locate the decisive sentence and compare the scope of each option. The wording and contextual logic support  ...
  p  4 [ p] Why every option succeeds or fails. A (the stated central idea) best satisfies the wording and scope of the question when checked against the passage. ...
  p  4 [ p] Broad comprehension lesson. Comprehension is evidence-based interpretation, not memory or personal opinion. Read the question first for its task: main ...
  p  4 [ p] Exam method, assumptions and traps. Use elimination systematically. Reject an option that contradicts the passage, imports outside knowledge, exaggera ...
```

### 2) Chemistry Vol I — `jamb_chemistry_volume_i_foundations_of_chemistry.json`

```
TOC: [{"page":1,"title":"JAMB Chemistry Volume I — Foundations of Chemistry"},
      {"page":2,"title":"How to Use This Volume"}, {"page":2,"title":"Contents"},
      {"page":3,"title":"CHAPTER 1: Nature of Matter and Separation of Mixtures"},
      {"page":36,"title":"CHAPTER 2: Particulate Nature, Formulae, Equations and Chemical Laws"},
      {"page":71,"title":"CHAPTER 3: Atomic Structure, Electronic Configuration and Periodicity"},
      {"page":125,"title":"CHAPTER 4: Chemical Bonding and Intermolecular Forces"},
      {"page":162,"title":"CHAPTER 5: Kinetic Theory of Matter and Gas Laws"},
      {"page":254,"title":"CHAPTER 6: Air, Composition of Air and Environmental Pollution"},
      {"page":295,"title":"CHAPTER 7: Water, Solutions and Solubility"}]

  p  1 [h1] JAMB CHEMISTRY — VOLUME I — Foundations of Chemistry
  p  1 [ p] Complete worked past-question textbook · Chapters 1–7
  p  1 [ p] Questions are independently re-derived. Corrupt scans, ambiguous data and
  p  1 [ p] incorrect historical keys are identified in the relevant treatments.
  p  2 [h1] How to Use This Volume
  p  2 [ p] Attempt every question before reading the disposition. Then compare your method with the independent reasoning, inspect why each actual distractor fai ...
  p  2 [h1] Contents
  p  2 [ p] Chapter 1: Nature of Matter and Separation of Mixtures
  p  2 [ p] Chapter 2: Particulate Nature, Formulae, Equations and Chemical Laws
  p  2 [ p] Chapter 3: Atomic Structure, Electronic Configuration and Periodicity
  p  2 [ p] Chapter 4: Chemical Bonding and Intermolecular Forces
  p  2 [ p] Chapter 5: Kinetic Theory of Matter and Gas Laws
  p  2 [ p] Chapter 6: Air, Composition of Air and Environmental Pollution
  p  2 [ p] Chapter 7: Water, Solutions and Solubility
  p  3 [h1] CHAPTER 1: Nature of Matter and Separation of Mixtures
  p  3 [ p] JAMB syllabus-aligned worked questions, distractor analysis and transferable topic lessons.
  p  3 [h2] QUESTION 1 · JAMB 1978 Q7
  p  3 [ p] i CHAPTER 1 NATURE OF MATTER. SEPARATION OF MIXTURES. . 1. Asmall quantity of solid ammonium chloride (NH,Cl) was heated gently Inatesst-tube, the sol ...
  p  3 [ p] Options — draft extraction.
  p  3 [li] A. distillation
  p  3 [li] B. sublimation
  p  3 [li] C. precipitation
  p  3 [li] D. evaporation
  p  3 [li] E. decomposition
  p  3 [ p] Correct answer/editorial disposition. B. sublimation
  p  3 [ p] Independent reasoning. Apply the defining physical property and verify that the proposed operation actually separates or identifies the stated substan ...
  p  3 [ p] Why every option succeeds or fails. A (distillation) fails the relevant property, reversibility test or separation sequence and is eliminated. B (subl ...
  p  3 [ p] Topic lesson. A pure crystalline substance has a sharp or very narrow melting/boiling range. Impurities generally lower and broaden melting point and  ...
  p  3 [ p] Exam method and traps. Name the property before naming the technique. Track each component through every step, distinguish residue from filtrate and r ...
  p  3 [ p] Further application and verification. Test the proposed method against boiling points, solubility, miscibility, particle size, thermal stability and r ...
  p  3 [ p] Extended syllabus connection. Separation and purity questions connect laboratory technique with particle behavior. Solubility, intermolecular attracti ...
  p  3 [h2] QUESTION 2 · JAMB 1978 Q39
  p  3 [li] 2. Whichof the following changes Is a physical?
  p  3 [ p] Options — draft extraction.
  p  3 [li] A. adding iron fillings to aerated water
  p  3 [li] B. adding sodium metal to water
  p  3 [li] C. cooling a solution of iron(II) sulphate to obtain the tegdrated salt
  p  3 [li] D. cooling water to obtain ice
  p  4 [li] E. buming domesticgas(Utigas)
  p  4 [ p] Correct answer/editorial disposition. D. cooling water to obtain ice
```

## Verification performed

- Every generated file (and `manifest.json`) `json.load()`s cleanly — checked inside the
  pipeline *and* by an independent verifier.
- Page arrays are exactly `1..pageCount` in order for all 14 files; no page dropped.
- All block `type`s valid; all `toc` entries non-empty and within page range.
- Per-page character floor (85% of raw minus removed footer chars): **0 pages flagged**.
- Per-file ratio: **0.974–0.983** (target 0.85–1.15) — the ~2% delta is the stripped
  running footer/page numbers, exactly as the rules require.
- Footer regex scan over all 83,223 blocks: **0 leaks**.
- Idempotency: full re-run produced **15/15 byte-identical files** (SHA-256).
- Lekki guard check: its 13 pt **bold prose blocks classify as `p`, not headings**;
  its `1. Orientation`-style sections classify as `h1`.

## Caveats (unsolved / by design)

1. **18 volumes, not 20** — Chemistry ships 3 volumes (I–III), not the 5 the brief expected,
   so 14 conversions (not ~16). Recorded in the audit table; no file is missing or skipped
   silently.
2. **Source typos are preserved verbatim** — the underlying PDFs contain OCR-era errors
   ("Inatesst-tube", "tegdrated", "buming", "Whichof", "NH,Cl"). Extraction is faithful
   (0.97–0.98 char ratio); the pipeline does not "fix" source content.
3. **Rare mid-sentence paragraph splits** — where the source PDF's own text-block boundary
   falls inside a sentence (e.g. the Chemistry cover subtitle "…ambiguous data and /
   incorrect historical keys…"), the paragraph breaks there. This follows rule 1
   ("start a new paragraph when the block id changes") but reads slightly choppy.
   Cosmetic only; no text lost.
4. **`h3` count is 0 everywhere** — these sources have no third heading tier
   (body 8.1–8.4 pt → sub-head 12.2–12.5 pt bold → chapter 18–24 pt bold). The classifier
   supports `h3` should a future source need it.
5. **TOC is chapter-level** (6–11 entries per volume): `QUESTION n` `h2`s are excluded on
   purpose (126–747 per volume would make the TOC unusable); they remain available in
   `pages` as `h2` for in-page navigation.
6. **MCQ options `A.`–`E.` and numbered stems (`2. Whichof…`) are `li`** per rule 4
   (marker kept). The Flutter renderer can style them as option lists.
7. **Content JSON (20.21 MiB) is not dramatically smaller than 13.1 MiB of converted PDFs**
   — inherent to verbatim (uncompressed) text; see "Sizes" above. It *is* 60% smaller than
   the full 50.85 MiB corpus as it existed at audit time.
8. **3 Physics PDFs were recompressed externally during this task** — another session's
   `tools/compress_materials.py` rewrote Physics I–III in place (losslessly: pages, images
   and drawings re-verified identical) shortly after this pipeline's run. This pipeline
   never writes to any PDF; the 14 converted sources and all 15 generated files are
   unaffected (`manifest.sourceBytes` matches disk for all 14).
