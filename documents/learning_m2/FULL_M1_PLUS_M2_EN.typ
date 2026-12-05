// Shared presentation typography. Figures use the same Arial family and roles.
#set document(title: "Aerial Emergency Classification — Complete M1 + M2 / Final Presentation", author: "Răzvan Goga, Dragoș Preda", keywords: ("AIDER", "M1", "baseline", "local baseline results"))
#let navy = rgb("102c46")
#let blue = rgb("1576b8")
#let teal = rgb("008779")
#let orange = rgb("d57a18")
#let muted = rgb("53677a")
#let title-size = 30pt
#let section-size = 20pt
#let body-size = 18pt
#let caption-size = 16pt
#let figure-size = 28pt
#set page(width: 960pt, height: 540pt, margin: (top: 30pt, bottom: 34pt, x: 42pt), fill: white)
#set text(font: "Arial", size: body-size, fill: navy, lang: "en", hyphenate: false)
#set par(leading: 0.5em, spacing: 0.4em)
#set list(indent: 16pt, body-indent: 8pt, spacing: 12pt)
#show raw: set text(font: "Arial", size: body-size)
#let card(title, body, color: blue) = block(width: 100%, fill: color.lighten(94%), stroke: 0.7pt + color.lighten(55%), radius: 10pt, inset: 14pt)[
  #text(fill: color, weight: "bold", size: section-size)[#title]
  #v(8pt)
  #text(size: body-size, body)
]
#let bodycopy(body) = block(text(size: body-size, fill: navy, body))
#let caption(body) = block(text(size: caption-size, fill: navy, body))
#let small(body) = caption(body)
#let slide(n, title, source, body) = {
 set page(footer: context grid(columns: (1fr, auto), column-gutter: 16pt,
  text(size: 9pt, fill: muted)[#source], text(size: 9pt, fill: muted)[M1 / #n]))
 text(size: 11pt, weight: "bold", fill: teal, tracking: 1.2pt)[ARTIFICIAL INTELLIGENCE APPLICATIONS]
 v(12pt)
 text(size: title-size, weight: "bold")[#title]
 v(16pt)
 body
}
#slide(1, [Bigger picture: drone-assisted emergency monitoring], [University of Craiova · AAIMR, Year I · M1 · 11 November 2026 · Application context and possible future integration.], [
 #text(size:body-size,fill:teal)[A possible future system around our image-classification module.]
 #v(8pt)
 #image("../learning_m1/slide_assets/12_future_system_scope.svg",width:100%)
 #v(6pt)
 #grid(columns:(1fr,1.3fr),gutter:20pt,
 [#text(size:caption-size,weight:"bold")[Răzvan Goga · Dragoș Preda]],
 [#caption[Coordinator: Prof. Cristina Floriana Pană]])
 #v(6pt)
 #text(size:body-size,fill:teal)[Semester scope: prepare the data, train/evaluate classifiers and demonstrate predictions.]
])
#pagebreak()
#slide(2, [Our project: aerial-scene classification], [Current contribution: data preparation, classifier training/validation, error analysis and a prediction demonstration.], [
 #text(size:body-size)[Train and evaluate the recognition module: one aerial image → one of five scene classes.]
 #v(12pt)
 #image("../learning_m1/slide_assets/11_scene_review.svg",width:100%)
 #v(15pt)
 #block(width:100%,fill:orange.lighten(95%),stroke:0.7pt+orange.lighten(55%),radius:10pt,inset:14pt)[
  #text(size:section-size,fill:orange,weight:"bold")[Why this component matters]
  #v(5pt)
  #text(size:body-size)[In a future camera system, the classifier could flag suspected incidents for human review while keeping live video or recordings available.]
 ]
])
#pagebreak()
#slide(3, [Define the task with PEAS], [PEAS: Performance, Environment, Actuators, Sensors · Current agent action: displayed prediction for human review.], [
 #grid(columns:(1fr,1fr),gutter:16pt,
 card([P · Performance], [*Macro-F1:* balanced performance across all five classes.\ *Recall:* how many cases of each class are recognised?],color:teal),
 card([E · Environment], [Varied aerial scenes: viewpoint, altitude, lighting, weather and incident appearance.]),
 card([A · Actuator / action], [Display a class, model scores and warning. The operator interprets the result.],color:orange),
 card([S · Sensor / input], [RGB aerial images supplied to the recognition module.]))
 #v(14pt)
 #text(size:body-size,fill:teal)[Success means useful class decisions while keeping missed emergencies visible.]
])
#pagebreak()
#slide(4, [How do we measure success?], [P in PEAS · Recorded baseline validation: 965 images · results_m1/metrics/baseline_val.json · Scores rounded for display.], [
#caption([Macro-F1 combines precision and recall for each class, then averages all five class scores equally.])
#v(8pt)
#align(center, image("../learning_m1/peas_assets/macro_f1_example.svg", width: 100%, height: 330pt, fit: "contain"))
])
#pagebreak()
#slide(5, [Our approach: prepare, learn, compare, review], [Pipeline: download → check → split → baseline / improved → validation selection → final evaluate · Gradio is a separate inference entry point.], [
 #image("../learning_m1/slide_assets/03_approach_pipeline.svg",width:100%)
 #v(5pt)
 #bodycopy[Compare an SVM classifier using fixed colour/edge features with a CNN that learns visual features. Dashed boxes mark local work still planned.]
])
#pagebreak()
#slide(6, [How the code runs the pipeline], [Example dispatch verified in main.py and functions/pipeline.py · Single commands use saved prerequisites; app/app.py is a separate entry point.], [
 #image("../learning_m1/slide_assets/10_code_pipeline.svg",width:100%)
 #v(13pt)
 #bodycopy[One command runs one stage. Preparation produces files that later stages read.]
 #v(7pt)
 #bodycopy[For M1 we executed download, check, split and baseline. CNN training and final evaluation are later steps.]
])
#pagebreak()
#slide(7, [Where the data comes from], [Source: Kyrkou, #link("https://zenodo.org/records/3888300")[AIDER v1.0 (2020), Zenodo doi:10.5281/zenodo.3888300] · Counts checked locally in results_m1/data_checks/data_summary.json.], [
 #text(size:body-size)[*AIDER:* Aerial Image Dataset for Emergency Response Applications.]
 #v(12pt)
 #image("../learning_m1/slide_assets/04_data_origin.svg",width:100%)
 #v(16pt)
 #text(size:body-size)[The publisher assembled aerial images from online image sources, video and news material. We download the labelled archive, check it, and create our train/validation/test split.]
 #v(9pt)
 #bodycopy[Labels describe complete scenes. We do not have event or flight IDs to verify event-level independence.]
])
#pagebreak()
#slide(8, [Meet the five classes — and the imbalance], [AIDER: one actual training image per class, not model predictions · Counts: local integrity check, 6433 readable RGB images.], [
 #grid(columns:(1fr,1fr,1fr,1fr,1fr),gutter:14pt,
 [#image("../learning_m1/run_assets/scene_collapsed_building.jpg",width:100%,height:155pt,fit:"contain")
 #caption[*Collapsed building*\ 511 images]],
 [#image("../learning_m1/run_assets/scene_fire.jpg",width:100%,height:155pt,fit:"contain")
 #caption[*Fire*\ 521 images]],
 [#image("../learning_m1/run_assets/scene_flooded_areas.jpg",width:100%,height:155pt,fit:"contain")
 #caption[*Flooded area*\ 526 images]],
 [#image("../learning_m1/run_assets/scene_normal.jpg",width:100%,height:155pt,fit:"contain")
 #caption[*Normal scene*\ 4390 images]],
 [#image("../learning_m1/run_assets/scene_traffic_incident.jpg",width:100%,height:155pt,fit:"contain")
 #caption[*Traffic incident*\ 485 images]])
 #v(9pt)
 #image("../learning_m1/slide_assets/09_class_balance.svg",width:100%)
 #v(12pt)
 #text(size:body-size)[*68.2% are normal scenes.* A model can look accurate while missing emergencies.]
 #bodycopy[Macro-F1 averages five class F1 scores equally; recall shows how many true cases of each class are found.]
])
#pagebreak()
#slide(9, [Separate learning, model choice and final testing], [Local split: results_m1/splits/split_table.csv and split_report.json · Grouped split, approximately 70% / 15% / 15%.], [
 #image("../learning_m1/slide_assets/05_split_roles.svg",width:100%)
 #v(13pt)
 #text(size:body-size)[SHA-256 finds exact copies; perceptual hashes group visually similar images. Keep every duplicate cluster in one subset.]
 #v(10pt)
 #bodycopy[2 exact duplicate pairs · 567 near-duplicate pairs · 0 overlap by path, exact hash or cluster. Different views of one event can still cross subsets.]
])
#pagebreak()
#slide(10, [Why a baseline first, then a CNN?], [Baseline: functions/features.py + baseline.py · CNN: functions/cnn.py · Same task, labels and split; separate model routes.], [
 #image("../learning_m1/slide_assets/06_two_models.svg",width:100%)
 #v(10pt)
 #grid(columns:(1fr,1fr),gutter:28pt,
 [#bodycopy[*Why baseline first?* A quick, inspectable reference. Fixed colour and edge measurements let us check the data and evaluation pipeline.]],
 [#bodycopy[*Why CNN next?* Learn visual patterns that fixed features may miss. Compare on the same split; extra complexity must earn better results.]])
])
#pagebreak()
#slide(11, [Colour: one pixel contributes to three bins], [Measured on the resized validation image fire/fire_image0009.jpg · Pillow HSV bytes, not HSL · Zero-based bin numbers.], [
 #grid(columns: (0.85fr, 1.45fr), gutter: 25pt,
 [#image("../learning_m1/visual_assets/fire_pixel_locations.png", width:100%, height:265pt, fit:"contain")
 #caption[Pixel A at (86,74): RGB (255,218,59).]],
 [
 #image("../learning_m1/visual_assets/hsv_slide_swatches.svg",width:100%)
 #v(15pt)
 #text(size:body-size)[A becomes HSV *(34,196,255)*.\ H: 34 → bin *2* (32–47)\ S: 196 → bin *6* (192–223)\ V: 255 → bin *7* (224–255)]
 #v(12pt)
 #bodycopy[Count all 16,384 pixels, then divide each bin count by 16,384. H: 16 bins; S: 8; V: 8 → *32 colour proportions*.]
 ])
 #v(9pt)
 #text(size:body-size, fill:teal)[These bins describe colour. The SVM later assigns the whole image a scene class.]
])
#pagebreak()
#slide(12, [Counting pixels produces 32 colour features], [Same validation fire and pixel A as the previous slide · Saved measured counts: visual_assets/pixel_evidence.json · functions/features.py.], [
 #bodycopy[Bar height = pixel count / 16,384. Orange outlines mark pixel A's bins: H2, S6 and V7.]
 #v(10pt)
 #image("../learning_m1/model_slide_assets/01_hsv_histograms.svg",width:100%)
 #v(10pt)
 #bodycopy[16 hue + 8 saturation + 8 value bins = *32 colour features*. Each histogram sums to 1; the combined vector sums to 3.]
 #v(8pt)
 #bodycopy[These proportions summarise colour, but lose pixel positions. HOG adds local edge patterns.]
])
#pagebreak()
#slide(13, [Edges: HOG summarises local directions], [Actual grayscale image and HOG visualisation from the same validation fire · functions/features.py · This is not a CNN activation map.], [
 #grid(columns:(1fr,1fr,1.1fr), gutter:20pt,
 [#image("../learning_m1/visual_assets/hog_cell_block.png",width:100%,height:245pt,fit:"contain")
 #caption[128 × 128 grayscale. Blue: 16 × 16 cells. Orange: one 2 × 2 block.]],
 [#image("../learning_m1/visual_assets/fire_hog.png",width:100%,height:245pt,fit:"contain")
 #caption[HOG drawing: local edge directions and strength; not a fire mask.]],
 [#v(10pt)
 *1.* Brightness changes → edges.
 #v(12pt)
 *2.* Collect 9 direction bins per cell.
 #v(12pt)
 *3.* Normalise overlapping blocks.
 #v(15pt)
 #text(size:figure-size,weight:"bold",fill:teal)[7 × 7 × 4 × 9\ = 1764 values]
 ])
 #v(12pt)
 #text(size:body-size)[32 HSV + 1764 HOG = *1796 numbers per image*.]
])
#pagebreak()
#slide(14, [How the baseline is trained and selected], [Actual local run: 4506 train / 965 validation · select_and_train fits five fresh sklearn pipelines and retains the validation winner.], [
 #image("../learning_m1/slide_assets/07_baseline_training.svg",width:100%)
 #v(14pt)
 #text(size:body-size)[*SVM:* a support vector machine learns boundaries between labelled feature vectors. Its RBF kernel supports nonlinear boundaries.]
 #v(9pt)
 #bodycopy[Logistic regression is the linear classification alternative. Fit uses training data; validation chooses settings; the best fitted pipeline is saved.]
])
#pagebreak()
#slide(15, [The fitted SVM classifies the whole image], [Measured validation example: fire/fire_image0009.jpg · models_m1/model_baseline.joblib · SoftmaxSVC extends scikit-learn SVC.], [
 #image("../learning_m1/model_slide_assets/02_svm_prediction.svg",width:100%)
 #v(12pt)
 #bodycopy[*SVM = support vector machine.* It learns boundaries between labelled image-feature vectors. The RBF kernel allows nonlinear boundaries.]
 #v(8pt)
 #bodycopy[The 1796 measurements describe one image. HSV/HOG measure colour and edges; the fitted classifier assigns the scene class.]
 #v(8pt)
 #caption[Inference reuses the fitted model. The display score is not a calibrated probability.]
])
#pagebreak()
#slide(16, [Choose the baseline using validation macro-F1], [Measured locally, 8 Nov 2026 · results_m1/metrics/baseline_val.json · All five candidates use the same training and validation images.], [
 #bodycopy[*4506 training images* → fit five candidates → compare on *965 validation images*.]
 #v(12pt)
 #image("../learning_m1/model_slide_assets/05_baseline_comparison.svg",width:100%)
 #v(12pt)
 #bodycopy[Select the highest *macro-F1*: each class contributes equally. Accuracy reports the overall proportion of correct predictions.]
 #v(8pt)
 #caption[34.0 s for features, candidate fitting and saved outputs. The 962 test images were not evaluated in this local run.]
])
#pagebreak()
#slide(17, [Read the validation errors], [Local validation: 965 images · results_m1/metrics/baseline_val.json · Image: AIDER validation example predicted normal.], [
 #grid(columns: (1.35fr, 1fr), gutter: 24pt,
 [
 #caption[Rows: true class · Columns: predicted class]
 #v(8pt)
 #set text(size:body-size)
 #table(columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr), inset: 8pt, stroke: 0.5pt + rgb("d7e2ea"),
 table.header([], [*Coll.*], [*Fire*], [*Flood*], [*Norm.*], [*Traffic*]),
 [Coll.], [*57*], [5], [2], [13], [0],
 [Fire], [14], [*37*], [1], [20], [6],
 [Flood], [8], [3], [*41*], [23], [4],
 [Normal], [34], [16], [25], [*566*], [18],
 [Traffic], [5], [3], [0], [25], [*39*])
 #v(13pt)
 #text(size:body-size)[Fire recall: 37 / 78 = 47.4%]
 #bodycopy[20 fires were predicted normal.]
 ],
 [#image("../learning_m1/run_assets/validation_fire_missed.jpg", width:100%,height:215pt,fit:"contain")
 #caption[True: fire · Predicted: normal]
 ])
 #v(14pt)
 #text(size:body-size)[Always predicting normal: 68.29% accuracy, but only 0.1623 macro-F1.]
 #bodycopy[The local baseline improves on that trivial model, but still misses emergencies.]
])
#pagebreak()
#slide(18, [Next model: CNN features and transfer learning], [Code: cnn.build_model() → train_model() · MobileNetV3-Small · Local plan: reproduce fine-tuning, select on validation, then compare on the held-out test.], [
 #bodycopy[*Why CNN?* Learned filters can adapt to patterns that fixed colour and edge rules miss. A better result must be demonstrated.]
 #v(10pt)
 #image("../learning_m1/model_slide_assets/04_cnn_training_steps.svg",width:100%)
 #v(9pt)
 #bodycopy[Convolutions produce feature maps. Later layers combine them; pooling and a five-class output layer turn the representation into scene scores.]
 #v(8pt)
 #caption[The CNN code and supplied trained checkpoint exist. Reproducing its training and comparing it with our baseline are the next local steps.]
])
#pagebreak()
#slide(19, [Inside the CNN: actual feature maps], [One previously recorded inference on validation fire/fire_image0009.jpg · Supplied MobileNetV3-Small checkpoint · visual_assets/cnn_activation_evidence.json.], [
 #image("../learning_m1/model_slide_assets/03_cnn_feature_maps.svg",width:100%)
 #v(12pt)
 #bodycopy[Each tile is a learned filter response. Early layers retain more spatial detail; later layers combine responses into a smaller, richer representation.]
 #v(8pt)
 #caption[Four channels shown at each stage, each with its own colour scale. These are feature responses, not incident masks. This illustration reuses a supplied model; it is not a new training result.]
])
#pagebreak()
#slide(20, [M1 achieved: prepared data and a working baseline], [M1: problem, prepared data, first model and realistic plan · Local evidence: results_m1/ and models_m1/model_baseline.joblib.], [
 #bodycopy[We now have a reproducible starting point for five-class aerial-scene classification.]
 #v(16pt)
 #grid(columns:(1fr,1fr,1fr),gutter:18pt,
 card([Prepared data], [
  *6433* readable RGB images.\
  *4506* train · *965* validation.\
  *962* reserved for final testing.\
  No duplicate-cluster overlap.
 ]),
 card([Trained baseline], [
  HSV/HOG → scaler → classifier.\
  *Five candidates fitted*.\
  Selected *RBF-SVM, C=1*.\
  Fitted model saved for reuse.
 ],color:teal),
 card([Measured result], [
  #text(size:figure-size,weight:"bold",fill:teal)[0.6175]\
  Validation macro-F1.\
  *76.68%* validation accuracy.\
  Errors inspected by class.
 ],color:teal))
 #v(18pt)
 #block(width:100%,fill:orange.lighten(95%),stroke:0.7pt+orange.lighten(55%),radius:10pt,inset:14pt)[
  #text(size:section-size,fill:orange,weight:"bold")[Working first model, with a clear limitation]
  #v(5pt)
  #bodycopy[Only *37 of 78* validation fires were labelled fire (*47.4% recall*). The next experiment tests whether a fine-tuned CNN improves class performance.]
 ]
])

