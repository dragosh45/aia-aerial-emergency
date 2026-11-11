#let horizontalrule = line(start: (25%,0%), end: (75%,0%))

#show terms.item: it => block(breakable: false)[
  #text(weight: "bold")[#it.term]
  #block(inset: (left: 1.5em, top: -0.4em))[#it.description]
]

#set table(
  inset: 6pt,
  stroke: none
)

#show figure.where(
  kind: table
): set figure.caption(position: top)

#show figure.where(
  kind: image
): set figure.caption(position: bottom)

#let content-to-string(content) = {
  if content.has("text") {
    content.text
  } else if content.has("children") {
    content.children.map(content-to-string).join("")
  } else if content.has("body") {
    content-to-string(content.body)
  } else if content == [ ] {
    " "
  }
}
#let conf(
  title: none,
  subtitle: none,
  authors: (),
  keywords: (),
  date: none,
  abstract-title: none,
  abstract: none,
  thanks: none,
  cols: 1,
  margin: (x: 1.25in, y: 1.25in),
  paper: "us-letter",
  lang: "en",
  region: "US",
  font: none,
  fontsize: 11pt,
  mathfont: none,
  codefont: none,
  linestretch: 1,
  sectionnumbering: none,
  linkcolor: none,
  citecolor: none,
  filecolor: none,
  pagenumbering: "1",
  doc,
) = {
  set document(
    title: title,
    keywords: keywords,
  )
  set document(
      author: authors.map(author => content-to-string(author.name)).join(", ", last: " & "),
  ) if authors != none and authors != ()
  set page(
    paper: paper,
    margin: margin,
    numbering: pagenumbering,
    columns: cols
  )

  set par(
    justify: true,
    leading: linestretch * 0.65em
  )
  set text(lang: lang,
           region: region,
           size: fontsize)

  set text(font: font) if font != none
  show math.equation: set text(font: mathfont) if mathfont != none
  show raw: set text(font: codefont) if codefont != none

  set heading(numbering: sectionnumbering)

  show link: set text(fill: rgb(content-to-string(linkcolor))) if linkcolor != none
  show ref: set text(fill: rgb(content-to-string(citecolor))) if citecolor != none
  show link: this => {
    if filecolor != none and type(this.dest) == label {
      text(this, fill: rgb(content-to-string(filecolor)))
    } else {
      text(this)
    }
  }

  if title != none {
    place(top, float: true, scope: "parent", clearance: 4mm, block(below: 1em, width: 100%)[
      #if title != none {
        align(center, block[
            #text(weight: "bold", size: 1.5em, hyphenate: false)[#title #if thanks != none {
                footnote(thanks, numbering: "*")
                counter(footnote).update(n => n - 1)
              }]
            #(
              if subtitle != none {
                parbreak()
                text(weight: "bold", size: 1.25em, hyphenate: false)[#subtitle]
              }
             )])
      }

      #if authors != none and authors != [] {
        let count = authors.len()
        let ncols = calc.min(count, 3)
        grid(
          columns: (1fr,) * ncols,
          row-gutter: 1.5em,
          ..authors.map(author => align(center)[
            #author.name \
            #author.affiliation \
            #author.email
          ])
        )
      }

      #if date != none {
        align(center)[#block(inset: 1em)[
            #date
          ]]
      }

      #if abstract != none {
        block(inset: 2em)[
          #text(weight: "semibold")[#abstract-title] #h(1em) #abstract
        ]
      }
    ])
  }
  doc
}
#set page(paper: "a4", margin: (x: 18mm, y: 19mm), numbering: "1", header: align(right)[#text(size: 8pt, fill: rgb("53677a"))[AIDER · Study materials · M1]])
#set text(font: "Arial", size: 10.5pt)
#set par(justify: false, leading: 0.6em)
#set heading(numbering: none)
#show heading: it => text(fill: rgb("102c46"), it)
#show heading.where(level: 1): it => block(above: 18pt, below: 10pt)[#text(size: 18pt, weight: "bold", it)]
#show heading.where(level: 2): it => block(above: 13pt, below: 7pt)[#text(size: 13pt, weight: "bold", it)]
#show raw: set text(font: "Menlo", size: 7.5pt)
#show raw.where(block: true): it => block(width: 100%, inset: 8pt, radius: 4pt, fill: rgb("f1f5f8"), breakable: true)[#it]
#show link: set text(fill: rgb("1576b8"))
#set table(inset: 6pt, stroke: 0.4pt + rgb("ccd8e1"))
#show figure.where(kind: image): set block(breakable: false)
#show figure.where(kind: table): set block(breakable: true)

