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

#show: doc => conf(
  title: [Milestone 1 --- English speaker notes],
  subtitle: [10 slides • 10-minute rehearsal budget],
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


= How to use these notes
<how-to-use-these-notes>
The slides and spoken text are in English. The detailed learning guide
is in Romanian. Numbers refer to the #strong[supplied reference run],
not to a local run completed by you. Keep that distinction when
rehearsing. After reproducing the baseline, replace figures and
provenance labels together. Never change only the label to imply
reproduction.

The time budget includes pointing to figures, pauses and handovers. The
text is a rehearsal scaffold; explain in your own words. Speaker
allocation is suggested: Răzvan 1--5; Dragoș 6--9; both 10. Adjust to
actual contributions and speaking confidence.

#figure(
  align(center)[#table(
    columns: 4,
    align: (auto,right,right,auto,),
    table.header([Slide], [Time], [Cumulative], [M1 requirement],),
    table.hline(),
    [1. Title and scope], [0:25], [0:25], [Identify the project],
    [2. Problem and user], [0:55], [1:20], [Problem well described],
    [3. Pipeline], [0:50], [2:10], [Understand the solution],
    [4. AIDER data], [1:10], [3:20], [Data prepared],
    [5. Duplicate-aware split], [1:00], [4:20], [Correct preparation],
    [6. Baseline], [1:25], [5:45], [First model],
    [7. Validation selection], [1:15], [7:00], [First model evidence],
    [8. Errors and metrics], [1:10], [8:10], [Interpret first results],
    [9. Improved-model plan], [1:05], [9:15], [Realistic next step],
    [10. Plan and limits], [0:45], [10:00], [Realistic plan and
    provenance],
  )]
  , kind: table
  )

= Slide 1 --- Classifying emergencies from aerial images
<slide-1-classifying-emergencies-from-aerial-images>
"Our project classifies aerial images into five scene categories. The
aim is to support a human reviewing a large image collection. Today we
will explain the problem, the data preparation, our starting baseline
and the next steps. The figures shown come from the supplied reference
run; our local reproduction is still pending."

#strong[Point to:] the input/output statement, then the M1 scope. Keep
this opening short.

= Slide 2 --- The task: support aerial image review
<slide-2-the-task-support-aerial-image-review>
"An aerial image may show a collapsed building, fire, flooding, a
traffic incident, or a normal scene. The model assigns one label to the
whole image. It does not locate individual damaged buildings or outline
flooded pixels. A human operator can use the prediction to prioritise
review, but the operator remains responsible for interpretation.

The motivation is that reviewing large collections manually takes time.
Our baseline uses fixed visual descriptors and a classifier. We then
plan to compare it with a convolutional network using transfer learning.
The primary performance measure is macro-F1, with recall also important
for missed emergencies. In PEAS terms, the sensor is the uploaded image
and the action is displaying a prediction."

#strong[If asked about existing work:] AIDER and EmergencyNet establish
a closely related research setting. This project uses its own
baseline/MobileNet pipeline; it does not implement EmergencyNet.

= Slide 3 --- A pipeline with clear responsibilities
<slide-3-a-pipeline-with-clear-responsibilities>
"The project is organised as separate stages. First, we inspect the
images and build a manifest. Next, we create the training, validation
and test subsets. The baseline stage reads this split, computes image
features, fits candidate classifiers and saves the selected one.

The main script selects the command. The pipeline module coordinates the
work, while specialised modules handle features, models and metrics.
Files connect the stages: a manifest becomes a split CSV, and the split
leads to a trained model and validation metrics. The later stages add
the CNN, final evaluation and local demo."

#strong[Code to open if needed:] `main.py: main` →
`pipeline.py: step_baseline`. Do not navigate all files during the timed
talk.

= Slide 4 --- The data: AIDER is strongly imbalanced
<slide-4-the-data-aider-is-strongly-imbalanced>
"The saved manifest describes 6433 RGB images. There are roughly five
hundred images for each emergency category, but 4390 normal images.
Normal scenes therefore account for about 68 percent of the dataset.

