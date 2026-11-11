#set document(title: "Aerial Emergency Classification — Milestone 1", author: "Răzvan Goga, Dragoș Preda", keywords: ("AIDER", "M1", "baseline", "local baseline results"))
#let navy = rgb("102c46")
#let blue = rgb("1576b8")
#let teal = rgb("008779")
#let orange = rgb("d57a18")
#let muted = rgb("53677a")
#set page(width: 960pt, height: 540pt, margin: (top: 30pt, bottom: 34pt, x: 42pt), fill: white)
#set text(font: "Arial", size: 20pt, fill: navy, lang: "en")
#set par(leading: 0.65em, spacing: 0.8em)
#set list(indent: 16pt, body-indent: 8pt, spacing: 12pt)
#let card(title, body, color: blue) = block(width: 100%, fill: color.lighten(94%), stroke: 0.7pt + color.lighten(55%), radius: 10pt, inset: 18pt)[
  #text(fill: color, weight: "bold", size: 21pt)[#title]
  #v(8pt)
  #body
]
#let small(body) = text(size: 14pt, fill: muted, body)
#let slide(n, title, source, body) = {
 set page(footer: context grid(columns: (1fr, auto), column-gutter: 16pt,
  text(size: 9pt, fill: muted)[#source], text(size: 10pt, fill: muted)[M1 / #n]))
 text(size: 11pt, weight: "bold", fill: teal, tracking: 1.2pt)[AIDER · ARTIFICIAL INTELLIGENCE APPLICATIONS]
 v(12pt)
 text(size: 30pt, weight: "bold")[#title]
 v(16pt)
 body
}
#slide(1, [Classifying emergencies from aerial images], [University of Craiova · AAIMR, Year I · M1 study draft · 11 November 2026], [
 #grid(columns: (1.35fr, 1fr), gutter: 30pt,
 [
  #v(13pt)
  #text(size: 28pt)[One RGB image.\ Five scene classes.\ A prediction for human review.]
  #v(22pt)
  *Răzvan Goga · Dragoș Preda*\
  #small[Coordinator: Prof. Cristina Floriana Pană]
 ],
 card([Milestone 1 · 10 minutes], [
  Problem → data → first model → plan
  #v(16pt)
  #text(size: 16pt)[Baseline executed locally on 8 November 2026. Validation results and real data examples are shown.]
 ], color: teal))
])
#pagebreak()
#slide(2, [The task: support aerial image review], [Task scope: local specifications · Related work: Kyrkou & Theocharides, CVPRW 2019; EmergencyNet, JSTARS 2020.], [
 #text(size: 22pt)[Upload an aerial image → display its scene class and model scores.]
 #v(12pt)
 #grid(columns: (1fr, 1fr), gutter: 18pt,
 card([Input and output], [Local Gradio browser → Python classifier → result on screen. The human interprets it.]),
 card([Why this matters], [Large image collections take time to inspect. Live drone feeds and transmitted alarms are future extensions.], color: orange))
 #v(18pt)
 #small[*PEAS:* performance = macro-F1 / recall; environment = varied aerial scenes; actuator = displayed prediction; sensor = uploaded RGB image.]
 #v(12pt)
 #text(size: 17pt)[Approach: compare fixed visual descriptors + SVM with a pretrained CNN. Academic prototype; human decision required.]
])
#pagebreak()
#slide(3, [A pipeline with clear responsibilities], [Actual commands: check → split → baseline, using configs/config_m1.yaml · Logs and profiles: results_m1/.], [
 #grid(columns: (1fr, 1fr, 1fr), gutter: 16pt,
 card([1 · Check], [6433 JPEGs → manifest\ Check readability and duplicate clusters.]),
 card([2 · Split], [4506 train / 965 val / 962 test. Whole clusters stay together.]),
 card([3 · Baseline], [Extract features → fit five candidates → select by validation F1.], color: orange))
 #v(22pt)
 #grid(columns: (1fr, 1fr), gutter: 18pt,
 card([What connects the steps?], [`manifest.csv` → `split.csv` → Xtr [4506,1796] and Xva [965,1796].], color: teal),
 card([Next stages], [Saved now: fitted sklearn model + baseline_val.json. Next: compare CNN variants on validation.]))
 #v(15pt)
 #small[`main.py` selects the command; `pipeline.py` connects the modules; each stage saves evidence.]
])
#pagebreak()
#slide(4, [AIDER: five scene classes, real examples], [Source: AIDER, Christos Kyrkou, Zenodo doi:10.5281/zenodo.3888300 · Shown: deterministic training examples, not test results.], [
 #image("run_assets/five_training_scenes.png", width: 100%, height: 235pt, fit: "contain")
 #v(12pt)
 #grid(columns: (1fr, 1fr, 1fr), gutter: 16pt,
 [*6433 RGB images* #small[All readable in the local integrity check.]],
 [*68.2% normal* #small[Class imbalance motivates macro-F1.]],
 [*No event IDs* #small[Independent-event generalisation remains uncertain.]])
])
#pagebreak()
#slide(5, [Keep duplicate images in the same subset], [Local evidence: results_m1/data_checks/duplicate_pairs.csv; results_m1/splits/ count table and overlap report · Fractions are approximate because clusters stay intact.], [
 #grid(columns: (1fr, 1fr, 1fr), gutter: 18pt,
 card([Train · 4506], [Learn preprocessing statistics and model parameters.]),
 card([Validation · 965], [Choose the classifier and hyperparameters.], color: orange),
 card([Test · 962], [Reserve for the final comparison of chosen models.], color: teal))
 #v(22pt)
 #text(size: 21pt)[SHA-256 finds exact copies; pHash finds visually similar images.]
 #v(12pt)
 #text(size: 19pt)[2 exact duplicate pairs · 567 near-duplicate pairs\ 0 overlap across subsets by path, SHA-256 or cluster.]
 #v(14pt)
 #small[Remaining limitation: different views of the same event may still appear in different subsets.]
])
#pagebreak()
#slide(6, [How the baseline learns and is selected], [Calls: step_baseline → extract_many → select_and_train → make_classifier().fit() → predict() / f1_score().], [
 #grid(columns: (1fr, 1fr), gutter: 18pt,
 card([Image → 1796 numbers], [128 × 128 RGB → 32 HSV colour values + 1764 HOG edge values.]),
 card([What learns?], [StandardScaler learns train-column statistics. RBF-SVM learns class boundaries.], color: orange))
 #v(18pt)
 #grid(columns: (1fr, 1fr), gutter: 18pt,
 card([Train: fit(Xtr, ytr)], [4506 labelled images teach one fresh scaler + classifier per candidate.], color: teal),
 card([Validate: predict(Xva)], [965 other images → class F1 values → macro-F1 → keep the best fitted object.]))
 #v(15pt)
 #small[The test partition is not used. Five candidates compare logistic regression and RBF-SVM with different C settings.]
])
#pagebreak()
#slide(7, [Choose the baseline using validation macro-F1], [Measured locally, 8 Nov 2026 · results_m1/metrics/baseline_val.json · Selected model matches the supplied reference validation scores.], [
 #grid(columns: (1.3fr, 1fr), gutter: 30pt,
 [
  #set text(size: 18pt)
  #table(columns: (1fr, auto), inset: 10pt, stroke: (bottom: 0.4pt + rgb("d7e2ea")),
   table.header([*Candidate*],[*Val. macro-F1*]),
   [Logistic regression · C=0.01],[0.5274],
   [Logistic regression · C=0.1],[0.5146],
   [Logistic regression · C=1],[0.4950],
   [*RBF-SVM · C=1*],[*0.6175*],
   [RBF-SVM · C=10],[0.5777])
 ],
 card([Selected: RBF-SVM · C=1], [
  #text(size: 36pt, weight: "bold", fill: teal)[0.6175]\
  Validation macro-F1
  #v(10pt)
  #text(size: 30pt, weight: "bold")[76.68%]\
  Validation accuracy
 ], color: teal))
 #v(17pt)
 #small[Local baseline pipeline time: 34.0 s, including features, five candidates and saved outputs. Test remains reserved.]
])
#pagebreak()
#slide(8, [Read the validation errors], [Local validation: 965 images · results_m1/metrics/baseline_val.json · Image: AIDER validation example predicted normal.], [
 #grid(columns: (1.35fr, 1fr), gutter: 24pt,
 [
 #small[Rows: true class · Columns: predicted class]
 #v(8pt)
 #set text(size: 17pt)
 #table(columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr), inset: 8pt, stroke: 0.5pt + rgb("d7e2ea"),
 table.header([], [*Coll.*], [*Fire*], [*Flood*], [*Norm.*], [*Traffic*]),
 [Coll.], [*57*], [5], [2], [13], [0],
 [Fire], [14], [*37*], [1], [20], [6],
 [Flood], [8], [3], [*41*], [23], [4],
 [Normal], [34], [16], [25], [*566*], [18],
 [Traffic], [5], [3], [0], [25], [*39*])
 #v(13pt)
 #text(size: 19pt)[Fire recall: 37 / 78 = 47.4%]
 #small[20 fires were predicted normal.]
 ],
 [#image("run_assets/validation_fire_missed.jpg", width:100%,height:215pt,fit:"contain")
 #small[True: fire · Predicted: normal]
 ])
 #v(14pt)
 #text(size: 18pt)[Always predicting normal: 68.29% accuracy, but only 0.1623 macro-F1.]
 #small[The local baseline improves on that trivial model, but still misses emergencies.]
])
#pagebreak()
#slide(9, [Next model: transfer learning with MobileNetV3], [Code: cnn.build_model(), cnn.train_model() · PyTorch transfer-learning tutorial · A planned reproduction, not a new result.], [
 #grid(columns: (1fr, 1fr, 1fr), gutter: 18pt,
 card([1 · Start pretrained], [Reuse visual-layer weights learned on ImageNet.]),
 card([2 · Adapt the output], [Replace the 1000-class final layer with a new 5-class layer.], color: orange),
 card([3 · Fine-tune], [Train all layers on AIDER; keep the best validation epoch.], color: teal))
 #v(24pt)
 #text(size: 23pt)[The CNN learns features from pixels instead of using fixed HSV/HOG descriptors.]
 #v(18pt)
 #small[Compare a small number of variants on validation. After choosing the models, evaluate both on the same held-out test set.]
 #v(12pt)
 #small[Existing demo: local image upload and displayed scores. Drone feeds, remote services and alert delivery are not implemented.]
])
#pagebreak()
#slide(10, [A realistic plan and clear limits], [Milestones: Proiect-1.pdf pp. 9, 13 · AI disclosure: p. 14 · Sources and rehearsal notes accompany this deck.], [
 #grid(columns: (1.2fr, 1fr), gutter: 24pt,
 card([Next work], [
  *Executed locally:* tests, check, split and baseline; inspect the recorded outputs.\
  *W8–W9:* compare CNN variants on validation.\
  *W10–W12:* integrate, test new images, prepare M2.\
  *W13–W14:* report, video and final defence.
 ], color: teal),
 card([Limits to explain], [
  No event-level independence guarantee.\
  No calibration evaluation.\
  No drone connection or transmitted alarms. No operational validation.
 ], color: orange))
 #v(18pt)
 #text(size: 16pt)[*Provenance:* supplied project documentation attributes the initial implementation and reference experiments to an AI tool. The assistant executed this local baseline run on 8 Nov. The team must review it, understand it and accurately state its own contributions. This deck and study materials are AI-assisted.]
])