// Speaker copy shares the deck's font; code names stay readable within prose.
// Applied after guide_style.typ by the speaker PDF build.
#show raw: it => text(font: "Arial", size: 10.5pt, it.text)
#show heading: set text(hyphenate: false)
#set par(leading: 0.45em, spacing: 0.5em)
#show par: set par(justify: false)
#set list(indent: 11pt, body-indent: 5pt, spacing: 3pt)
#show list: it => block(breakable: false)[#it]
#show table: it => block(breakable: false)[#it]
#show table.cell: set align(left)
// Quoted speech is visually distinct from reminders and preparation answers.
#show quote.where(block: true): it => block(width: 100%, inset: 10pt, radius: 4pt, fill: rgb("eef6fa"), breakable: false)[#it.body]
// Keep each section label with its first paragraph, quote or bullet.
#show strong: it => {
  if it.body in ([Remember], [Possible questions / concepts], [Say · 0:25], [Say · 0:30], [Say · 0:35], [Say · 0:40]) {
    block(sticky: true, above: 5pt, below: 4pt)[#it]
  } else { it }
}

#show: doc => conf(
  title: [Milestone 1 --- Presenter notes],
  subtitle: [20 slides • Say → Remember → Possible questions /
concepts],
  lang: "en",
  abstract-title: [Abstract],
  margin: (x: 18mm,y: 19mm,),
  paper: "a4",
  font: ("Arial",),
  fontsize: 10.5pt,
  pagenumbering: "1",
  cols: 1,
  doc,
)


= Slide 1 --- Bigger picture: drone-assisted emergency monitoring
<slide-1-bigger-picture-drone-assisted-emergency-monitoring>
#strong[Can Say]

- The drone's camera captures images. A trained model could classify
  them on an onboard computer, or on a ground computer if the wireless
  connection is fast and reliable enough to transmit the images. An
  alert system could then send suspected incidents to an operator for
  review
- The teal section shows the part we focus on in this project: training
  and evaluating the image classifier. The dashed orange sections show
  possible future integration, such as connecting the drone camera,
  running the model onboard and sending alerts to an operator
-

#strong[Possible questions / concepts]

- #strong[Where does the model run now?] On the laptop. Raspberry Pi is
  a possible future host; this model's onboard speed and power use are
  untested.
- #strong[Who flies the drone?] The flight controller handles flight and
  stabilisation. A companion computer could run image classification as
  a separate task; this classifier does not control the aircraft.
- #strong[How do camera images reach the model?] A camera can record or
  stream video. Future software would sample frames, preprocess them and
  call the loaded model; the sampling rate would need testing.
- #strong[Does every prediction become an alert?] Separate rules would
  decide when to flag an incident and suppress repeated alerts, then
  attach time, telemetry/GPS and an image for transmission.
- #strong[What if the wireless link is lost?] With power and camera
  input available, onboard analysis could continue. A future buffering
  mechanism could hold results, but alert delivery would wait for
  connectivity. Flight behaviour remains the flight controller's
  responsibility.
- #strong[Does GPS locate the incident exactly?] Drone position at
  capture is available in principle; locating the incident on the ground
  needs additional camera geometry.

= Slide 2 --- Our project: aerial-scene classification
<slide-2-our-project-aerial-scene-classification>
#strong[Can Say ]

"We classify one aerial image into five scene categories. For Milestone
1 we prepared data, trained a baseline and measured its errors. In a
future live feed, predictions could flag frames for operator review
while video or recordings remain available. Automatic camera transfer
and alerts require integration."

#strong[Remember]

- One image → one scene label and scores.
- Current deliverable: data + working first model.
- Future flags guide attention; the operator still reviews the imagery.

#strong[Possible questions / concepts]

- #strong[Who supplies the demo image?] A person selects a saved file in
  a browser. This tests the classifier; a future camera connection would
  automate input.
- #strong[Why classify if the operator already sees live video?] Flags
  could draw attention to candidate incidents during a longer feed and
  help locate moments for review. Their usefulness must be tested on
  actual footage.
- #strong[Why retain video or recordings rather than only positive
  predictions?] The model can miss cases. In validation, 20 of 78 fire
  images were called normal. Keeping imagery available for review
  preserves context that an alert-only view could hide; see slide 17.
