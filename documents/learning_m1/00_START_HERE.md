# Start here — all current study documents are English

This edition expands the original study package based on your questions. Earlier Romanian PDFs/Markdown are preserved under `archive_ro/`; use the English files below. The original colleague-supplied project documents are preserved unchanged outside this study package.

## Edit directly in Obsidian

- [Editable presentation — 20 slides](05_M1_PRESENTATION_EN.md)
- [Editable speaker notes](04_SPEAKER_NOTES_EN.md)
- [How to edit, preview and export](EDIT_IN_OBSIDIAN.md)

Open these notes and press **⌘E** to edit. The presentation note is an editable content copy with embedded diagrams; existing PDFs do not update automatically. Obsidian's own PDF export uses its note layout.

## Training or a loaded model? Start with this clarification

[What was trained, loaded and evaluated? — PDF](EXECUTION_STATUS_EN.pdf) · [source](10_EXECUTION_STATUS_EN.md). We trained five fresh baseline pipelines on real AIDER data, selected an SVM on validation, and separately loaded the supplied trained CNN for a feature-map illustration. The 962 held-out test images are part of AIDER; this local run did not evaluate them.

## New: the actual local run

[Illustrated local run walkthrough — PDF](LOCAL_RUN_WALKTHROUGH_EN.pdf) · [source](08_LOCAL_RUN_WALKTHROUGH_EN.md). This records the 8 November assisted execution: commands, actual data rows, observed function calls, feature/scaler/SVM values and local validation results. The main deck now has 20 slides with an optional ten-minute rehearsal route: real scene examples, training/selection, measured HSV pixel bins, actual HOG patterns, the SVM prediction and local results.

## New: see the algorithm work

- [Visual algorithm companion — PDF](VISUAL_EXPLAINER_EN.pdf): 13 optional study/backup pages with HSV swatches, actual pixel bins and histograms, HOG images, the SVM route, Gradio, PEAS, macro-F1 and actual saved-CNN feature maps.
- [Open the offline pixel-to-prediction explorer](PIXEL_TO_PREDICTION_EXPLORER.html): choose five validation scenes and click pixels to inspect colour bins and HOG cells. This standalone HTML uses cached local-baseline predictions; selecting a pixel does not alter classification.
- The main deck groups the problem (1–3), approach (4), code pipeline (5), data (6–8), the baseline and feature pipeline (9–14), results (15–16), planned CNN comparison (17–18), M1 achievements (19) and plan (20). The repeated header now omits the dataset name. The notes start at Slide 1; drone/Pi transfer questions, Gradio wiring, model definitions and a worked macro-F1 calculation are attached to the relevant slides. The complete guide now embeds and links these figures in its colour, HOG, SVM, CNN and Gradio sections. The main deck now also includes measured HSV histograms, the fitted SVM route, why we compare a baseline and CNN, and actual CNN feature maps. The CNN picture is one previously recorded inference with the supplied checkpoint, not new CNN training or test evaluation. Slide 20 now compares onboard and ground processing; the opening notes explain video-frame input, separate alert rules and keeping footage available for review.

## Continue the slide review

[Overall assessment — PDF](M1_PRESENTATION_REVIEW_EN.pdf) · [source](11_PRESENTATION_REVIEW_EN.md). The presenter notes now give each slide a short quoted **Say** script, three **Remember** bullets, and **Possible questions / concepts** with brief answers. Read the quoted text during rehearsal and keep the question section for preparation. The 915-word spoken core leaves room for pointing and transitions; delivery still needs a timed rehearsal.

The early slides have been revised through the data/imbalance slide. Resume at **slide 8, “Separate learning, model choice and final testing.”** Slides 1–8 are retained. The expanded model explanation begins at slide 9: the working M1 baseline leads through colour histograms, HOG, SVM training and results; slides 17–18 explain the CNN as the next local training/comparison step. The optional rehearsal route still totals ten minutes.

