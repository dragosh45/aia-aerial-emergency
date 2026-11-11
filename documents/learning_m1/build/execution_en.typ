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
  title: [What was trained, loaded and evaluated?],
  subtitle: [AIDER local execution --- baseline, CNN and held-out test
explained],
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


= Yes: a model was trained locally
<yes-a-model-was-trained-locally>
We trained the #strong[baseline] on real AIDER images. We also used an
#strong[already trained CNN] for an illustration. These are two
different model routes, not two names for the same model.

#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([Model / activity], [What happened in this local
      session?], [What was learned or reused?],),
    table.hline(),
    [Baseline scaler + classifier], [Five fresh pipelines were fitted on
    4,506 training images.], [New train-column means/stds and new
    classifier parameters. HSV/HOG calculations stayed fixed.],
    [Baseline selection], [Each candidate predicted 965 validation
    images; macro-F1 selected RBF-SVM C=1.], [We kept the fitted winner.
    The validation images selected it but did not fit its parameters.],
    [Baseline later predictions], [We loaded our saved local winner for
    worked validation examples.], [Its learned parameters were reused
    without updates.],
    [Supplied CNN], [We loaded an existing MobileNetV3-Small checkpoint
    and ran one validation image through it for feature-map
    illustrations.], [Existing AIDER-fitted neural weights were reused.
    We did not repeat AIDER CNN training.],
    [Synthetic CNN smoke test], [A tiny one-epoch test trained on
    artificial images.], [This checks the code path; it is not an AIDER
    CNN experiment.],
    [Local final AIDER test evaluation], [Not run.], [No new local test
    scores were generated.],
  )]
  , kind: table
  )

#strong[So the answer is both:] we trained a baseline, and we loaded an
already trained CNN. The presentation's new numerical results belong to
baseline training and validation.

= What was already trained in the supplied CNN?
<what-was-already-trained-in-the-supplied-cnn>
There are three distinct stages:

+ #strong[ImageNet pretraining:] an earlier model learned generic visual
  weights on a different large image dataset.
+ #strong[AIDER fine-tuning:] the supplied project replaced the final
  1000-category layer with five outputs and trained all layers on AIDER.
  Its saved checkpoint arrived with the project. We have not reproduced
  that training locally.
+ #strong[Our inference illustration:] load that checkpoint, preprocess
  one AIDER validation image and run a forward pass. This produces
  predictions and intermediate feature maps without changing weights.

Loading a checkpoint does not mean it is being trained again. Training
updates parameters using labels and loss; inference applies stored
parameters to an image.

= What is the AIDER held-out test?
<what-is-the-aider-held-out-test>
AIDER is the #strong[Aerial Image Dataset for Emergency Response
Applications], published by Christos Kyrkou through Zenodo. Its five
scene labels cover collapsed buildings, fire, flooding, normal scenes
and traffic incidents. The original collection used online aerial
imagery from image sources, video and news material.
#link("https://zenodo.org/records/3888300")[AIDER publisher].

Our code divided the downloaded AIDER images into three groups.
#strong[The held-out test is part of AIDER, not another dataset.]

#figure(image("../story_assets/05_split_roles.svg", alt: "Training learns parameters, validation chooses the model, and test is set aside for the final comparison."),
  caption: [
    Training learns parameters, validation chooses the model, and test
    is set aside for the final comparison.
  ]
)

A helpful analogy: training is studying examples; validation is practice
that helps choose your approach; the held-out test is the final exam
after those choices. A score used to keep changing the model becomes
part of development instead of an untouched final assessment.

The 962 test images were assigned their role by our saved `split.csv`\;
they do not come from a separate official AIDER test download. Duplicate
clusters were grouped before assigning subsets. That limits copy
leakage, but does not guarantee all photographs of the same event stay
together because event IDs are unavailable.

= Earlier reference results and this local run
<earlier-reference-results-and-this-local-run>
The supplied project already contains older test metrics in `results/`.
Those came with the project. Our current local outputs are in
`results_m1/`\; its fitted baseline is in `models_m1/`. We did not
execute a new final AIDER test evaluation in that local run. "Held out
locally" must not be read as "nobody has ever evaluated these images."

The baseline results shown in the presentation are #strong[validation]
accuracy 76.68% and macro-F1 0.6175. The CNN feature-map picture is an
#strong[inference illustration] from the supplied checkpoint, not a new
training run or performance estimate.

= Where to verify this
<where-to-verify-this>
- `results_m1/run_commands.json`: the actual download, tests, check,
  split and baseline invocations.
- `results_m1/metrics/baseline_val.json`: candidate scores and selected
  model.
- `models_m1/model_baseline.joblib`: newly fitted local pipeline.
- `results_m1/splits/split_table.csv`: 4,506 train / 965 validation /
  962 test.
- `visual_assets/cnn_activation_evidence.json`: supplied checkpoint
  hash, image and layer shapes from the one CNN forward pass.
- `models/` and `results/`: preserved supplied models and reference
  results.

See
#link("LOCAL_RUN_WALKTHROUGH_EN.pdf")[the full local run walkthrough]
for commands and code/data flow. The assistant executed the recorded run
during preparation; students should accurately describe their own
subsequent review, reruns and contributions.