- #strong[Does it locate individual fires or vehicles?] No.~It
  classifies the whole scene; object detection and segmentation are
  different tasks.

= Slide 3 --- Define the task with PEAS
<slide-3-define-the-task-with-peas>
#strong[Say · 0:25]

#quote(block: true)[
"PEAS describes the recognition task. Performance means balanced
classification across classes. The environment is varied aerial scenes.
The action is displaying a prediction for review, and the input is an
RGB image. Macro-F1 calculates an F1 score for each class, balancing
#strong[precision]---how many predictions for that class are
correct---and #strong[recall]---how many actual examples of that class
we find. It then adds the five F1 scores and divides by five, giving
every class equal importance"
]

#strong[Remember]

- P: performance; E: environment.
- A: displayed result; S: image input.
- Point to each card once.

#strong[Possible questions / concepts]

- #strong[Why call the display an actuator?] It is the software agent's
  output action; it does not control a drone motor.
- #strong[What does recall mean here?] Correct predictions of a class
  divided by all real cases of that class. It is not a measured
  end-to-end alarm-detection rate.
- #strong[Does PEAS describe the whole drone?] Here it describes the
  recognition component. Flight control and alert delivery are outside
  that boundary.

= Slide 4 --- How do we measure success?
<slide-4-how-do-we-measure-success>
#strong[Say · 0:45]

#quote(block: true)[
"Performance is how we measure success. Precision asks whether our
predictions are correct; recall asks how many actual cases we recognise.
F1 combines both.

In validation, there were 78 actual fire images. The model predicted
fire for 64 images, and 37 predictions were correct. That gives 57.8%
precision, 47.4% recall and a fire F1 of 0.5211.

Macro-F1 averages the five class F1 scores equally. Every class matters
equally, even though normal scenes are much more common. Our baseline
achieved 0.6175 on validation."
]

#strong[Remember]

- Precision: 37 correct / 64 fire predictions.
- Recall: 37 recognised / 78 actual fire images.
- F1 combines precision and recall; macro-F1 averages five class F1
  scores.
- Point from the fire example to the five bars and their average.

#strong[Possible questions / concepts]

- #strong[How is F1 calculated?] 2 × precision × recall / (precision +
  recall). It ranges from 0 to 1 and requires both measures to be high
  for a high score.
- #strong[Why not accuracy alone?] Normal scenes dominate the dataset.
  Accuracy can hide weak emergency-class performance.
- #strong[Does 0.6175 mean 61.75% correct?] No.~That would be accuracy.
  Macro-F1 averages the five class F1 scores.
- #strong[Why also inspect recall?] The average can hide a weak class.
  Only 37 of 78 fire images were correctly labelled fire; the other 41
  received other labels, including 20 labelled normal.
- #strong[How did we use macro-F1?] We selected the baseline candidate
  with the highest validation macro-F1: RBF-SVM, C=1. This is not a
  final test result.

= Slide 5 --- Our approach: prepare, learn, compare, review
<slide-5-our-approach-prepare-learn-compare-review>
#strong[Say · 0:30]

#quote(block: true)[
"First we acquire and check the images, then split them. We compare two
routes: fixed colour and edge features with an SVM, or features learned
by a CNN. Validation chooses settings. Final testing follows selection.
A saved model can then classify new images."
]

#strong[Remember]

- Preparation first; two independent model routes.
- Validation selects; test evaluates after selection.
- Dashed boxes = local work still planned.

#strong[Possible questions / concepts]

- #strong[What are HSV and HOG?] HSV describes colour proportions; HOG
  summarises local edge directions.
- #strong[What are SVM and CNN?] SVM learns boundaries between feature
  vectors; a CNN learns visual filters from image pixels.
- #strong[Does the SVM feed the CNN?] No.~They solve the same task using
  different representations and the same split.

= Slide 6 --- How the code runs the pipeline
<slide-6-how-the-code-runs-the-pipeline>
#strong[Say · 0:30]

#quote(block: true)[
"The command enters main.py, which loads the settings and sets the
random seed. Its mapping selects a function in pipeline.py. For
baseline, that function reads the prepared split, extracts features,
trains candidates and saves the validation winner. Saved files connect
the stages; earlier commands are not run automatically."
]

#strong[Remember]

- Point to the top call chain; avoid reading all eight cards.
- download → check → split → baseline.
- Configuration → settings; files → stage dependencies.

#strong[Possible questions / concepts]

- #strong[What are config, seed and ap?] Config holds paths, split
  ratios and model settings. The seed helps repeat random choices. `ap`
  is the command-line argument parser.
