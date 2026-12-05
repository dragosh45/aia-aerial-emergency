// Upgraded M2 & Final Defence Presentation (16:9) — built directly on the verified M1 typography & palette.
#set document(
  title: "Aerial Emergency Classification — Improved CNN, Robustness & Final Defence",
  author: "Răzvan Goga, Dragoș Preda",
  keywords: ("AIDER", "M2", "Final Defence", "MobileNetV3-Small", "EfficientNet-B0", "Grad-CAM")
)

#let navy = rgb("102c46")
#let blue = rgb("1576b8")
#let teal = rgb("008779")
#let orange = rgb("d57a18")
#let muted = rgb("53677a")
#let soft-border = rgb("d7e2ea")

#let title-size = 28pt
#let section-size = 18pt
#let body-size = 16.5pt
#let caption-size = 14.5pt
#let figure-size = 26pt

#set page(width: 960pt, height: 540pt, margin: (top: 28pt, bottom: 32pt, x: 40pt), fill: white)
#set text(font: "Arial", size: body-size, fill: navy, lang: "en", hyphenate: false)
#set par(leading: 0.48em, spacing: 0.38em)
#set list(indent: 14pt, body-indent: 8pt, spacing: 8pt)
#show raw: set text(font: "Arial", size: caption-size)

#let card(title, body, color: blue) = block(
  width: 100%,
  fill: color.lighten(94%),
  stroke: 0.7pt + color.lighten(55%),
  radius: 10pt,
  inset: 12pt,
)[
  #text(fill: color, weight: "bold", size: section-size)[#title]
  #v(6pt)
  #text(size: body-size, body)
]

#let kpi(value, label, sub, color: teal) = block(
  width: 100%,
  fill: color.lighten(94%),
  stroke: 0.8pt + color.lighten(50%),
  radius: 10pt,
  inset: 11pt,
)[
  #text(fill: color, weight: "bold", size: 24pt)[#value]
  #v(3pt)
  #text(fill: navy, weight: "bold", size: 14pt)[#label]
  #v(2pt)
  #text(fill: muted, size: 12.5pt)[#sub]
]

#let bodycopy(body) = block(text(size: body-size, fill: navy, body))
#let caption(body) = block(text(size: caption-size, fill: navy, body))

