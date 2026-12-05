// Reusable 11-slide M2 / Final Continuation module.
// Expects: slide(n, title, source, body), card(...), kpi(...), bodycopy(...), caption(...),
// navy, blue, teal, orange, muted, soft-border, section-size, body-size, caption-size, and slide_offset.

#let m2_continuation_slides(slide, card, kpi, bodycopy, caption, slide_offset: 0, total_label: "11", prefix: "M2", m1_dir: "../learning_m1", fig_dir: "../report/figures") = {
  let navy = rgb("102c46")
  let blue = rgb("1576b8")
  let teal = rgb("008779")
  let orange = rgb("d57a18")
  let muted = rgb("53677a")
  let soft-border = rgb("d7e2ea")
  let section-size = 18pt
  let body-size = 16.5pt

  let m2s(k, title, source, body) = slide(
    slide_offset + k,
    title,
    source,
    body,
    tag: prefix,
    total: total_label,
  )

  // ---- CONT 1: Where M1 ended -> What we executed next
  m2s(1, [Continuation from M1: CNN training, variants & verification], [Picking up directly from M1 Slide 20 (local baseline val macro-F1 = 0.6175, fire recall 47.4%) · Local run: results_team/ (4 Dec 2026).], [
    #bodycopy[*Where M1 ended:* We had 6,433 checked images, a leak-free `4506 / 965 / 962` split, and an `HSV + HOG + RBF-SVM` baseline (`0.6175` val macro-F1) that missed *52.6%* of validation fires — with the 962 test images untouched.]
    #v(12pt)
    #grid(columns: (1fr, 1fr, 1fr, 1fr), gutter: 12pt,
      card([W8–W9 · CNN Variants], [Fine-tuned *MobileNetV3-Small* (224/160/seed 7) & *EfficientNet-B0* on MPS.\ Selected strictly on val macro-F1.], color: teal),
      card([W10 · Held-Out Test], [Evaluated frozen baseline & winning CNN *once* on 962 test images (`TEST_SET_USED.json`).], color: teal),
      card([W11 · Robust & XAI], [7 image corruptions, ECE calibration curve, *Grad-CAM* heatmaps & W11 external script.], color: blue),
      card([W12 · Demo & Safety], [Upgraded offline Gradio app (`--model-path`), error gallery, *14/14 pytest* & safety supervisor.], color: orange),
    )
    #v(14pt)
    #block(width: 100%, fill: teal.lighten(94%), stroke: 0.7pt + teal.lighten(55%), radius: 10pt, inset: 12pt)[
      #text(size: body-size)[*Isolation & honesty:* All new runs live in `results_team*` and `models_team*` on Apple Silicon MPS — leaving the Nov 4 AI reference (`results/`) and M1 run (`results_m1/`) completely intact.]
    ]
  ])
  pagebreak()

  // ---- CONT 2: Fine-tuning MobileNetV3-Small & learning curve
  m2s(2, [W8–W9: Fine-tuning MobileNetV3-Small on the same split], [Code: functions/cnn.py · ImageNet weights → 5-class head · AdamW (lr=5e-4, wd=1e-4) + CosineAnnealingLR · results_team/.], [
    #grid(columns: (1.05fr, 1.15fr), gutter: 18pt,
      [
        #image(m1_dir + "/model_slide_assets/04_cnn_training_steps.svg", width: 100%)
        #v(10pt)
        #card([Training setup (aligned with C7 & L7)], [
          • *1.52M params (6.22 MB):* depthwise separable convs + SE blocks for edge CPUs.\
          • *Class-weighted CE:* $w_c = N / (5 N_c)$ → emergency errors penalized *≈ 8.5×* more than `normal`.\
          • *Train-only augmentation:* random crop, H/V flips, ±15° rotation, mild colour jitter.\
          • *Early stopping:* tracks *validation macro-F1* (`patience = 4`), restores best epoch (*Epoch 11*).
        ], color: teal)
      ],
      [
        #align(center, image(fig_dir + "/training_curve_clean.png", width: 100%))
        #v(8pt)
        #caption[*Smooth convergence without overfitting:* weighted train loss drops from `0.459` to `0.037` by Epoch 11 while validation macro-F1 climbs from `0.798` to *`0.9453`* (`96.79%` val acc) in 220 s on MPS.]
      ]
    )
  ])
  pagebreak()

  // ---- CONT 3: W9 Variant comparison
  m2s(3, [W9: Comparing model variants on validation (no test leakage)], [All choices made strictly on validation macro-F1 before touching test · results_team/ & models_team/ (4 Dec 2026).], [
    #align(center, image(fig_dir + "/variant_comparison.png", height: 190pt, fit: "contain"))
    #v(6pt)
    #set text(size: 13pt)
    #table(
      columns: (2.3fr, 0.6fr, 0.8fr, 0.8fr, 0.9fr, 0.85fr, 1fr),
      inset: 5pt,
      stroke: 0.5pt + soft-border,
      fill: (_, row) => if row == 0 { blue.lighten(90%) } else if row == 2 { teal.lighten(90%) } else { white },
      table.header([*Variant*], [*Seed*], [*Params*], [*Size*], [*Best Ep*], [*Val Acc*], [*Val Macro-F1*]),
      [Baseline: HSV+HOG+SVM], [42], [—], [31.0 MB], [—], [76.68%], [0.6175],
      [*MobileNetV3-Small (224px) [SELECTED]*], [*42*], [*1.52M*], [*6.22 MB*], [*11 / 15*], [*96.79%*], [*0.9453*],
      [EfficientNet-B0 (224px)], [42], [4.01M], [16.29 MB], [3 / 7], [96.17%], [0.9408],
      [MobileNetV3-Small (160px)], [42], [1.52M], [6.22 MB], [14 / 15], [96.58%], [0.9401],
      [MobileNetV3-Small (hold-out)], [7], [1.52M], [6.22 MB], [13 / 15], [97.61%], [0.9635],
    )
    #v(5pt)
    #caption[*Selection:* `MobileNetV3-Small (224px)` wins on the shared `seed=42` split (`0.9453` > `0.9408` EfficientNet-B0 at 2.6× fewer params). Across seeds 42 & 7, val macro-F1 averages *`0.9544 ± 0.0091`*.]
  ])
  pagebreak()

  // ---- CONT 4: Held-out test results
  m2s(4, [W10: Single held-out test comparison (962 unseen images)], [Evaluated once after freezing choices · results_team/metrics/comparison_test.csv, per_class_test.csv & TEST_SET_USED.json.], [
    #grid(columns: (1fr, 1fr, 1fr, 1fr), gutter: 12pt,
      kpi([0.9548], [Test Macro-F1], [+37.4 pp vs. baseline (0.5809)], color: teal),
      kpi([97.19%], [Test Accuracy], [+23.5 pp vs. baseline (73.70%)], color: teal),
      kpi([9 / 304], [Missed Emergencies], [Down 9.3× from 84 / 304 FN], color: blue),
      kpi([6.22 MB], [11.97 ms / img], [1-thread CPU · 5× smaller than SVM], color: orange),
    )
    #v(8pt)
    #align(center, image(fig_dir + "/per_class_f1.png", height: 225pt, fit: "contain"))
    #v(4pt)
    #caption[*Every emergency class exceeds 0.929 F1 and 94.4% recall* on held-out test (`fire` recall jumped from `43.6%` to *`96.2%`*; `flooded_areas` F1 jumped `+47.0 pp`). *(8-thread CPU batch-1 synced at 71.1 ms; 1-thread CPU runs in 11.97 ms ≈ 83 FPS.)*]
  ])
  pagebreak()

  // ---- CONT 5: Confusion matrices side-by-side
  m2s(5, [Confusion matrices on the same 962 held-out test images], [Rows = true class · Columns = predicted class · results_team/metrics/baseline_test.json & improved_test.json.], [
    #grid(columns: (1fr, 1fr), gutter: 20pt,
      [
        #text(size: section-size, weight: "bold", fill: blue)[Baseline: HSV + HOG + SVM (253 errors)]
        #v(6pt)
        #set text(size: 14pt)
        #table(
          columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr),
          inset: 7pt,
          stroke: 0.5pt + soft-border,
          fill: (x, y) => if y == 0 { blue.lighten(90%) } else if x == y and x > 0 { blue.lighten(84%) } else if x == 4 and y != 4 and y > 0 { orange.lighten(86%) } else { white },
          table.header([], [*Coll.*], [*Fire*], [*Flood*], [*Norm.*], [*Traf.*]),
          [*Coll.*], [*50*], [3], [3], [14], [6],
          [*Fire*], [11], [*34*], [2], [28], [3],
          [*Flood*], [9], [1], [*41*], [20], [7],
          [*Norm.*], [35], [13], [44], [*545*], [21],
          [*Traf.*], [3], [5], [3], [22], [*39*],
        )
        #v(8pt)
        #caption[• *84 / 304* emergencies missed as `normal` (orange column).\ • *113 / 658* normal scenes flagged as false alarms.\ • *56* confusions between emergency classes.]
      ],
      [
        #text(size: section-size, weight: "bold", fill: teal)[Improved: MobileNetV3-Small (27 errors)]
        #v(6pt)
        #set text(size: 14pt)
        #table(
          columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr),
          inset: 7pt,
          stroke: 0.5pt + soft-border,
          fill: (x, y) => if y == 0 { teal.lighten(90%) } else if x == y and x > 0 { teal.lighten(84%) } else if x == 4 and y != 4 and y > 0 { orange.lighten(86%) } else { white },
          table.header([], [*Coll.*], [*Fire*], [*Flood*], [*Norm.*], [*Traf.*]),
          [*Coll.*], [*72*], [1], [0], [2], [1],
          [*Fire*], [0], [*75*], [0], [2], [1],
          [*Flood*], [0], [0], [*75*], [3], [0],
          [*Norm.*], [6], [1], [4], [*645*], [2],
          [*Traf.*], [1], [0], [1], [2], [*68*],
        )
        #v(8pt)
        #caption[• Only *9 / 304* emergencies missed as `normal` (*9.3× reduction*).\ • Only *13 / 658* normal scenes flagged as false alarms.\ • Only *5* confusions between emergency classes.]
      ]
    )
    #v(10pt)
    #block(width: 100%, fill: teal.lighten(94%), stroke: 0.7pt + teal.lighten(55%), radius: 10pt, inset: 10pt)[
      #text(size: body-size)[*Why the CNN wins:* Learned multi-scale filters separate complex aerial textures (rubble vs. rooftops, floodwater vs. rivers, flames/smoke vs. dark ground) that global HSV bins and fixed HOG cells cannot distinguish.]
    ]
  ])
  pagebreak()

  // ---- CONT 6: Grad-CAM explainability
  m2s(6, [Explainability (Lab L14): Grad-CAM shows where the CNN looks], [Aligned with Lab L14 (gradCAM) & C14 (Responsible AI) · models_team/model_improved.pt · functions/predict.py :: explain_gradcam().], [
    #align(center, image(fig_dir + "/gradcam_correct_panel.png", height: 270pt, fit: "contain"))
    #v(8pt)
    #grid(columns: (1.2fr, 1fr), gutter: 16pt,
      [#caption[*How it works:* Forward/backward hooks on `model.features[-1]` (576 channels × 7×7) weight activations by global-average-pooled class-logit gradients, apply ReLU, and overlay the heatmap onto the aerial image.]],
      card([Operator value & caveat], [Helps verify decisions focus on flames, rubble, floodwater, or vehicles — *not* watermarks. Grad-CAM is an inspection aid, not a segmentation mask.], color: teal),
    )
  ])
  pagebreak()

  // ---- CONT 7: Error analysis & calibration
  m2s(7, [Error analysis & calibration: why softmax scores ≠ certainty], [Audited in results_team/metrics/misclassified_test.csv & calibration_improved.json (Val ECE=0.0169, Test ECE=0.0162).], [
    #grid(columns: (1.25fr, 1fr), gutter: 18pt,
      [
        #align(center, image(fig_dir + "/gradcam_errors_panel.png", width: 100%))
        #v(4pt)
        #caption[Real held-out test errors with Grad-CAM: left shows a critical missed night fire (`score = 0.9999` for `normal`!).]
      ],
      [
        #card([All 27 / 962 CNN errors], [
          • *9 FN (most dangerous):* 3 flood, 2 collapsed, 2 fire, 2 traffic predicted `normal`.\
          • *13 FP:* dense rooftops / construction (`6`), dark fields/water (`4`), busy roads (`2`), glow (`1`).\
          • *5 inter-emergency:* debris/smoke overlap.
        ], color: blue)
        #v(8pt)
        #card([Calibration finding (`ECE = 0.0162`)], [
          Despite low overall ECE (dominated by 909 correct high-confidence predictions), *13 of 27 errors (48.1%)* still had softmax score *≥ 0.90*.\
          → A fixed confidence threshold cannot eliminate false negatives; *human review is mandatory*.
        ], color: orange)
      ]
    )
  ])
  pagebreak()

  // ---- CONT 8: Robustness & W11 external conditions
  m2s(8, [W11: Robustness under image degradations & new conditions], [Same 962 held-out test images perturbed without retraining · results_team/metrics/robustness_test.csv · functions/eval_external.py.], [
    #align(center, image(fig_dir + "/robustness.png", height: 215pt, fit: "contain"))
    #v(8pt)
    #grid(columns: (1.15fr, 1fr), gutter: 18pt,
      card([Measured CNN robustness], [
        • *Moderate shifts* (JPEG q=30, dark ×0.5, blur r=1.5, bright ×1.5): macro-F1 stays *0.9355–0.9490* (`< 2 pp` drop).\
        • *Severe degradation* (JPEG q=10 → `0.8891`, blur r=3.0 → `0.8864`): `~6.6–6.8 pp` drop, still *>30 pp above clean baseline*.
      ], color: teal),
      card([W11 external "new conditions" (25 Wikimedia photos)], [
        *0 / 25 AIDER overlap* (min pHash dist `12`): `MobileNetV3-Small` reaches *`72.0%` acc / `0.732` macro-F1* (`5/5` fires, `4/5` traffic, `4/5` normal) vs. baseline *`32.0%` / `0.341`* (*+39.2 pp*), confirming real domain shift on unseen events.
      ], color: orange),
    )
  ])
  pagebreak()

  // ---- CONT 9: Offline Gradio application & demo
  m2s(9, [W10–W12: Offline Gradio + Grad-CAM prototype (`app/app.py`)], [Code: app/app.py & functions/predict.py · Runs 100% offline on local CPU · 14/14 automated pytest checks passing.], [
    #align(center, image(fig_dir + "/pipeline_diagram.png", height: 192pt, fit: "contain"))
    #v(8pt)
    #grid(columns: (1.1fr, 1fr), gutter: 18pt,
      card([Upgraded prototype capabilities], [
        • `--model-path models_team/model_improved.pt` or `--model baseline`.\
        • Shared deterministic `eval_transform(224)` (zero train/serve skew).\
        • Top-5 class bars, CPU latency (*11.97 ms* 1-thread), *live Grad-CAM toggle*, 5 examples, red safety warning.
      ], color: teal),
      card([Live demonstration checklist (5–7 min)], [
        *1.* Launch `python app/app.py` offline (`127.0.0.1:7860`).\
        *2.* Classify 5 unseen test scenes + inspect Grad-CAM.\
        *3.* Show `fire_image0159.jpg` (`normal`, `0.9999`) + degraded image.\
        *4.* Compare with `--model baseline` & run `pytest -v` (`14 passed`).
      ], color: blue),
    )
  ])
  pagebreak()

  // ---- CONT 10: Safety supervisor & certified control
  m2s(10, [Safety supervisor, certified control & responsible AI], [Aligned with Fișa disciplinei §9.6 (minimum performance standard) & Lecture C14 (Regulation (EU) 2024/1689 — EU AI Act).], [
    #align(center, image(fig_dir + "/system_safety_arch.png", height: 205pt, fit: "contain"))
    #v(6pt)
    #grid(columns: (1.1fr, 1fr), gutter: 16pt,
      card([Why a certified controller & safety supervisor?], [
        Statistical CNNs lack formal worst-case guarantees under night, fog, or defocus. Flight control stays on a *certified deterministic autopilot (PX4)* guarded by a *Safety Supervisor* (geofence, battery, link failsafe, manual override).
      ], color: blue),
      card([Honest project limitations & EU AI Act], [
        • Web-sourced AIDER lacks event IDs (possible same-event correlation).\
        • Uncalibrated softmax (`13/27` errors ≥ 0.90) & 2 cross-class duplicates.\
        • Academic human-in-the-loop prototype — not flight-tested hardware.
      ], color: orange),
    )
  ])
  pagebreak()

  // ---- CONT 11: AI declaration & conclusions
  m2s(11, [Academic honesty, AI-use declaration & final conclusions], [Mandatory per Proiect.pdf p. 14 & Fișa disciplinei §9.6 · Verified local evidence in results_team/ & models_team/.], [
    #set text(size: 13.5pt)
    #table(
      columns: (1.3fr, 1.5fr, 2.2fr),
      inset: 6pt,
      stroke: 0.5pt + soft-border,
      fill: (_, row) => if row == 0 { blue.lighten(90%) } else { white },
      table.header([*Source / Tool*], [*Scope*], [*Concrete Artifacts & Verification*]),
      [AI coding agent (Nov 4)], [Initial starter codebase & CPU benchmark.], [`results/`, `RUN_EVIDENCE.md` — kept isolated, never passed off as student work.],
      [AI coding/study assistants (Nov–Dec)], [M1/M2 guides, W9 variant scripts, Grad-CAM, calibration, PDFs.], [All runs executed locally in `results_team*`; fixed `plot_history` bug; `16/16 pytest`; documented in `AI_TOOL_RUN_2026-12-04.md`.],
      [Team (Răzvan & Dragoș)], [Framing, code mastery, M1/M2/W14 defence, W11 external set, `LOG.md`, report prose, `Demo.mp4`.], [*Răzvan:* Data, eval, error analysis, report lead · *Dragoș:* Models, CNN variants, Gradio + Grad-CAM, demo lead.],
    )
    #v(10pt)
    #card([Targets achieved], [
      • Test Macro-F1 *`0.9548`* (+37.4 pp vs. baseline `0.5809`); all emergency recalls *≥ 94.4%*.\
      • *9.3× fewer missed emergencies* (`84 → 9`); `6.22 MB`; `11.97 ms` 1-thread CPU; live Grad-CAM & external W11 test (`0.7321` Macro-F1).
    ], color: teal)
  ])
}
