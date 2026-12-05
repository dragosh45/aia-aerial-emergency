# Final Presentation & M2 Speaker Notes (`FINAL_PRESENTATION_EN.pdf` — 18 Slides)

> **Target Timing:** **~13.5 minutes** for W14 Final Defence (fits the 12–15 min rubric) + **5–7 min live Gradio demo**. For **M2 (10 min)**, breeze through Slides 1–5 in ~2.5 min and focus on Slides 8–16 + live demo.
> **Split Roles:** **Răzvan Goga** (Data, evaluation, confusion matrices, error analysis, robustness) · **Dragoș Preda** (Baseline, CNN transfer learning, W9 variants, Grad-CAM, offline Gradio demo, safety supervisor).

---

| Slide | Speaker | Time | Key Talking Points (Own Words) |
|---|---|---:|---|
| **1. Title & Bigger Picture** | Răzvan | 0:30 | Introduce team, topic, and scope: we built and verified the aerial scene-classification module inside a human-in-the-loop drone monitoring pipeline; hardware/flight control are future integration. |
| **2. Problem & State of the Art** | Răzvan | 0:50 | Explain manual video-feed overload during disasters. Contrast AIDER (scene-level RGB, fast edge triage, inspired by Kyrkou's *EmergencyNet*) with pixel-segmentation datasets (FloodNet, xBD). |
| **3. PEAS & Success Metric** | Răzvan | 0:50 | Walk through P/E/A/S. Emphasize the trivial baseline (`68.4%` test accuracy but `0.162` macro-F1) to justify why **macro-F1** and per-class **recall** are our primary metrics. |
| **4. AIDER & Imbalance** | Răzvan | 0:45 | Show all 5 real classes (`6,433` readable RGB, `0` corrupt). Highlight `68.2%` `normal` imbalance (~8% per emergency class). |
| **5. Leak-Free Grouped Split** | Răzvan | 0:50 | Explain SHA-256 (`2` cross-class exact pairs!) + 64-bit pHash (`567` near-dup pairs, Hamming ≤ 4) + Union-Find before `70/15/15` split (`4506 / 965 / 962`, zero overlap). State the honest limitation: no event IDs in AIDER. |
| **6. Reproducible Pipeline** | Dragoș | 0:40 | Show that all 4 stages are now completed and verified locally (`results_team/`, `seed=42`, isolated from Nov 4 AI run, `14/14 pytest` passing). |
| **7. Baseline Recap (M1)** | Dragoș | 0:50 | Recap 32 HSV + 1,764 HOG = 1,796 fixed features → balanced RBF-SVM `C=1` (`0.6175` val F1, `0.5809` test F1). Mention Attempt 1 lesson: Platt calibration broke class balance (`0.26`). |
| **8. Improved CNN: MobileNetV3-Small** | Dragoș | 1:05 | Explain ImageNet transfer learning (`1.52M` params, `6.22 MB`), new 5-class head, inverse-frequency class weights (`~8.5×` penalty on missed emergencies), `AdamW` + cosine LR, train-only augmentation, and early stopping on val macro-F1 (best Epoch 11: `0.9453`). Point to the smooth training curve. |
| **9. W9 Variant Comparison** | Dragoș | 0:55 | Show all 4 MPS experiments on validation: `MobileNetV3-Small 224px` (`0.9453`) beat `EfficientNet-B0` (`0.9408`, 2.6× larger) and `160px` (`0.9401`). Second split (`seed=7`) scored `0.9635` (mean `0.9544 ± 0.0091`), confirming stability. Test remained untouched until after selection. |
| **10. Held-Out Test Results** | Răzvan | 1:00 | Present the single held-out 962-image test comparison: macro-F1 jumped **`0.5809 → 0.9548` (+37.4 pp)**, accuracy **`73.7% → 97.2%`**, missed emergencies cut **9.3× (`84 → 9`)**, `6.22 MB`, `11.97 ms` 1-thread CPU. Point to every emergency class exceeding `0.929` F1. |
| **11. Confusion Matrices** | Răzvan | 0:55 | Compare Baseline (`253` errors, orange column = `84` missed emergencies) vs. Improved (`27` errors, orange column = only `9` FN). Explain *why* CNN wins: hierarchical spatial filters beat global HSV + fixed HOG cells. |
| **12. Grad-CAM Explainability** | Dragoș | 0:50 | Connect directly to **Lab L14 (`gradCAM`)**. Walk through the 4 real test overlays (`features[-1]` gradients × activations): CNN focuses on actual rubble, flames, floodwater, and vehicles — while noting Grad-CAM is a visual aid, not a segmentation mask. |
| **13. Error Analysis & Overconfidence** | Răzvan | 0:55 | Break down all 27 errors (`9` FN, `13` FP, `5` inter-emergency). Highlight the crucial finding: **13/27 errors (48.1%) had softmax score ≥ 0.90**, including `fire_image0159` predicted `normal` at `0.9999` → proves softmax is uncalibrated. |
| **14. Robustness & New Conditions** | Răzvan | 0:45 | Show 7-condition robustness chart: moderate blur/lighting/JPEG drop `<2 pp`; severe blur (`r=3.0`) and JPEG (`q=10`) drop `~6.6–6.8 pp` yet still beat clean baseline by `>30 pp`. Note W11 external legal non-AIDER image test. |
| **15. Offline Gradio Demo** | Dragoș | 0:45 | Summarize `app/app.py` (`--model-path`, live Grad-CAM, shared `eval_transform`, offline CPU `11.97 ms` on 1 thread vs. `71.1 ms` 8-thread sync overhead) and transition plan for live demo. |
| **16. Safety Supervisor & Responsible AI** | Dragoș | 0:55 | Directly address **Fișa disciplinei §9.6**: Certified flight controller (PX4) + Safety Supervisor (geofence, battery, failsafe, override) isolate physical flight from AI errors; our CNN is strictly advisory for a human operator (aligned with EU AI Act 2024/1689). List honest limitations. |
| **17. Academic Honesty & AI Declaration** | Both | 0:35 | State transparently what the initial AI run generated vs. what the team reproduced, debugged, extended (`EfficientNet-B0`, `seed 7`, `160px`, Grad-CAM, `--model-path`), verified (`14/14 pytest`), and owns. |
| **18. Conclusions & Future Work** | Both | 0:30 | Summarize headline achievements and future steps (external non-AIDER set, temperature scaling calibration, Raspberry Pi / ONNX edge benchmark). Invite questions & launch live demo. |

**Total presentation time:** **~13 min 45 sec** (leaves 10–15 min for live demo + commission Q&A).