#let slide(n, title, source, body) = {
  set page(footer: context grid(
    columns: (1fr, auto),
    column-gutter: 16pt,
    text(size: 9pt, fill: muted)[#source],
    text(size: 9pt, fill: muted)[Final / #n of 18],
  ))
  text(size: 10.5pt, weight: "bold", fill: teal, tracking: 1.2pt)[ARTIFICIAL INTELLIGENCE APPLICATIONS · M2 & FINAL DEFENCE]
  v(8pt)
  text(size: title-size, weight: "bold")[#title]
  v(12pt)
  body
}

// ---------------------------------------------------------------- SLIDE 1
#slide(1, [Aerial Emergency Classification with Deep Transfer Learning], [University of Craiova · Master AAIMR, Year I · Răzvan Goga & Dragoș Preda · Coordinator: Prof. Cristina Floriana Pană.], [
  #text(size: body-size, fill: teal)[From a classical baseline (M1) to a verified, explainable CNN triage prototype (M2 / W14).]
  #v(8pt)
  #image("../learning_m1/slide_assets/12_future_system_scope.svg", width: 98%)
  #v(6pt)
  #grid(columns: (1fr, 1.3fr), gutter: 20pt,
    [#text(size: caption-size, weight: "bold")[Răzvan Goga · Dragoș Preda]],
    [#caption[Coordinator: Prof. Cristina Floriana Pană]])
  #v(6pt)
  #text(size: body-size, fill: teal)[Delivered: leak-free AIDER split, HSV+HOG+SVM baseline, W9 CNN variants, held-out test, robustness & offline Gradio + Grad-CAM demo.]
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 2
#slide(2, [Problem context & state of the art], [Sources: Kyrkou & Theocharides (CVPRW 2019, JSTARS 2020 — AIDER & EmergencyNet); Rahnemoonfar et al. (FloodNet 2021); Gupta et al. (xBD 2019).], [
  #text(size: body-size)[Task: classify one aerial RGB frame into one of five emergency categories to assist a human triage operator.]
  #v(10pt)
  #image("../learning_m1/slide_assets/11_scene_review.svg", width: 96%)
  #v(12pt)
  #grid(columns: (1.15fr, 1fr), gutter: 18pt,
    card([Why this matters operationally], [Manual scanning of live drone feeds scales poorly during disasters. Lightweight CNNs (e.g., *EmergencyNet*, *MobileNetV3*) prioritize suspected incidents for rapid human confirmation.], color: teal),
    card([Related aerial datasets], [*AIDER (chosen):* 6,433 scene-level RGB images, 5 classes, lightweight CPU/edge focus.\ *FloodNet / xBD:* pixel segmentation & satellite imagery — heavier labelling and compute.], color: blue),
  )
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 3
#slide(3, [Task specification: PEAS & primary metric], [PEAS: Russell & Norvig (C1) · Trivial majority baseline on held-out test: 658/962 = 68.40% accuracy, 0.1625 macro-F1.], [
  #grid(columns: (1fr, 1fr), gutter: 14pt,
    card([P · Performance], [*Macro-F1 (primary):* equal 1/5 weight per class despite 68.2% `normal` majority.\ *Per-class Recall:* tracks missed emergencies (False Negatives).], color: teal),
    card([E · Environment], [Varied aerial viewpoints, altitudes, lighting, blur, JPEG compression, and disaster appearances.]),
    card([A · Actuator / action], [Display predicted class, top-5 softmax scores, Grad-CAM heatmap and safety warning for human review.], color: orange),
    card([S · Sensor / input], [RGB aerial camera frames supplied to the deterministic preprocessing + CNN module.]),
  )
  #v(12pt)
  #block(width: 100%, fill: orange.lighten(95%), stroke: 0.7pt + orange.lighten(55%), radius: 10pt, inset: 11pt)[
    #text(size: body-size)[*Why not accuracy alone?* Always predicting `normal` scores *68.4% accuracy* on test while missing *100% of emergencies* (*0.162 macro-F1*).]
  ]
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 4
#slide(4, [AIDER dataset: five classes & severe imbalance], [Source: Kyrkou, AIDER v1.0 (Zenodo doi:10.5281/zenodo.3888300) · Verified locally: results_team/data_checks/data_summary.json (0 corrupted).], [
  #grid(columns: (1fr, 1fr, 1fr, 1fr, 1fr), gutter: 12pt,
    [#image("../learning_m1/run_assets/scene_collapsed_building.jpg", width: 100%, height: 145pt, fit: "contain")
     #caption[*Collapsed building*\ 511 images (7.9%)]],
    [#image("../learning_m1/run_assets/scene_fire.jpg", width: 100%, height: 145pt, fit: "contain")
     #caption[*Fire*\ 521 images (8.1%)]],
    [#image("../learning_m1/run_assets/scene_flooded_areas.jpg", width: 100%, height: 145pt, fit: "contain")
     #caption[*Flooded area*\ 526 images (8.2%)]],
    [#image("../learning_m1/run_assets/scene_normal.jpg", width: 100%, height: 145pt, fit: "contain")
     #caption[*Normal scene*\ 4,390 images (68.2%)]],
    [#image("../learning_m1/run_assets/scene_traffic_incident.jpg", width: 100%, height: 145pt, fit: "contain")
     #caption[*Traffic incident*\ 485 images (7.5%)]],
  )
  #v(8pt)
  #image("../learning_m1/slide_assets/09_class_balance.svg", width: 100%)
  #v(10pt)
  #bodycopy[*6,433 readable RGB images (0 corrupted).* Each emergency class represents only ~8% of the dataset, requiring stratified splitting, class-weighted loss, and macro-F1 selection.]
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 5
#slide(5, [Leak-free grouped split & test-set protection], [Local verification: results_team/splits/split_report.json (seed=42, leakage_check.ok = true) · Guard: TEST_SET_USED.json.], [
  #grid(columns: (1fr, 1fr, 1fr), gutter: 16pt,
    card([TRAIN · 4,506 (70.0%)], [Learn scaler, SVM boundaries, and CNN weights. Train-only augmentation.], color: blue),
    card([VALIDATION · 965 (15.0%)], [Select baseline candidate, CNN architecture, early-stopping epoch & hyperparams.], color: orange),
    card([HELD-OUT TEST · 962 (15.0%)], [Frozen until selection is complete. Evaluated *once* (`TEST_SET_USED.json`).], color: teal),
  )
  #v(14pt)
  #grid(columns: (1.15fr, 1fr), gutter: 18pt,
    card([Duplicate clustering before splitting], [• *2 exact duplicate pairs* (SHA-256 — both cross-class `normal ↔ traffic_incident`).\ • *567 near-duplicate pairs* (64-bit pHash, Hamming ≤ 4) → 217 multi-image clusters.\ • Union-Find keeps every cluster inside one subset: *0 path, hash, or cluster overlap*.], color: teal),
    card([Honest residual limitation], [AIDER lacks event/flight/GPS metadata. Different angles of the same real-world disaster event can still cross splits.\ \ *Mitigation:* strict one-shot test guard + W11 external non-AIDER validation.], color: orange),
  )
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 6
#slide(6, [Complete reproducible pipeline (all stages executed)], [All commands verified locally in results_team/ & models_team/ (4 Dec 2026) · 14/14 automated pytest checks passing.], [
  #grid(columns: (1fr, 1fr, 1fr, 1fr), gutter: 12pt,
    card([1 · Check & Split], [MD5 verify, SHA-256 + pHash Union-Find, grouped `4506 / 965 / 962` split.\ *Status: Verified*], color: blue),
    card([2 · Baseline (M1)], [32 HSV + 1,764 HOG → 5 sklearn candidates → `RBF-SVM C=1` (`0.6175` val F1).\ *Status: Verified*], color: blue),
    card([3 · CNN Variants (W9)], [4 MPS runs: MobileNetV3 (224/160/seed 7) & EfficientNet-B0 on validation.\ *Status: Verified*], color: teal),
    card([4 · Test, Robust & Demo], [One-shot 962-img test (`0.9548` F1), 7 corruptions, error gallery & Gradio + Grad-CAM.\ *Status: Verified*], color: teal),
  )
  #v(14pt)
  #card([Engineering reproducibility guarantees], [
    • *Fixed random seed (`seed = 42`)* across Python, NumPy, and PyTorch, driven by isolated YAML configs (`configs/config_team*.yaml`).\
    • *Strict separation of runs:* initial AI reference (`results/`) is untouched; all new team experiments are isolated in `results_team*` and `models_team*`.\
    • *Automated verification:* `python -m pytest -v` passes *14 / 14* tests (data hygiene, zero cluster leakage, transforms, CNN shape, Grad-CAM, and end-to-end smoke test).
  ], color: blue)
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 7
#slide(7, [M1 baseline recap: fixed HSV + HOG + RBF-SVM], [Local run: results_team/metrics/baseline_val.json · 1,796 fixed descriptors (32 HSV + 1,764 HOG) · SoftmaxSVC (balanced).], [
  #bodycopy[*4,506 training images* → 5 classical candidates compared on *965 validation images*:]
  #v(8pt)
  #image("../learning_m1/model_slide_assets/05_baseline_comparison.svg", width: 96%)
  #v(10pt)
  #grid(columns: (1.2fr, 1fr), gutter: 18pt,
    [#bodycopy[*Why baseline struggled:* HSV histograms lose pixel locations and HOG captures fixed 16×16 edge grids at 128×128. On held-out test, baseline achieved *0.5809 macro-F1* and missed *84 / 304* emergencies.]],
    card([Key baseline lesson (Attempt 1)], [Platt-calibrated SVM collapsed to *0.26 val macro-F1* on imbalanced data by overriding `class_weight`. Switching to balanced `SoftmaxSVC` restored `0.6175`.], color: orange),
  )
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 8
#slide(8, [Improved model: MobileNetV3-Small transfer learning], [Code: functions/cnn.py · ImageNet weights → 5-class head · AdamW (lr=5e-4, wd=1e-4) + CosineAnnealingLR · MPS run: results_team/.], [
  #grid(columns: (1.05fr, 1.15fr), gutter: 18pt,
    [
      #image("../learning_m1/model_slide_assets/04_cnn_training_steps.svg", width: 100%)
      #v(10pt)
      #card([Design choices aligned with C7 & L7], [
        • *1.52M params (6.22 MB):* depthwise separable convs + SE blocks for edge CPUs.\
        • *Class-weighted CE:* $w_c = N / (5 N_c)$ → emergency errors penalized *≈ 8.5×* more than `normal`.\
        • *Train-only augmentation:* random crop, H/V flips, ±15° rotation, mild colour jitter.\
        • *Early stopping:* tracks *validation macro-F1* (`patience = 4`), restores best epoch (*Epoch 11*).
      ], color: teal)
    ],
    [
      #align(center, image("assets/training_curve_clean.png", width: 100%))
      #v(8pt)
      #caption[*Smooth convergence without overfitting:* weighted train loss drops from `0.459` to `0.037` by Epoch 11 while validation macro-F1 climbs from `0.798` to *`0.9453`* (`96.79%` val accuracy) in 220 s on MPS.]
    ]
  )
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 9
#slide(9, [W9 variant comparison — model selection on validation], [All choices made strictly on validation macro-F1 before touching test · results_team/ & models_team/ (4 Dec 2026).], [
  #align(center, image("assets/variant_comparison.png", height: 190pt, fit: "contain"))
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
#pagebreak()