This imbalance matters: a model can achieve apparently reasonable
accuracy by predicting normal too often, while missing emergencies. We
therefore report performance per class and use macro-F1 to give every
class equal importance.

The reference integrity checks found no unreadable files. The original
images vary in size, and the full dataset must be downloaded separately.
A further limitation is that we have no event or flight identifiers, so
we cannot guarantee that the evaluation contains completely independent
events."

#strong[Point to:] the normal bar, rather than reading all five counts
aloud.

= Slide 5 --- Keep duplicate images in the same subset
<slide-5-keep-duplicate-images-in-the-same-subset>
"The split contains 4506 training images, 965 validation images and 962
test images. Training learns the parameters. Validation chooses the
model and its settings. Test is reserved for the final comparison after
these choices.

Before splitting, SHA-256 detects exact copies and perceptual hashing
identifies visually similar images. The supplied checks contain two
exact duplicate pairs and 567 near-duplicate pairs. We keep each
connected cluster in one subset, so a copy cannot appear in both
training and validation or test.

The saved checks show zero overlap by path, exact hash and cluster.
However, different photographs of the same event can still cross
subsets. Duplicate grouping reduces one kind of leakage; it does not
establish event-level independence."

= Slide 6 --- The first model: HSV + HOG + RBF-SVM
<slide-6-the-first-model-hsv-hog-rbf-svm>
"For the baseline, every image is resized to 128 by 128 pixels and
converted into a feature vector. The HSV histograms describe colour
proportions: hue, saturation and brightness. They contribute 32 values.

HOG describes local edge directions. The image is divided into cells,
and neighbouring cells form overlapping blocks. With our settings, seven
by seven block positions, four cells per block and nine orientation bins
give 1764 values. Together, HSV and HOG produce a vector of 1796
numbers.

These descriptors are fixed calculations. The SVM then learns which
regions of this feature space correspond to the classes. A
StandardScaler is fitted on training features only. Balanced class
weights increase the cost of mistakes on rare classes. We compare
RBF-SVM and logistic-regression candidates using validation macro-F1."

#strong[Explain, do not recite:] 32 colour values + 1764 edge values.
The formula is available if asked.

= Slide 7 --- Choose the baseline using validation macro-F1
<slide-7-choose-the-baseline-using-validation-macro-f1>
"The supplied run compared five candidates. The best validation macro-F1
was 0.6175, obtained by the RBF-SVM with C equal to one. Its validation
accuracy was 76.68 percent.

Each candidate was fitted on training data and then scored on
validation. The validation set selects the candidate; it is not used to
fit the scaler or the classifier. The test set plays no role in this
selection.

Increasing C from one to ten did not improve this validation score,
which illustrates why a more flexible setting is not automatically
better. Our immediate task is to reproduce this stage locally and verify
the resulting files before reporting the numbers as our own
measurements."

#strong[Provenance reminder:] this slide is evidence of the supplied
pipeline's recorded run, not proof that your local environment already
runs it.

= Slide 8 --- Read errors, not just a single score
<slide-8-read-errors-not-just-a-single-score>
"Rows show true classes and columns show predictions. The diagonal gives
correct classifications. Look at the fire row: 37 out of 78 fires were
found, but 20 were predicted normal. Fire recall is therefore
approximately 47 percent.

This explains why overall accuracy is not enough. On validation, always
predicting normal would already give about 68 percent accuracy, but only
0.1623 macro-F1. Macro-F1 averages the F1 scores of all five classes
equally.

The baseline improves on that trivial reference, but it still misses
many emergencies. Understanding these errors motivates a model that can
learn richer visual features. We will also inspect examples rather than
infer all causes from the confusion matrix alone."

= Slide 9 --- Next model: transfer learning with MobileNetV3
<slide-9-next-model-transfer-learning-with-mobilenetv3>
"The next model is MobileNetV3-Small. Instead of learning every visual
representation from scratch, we start with weights trained on ImageNet.
We replace the original final layer for one thousand categories with a
new layer for our five classes.