- #strong[What does all do?] check → split → baseline → improved →
  evaluate → robustness. It excludes download, gallery and the app; it
  includes later training/testing.
- #strong[What does Gradio do?] It connects a browser image input and
  button to Python prediction, then shows the label, scores and warning.
  Prediction is inference, not training.
- #strong[Which model does the app load?] The supplied app loads
  `models/`\; our reproduced baseline is in `models_m1/`. The slides
  show recorded predictions, not a captured browser session.

= Slide 7 --- Where the data comes from
<slide-7-where-the-data-comes-from>
#strong[Say · 0:25]

#quote(block: true)[
"We use AIDER, the Aerial Image Dataset for Emergency Response
Applications. It contains published aerial imagery gathered from online
images, video and news sources. Folder names provide the scene labels.
Our local check found 6433 readable RGB images, from which we prepared
the training, validation and test subsets."
]

#strong[Remember]

- Published dataset, not footage collected by our team.
- Folder name = label.
- Varied sizes, viewpoints and lighting.

#strong[Possible questions / concepts]

- #strong[Who published it?] Christos Kyrkou; the archive used here is
  on Zenodo, published in 2020.
- #strong[How are images labelled?] Each class folder assigns one
  whole-image scene label.
- #strong[What metadata is missing?] Event/flight identifiers are
  unavailable for our grouping checks, so different views of one event
  may cross subsets.

= Slide 8 --- Meet the five classes --- and the imbalance
<slide-8-meet-the-five-classes-and-the-imbalance>
#strong[Say · 0:30]

#quote(block: true)[
"The five classes are collapsed building, fire, flood, normal scene and
traffic incident. About 68 percent of the images are normal. Accuracy
alone can therefore hide missed emergencies. Macro-F1 balances precision
and recall for each class, then averages the five class scores equally."
]

#strong[Remember]

- Point to five photos, then the large normal segment.
- Imbalance explains our metric choice.
- Photos are dataset examples, not prediction results.

#strong[Possible questions / concepts]

- #strong[Precision versus recall?] Precision asks how often a predicted
  class is correct. Recall asks how many real cases of that class we
  find.
- #strong[How is macro-F1 calculated?] Compute F1 for each class, then
  average: (0.5846 + 0.5211 + 0.5541 + 0.8668 + 0.5612) / 5 ≈
  #strong[0.6175] for our validation predictions.
- #strong[Why not just accuracy?] Always predicting normal already gives
  #strong[68.29% validation accuracy], but macro-F1 is only
  #strong[0.1623]. The full-dataset normal share is a separate 68.2%
  figure.

= Slide 9 --- Separate learning, model choice and final testing
<slide-9-separate-learning-model-choice-and-final-testing>
#strong[Say · 0:30]

#quote(block: true)[
"The 4506 training images teach the model. We use 965 validation images
to choose settings and reserve 962 test images for the final comparison.
Duplicate groups stay together to reduce leakage. Our local run trained
and validated the baseline; it has not evaluated that held-out test."
]

#strong[Remember]

- Train learns; validation chooses; test checks afterwards.
- Held out = reserved from fitting and selection.
- No overlap does not prove complete event independence.

#strong[Possible questions / concepts]

- #strong[Is the test a different dataset?] No.~It is a reserved part of
  the same AIDER dataset.
- #strong[How were duplicates handled?] Exact hashes and perceptual
  hashes form groups kept in one subset. Checks found two exact pairs,
  567 near pairs and zero path/hash/group overlap across subsets.
- #strong[Has nobody evaluated these images before?] The supplied
  project contains older test results. Our new local run reserved the
  test; distinguish the two histories.

= Slide 10 --- Why a baseline first, then a CNN?
<slide-10-why-a-baseline-first-then-a-cnn>
#strong[Say · 0:30]

#quote(block: true)[
"The baseline gives us a measured reference and a training pipeline we
can trace. HSV and HOG stay fixed; the SVM learns from their
measurements. A CNN can instead learn visual patterns from pixels. We
will test whether that flexibility improves results using the same split
and metrics."
]

#strong[Remember]

- Baseline = reference, not an untrained model.
- Fixed measurements versus learned visual features.
- More complexity needs measured benefit.

#strong[Possible questions / concepts]

- #strong[What learns in the baseline?] The scaler learns feature
  statistics; the classifier learns relationships between features and
  labels. HSV/HOG rules remain fixed.