// ---------------------------------------------------------------- SLIDE 10
#slide(10, [Held-out test results: baseline vs. improved CNN], [Single final evaluation on 962 unseen test images · results_team/metrics/comparison_test.csv & per_class_test.csv.], [
  #grid(columns: (1fr, 1fr, 1fr, 1fr), gutter: 12pt,
    kpi([0.9548], [Test Macro-F1], [+37.4 pp vs. baseline (0.5809)], color: teal),
    kpi([97.19%], [Test Accuracy], [+23.5 pp vs. baseline (73.70%)], color: teal),
    kpi([9 / 304], [Missed Emergencies], [Down 9.3× from 84 / 304 FN], color: blue),
    kpi([6.22 MB], [11.97 ms / img], [1-thread CPU · 5× smaller than SVM], color: orange),
  )
  #v(8pt)
  #align(center, image("assets/per_class_f1_comparison.png", height: 225pt, fit: "contain"))
  #v(4pt)
  #caption[*Every emergency class exceeds 0.929 F1 and 94.4% recall* on held-out test (`fire` recall jumped from `43.6%` to *`96.2%`*; `flooded_areas` F1 jumped `+47.0 pp`). *(8-thread CPU batch-1 synced at 71.1 ms; 1-thread CPU runs in 11.97 ms ≈ 83 FPS.)*]
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 11
#slide(11, [Confusion matrices on the same 962 held-out test images], [Rows = true class · Columns = predicted class · results_team/metrics/baseline_test.json & improved_test.json.], [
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
    #text(size: body-size)[*Why the huge gain?* Learned multi-scale filters separate complex textures (rubble vs. rooftops, floodwater vs. rivers, flames/smoke vs. sunset) that global HSV bins and fixed HOG cells cannot distinguish.]
  ]
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 12
#slide(12, [Explainability: Grad-CAM shows where the CNN looks], [Aligned with Lab L14 (gradCAM) & C14 (Responsible AI) · models_team/model_improved.pt · functions/predict.py :: explain_gradcam().], [
  #align(center, image("assets/gradcam_correct_panel.png", height: 270pt, fit: "contain"))
  #v(8pt)
  #grid(columns: (1.2fr, 1fr), gutter: 16pt,
    [#caption[*How it works:* Forward/backward hooks on `model.features[-1]` (576 channels × 7×7) weight activations by global-average-pooled class-logit gradients, apply ReLU, and overlay the heatmap onto the aerial image.]],
    card([Operator value & caveat], [Helps verify decisions focus on flames, rubble, floodwater, or vehicles — *not* watermarks. Grad-CAM is an aid, not a segmentation mask.], color: teal),
  )
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 13
#slide(13, [Error analysis & uncalibrated confidence scores], [All 27 CNN errors audited in results_team/metrics/misclassified_test.csv & results_team/gallery/improved/.], [
  #grid(columns: (1.25fr, 1fr), gutter: 18pt,
    [
      #align(center, image("assets/gradcam_errors_panel.png", width: 100%))
      #v(4pt)
      #caption[Real held-out test errors with Grad-CAM: left shows a critical missed fire (`score = 0.9999` for `normal`!).]
    ],
    [
      #card([Breakdown of all 27 / 962 errors], [
        • *9 FN (most dangerous):* 3 flood, 2 collapsed, 2 fire, 2 traffic predicted `normal`.\
        • *13 FP:* dense rooftops / construction sites (`6`), dark fields/water (`4`), busy roads (`2`), warm glow (`1`).\
        • *5 inter-emergency:* debris-heavy road crashes or smoke overlap.
      ], color: blue)
      #v(10pt)
      #card([Key finding: uncalibrated softmax], [
        *13 of 27 errors (48.1%)* had predicted softmax score *≥ 0.90*.\ \
        A fixed confidence threshold cannot eliminate false negatives → *temperature scaling + human review* are required.
      ], color: orange)
    ]
  )
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 14
#slide(14, [Robustness under synthetic image degradations], [Same 962 held-out test images perturbed without retraining · results_team/metrics/robustness_test.csv.], [
  #align(center, image("assets/robustness_comparison.png", height: 215pt, fit: "contain"))
  #v(8pt)
  #grid(columns: (1.15fr, 1fr), gutter: 18pt,
    card([Measured CNN degradation], [
      • *Moderate shifts* (JPEG q=30, dark ×0.5, blur r=1.5, bright ×1.5): macro-F1 stays *0.9355–0.9490* (`< 2 pp` drop).\
      • *Severe degradation* (JPEG q=10 → `0.8891`, blur r=3.0 → `0.8864`): `~6.6–6.8 pp` drop, still *>30 pp above clean baseline*.
    ], color: teal),
    card([W11 external "new conditions" plan], [
      Synthetic corruptions do not replace unseen disaster events. Next team check: *20–50 legal aerial images outside AIDER* (Wikimedia Commons, pHash-checked against `manifest.csv`).
    ], color: orange),
  )
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 15
#slide(15, [Offline Gradio application & live demo workflow], [Code: app/app.py & functions/predict.py · Runs 100% offline on local CPU after weights are saved.], [
  #grid(columns: (1.1fr, 1fr), gutter: 18pt,
    card([Upgraded prototype capabilities (`app/app.py`)], [
      • *Flexible model loading:* `--model improved|baseline` and `--model-path models_team/model_improved.pt`.\
      • *Identical preprocessing:* shares `eval_transform(224)` with training & evaluation (zero train/serve skew).\
      • *Rich operator output:* top-5 class bars, single-image CPU latency (`~12 ms`), *live Grad-CAM toggle*, 5 built-in AIDER examples, and prominent red safety warning.
    ], color: teal),
    card([Live defence demo script (5–7 min)], [
      *1.* Launch `python app/app.py` (offline at `127.0.0.1:7860`).\
      *2.* Classify 5 unseen test scenes (1 per class) + inspect Grad-CAM.\
      *3.* Load known high-confidence error (`fire_image0159.jpg` → `normal`, `0.9999`) to prove scores ≠ certainty.\
      *4.* Compare degraded image & baseline (`--model baseline`).\
      *5.* Run `python -m pytest -v` (`14 passed`) for reproducibility.
    ], color: blue),
  )
  #v(12pt)
  #block(width: 100%, fill: orange.lighten(95%), stroke: 0.7pt + orange.lighten(55%), radius: 10pt, inset: 10pt)[
    #text(size: body-size)[*Engineering note:* On Apple Silicon ARM64, batch-1 CPU inference runs in *11.97 ms* (`~83 FPS`) on 1 thread vs. `71.1 ms` on 8 threads due to small-tensor thread-synchronization overhead.]
  ]
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 16
#slide(16, [Safety supervisor, certified control & responsible AI], [Aligned with Fișa disciplinei §9.6 (minimum standard) & Lecture C14 (Regulation (EU) 2024/1689 — EU AI Act).], [
  #grid(columns: (1fr, 1fr, 1fr), gutter: 14pt,
    card([1 · Certified Control Layer], [
      *Deterministic autopilot (PX4):*\
      Attitude stabilization, trajectory tracking, obstacle avoidance.\ \
      *AI never sends direct actuator commands* — statistical CNNs lack formal worst-case bounds.
    ], color: blue),
    card([2 · Safety Supervisor], [
      *Hard physical invariants:*\
      Geofencing, battery reserve, comms failsafe, and instant manual pilot override.\ \
      Isolates flight safety from perception failures (blur, fog, night, false positives).
    ], color: orange),
    card([3 · Advisory AI & Human Oversight], [
      *Our semester module:*\
      Outputs class + uncalibrated scores + Grad-CAM to a *human operator*.\ \
      Aligns with *EU AI Act (2024/1689)* transparency, robustness & human-in-the-loop principles.
    ], color: teal),
  )
  #v(12pt)
  #card([Key project limitations (reported honestly)], [
    *1.* Web-sourced AIDER imagery with no event/flight IDs (potential same-event correlation across splits). ·
    *2.* Uncalibrated softmax scores (`13/27` errors ≥ 0.90). ·
    *3.* Two exact cross-class label duplicates in AIDER (`normal ↔ traffic_incident`). ·
    *4.* Prototype only — not flight-tested on drone or Raspberry Pi hardware.
  ], color: muted)
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 17
#slide(17, [Academic honesty & AI-use declaration], [Mandatory per Proiect.pdf p. 14 & Fișa disciplinei §9.6 · Every team member can explain every line of code and every result.], [
  #set text(size: 14pt)
  #table(
    columns: (1.2fr, 1.5fr, 2.2fr),
    inset: 8pt,
    stroke: 0.5pt + soft-border,
    fill: (_, row) => if row == 0 { blue.lighten(90%) } else { white },
    table.header([*Tool / Source*], [*Scope of AI Assistance*], [*Concrete Example & Team Verification*]),
    [AI coding agent (Nov 4, 2026)], [Initial starter pipeline & reference CPU run (`results/`).], [Isolated from team runs (`RUN_EVIDENCE.md`); never submitted as unverified work.],
    [AI coding & study assistants (Nov–Dec 2026)], [M1/M2 study guides, Mermaid/Typst templates, Grad-CAM & app extensions, MPS variant scripting.], [All runs reproduced locally in `results_team*`; fixed `plot_history` bug; verified `14/14 pytest`; team verifies & owns all code.],
    [Team work (Răzvan & Dragoș)], [Problem framing, code mastery, M1/M2/W14 presentations, W11 external images, Final Report prose, `LOG.md`, `Demo.mp4`.], [Split roles: *Răzvan* (Data, evaluation, error analysis, report lead) · *Dragoș* (Models, CNN variants, Gradio + Grad-CAM, demo lead).],
  )
  #v(14pt)
  #block(width: 100%, fill: teal.lighten(94%), stroke: 0.7pt + teal.lighten(55%), radius: 10pt, inset: 11pt)[
    #text(size: body-size)[*Accountability:* Both authors have inspected `main.py`, `functions/*.py`, and `app/app.py`, verified all measured metrics in `results_team/`, and take full responsibility for every result presented.]
  ]
])
#pagebreak()