The new output layer starts randomly, while the earlier layers start
from pretrained weights. In this code all layers are fine-tuned on
AIDER. We select the best epoch using validation macro-F1.

We plan to compare a small number of variants on validation, then
evaluate the selected baseline and CNN on the same held-out test set. A
local interface will display the image, predicted class and scores.
Integration and robustness testing belong to the later project stages."

= Slide 10 --- A realistic plan and clear limits
<slide-10-a-realistic-plan-and-clear-limits>
"The immediate priority is to reproduce the prepared-data checks and
baseline, verify the validation results and explain the code
confidently. Next come CNN comparisons, integration and testing on new
images, followed by the final report and demonstration.

We must keep the limitations visible: event independence is not
guaranteed, score calibration has not been evaluated, and the prototype
is not operationally validated. The supplied documents attribute the
initial reference implementation and experiments to an AI tool. This
presentation was also AI-assisted; our submission must state what we
verified and completed ourselves."

= Questions to rehearse
<questions-to-rehearse>
#figure(
  align(center)[#table(
    columns: (50%, 50%),
    align: (auto,auto,),
    table.header([Question], [Short answer],),
    table.hline(),
    [What are the 1796 numbers?], [32 normalised colour-histogram values
    plus 1764 HOG descriptor values.],
    [Where does the baseline learn?], [`Pipeline.fit(Xtr,ytr)` fits
    train-only scaling statistics and the classifier. HSV/HOG themselves
    are fixed.],
    [Why three subsets?], [Training learns; validation chooses; test
    estimates performance after the choices.],
    [What is RBF?], [A kernel measuring nonlinear similarity between
    feature vectors; it supports nonlinear decision boundaries.],
    [What does C do?], [Controls the penalty on training errors relative
    to regularisation. Larger is not necessarily better.],
    [What is transferred?], [Learned weights from ImageNet; the last
    classifier is replaced and all layers are fine-tuned here.],
    [What is a tensor?], [A numerical array; one CNN image is
    `[3,224,224]`, a batch is `[B,3,224,224]`.],
    [Is 0.95 a 95% guarantee?], [No.~The displayed normalised score has
    not been validated as a calibrated probability.],
    [Why not show final CNN test scores?], [M1 focuses on the first
    model and plan. The supplied archive already has test results, but
    these are not new local evidence.],
    [Have you run it yourselves?], [State the actual status. This
    package was prepared without training or a new test evaluation.],
  )]
  , kind: table
  )

= M1 requirement mapping and sources
<m1-requirement-mapping-and-sources>
`Proiect-1.pdf` p.~9 defines the 10-minute M1 presentation; p.~13
assigns 15 points to a well-described problem, prepared data, a working
first model and a realistic plan. A later M2 demonstration and the final
12--15 minute defence are separate milestones. The original guide uses
MATLAB tools; the supplied Python implementation's acceptance remains to
be confirmed if it has not already been agreed.

- Slides 2--3: problem, scope, PEAS and approach.
- Slides 4--5: prepared data, imbalance and split integrity.
- Slides 6--8: baseline method, selection and errors.
- Slides 9--10: realistic next steps, limitations and provenance.

Primary technical references for study:

- #link("https://zenodo.org/records/3888300")[AIDER / Zenodo].
- #link("https://docs.pytorch.org/tutorials/beginner/transfer_learning_tutorial.html")[PyTorch transfer-learning tutorial].
- #link("https://scikit-image.org/docs/stable/auto_examples/features_detection/plot_hog.html")[scikit-image HOG explanation].
- #link("https://scikit-learn.org/stable/modules/generated/sklearn.svm.SVC.html")[scikit-learn SVC documentation].

Recorded experiment evidence is local: `baseline_val.json`,
`data_summary.json`, `split_table.csv`, `split_report.json`,
`RUN_EVIDENCE.md`. The runnable-study commands are in
`03_RUN_AND_OBSERVE_RO.md`.
