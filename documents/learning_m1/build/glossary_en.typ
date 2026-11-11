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


= Glossary
<glossary>
Click a term in the main guide to jump here inside the combined PDF. In
Obsidian, this file is also available separately. Each entry gives a
short definition, its code location and a route back to a relevant
explanation or diagram.

== Configuration / config
<g-config>
A collection of settings read by code: paths, model choices, dimensions,
fractions and numeric hyperparameters. `configs/config.yaml` is the
default; `--config` selects another file. `utils.load_config()` reads it
into `cfg`, a nested Python dictionary. Config contains
recipes/settings, not trained weights. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#main-flow")[main flow] and
#link("AIDER_LEARNING_GUIDE_EN.pdf#d13")[configuration diagram].

== YAML
<g-yaml>
The readable text format of the configuration file. Indentation
describes nested settings: `baseline: image_size: 128` becomes
`cfg["baseline"]["image_size"]` in Python. Read by `yaml.safe_load()` in
`utils.py`.

== argparse / ArgumentParser
<g-argparse>
Python's command-line argument library. `ap` is the parser object;
`args` is the parsed collection of values. `parse_args(None)` reads the
terminal arguments. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#main-flow")[main flow].

== Seed / pseudo-random generator
<g-seed>
A seed initialises a repeatable sequence of pseudo-random choices.
`set_seed(42)` seeds Python, NumPy and PyTorch generators, helping
repeat splitting, shuffling, new-layer initialisation and augmentation.
It does not guarantee equal results across every device/library version
or improve accuracy by itself. `PYTHONHASHSEED` set inside a running
process does not reset that process's existing hash randomisation. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#config-seed")[configuration and seed].

== AIDER
<g-aider>
Aerial Image Dataset for Emergency Response applications: images
labelled with four emergency categories and a normal category. This
project's saved manifest has 6433 rows. It is the target dataset used to
train/validate/test these classifiers. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#data")[data].

== Label / target / class ID
<g-label>
The reference category, taken from an image's folder. `classes` stores
names alphabetically; `classes.index(label)` converts them to IDs 0--4,
with `fire=1` and `normal=3`. Labels teach/evaluate the model; they are
not additional image pixels. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#representation")[data representation].

== Feature / descriptor / feature vector
<g-feature>
A numerical description of an image used by a classifier. The baseline
concatenates fixed colour and edge descriptors into a 1796-number
vector; a CNN learns internal features. `features.extract_features()`
creates the fixed vector. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#image-numbers")[image to numbers].

== HSV / histogram / bin
<g-hsv>
HSV represents hue (colour family), saturation (grey to vivid) and value
(dark to bright). It differs from HSL lightness. A histogram counts
values falling in fixed intervals called bins; dividing by the total
turns counts into proportions. This code uses three separate histograms
with 16, 8 and 8 bins, giving 32 values. These bins describe colours,
not disaster classes. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#hsv")[HSV explanation],
#link("AIDER_LEARNING_GUIDE_EN.pdf#v-hsv")[swatches] and
#link("AIDER_LEARNING_GUIDE_EN.pdf#v-pixel")[actual pixel bins].

== Gradient / HOG / cell / block
<g-hog>
A gradient measures local brightness change. HOG summarises gradient
directions in small spatial cells, then normalises groups of
neighbouring cells called blocks. This code uses 16×16-pixel cells and
overlapping 2×2-cell blocks. The 1764 HOG values summarise edges, not
detected object identities. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#hog")[HOG choices and formula] and
#link("AIDER_LEARNING_GUIDE_EN.pdf#d09")[diagram].

== L2-Hys
<g-l2hys>
HOG's block normalisation: scale a block descriptor by its L2 magnitude,
clip unusually large components, then normalise again. This reduces
sensitivity to local contrast, while retaining the distribution of edge
directions. It is not the later StandardScaler. Used by
`hog(..., block_norm="L2-Hys")`.

== Scaler / StandardScaler / fitted scaler
<g-scaler>
`sklearn.preprocessing.StandardScaler` learns a mean and standard
deviation for each training-feature column. After fitting, it transforms
values using `(x-mean_train)/std_train`. "Fitted" means these statistics
have been learned and stored. The scaler transforms validation/new
images without relearning their statistics. A #strong[scalar], with an
"a", is just a single number; it is a different word. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#scaler")[worked example].

== SVM / SVC / RBF
<g-svm>
Support Vector Machine is a supervised algorithm that learns decision
boundaries from labelled numerical examples. Support Vector
Classification (`SVC`) is scikit-learn's implementation for categories.
The RBF kernel measures nonlinear similarity between feature vectors,
allowing curved class boundaries. This project subclasses `SVC` as
`SoftmaxSVC`\; the library still performs fitting. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#svm")[SVM explanation] and
#link("AIDER_LEARNING_GUIDE_EN.pdf#d22")[SVM diagram].

== Support vector
<g-support-vector>
A training example that contributes to defining an SVM's decision
boundary. The fitted SVM keeps numerical support vectors and learned
coefficients, not the original JPEG files. This is part of why model
file size can depend on the training data.

