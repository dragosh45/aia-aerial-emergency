# Final Submission Checklist (`Project_T14_GogaPreda/`)

> Aligned with `Proiect.pdf` (pp. 9–14) & `Fișa disciplinei` (§9). Run `python3 scripts/verify_submission.py` anytime to verify readiness.

## 1. Ready & Verified Deliverables

| Deliverable | File(s) | Status |
|---|---|---|
| Reproducible ML Pipeline & Configs | `main.py`, `functions/*.py`, `configs/config_team*.yaml` | **READY** (`16/16 pytest` passing) |
| Trained Team Models & Held-Out Test | `models_team/model_improved.pt` (`6.22 MB`), `results_team/metrics/` (`0.9548` test macro-F1, `TEST_SET_USED.json`) | **READY** |
| W9 Variant Table (4 CNN runs + 5 Baseline) | `results_team*` (`MobileNetV3-Small 224/160/seed7`, `EfficientNet-B0 224`) | **READY** |
| Robustness, Calibration & EDA Figures | `results_team/metrics/{robustness_test.csv,calibration_improved.json}`, `documents/report/figures/` (11+ figures) | **READY** |
| Offline Gradio + Grad-CAM App | `app/app.py --model improved --model-path models_team/model_improved.pt` (`11.97 ms` 1-thread CPU) | **READY** |
| M2 Continuation Presentation (PDF) | `documents/M2_CONTINUATION_PRESENTATION_EN.pdf` (11 continuation slides, M1 untouched) | **READY** |
| Complete M1 + M2 Presentation (PDF) | `documents/FULL_PRESENTATION_M1_PLUS_M2_EN.pdf` (original M1 Slides 1–20 + 11 continuation = 31 slides) | **READY** |
| Updated Technical Report Draft (A4, TNR 12pt) | `documents/Final_Report_DRAFT.pdf` (23 body pages excl. appendices, 14 figures) | **DRAFT READY** (finalize 3 team TODOs) |
| Learning Pack & Obsidian Diagrams | `documents/learning_m2/00_START_HERE.md`, `01_CNN_AND_IMPROVED_MODEL_GUIDE_EN.md`, `02_ARCH_AND_CODE_DIAGRAMS_OBSIDIAN.md` | **READY** |
| Honest AI-Use Audit Trail | `RUN_EVIDENCE.md`, `documents/logs/AI_TOOL_RUN_2026-11-04.md`, `documents/logs/AI_TOOL_RUN_2026-12-04.md` | **READY** |

---

## 2. Final 4 Team-Only Steps Before Uploading to E-Learning

1. **Fill `LOG.md` & `documents/logs/W01–W14.md`** with your real dated sessions (Răzvan & Dragoș).
2. **Run W11 External Generalization Test:**
   - Download 20–50 legal aerial images outside AIDER (e.g., Wikimedia Commons, no identifiable persons) into `local_data/external_w11/` + fill `metadata.csv` from `data/external_template.csv`.
   - Run:
     ```bash
     source .venv/bin/activate
     python functions/eval_external.py --images-dir local_data/external_w11 --metadata local_data/external_w11/metadata.csv
     ```
3. **Finalize `documents/Final_Report.pdf`:**
   - Add the W11 external results, confirm §10 team contributions + any personal prose tweaks in `documents/report/Final_Report_DRAFT.md`, rebuild via `python3 documents/report/build_report_typst.py`, and copy/rename to `documents/Final_Report.pdf`.
4. **Record `documents/Demo.mp4` (2–3 min)** following `documents/Scenariu_video_2-3min.md`, confirm Python acceptance + folder name (`Project_T14_GogaPreda/`) with Prof. Pană, and verify a clean run of `python -m pytest -v`.
