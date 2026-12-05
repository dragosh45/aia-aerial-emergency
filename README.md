# AI-Based Classification of Emergency Situations from Aerial Images (AIDER)

Course project for **Artificial Intelligence Applications (AIA)** — MSc *Applied Artificial Intelligence in Mechatronics and Robotics (AAIMR)*, Year 1, University of Craiova.  
**Team:** Răzvan Goga, Dragoș Preda · **Coordinator:** Prof. Cristina Floriana Pană, PhD Eng.

> **Academic Integrity & AI-Use Transparency (`Proiect.pdf` p. 14 & `Fișa disciplinei` §9.6):**  
> The initial starter codebase and CPU reference run (`results/`, 4 Nov 2026) were generated with an AI coding agent and are kept strictly isolated (`RUN_EVIDENCE.md`, `documents/logs/AI_TOOL_RUN_2026-11-04.md`). Subsequent local reproduction, W9 CNN variant experiments (`results_team*/`, `models_team*/`), W11 external evaluation, multi-layer Grad-CAM UI, and report/slide compilation were executed locally, verified via `16/16 pytest`, and documented in `documents/logs/AI_TOOL_RUN_2026-12-04.md` and Section 10 of `documents/Final_Report.pdf`.

---

## Essential Deliverables (`documents/`)

- **Technical Report (PDF, A4, TNR 12pt):** [documents/Final_Report.pdf](documents/Final_Report.pdf)
- **Full Presentation (M1 + M2 / Final, 31 slides):** [documents/FULL_PRESENTATION_M1_PLUS_M2_EN.pdf](documents/FULL_PRESENTATION_M1_PLUS_M2_EN.pdf)
- **M2 Continuation Slides (11 slides):** [documents/M2_CONTINUATION_PRESENTATION_EN.pdf](documents/M2_CONTINUATION_PRESENTATION_EN.pdf)
- **Demo Video:** [documents/Demo.mp4](documents/Demo.mp4) · **[Watch Full 1440p HD on Google Drive](https://drive.google.com/file/d/1MIrZ1oMZq-62n3Q12QU01ujS2BmAtgPr/view?usp=sharing)**
- **Weekly Activity Log:** [LOG.md](LOG.md) · [documents/LOG.pdf](documents/LOG.pdf)
- **Specification Sheet (W3):** [documents/W03_Fisa_specificatii.md](documents/W03_Fisa_specificatii.md)

---

## 1. Problem & Key Results (`results_team/`, 4–5 Dec 2026)

Five-class aerial scene classification on **AIDER** (`6,433` readable RGB images, `0` corrupt, `68.2%` `normal`): `collapsed_building`, `fire`, `flooded_areas`, `traffic_incident`, `normal`. Exact (`SHA-256`) and near-duplicate (`pHash ≤ 4`) images are clustered via Union-Find before a grouped stratified `70 / 15 / 15` split (`4,506 / 965 / 962`, `leakage_check.ok = true`). Model selection happens strictly on validation **macro-F1**; the `962`-image test set is evaluated **once** (`results_team/metrics/TEST_SET_USED.json`).

### Held-Out Test Performance (`962` unseen AIDER images)

| Model | Test Accuracy | **Test Macro-F1** | Total Errors | Missed Emergencies (FN / 304) | CPU Latency (1-thread) | Model Size |
|---|---:|---:|---:|---:|---:|---:|
| Baseline (`HSV + HOG + RBF-SVM`) | `73.70%` | `0.5809` | `253` | `84` | `6.52 ms` | `30.96 MB` |
| **Improved (`MobileNetV3-Small`, 224 px)** | **`97.19%`** | **`0.9548`** | **`27`** | **`9`** | **`11.97 ms`** | **`6.22 MB`** |

- **W9 Validation Variant Comparison (`results_team*`):** `MobileNetV3-Small 224 px` (`0.9453`, `seed 42`; `0.9635`, `seed 7` → `0.9544 ± 0.0091`) outperformed `2.6×` larger `EfficientNet-B0 224 px` (`0.9408`) and `MobileNetV3-Small 160 px` (`0.9401`).
- **Calibration (`functions/calibration.py`):** `Test ECE = 0.0162`, yet `13 / 27` errors (`48.1%`) exceed `0.90` softmax confidence — demonstrating why human-in-the-loop review is mandatory.
- **Synthetic Robustness (`results_team/metrics/robustness_test.csv`):** Moderate shifts (JPEG q=30, blur r=1.5, brightness ×0.5 / ×1.5) lose `< 0.02` macro-F1; harshest blur (`r = 3.0`) remains `0.8864` (`+30.5 pp` over clean baseline).
- **W11 External Generalization (`results_team/external_w11/`):** On **25 unseen Wikimedia Commons aerial photos** (`0 / 25` AIDER overlap, min pHash distance `12`), `MobileNetV3-Small` reaches **`72.0%` acc / `0.7321` macro-F1** (`18/25`) vs. **`32.0%` / `0.3406`** (`8/25`) for the baseline (**+39.15 pp**).

---

## 2. Quickstart & Local Gradio Demo

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python -m pytest -v                        # 16/16 unit + Grad-CAM + calibration + E2E tests
python app/app.py                          # Launches http://127.0.0.1:7860
```

The offline Gradio UI ([app/app.py](app/app.py)) supports:
- **`MobileNetV3-Small (CNN + Grad-CAM)`**, **`Baseline Clasic (HSV + HOG + SVM)`**, and **side-by-side comparison mode** on the exact same aerial image;
- **Multi-layer Grad-CAM** (`features[3]`, `features[8]`, `features[-1]`, or a 3-layer comparative strip);
- Explicit human-in-the-loop triage guidance and CPU inference latency readout.

*(Note: `*.joblib` baseline checkpoints are gitignored to keep the repository lightweight; regenerate `models_team/model_baseline.joblib` anytime with `python main.py baseline --config configs/config_team.yaml` after downloading AIDER via `python main.py download`.)*

---

## 3. Reproducible Pipeline Commands

```bash
python main.py download --config configs/config_team.yaml    # Download & MD5-verify AIDER (stored outside Git)
python main.py all --config configs/config_team.yaml         # check -> split -> baseline -> improved -> evaluate -> robustness
python functions/calibration.py                              # ECE & reliability plots
python3 documents/report/build_report_typst.py               # Rebuild documents/Final_Report.pdf
python3 scripts/verify_submission.py                         # Submission readiness audit
```

---

## 4. Dataset Citation & Data Hygiene

Raw AIDER images are **never** committed to Git (`data/raw/`, `data/AIDER/`, `local_data/`, and `results*/gallery/` are gitignored).

> C. Kyrkou and T. Theocharides, "EmergencyNet: Efficient aerial image classification for drone-based emergency monitoring using atrous convolutional feature fusion," *IEEE JSTARS*, vol. 13, pp. 1687–1699, 2020, doi: 10.1109/JSTARS.2020.2969809.  
> Dataset: Zenodo, doi: 10.5281/zenodo.3888300 (CC BY 4.0).