== C / regularisation
<g-c>
`C` controls how strongly training errors are penalised relative to
regularisation in these sklearn classifiers. A larger C means weaker
regularisation; it does not necessarily improve validation performance.
The five baseline candidates use different algorithm/C combinations. C
is a setting, not an accuracy or probability. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#selection")[candidate selection].

== Logistic regression
<g-logreg>
A supervised #strong[classification] model despite its name. It learns
class scores from weighted sums of input features; the multiclass model
uses them to distinguish categories. Unlike this RBF-SVM, its decision
boundaries in the scaled descriptor space are linear. In
`make_classifier()`, `LogisticRegression(...)` is a competing baseline
algorithm, not a metric. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#selection")[the five-row results table].

== Pipeline / fitted model object
<g-pipeline>
A sklearn `Pipeline` combines preprocessing and classifier in order.
Here `fit(Xtr,ytr)` learns the scaler and classifier; `predict(Xva)`
transforms with the stored scaler, then predicts. The chosen `pipe`
object retains the learned state, so saving it saves an operational
classifier rather than merely a score. Distinguish this object from the
`functions/pipeline.py` module that orchestrates the entire project.

== One-vs-one / one-vs-rest / decision\_function
<g-ovo>
One-vs-one trains pairwise class comparisons: five classes give 5×4/2 =
ten comparisons. SVC does this internally. Its default
`decision_function_shape="ovr"` aggregates evidence into one score per
class, shaped like a one-vs-rest output. It does not mean this SVC was
trained as five independent one-vs-rest classifiers. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#scores")[multiclass scoring].

== argmax
<g-argmax>
The position of the largest value. For scores `[0.2,0.7,0.1]`, argmax is
index 1. The project maps that index to the ordered class name.
`SoftmaxSVC.predict()` explicitly uses argmax of the five decision
scores.

== Softmax
<g-softmax>
The transformation `exp(score_i) / sum(exp(scores))` produces positive
values summing to 1 and preserves the order of the scores. The
implementation subtracts the row maximum before exponentiation for
numerical stability. This SVM wrapper uses softmax for display; a CNN
uses softmax on logits at inference. Neither fact by itself establishes
probability calibration. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#scores")[scores].

== Calibration / Platt calibration
<g-calibration>
Calibration concerns whether stated probabilities agree with observed
frequencies across many examples. Platt-style calibration fits a mapping
from decision scores using labelled calibration data; multiclass
handling can add combination steps. This `SoftmaxSVC` has no fitted
calibrator: it only exponentiates scores. A high-confidence mistake
shows that confidence can fail, but alone does not prove poor
calibration. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#scores")[score interpretation].

== Precision / recall / F1
<g-f1>
Precision asks how often predictions of a class are correct; recall asks
how much of that true class was recovered. With true positives TP, false
positives FP and false negatives FN: precision = TP/(TP+FP), recall =
TP/(TP+FN), F1 = 2TP/(2TP+FP+FN). The guide works through the `fire`
class. See #link("AIDER_LEARNING_GUIDE_EN.pdf#metrics")[metrics].

== Macro-F1 / validation macro-F1
<g-macro-f1>
Calculate F1 separately for each class and average those F1 values with
equal class weights. "Validation" tells you #strong[which subset] was
scored. A validation macro-F1 of 0.5274 means the mean class F1 on the
validation images was 0.5274; it does not mean 52.74% of images were
correct. `select_and_train()` uses it to compare candidates. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#d24")[worked diagram].

== Accuracy / confusion matrix / support
<g-accuracy>
Accuracy is all correct predictions divided by all evaluated images. A
confusion matrix counts true class versus predicted class; rows are true
labels here. Class support is the number of actual examples in that
class, the row sum. Accuracy can hide poor rare-class performance.

== Class weights / balanced
<g-class-weight>
Loss/penalty weights increase the relative contribution of errors on
rare classes. Both baseline candidates use sklearn's
`class_weight="balanced"`\; the CNN uses inverse-frequency weights in
cross-entropy. These weights differ from the neural network's learned
connection weights. They do not add images or guarantee equal class
recall.

== ImageNet
<g-imagenet>
A large labelled image dataset used to pretrain general-purpose image
classifiers. The `IMAGENET1K_V1` weights used here come from training
for 1000 categories. ImageNet is the earlier training dataset,
#strong[not] the MobileNet architecture, AIDER data or a package
containing AIDER labels. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#transfer")[transfer learning].

== Weights / pretrained weights / parameters
<g-weights>
Learned numerical parameters controlling a model's calculations.
"ImageNet weights" means parameter values obtained from training on
ImageNet, not weights assigned to individual image files. `torchvision`
loads those starting values; AIDER training can then change them. The
new five-output head starts randomly. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#d05")[transfer diagram].

== CNN
<g-cnn>
A convolutional neural network learns reusable local filters and
combines their activation maps through layers. A filter is applied at
many image positions with the same learned parameters. Here it receives
image tensors and produces five class scores; it does not receive the
1796 HSV/HOG descriptor.

== Feature map / activation / channel
<g-activation>
A feature map records an intermediate filter response across image
positions. A channel is one such response plane. Activations are
intermediate numerical outputs, not automatically object masks or
probabilities. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#v-cnn")[actual early and late MobileNet responses]\;
each displayed tile has its own colour scale.