// ---------------------------------------------------------------- SLIDE 18
#slide(18, [Conclusions & next engineering steps], [Verified local evidence: results_team/, models_team/model_improved.pt, 14/14 pytest passing.], [
  #grid(columns: (1.15fr, 1fr), gutter: 18pt,
    card([What we achieved], [
      • *Leak-free curation:* 6,433 AIDER images, 0 corrupt, exact + near-duplicate clusters isolated (`0` split overlap).\
      • *Validated improvement:* `MobileNetV3-Small` outperformed baseline (*`0.9548` vs. `0.5809` test macro-F1*, *9.3× fewer missed emergencies*) and beat 2.6× larger `EfficientNet-B0` on validation.\
      • *Deployable & explainable:* `6.22 MB` checkpoint, `11.97 ms` 1-thread CPU latency, offline Gradio UI + *Grad-CAM* + explicit safety-supervisor architecture.
    ], color: teal),
    card([Future engineering roadmap], [
      • *External generalization (W11):* evaluate on 20–50 legal non-AIDER aerial scenes.\
      • *Probability calibration:* apply temperature scaling on validation to fix softmax overconfidence.\
      • *Edge deployment:* ONNX / INT8 quantization benchmark on Raspberry Pi 5 / Jetson Orin Nano behind a PX4 safety supervisor.
    ], color: orange),
  )
  #v(16pt)
  #align(center, text(size: 20pt, weight: "bold", fill: navy)[Thank you! Questions & Live Demonstration])
])