- #strong[Why might a CNN help?] Learned filters can capture useful
  patterns that the chosen descriptors miss; improvement is a
  hypothesis, not a guarantee.
- #strong[What exists already?] The local SVM is trained. CNN code and a
  supplied trained checkpoint exist; reproducing CNN training and
  comparing models are next.

= Slide 11 --- Colour: one pixel contributes to three bins
<slide-11-colour-one-pixel-contributes-to-three-bins>
#strong[Say · 0:30]

#quote(block: true)[
"HSV separates colour family, saturation and brightness. Pixel A has HSV
values 34, 196 and 255, so it contributes to bins two, six and seven.
Every pixel contributes once to each channel histogram. These bins
describe colour; they do not classify individual pixels as fire."
]

#strong[Remember]

- H = colour family; S = grey to vivid; V = dark to bright.
- Point to pixel A, swatches, then three bin numbers.
- Colour bin is not a disaster class.

#strong[Possible questions / concepts]

- #strong[HSV or HSL?] This code uses HSV; value and HSL lightness are
  different quantities.
- #strong[Why values up to 255?] Pillow encodes each HSV component as a
  byte here. Bin numbers start at zero.
- #strong[Why resize first?] The baseline uses a consistent 128 × 128
  input, giving fixed descriptor dimensions; resizing can alter scene
  proportions.

= Slide 12 --- Counting pixels produces 32 colour features
<slide-12-counting-pixels-produces-32-colour-features>
#strong[Say · 0:30]

#quote(block: true)[
"Now count all 16,384 pixels. Each bar is a bin count divided by that
total. Sixteen hue bins plus eight saturation and eight brightness bins
give 32 features. The orange outlines mark pixel A's bins. This
describes the colour mixture, but loses the positions of those colours."
]

#strong[Remember]

- Bar height = fraction of pixels.
- 16 + 8 + 8 = 32 features.
- Losing position motivates adding HOG.

#strong[Possible questions / concepts]

- #strong[Why does the vector sum to three?] H, S and V are three
  separately normalised histograms; each sums to one. These are not
  scene probabilities.
- #strong[Show one calculation?] Hue bin 2 contains 307 pixels:
  #strong[307 / 16,384 ≈ 0.01874]. Pixel A contributes one of those
  counts.
- #strong[Can different scenes have similar histograms?] Yes. Similar
  colours arranged differently can yield similar proportions.

= Slide 13 --- Edges: HOG summarises local directions
<slide-13-edges-hog-summarises-local-directions>
#strong[Say · 0:30]

#quote(block: true)[
"HOG measures local brightness changes in grayscale. Cells collect edge
directions, and overlapping blocks are normalised to reduce contrast
sensitivity. The drawing shows those edge patterns. Our settings produce
1764 HOG values. Together with 32 colour features, one image becomes a
vector of 1796 numbers."
]

#strong[Remember]

- Grayscale → edge directions → cells and blocks.
- Point to the highlighted block and HOG drawing.
- Fixed measurements; no learned CNN filters here.

#strong[Possible questions / concepts]

- #strong[Where does 1764 come from?] 128/16 = 8 cells per axis; 2 × 2
  blocks have 7 × 7 positions. #strong[7 × 7 × 4 × 9 = 1764].
- #strong[Why overlap and normalise?] Overlap retains neighbouring
  context; block normalisation reduces sensitivity to local contrast.
- #strong[Is the drawing fed to the model?] No.~The input is the
  numerical descriptor; the picture only visualises it.

= Slide 14 --- How the baseline is trained and selected
<slide-14-how-the-baseline-is-trained-and-selected>
#strong[Say · 0:35]

#quote(block: true)[
"We train five fresh candidate pipelines. Each scaler learns from the
training features, then its classifier learns from the scene labels. We
predict the validation images and compare macro-F1. The best fitted
pipeline is saved. The candidates are three logistic-regression settings
and two RBF-SVM settings."
]

#strong[Remember]

- Fit on train; predict on validation; compare macro-F1.
- Five separate fits; save the winner.
- Test images do not select the model.

#strong[Possible questions / concepts]

- #strong[What is logistic regression?] A linear classification
  algorithm despite its name. It provides another baseline candidate.
- #strong[What does C mean?] It controls regularisation in these
  classifiers; smaller C generally means stronger regularisation.
  Validation chooses among the configured values.
- #strong[Is the winner retrained on train + validation?] No.~This code
  retains the already fitted winning object. Balanced class weights give
  rare-class errors more relative weight during fitting.