// ---- Seamless M2 / Final Continuation (Slides 21-31) ----
#import "M2_CONTINUATION_SLIDES.typ": m2_continuation_slides

#let kpi_m2(value, label, sub, color: teal) = block(
  width: 100%, fill: color.lighten(94%), stroke: 0.8pt + color.lighten(50%), radius: 10pt, inset: 11pt,
)[
  #text(fill: color, weight: "bold", size: 24pt)[#value]
  #v(3pt)
  #text(fill: navy, weight: "bold", size: 14pt)[#label]
  #v(2pt)
  #text(fill: muted, size: 12.5pt)[#sub]
]

#let card_m2(title, body, color: blue) = block(
  width: 100%, fill: color.lighten(94%), stroke: 0.7pt + color.lighten(55%), radius: 10pt, inset: 12pt,
)[
  #text(fill: color, weight: "bold", size: 18pt)[#title]
  #v(6pt)
  #text(size: 16.5pt, body)
]

#let bodycopy_m2(body) = block(text(size: 16.5pt, fill: navy, body))
#let caption_m2(body) = block(text(size: 14.5pt, fill: navy, body))

#let slide_m2(n, title, source, body, tag: "Final", total: "31") = {
  set page(footer: context grid(
    columns: (1fr, auto), column-gutter: 16pt,
    text(size: 9pt, fill: muted)[#source],
    text(size: 9pt, fill: muted)[#tag / #n of #total],
  ))
  set text(font: "Arial", size: 16.5pt, fill: navy, lang: "en", hyphenate: false)
  set par(leading: 0.48em, spacing: 0.38em)
  text(size: 10.5pt, weight: "bold", fill: teal, tracking: 1.2pt)[ARTIFICIAL INTELLIGENCE APPLICATIONS · M2 & FINAL CONTINUATION]
  v(8pt)
  text(size: 28pt, weight: "bold")[#title]
  v(12pt)
  body
}

#show raw: set text(font: "Arial", size: 14.5pt)
#m2_continuation_slides(slide_m2, card_m2, kpi_m2, bodycopy_m2, caption_m2, slide_offset: 20, total_label: "31", prefix: "Full")