## Recommended reading route

1. [English learning guide — PDF](AIDER_LEARNING_GUIDE_EN.pdf) · [editable source](02_UNDERSTAND_THE_PROJECT_EN.md). Start at chapters 1–3: reading order versus execution order, all of main.py, config/seed and the full-run dependency example.
2. Chapters 4–8 explain the data, every image-to-numbers box, scaler, SVC/SVM, candidate selection and validation macro-F1. Blue terms jump to the glossary **inside the same PDF**.
3. Chapter 11 shows the internals of **all eight stages**. Chapter 12 links every diagram to the relevant concept.
4. [File/module map](FILE_MAP_EN.pdf) · [Markdown](01_FILE_MAP_EN.md) · [complete original-file inventory](FILE_INVENTORY.csv).
5. [Run and observe](RUN_AND_OBSERVE_EN.pdf) · [commands](03_RUN_AND_OBSERVE_EN.md). This gives manual reproduction instructions; the completed assisted baseline run is in the new walkthrough.
6. [English M1 deck — 20 slides / optional 10-minute route](M1_PRESENTATION_EN.pdf) and [English speaker notes](M1_SPEAKER_NOTES_EN.pdf). Their scope stays problem, data, first model and plan.

## Direct visual/reference links

- [Standalone glossary](GLOSSARY_EN.pdf) · [glossary Markdown](07_GLOSSARY_EN.md).
- [Diagram atlas](DIAGRAM_ATLAS_EN.pdf): all vector diagrams and the actual CNN feature-map figure at readable page size.
- [New problem/data/model SVG and PNG diagrams](story_assets/): drone-to-review scenario, actual local server/UI, approach, data origin, held-out test, two models and training loops.
- [Editable Obsidian/Mermaid diagrams](06_DIAGRAMS_OBSIDIAN.md).
- [English SVG/PNG assets](assets/): full main flow, full run, configuration/seed, all eight stage internals, SVM scoring/geometry, candidate loop and worked macro-F1, plus original data/training/inference visuals.

## The most important clarification

`baseline` is **not the first preparation stage**. The reading route uses it as the easiest model to study. A fresh run needs download/images → check/manifest → split → baseline. Calling baseline alone does not execute those earlier stages. The reference archive already has saved check/split outputs, but retraining also requires the real images at a valid local path.

Baseline and CNN training both use the shared split; the CNN does not depend on the fitted SVM. `all` schedules check, split, baseline, improved, evaluate and robustness; it excludes download, gallery and the Gradio app.

## Code and evidence

Added concise English comments in `main.py` for config, seed, override, run modes and dispatch; in `utils.py` for path resolution and seed limitations; in `pipeline.py` for each stage's inputs/output purpose; in `baseline.py` for library inheritance and keeping the best fitted object. Existing learning comments remain. Executable syntax trees are checked unchanged.

Update, 8 November: dependencies and AIDER were downloaded, all 13 synthetic tests passed, and check/split/baseline ran locally. results_m1/ contains the evidence; models_m1/ contains the fitted baseline. The updated deck uses local validation results. Baseline training was executed locally. The supplied CNN was loaded for inference; its AIDER training and final test evaluation have not been repeated locally. Do not imply student-independent work that has not happened.

The app currently loads original `models/` artifacts; it cannot select `models_m1/` via its CLI. See the run guide before demonstrating a separately trained model.

## Rebuild

From this directory, with Python 3, pandoc and typst installed:

```bash
./build_pdfs.sh
```

The build only generates documentation/diagrams. It does not execute the ML pipeline. `render_validation.py` can later draw a saved local validation matrix from `results_study` without new inference.

Course references: `Proiect-1.pdf` p. 9 (M1 scope), p. 13 (marks), p. 14 (AI attribution). Those are reference requirements, not automatic instructions to email, upload or invent activity. The study package remains AI-assisted; verify it, cite assistance and describe actual contributions honestly.