= Slide 15 --- The fitted SVM classifies the whole image
<slide-15-the-fitted-svm-classifies-the-whole-image>
#strong[Say · 0:30]

#quote(block: true)[
"Follow this image through the saved model. Fixed HSV and HOG produce
1796 measurements. The stored scaler transforms them, and the fitted
support vector machine produces class scores. The largest score selects
fire. The displayed 0.671 is a model score, not an established
probability of being correct."
]

#strong[Remember]

- Image → features → stored scaler → SVM → class.
- Inference reuses what training learned.
- One whole-image prediction, not pixel votes.

#strong[Possible questions / concepts]

- #strong[What does the scaler do?] It subtracts each training-feature
  mean and divides by its training scale. No statistics are refitted on
  this image.
- #strong[What are support vectors and RBF?] Support vectors are
  selected training feature vectors used in the decision function. The
  RBF similarity kernel supports nonlinear class boundaries.
- #strong[Did we implement SVM from scratch?] No.~The project fits
  scikit-learn `SVC` through `SoftmaxSVC`. It selects the largest
  aggregated decision score and applies softmax for display; that is not
  probability calibration.

= Slide 16 --- Choose the baseline using validation macro-F1
<slide-16-choose-the-baseline-using-validation-macro-f1>
#strong[Say · 0:35]

#quote(block: true)[
"The chart compares three logistic-regression classifiers and two
RBF-SVMs. All use the same 4506 training and 965 validation images.
RBF-SVM with C equal to one wins: macro-F1 0.6175 and accuracy 76.68
percent. These validation results select the baseline; final test
evaluation comes later."
]

#strong[Remember]

- Point to the winning bar: RBF-SVM, C = 1.
- Same training and validation split for all five candidates.
- Macro-F1 selects; accuracy adds context.

#strong[Possible questions / concepts]

- #strong[Why include logistic regression?] It is a linear classifier
  despite its name. Its three regularisation settings provide
  classification baselines alongside the two RBF-SVM candidates.
- #strong[What does C control?] Regularisation: smaller C generally
  means stronger regularisation. Validation compares the configured
  settings; a larger value is not automatically better.
- #strong[Why not the SVM with C = 10?] Its validation macro-F1 was
  0.5777, below the winning C = 1 result of 0.6175.
- #strong[Where is the evidence?]
  `results_m1/metrics/baseline_val.json`\; the fitted model is
  `models_m1/model_baseline.joblib`. The saved winner was fitted on
  train, not refitted on train plus validation.
- #strong[How long did it take?] The recorded baseline pipeline took
  34.0 seconds, including features and five candidates. The complete
  process took 39.6 seconds; these describe this local run.

= Slide 17 --- Read the validation errors
<slide-17-read-the-validation-errors>
#strong[Say · 0:35]

#quote(block: true)[
"Rows are true classes and columns are predictions. This fire image was
classified as normal. Only 37 of 78 fires were correctly classified as
fire: 47.4 percent fire recall. Twenty were called normal. This shows
why accuracy alone is insufficient and why we need error analysis and
further comparison."
]

#strong[Remember]

- Read the fire row; point to 37 and 20.
- Correct fire label versus any emergency label are different targets.
- Errors motivate the next experiment.

#strong[Possible questions / concepts]

- #strong[Recall, precision and F1 for fire?] Recall = #strong[37/78 =
  47.4%]\; precision = #strong[37/64 = 57.8%]\; F1 = #strong[2 × 37 /
  (78 + 64) = 0.5211].
- #strong[Were all missed fire labels called normal?] No.~Of 41
  misclassified fires, twenty became normal and 21 became other
  emergency classes. Do not call all 41 missed alarms.
- #strong[Does this make the model useless?] It is a working reference
  that exposes limitations. It has not demonstrated readiness for
  autonomous incident alerts.

= Slide 18 --- Next model: CNN features and transfer learning
<slide-18-next-model-cnn-features-and-transfer-learning>
#strong[Say · 0:40]

#quote(block: true)[
"A CNN learns visual features from pixels. MobileNet starts with
ImageNet weights; we replace its output with five classes and fine-tune
all layers. Validation selects the best epoch. The code and trained
checkpoint exist. Next we will reproduce training and measure whether
this improves on the baseline."
]

#strong[Remember]

- ImageNet starting weights → five-class head → fine-tuning.
- Learned filters replace the fixed-descriptor route.
- Existing implementation; new local training/comparison still planned.

