# Gate M2 & Final Defence Package — `documents/learning_m2/`

> **What is in this folder:** Your synchronized **Gate M2 (W8–W12) + Final Defence (W14)** learning guide, Obsidian/Mermaid architecture diagrams, and upgraded English presentation deck (built directly on top of your verified M1 visual design system in `documents/learning_m1/`).

---

## Files in This Package

| File | Purpose | When to Use |
|---|---|---|
| [01_CNN_AND_IMPROVED_MODEL_GUIDE_EN.md](01_CNN_AND_IMPROVED_MODEL_GUIDE_EN.md) | Deep walkthrough of `functions/cnn.py`, class-weighted loss math, W9 variants, robustness, Grad-CAM explainability, safety supervisor (`Fișa disciplinei` §9.6), and **14 oral defence Q&A**. | Study with Răzvan + upload to **Gemini Notebook** for flashcards & Audio Overview before M2 & W14. |
| [02_ARCH_AND_CODE_DIAGRAMS_OBSIDIAN.md](02_ARCH_AND_CODE_DIAGRAMS_OBSIDIAN.md) | 5 quoted Mermaid diagrams ready for Obsidian Excalidraw (`Cmd + P` → *Excalidraw: Insert Mermaid diagram*) with clickable `[[file.py#func]]` links: Safety-Supervisor System Context, Pipeline & Variant Selection, `cnn.py` Training Loop, Baseline vs. CNN Comparison, and Offline Gradio + Grad-CAM Sequence. | Open in Obsidian to drill code-to-concept mastery and embed into your Final Report (§5–§6). |
| `../M2_CONTINUATION_PRESENTATION_EN.pdf` & `../FULL_PRESENTATION_M1_PLUS_M2_EN.pdf` | **11-slide M2 Continuation PDF** (picking up directly after M1 with zero modifications to M1) + **31-slide Full Combined PDF** (verbatim M1 Slides 1–20 + 11 continuation slides). | Present M2 continuation at W12 or full deck at W14. |
| `FINAL_SPEAKER_NOTES_EN.md` | Slide-by-slide speaker split (**Răzvan Goga** vs. **Dragoș Preda**), exact 13–14 min pacing, live demo script, and oral exam cues. | Rehearse 2–3 times with a timer before W12 & W14. |

---

## Quick Verification & Demo Commands (Team Local Run)

```bash
source .venv/bin/activate

# 1. Run full unit + end-to-end synthetic tests
python -m pytest -v

# 2. Launch offline Gradio demo with the team's trained CNN + Grad-CAM
python app/app.py --model improved --model-path models_team/model_improved.pt

# 3. Compare live against the team's classical baseline
python app/app.py --model baseline --model-path models_team/model_baseline.joblib --port 7861
```

---

## What Remains Strictly for the Team (Cannot Be Delegated to AI)

1. Fill real dated student entries in [../../LOG.md](../../LOG.md) and `documents/logs/W01.md`–`W14.md` (keeping the AI-assisted runs explicitly declared).
2. Collect & test **20–50 legal aerial images outside AIDER** (W11 "new conditions" deliverable — e.g., Wikimedia Commons with source + license).
3. Complete the remaining team-authored prose & §10 contributions in [../../documents/report/Final_Report_DRAFT.md](../../documents/report/Final_Report_DRAFT.md) → final `documents/Final_Report.pdf` (15–25 pages, A4, Times New Roman 12, 1.15 spacing).
4. Record the 2–3 min `documents/Demo.mp4` following [../../documents/Scenariu_video_2-3min.md](../../documents/Scenariu_video_2-3min.md).