== Gradio / local browser interface
<g-gradio>
Gradio is a Python UI library. This app starts a local web server,
receives an uploaded PIL image in a callback, calls the loaded
classifier and updates browser components with scores and text. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#gradio-visual")[the exact callback route].
The interface does not provide a live drone stream or remote alarm
service.

== PEAS
<g-peas>
Performance, Environment, Actuators and Sensors describe an agent's
task. Here: judge balanced class performance and emergency recall;
encounter varied aerial scenes; display predictions; receive an uploaded
RGB image. "Actuator" is the software's output action, not a physical
device in this prototype.

== MobileNetV3-Small / architecture / backbone / head
<g-mobilenet>
MobileNetV3-Small is a compact CNN architecture provided by
`torchvision.models`. Architecture means the arrangement of
operations/layers; weights are their learned numbers. The backbone
produces visual representations; the head turns them into class scores.
`cnn.build_model()` replaces MobileNet's final classifier layer with
`Linear(1024,5)`. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#cnn-route")[CNN route].

== Transfer learning / fine-tuning
<g-transfer>
Reuse parameters learned on an earlier task, then adapt to the target
task. This project loads ImageNet weights, replaces the last layer and
trains #strong[all] layers on AIDER. Fine-tuning means updating the
reused weights too; freezing the backbone would be a different strategy.
See #link("AIDER_LEARNING_GUIDE_EN.pdf#transfer")[transfer section].

== Tensor / preprocessing / normalisation
<g-tensor>
A tensor is a numerical array. One CNN image is float32 `[3,224,224]`\;
a batch is `[B,3,224,224]`. Preprocessing changes pixels into the format
expected by the model. `ToTensor` converts/scales RGB bytes; `Normalize`
applies fixed ImageNet per-channel means/stds. These statistics are not
fitted on AIDER here and differ from StandardScaler on HOG/HSV features.
See #link("AIDER_LEARNING_GUIDE_EN.pdf#cnn-route")[CNN input].

== Batch / epoch / learning rate
<g-batch>
A batch is a group of images processed together for a training update.
An epoch is one pass through the training set in batches. The learning
rate sets the scale of optimiser updates. Their configured values here
are batch 32, at most 15 epochs and initial learning rate 0.0005.

== Logits / loss / gradient / backpropagation
<g-loss>
Logits are unnormalised class scores from a neural network. Loss
measures mismatch with the true labels. A gradient gives how loss
changes with each parameter. `loss.backward()` computes gradients;
`opt.step()` changes parameters using them. CrossEntropyLoss takes
logits directly, so training should not apply softmax before it. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#training")[training loop].

== Checkpoint / state\_dict / early stopping
<g-checkpoint>
A checkpoint stores learned tensors plus metadata needed to rebuild a
model. `state_dict` maps named parameters/buffers to tensors. Early
stopping limits training when validation no longer improves; this code
restores the best validation state before saving. It does not simply
assume the last epoch is best.

== Train / validation / test / leakage
<g-split>
Train learns parameters; validation guides choices; test evaluates
already chosen models. Leakage means evaluation information improperly
influences learning/selection, such as duplicate images crossing subsets
or fitting preprocessing on all images. This split groups duplicates but
cannot guarantee independent events. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#preparation")[preparation].

== SHA-256 / pHash / cluster / stratification
<g-duplicates>
SHA-256 identifies byte-identical files; pHash describes visual
similarity. Similarity edges are joined into clusters using union-find;
whole clusters stay in one subset. Stratification tries to maintain
class proportions. This grouped greedy method approximates target
fractions; it does not guarantee exact percentages.

== Inference / robustness
<g-inference>
Inference uses a saved fitted model to predict without learning.
Robustness tests apply fixed image changes and repeat inference; they do
not automatically retrain. The Gradio app calls `Predictor`, while
`step_robustness()` evaluates blur/brightness/JPEG variants. See
#link("AIDER_LEARNING_GUIDE_EN.pdf#inference")[inference] and
#link("AIDER_LEARNING_GUIDE_EN.pdf#d20")[robustness step].

== Primary references
<glossary-sources>
Project-specific facts are checked against local code and saved JSON/CSV
files. General library behaviour can be checked in
#link("https://scikit-learn.org/stable/modules/generated/sklearn.svm.SVC.html")[scikit-learn SVC],
#link("https://scikit-learn.org/stable/modules/svm.html")[SVM multiclass details],
#link("https://scikit-learn.org/stable/modules/generated/sklearn.metrics.f1_score.html")[F1 score],
#link("https://scikit-learn.org/stable/modules/generated/sklearn.preprocessing.StandardScaler.html")[StandardScaler],
#link("https://docs.pytorch.org/vision/stable/models/generated/torchvision.models.mobilenet_v3_small.html")[torchvision MobileNetV3-Small]
and
#link("https://docs.pytorch.org/tutorials/beginner/transfer_learning_tutorial.html")[PyTorch transfer learning].
Definitions are short study aids; code-linked explanations and examples
are original to this guide.