#strong[Possible questions / concepts]

- #strong[What are ImageNet weights?] Learned numerical parameters from
  a large labelled image dataset, not stored training pictures. They
  provide a starting point for transfer learning.
- #strong[What is a CNN / MobileNetV3-Small?] A convolutional neural
  network learns visual filters. MobileNetV3-Small is the compact
  architecture selected here.
- #strong[What updates during training?] All layers. Each batch produces
  predictions and loss; backpropagation computes gradients, and AdamW
  updates parameters. An epoch is one pass through the training data.

= Slide 19 --- Inside the CNN: actual feature maps
<slide-19-inside-the-cnn-actual-feature-maps>
#strong[Say · 0:30]

#quote(block: true)[
"These are real intermediate responses from the supplied CNN for the
validation fire image. Early maps retain more spatial detail; later maps
combine responses on a coarser grid. Pooling and the head produce five
scores. This illustrates learned features, but it does not establish
better classification performance."
]

#strong[Remember]

- RGB → early maps → late maps → scores.
- Four channels shown from each stage.
- Existing checkpoint, one recorded inference.

#strong[Possible questions / concepts]

- #strong[What are the dimensions?] Input: 3 × 224 × 224. Early: 16
  channels of 112 × 112. Late: 576 channels of 7 × 7; only channels 0--3
  are pictured.
- #strong[Are dark squares detected fire?] No.~They are activation
  values, separately colour-scaled per tile. They are not masks,
  attention maps or comparable probabilities across tiles.
- #strong[What does pooling do?] It averages spatial positions within
  each final channel; the head maps the resulting representation to five
  scores. This picture involved no weight update or test evaluation.

= Slide 20 --- M1 achieved: prepared data and a working baseline
<slide-20-m1-achieved-prepared-data-and-a-working-baseline>
#strong[Say · 0:25]

#quote(block: true)[
"For M1, we prepared 6433 images, created the split and trained five
candidates. The selected SVM is a working baseline with measured
validation results and inspected errors, including 47.4 percent fire
recall. This gives us a concrete first model and a clear next
experiment."
]

#strong[Remember]

- Prepared data: 6433 images → 4506 train / 965 validation / 962 test.
- Five trained candidates → selected RBF-SVM, C = 1.
- Measured results and errors: 37 of 78 fires correctly classified.

#strong[Possible questions / concepts]

- #strong[What demonstrates the first model works?] The saved fitted
  pipeline makes scene predictions; its recorded validation macro-F1 is
  0.6175 and accuracy is 76.68%.
- #strong[What does 47.4% fire recall mean?] Of 78 true fire images in
  validation, 37 received the correct fire label. The confusion matrix
  shows where the other predictions went.
- #strong[What remains after M1?] Reproduce the CNN's training, compare
  models and complete final held-out test evaluation. The CNN code and
  supplied checkpoint exist, but these next local experiments are not
  part of the completed baseline result.

= Slide 21 --- Semester plan and possible future extension
<slide-21-semester-plan-and-possible-future-extension>
#strong[Say · 0:25]

#quote(block: true)[
"Next we will reproduce CNN training, compare models and complete
evaluation. For future integration, onboard processing could reduce
image transmission when continuous streaming is unnecessary. Ground
processing could analyse an existing live feed without adding onboard
inference hardware. Either route needs a tested camera-to-alert
pipeline."
]

#strong[Remember]

- Next experiment: reproduce CNN training and compare with the baseline.
- Two future locations: onboard computer or ground computer receiving
  video.
- Compare connectivity needs with added payload, power and cooling.

#strong[Possible questions / concepts]

- #strong[What changes between the two options?] Onboard inference uses
  local camera frames; ground inference uses frames received over a
  link. The classifier's image-to-label task is the same.
- #strong[Does onboard inference always save bandwidth?] No.~It could
  send selected alerts and previews when a continuous stream is
  unnecessary. If the operator still needs the full live video, that
  stream's bandwidth remains.
- #strong[What does ground processing gain and require?] It can reuse an
  accessible live feed without adding inference hardware to the drone,
  but depends on video connectivity, frame quality and transmission
  delay.
- #strong[What must be tested onboard?] Payload, power supply, cooling,
  sustained inference speed and image quality. Our model has no
  demonstrated Raspberry Pi performance yet.
- #strong[Is hardware required now?] The guide lists hardware as an
  extension/bonus. The semester work remains classifier comparison,
  final evaluation and a working demonstration.
- #strong[How will the models be compared?] Use the same split,
  validation metric and class-level error analysis to select settings,
  then evaluate the selected models on the same reserved test subset.

= Optional rehearsal route --- 10 minutes 45 seconds
<optional-rehearsal-route-10-minutes-45-seconds>
Read the #strong[quoted Say text] as the spoken core. Use
#emph[Remember] to point at the slide; keep #emph[Possible questions /
concepts] for preparation and answers. Do not read those answers during
the timed talk. Budgets include pointing and transitions; they are
targets, not a measured rehearsal.

#figure(
  align(center)[#table(
    columns: 3,
    align: (auto,right,right,),
    table.header([Slide], [Budget], [Finish at],),
    table.hline(),
    [1. Bigger application context], [0:30], [0:30],
    [2. Our recognition contribution], [0:25], [0:55],
    [3. PEAS], [0:25], [1:20],
    [4. Worked macro-F1 example], [0:45], [2:05],
    [5. Approach overview], [0:30], [2:35],
    [6. Code pipeline], [0:30], [3:05],
    [7. Data origin], [0:25], [3:30],
    [8. Classes and macro-F1], [0:30], [4:00],
    [9. Subset roles], [0:30], [4:30],
    [10. Why baseline, then CNN], [0:30], [5:00],
    [11. HSV pixel example], [0:30], [5:30],
    [12. HSV histograms], [0:30], [6:00],
    [13. HOG example], [0:30], [6:30],
    [14. Baseline training], [0:35], [7:05],
    [15. Fitted SVM prediction], [0:30], [7:35],
    [16. Validation comparison chart], [0:35], [8:10],
    [17. Validation errors], [0:35], [8:45],
    [18. CNN training plan], [0:40], [9:25],
    [19. Actual CNN feature maps], [0:30], [9:55],
    [20. M1 achievements], [0:25], [10:20],
    [21. Plan], [0:25], [10:45],
  )]
  , kind: table
  )

The new worked example adds 45 seconds to the previous route. For a
strict ten-minute slot, recover that time during rehearsal by shortening
repeated definitions and figure descriptions.

#strong[If running late:] use one sentence each on slides 12 and 19,
point to the figures, then move on. Preserve the validation result,
missed-fire example, M1 achievements and closing plan.

= Assessment and reference material
<assessment-and-reference-material>
#link("M1_PRESENTATION_REVIEW_EN.pdf")[Overall assessment of the slides and presenter preparation]
checks M1 coverage, pacing and what still needs rehearsal. It does not
grade delivery that has not been observed.

Course reference: `Proiect-1.pdf`, pp.~9 and 13 (M1 timing and
criteria), p.~14 (AI attribution). Further explanations:
#link("AIDER_LEARNING_GUIDE_EN.pdf")[learning guide],
#link("GLOSSARY_EN.pdf")[glossary],
#link("EXECUTION_STATUS_EN.pdf")[execution status],
#link("LOCAL_RUN_WALKTHROUGH_EN.pdf")[local run walkthrough].

Primary references:
#link("https://zenodo.org/records/3888300")[AIDER publisher],
#link("https://pillow.readthedocs.io/en/stable/handbook/concepts.html#modes")[Pillow modes],
#link("https://scikit-image.org/docs/stable/auto_examples/features_detection/plot_hog.html")[HOG],
#link("https://scikit-learn.org/stable/modules/generated/sklearn.svm.SVC.html")[SVC],
#link("https://docs.pytorch.org/tutorials/beginner/transfer_learning_tutorial.html")[transfer learning],
#link("https://docs.pytorch.org/tutorials/intermediate/realtime_rpi.html")[Raspberry Pi inference example],
#link("https://docs.px4.io/main/en/companion_computer/")[PX4 companion computers],
#link("https://docs.px4.io/main/en/companion_computer/video_streaming")[PX4 video streaming],
#link("https://docs.qgroundcontrol.com/master/en/qgc-user-guide/settings_view/video.html")[QGroundControl video and recording].

The two future processing options and their tradeoffs are proposed
designs, informed by those architecture/video references; they are not
measured deployments of our classifier.

Code/evidence: `main.py`, `functions/pipeline.py`, `features.py`,
`baseline.py`, `cnn.py`, `app/app.py`\;
`results_m1/metrics/baseline_val.json`\;
`visual_assets/pixel_evidence.json` and `cnn_activation_evidence.json`.
Earlier study documents retain the detailed calculations and full
function flows.
