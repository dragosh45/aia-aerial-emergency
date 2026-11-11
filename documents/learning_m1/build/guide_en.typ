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
  title: [AIDER --- understand the code, data and models],
  subtitle: [English learning guide • complete main flow • linked
glossary and diagrams],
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

#outline(
  title: auto,
  depth: 1
);

= 1. Start here: reading order is not execution order
<start>
This project receives one aerial RGB image and predicts one of five
scene classes: collapsed building, fire, flooded area, normal, or
traffic incident. It classifies the whole image. It does not detect
object locations or segment pixels.

#strong[Start reading at `main.py`, then follow the pipeline. Do not
start a fresh run with `baseline`.] The previous guide suggested the
baseline as a manageable #strong[reading example], because it is easier
to understand than CNN training. That did not mean it was the first
processing step.

For a fresh run, original images must exist before `check`\; `check`
creates the manifest needed by `split`\; `split` creates the assignments
needed by `baseline`. The supplied archive already contains these
outputs from its reference run. That is evidence of an earlier run, not
a command by `baseline` to execute them automatically. You also need the
original images at a valid local path: CSVs and model files alone cannot
retrain the baseline.

#strong[For M1:] understand the problem, data preparation, first model
and realistic plan. Read chapters 1--8 first. CNN training and later
stages are provided to explain the whole project; they do not all belong
in the ten-minute presentation.

#strong[How to use this PDF:] click blue terms such as
#link(<g-svm>)[SVM], #link(<g-imagenet>)[ImageNet],
#link(<g-weights>)[weights], #link(<g-macro-f1>)[macro-F1] or
#link(<g-scaler>)[fitted scaler] to jump to the glossary at the end. The
#link(<diagram-catalogue>)[diagram catalogue] links every diagram to the
concept it explains. The editable English Markdown sources and Mermaid
diagrams are supplied alongside the PDFs. The
#link("VISUAL_EXPLAINER_EN.pdf")[visual companion] expands the algorithm
illustrations; open
#link("PIXEL_TO_PREDICTION_EXPLORER.html")[the offline pixel explorer]
alongside this guide to inspect five actual validation images. The main
presentation remains a timed ten-minute route.

#strong[Evidence status, updated 8 November 2026:] the original guide
explains the supplied reference implementation. We have now also
executed the local preparation and baseline stages, with 13 passing
tests and new evidence in results\_m1/ and models\_m1/. The selected
validation SVM scores match the reference. See the separate
#link("LOCAL_RUN_WALKTHROUGH_EN.pdf")[illustrated local run walkthrough]
for actual commands, timings, sample rows, fitted-model values and
observed calls. #strong[The baseline was trained locally; the supplied
trained CNN was loaded for one inference illustration.] We have not
repeated the CNN training or evaluated the 962-image final test subset
in this local run.
#link("EXECUTION_STATUS_EN.pdf")[Execution status explained]. The
assistant executed the local commands; team verification/contributions
must be stated accurately.

== What does "held-out AIDER test" mean?
<what-does-held-out-aider-test-mean>
It is a portion of the same downloaded AIDER dataset, not a different
dataset: #strong[4506 train] images fit model parameters; #strong[965
validation] images choose candidates/settings; #strong[962 test] images
are reserved for evaluating chosen models. Our local run trained five
fresh baseline pipelines and selected an SVM on validation. For the CNN,
we reused a checkpoint already supplied with the project. That
checkpoint was not created by our one-image illustration. The supplied
reference already contains older test metrics; these are separate from
our newly recorded baseline validation results.

The revised presentation follows #strong[problem → approach → data →
models → results → plan]. Its
#link(<presentation-story>)[story diagrams] appear in chapter 15 and the
full atlas. The drone/operator-server path is the intended application;
the implemented prototype uses local image upload and Gradio output.

= 2. The whole of main.py
<main-flow>
#figure(image("../assets/11_main_run_modes.svg", alt: "Complete main.py control flow: inputs, configuration, seed, run modes and dispatch."),
  caption: [
    Complete main.py control flow: inputs, configuration, seed, run
    modes and dispatch.
  ]
)
<d11>

== 2.1 Entry point, parser and parsed values
<entry-point-parser-and-parsed-values>
When executed as a script, Python reaches
`if __name__ == "__main__": main()`. When imported, it defines the
functions and `STEPS` mapping without calling `main()` from that block.
Imports themselves still execute module-level statements.

`ap` abbreviates #link(<g-argparse>)[argument parser]. It defines
permitted terminal inputs; `args` holds their supplied values:

```python
ap = argparse.ArgumentParser(description="AIDER emergency classification pipeline")
ap.add_argument("step", choices=list(STEPS) + ["all"])
ap.add_argument("--config", default=None)
ap.add_argument("--data-root", default=None)
ap.add_argument("--force", action="store_true")
args = ap.parse_args(argv)
```

The fragment simplifies help text but preserves the accepted arguments.
`argv=None` means read the real terminal arguments. A caller/test can
instead pass a list of argument strings to `main(argv)`.

#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([Terminal input], [Value placed in `args`], [Purpose],),
    table.hline(),
    [`baseline`], [`args.step == "baseline"`], [Select one stage.],
    [`--config configs/config_study.yaml`], [`args.config` is that
    filename], [Choose a settings file.],
    [`--data-root /path/to/AIDER`], [`args.data_root` is that
    path], [Override the image root loaded from YAML.],
    [`--force`], [`args.force is True`], [Allow evaluate to bypass its
    existing-test-use guard.],
  )]
  , kind: table
  )

Argument parsing can stop before any pipeline step for invalid inputs or
`--help`. `main()` then loads configuration, applies the optional
data-root override, seeds libraries, builds a list of stages and runs
that list.

== 2.2 What configuration are we loading, and why?
<config-seed>
A #link(<g-config>)[configuration] is a recipe of settings the code
reads, so they do not need to be hard-coded into every function. The
default is #strong[`configs/config.yaml`]. If you supply `--config`,
that file is read instead.

```python
cfg = load_config(args.config)
if args.data_root:
    cfg["data"]["data_root"] = args.data_root
```

Inside `utils.load_config()`:

```python
path = Path(path) if path else PROJECT_ROOT / "configs" / "config.yaml"
with open(path, "r", encoding="utf-8") as f:
    cfg = yaml.safe_load(f)
return resolve_paths(cfg)
```

#link(<g-yaml>)[YAML] becomes a nested Python `dict`. For example,
`baseline.image_size: 128` becomes
`cfg["baseline"]["image_size"] == 128`. That value is used to resize
images for descriptors, not to choose a class.

#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([Config section], [Actual supplied settings], [Who uses
      them / why],),
    table.hline(),
    [`data`], [Linux `data_root` and `download_dir`, URL, MD5, file
    extensions], [Downloader and image-reading stages locate/verify
    data. Replace Linux paths for this Mac.],
    [`paths`], [`results`, `models`, `results/gallery`], [`_p(cfg)`
    builds all experiment output paths. Separate directories preserve
    reference evidence.],
    [`duplicates`], [64-bit pHash, Hamming threshold 4], [`step_check`
    groups likely copies before splitting.],
    [`split`], [train \.70, val \.15, test \.15], [`step_split` passes
    train/val fractions; the algorithm assigns the remainder to test.
    The `test` field is not directly read by that algorithm.],
    [`baseline`], [128px, HSV/HOG choices, jobs, five
    candidates], [Feature extraction and classifier selection.],
    [`improved`], [MobileNetV3-Small, pretrained true, 224px, batch 32,
    15 epochs, lr \.0005], [CNN construction/training, threads, workers
    and device.],
    [`evaluation`], [200 timing images, batch 64], [Final model
    evaluation and latency measurement.],
    [`robustness`], [blur 1.5/3, brightness \.5/1.5, JPEG 30/10], [Fixed
    corruption conditions for robustness analysis.],
    [`seed`], [42], [Controls repeatable pseudo-random choices.],
  )]
  , kind: table
  )

`resolve_paths()` converts #strong[`paths.*` output paths] to absolute
paths relative to the project root. It does not rewrite `data.data_root`
or `data.download_dir`\; these are used as supplied. A relative
`--config` filename is opened relative to your current working
directory. Run the documented commands from the project root.

== 2.3 Seeds: repeat choices, not scores
<seeds-repeat-choices-not-scores>
A #link(<g-seed>)[seed] starts a pseudo-random number generator at a
known point. Many operations deliberately use randomness: shuffling
duplicate groups, shuffling train batches, initialising a new classifier
head and choosing augmentations. Reusing a seed helps reproduce the
sequence of choices instead of changing them on every run.

```python
set_seed(cfg["seed"])
```

`set_seed()` calls Python's `random.seed`, NumPy's seed and PyTorch's
manual seed functions. It does not make the model accurate, remove all
uncertainty or guarantee identical outcomes across devices/library
versions. Some steps seed again so that separate command invocations
begin from a known state. `make_loader()` also seeds its own PyTorch
generator. Setting `PYTHONHASHSEED` inside an already-running
interpreter cannot reset that interpreter's existing hash randomisation.

#figure(image("../assets/13_config_and_seed.svg", alt: "Configuration sections, their consumers and the purpose of seeding."),
  caption: [
    Configuration sections, their consumers and the purpose of seeding.
  ]
)
<d13>

== 2.4 Run modes: one stage versus all
<run-modes-one-stage-versus-all>
```python
steps = ["check", "split", "baseline", "improved", "evaluate", "robustness"] \
    if args.step == "all" else [args.step]
for s in steps:
    if s == "evaluate":
        STEPS[s](cfg, force=args.force)
    else:
        STEPS[s](cfg)
```

The list construction is line-wrapped here for readability. `STEPS` maps
names to function objects, e.g.~`"baseline": pipeline.step_baseline`.
`STEPS[s](cfg)` means "look up that function and call it with this
settings dictionary."

- #strong[Single-stage mode:] runs only the requested stage. Missing
  inputs cause errors; previous stages are not automatically rerun.
- #strong[`all` mode:] runs check, split, baseline, improved, evaluate
  and robustness. It excludes download, gallery and the Gradio
  application. An uncaught failure stops execution before later steps.
- #strong[Application mode:] `python app/app.py` starts a separate
  program. It loads saved models for #link(<g-inference>)[inference]\;
  it is not a special `main.py` subcommand.

The default archive already has `TEST_SET_USED.json`, so `all` with
default outputs would eventually encounter that guard. For M1, use
separate output paths and execute preparation/baseline stages
deliberately, rather than using `all` just for convenience.

= 3. A full-run example and why the order matters
<full-run>
This is an illustrative execution trace, #strong[not a claim that we
executed it]. Assume a valid `config_study.yaml` points to real local
images and fresh `results_study`/`models_study` outputs.

```bash
python main.py download --config configs/config_study.yaml
python main.py check --config configs/config_study.yaml
python main.py split --config configs/config_study.yaml
python main.py baseline --config configs/config_study.yaml
# Stop and understand the validation outputs for M1.
```

Later, after studying/comparing variants: run `improved`\; once models
are chosen, run final `evaluate`, then fixed `robustness` analysis and
optional `gallery`. Start the Gradio app separately.

#figure(image("../assets/12_full_run_example.svg", alt: "Full run: each stage’s required artifact, specialised modules and produced outputs."),
  caption: [
    Full run: each stage's required artifact, specialised modules and
    produced outputs.
  ]
)
<d12>

The dependencies explain the order:

+ Without images, `check` cannot inspect pixels/readability or calculate
  hashes.
+ Without the manifest and duplicate clusters, `split` cannot safely
  assign images to subsets.
+ Without the split, training cannot consistently know which images may
  teach the model and which are reserved for selection/evaluation.
+ #strong[Baseline and improved are sibling branches.] They both need
  `split.csv`\; CNN training does not require the SVM model. `all`
  schedules baseline before improved, but that is not a learned-model
  dependency.
+ Final `evaluate` loads #strong[both] saved models to compare them on
  the same test images. It does not train a missing model automatically.
+ `gallery` needs the error list from `evaluate` and the original JPEGs.
  `robustness` needs models and the split/test images; it can compute
  clean/corrupted scores itself, although the intended workflow places
  it after final evaluation.

#figure(image("../assets/01_code_flow.svg", alt: "Original overview: entry points and major modules. Detailed main flow is in Figure 1."),
  caption: [
    Original overview: entry points and major modules. Detailed main
    flow is in Figure 1.
  ]
)
<d01>

= 4. Data and Python objects are different things
<data>
#link(<g-aider>)[AIDER] is the target image dataset. Its saved manifest
lists 6433 RGB JPEGs: 511 collapsed building, 521 fire, 526 flooded
area, 4390 normal and 485 traffic incident. Normal is 68.2% of the
complete set. Image dimensions vary: width 123--5184 pixels and height
152--3456. The saved scan recorded zero unreadable files.

#figure(image("../assets/07_class_counts.svg", alt: "Class counts from the supplied saved checks."),
  caption: [
    Class counts from the supplied saved checks.
  ]
)
<d07>

The full original image dataset is #strong[not bundled] in this project
directory. There are metadata tables, fitted model artifacts and 74
error thumbnails. Default data paths refer to the old Linux machine. A
`.pt` checkpoint is not a compressed replacement for the training
photographs.

A #link(<g-label>)[label] comes from the class folder, e.g.~`fire/`. It
is the reference answer for learning/evaluation, not a number hidden in
the RGB channels. Some source labels conflict: two byte-identical images
appear across `normal` and `traffic_incident`. Event/flight/location
identifiers are unavailable, so independence across events cannot be
guaranteed.

#figure(image("../assets/10_error_examples.png", alt: "Five true classes shown using existing error thumbnails. Every example here was misclassified; this is not a random sample. AIDER attribution: Kyrkou, Zenodo 3888300."),
  caption: [
    Five true classes shown using existing error thumbnails. Every
    example here was misclassified; this is not a random sample. AIDER
    attribution: Kyrkou, Zenodo 3888300.
  ]
)
<d10>

== 4.1 What exists on disk and in RAM?
<representation>
#figure(image("../assets/03_data_model.svg", alt: "Files, DataFrames, feature arrays, tensors and saved-model dictionaries."),
  caption: [
    Files, DataFrames, feature arrays, tensors and saved-model
    dictionaries.
  ]
)
<d03>

#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([Representation], [What it contains], [Used for],),
    table.hline(),
    [JPEG file], [Compressed image bytes], [Original observation.],
    [`PIL.Image`], [Decoded RGB pixels], [Feature extraction or tensor
    transforms.],
    [Manifest DataFrame], [Path, label, bytes, hashes, size, readable
    flag, cluster], [Data checks and split preparation.],
    [Split DataFrame], [Relative path, label, hash, cluster,
    subset], [Reuse exactly the same partition.],
    [`classes: list[str]`], [Ordered class names], [Translate names ↔
    IDs.],
    [`Xtr: ndarray[4506,1796]`], [One descriptor per training
    image], [Fit baseline.],
    [`ytr: ndarray[4506]`], [Integer class targets], [Tell the
    classifier the correct answers.],
    [CNN batch tensor], [`[B,3,224,224]` floats], [Feed image pixels to
    CNN.],
    [`cfg: dict`], [Settings loaded from YAML], [Connect consistent
    settings across functions.],
    [Fitted sklearn Pipeline], [Learned scaler and classifier], [Predict
    from descriptors.],
    [CNN checkpoint dict], [`state_dict`, architecture, classes, input
    size], [Rebuild and load learned network state.],
  )]
  , kind: table
  )

Class IDs are alphabetic: 0 collapsed, 1 fire, 2 flooded, 3 normal, 4
traffic. The integer 1 is a target class index; it is not a fire
probability.

== 4.2 Checks, duplicate grouping and subset roles
<preparation>
`manifest.build_manifest()` scans each class folder. Per image,
`check_image()` tries full decoding and `sha256_file()` hashes the
bytes. Duplicate analysis adds a visual pHash and cluster information.
#link(<g-duplicates>)[SHA-256 and pHash] answer different questions:
exact-byte identity versus approximate visual similarity.

A pHash Hamming threshold of ≤4 is a heuristic. Union-find joins
pairwise similarity edges into connected clusters: A and C may share a
cluster through B even if their direct distance exceeds four. The saved
run has 2 exact pairs, 567 near-duplicate pairs, 6023 clusters, and 627
images in 217 multi-image clusters. Pair counts are not counts of unique
duplicate images.

The grouped split assigns whole clusters, approximating class
stratification using each cluster's majority label. It does not relabel
the individual images. Its greedy cumulative thresholds yield train
4506, validation 965 and test 962. `check_no_leakage()` confirms no
cross-subset overlap by relative path, exact hash or cluster. It cannot
check unknown event identities.

#link(<g-split>)[Train learns; validation chooses; test evaluates]. The
baseline's scaler must also be fitted on train only. Computing scaling
statistics from all subsets would allow evaluation information to
influence preprocessing. Seeded choices support reproducibility but are
not a replacement for independent data.

= 5. One image becomes numbers: explain each box
<image-numbers>
#figure(image("../assets/04_image_to_numbers.svg", alt: "Two routes from original pixels to class scores; see the linked explanations below for each component."),
  caption: [
    Two routes from original pixels to class scores; see the linked
    explanations below for each component.
  ]
)
<d04>

The baseline route is #strong[fixed descriptors → fitted scaler → SVM].
The CNN route is #strong[image preprocessing → MobileNetV3-Small]. These
are alternatives: the CNN does not receive the baseline's HSV/HOG
vector.

== 5.1 Pixels and resizing
<pixels-and-resizing>
An RGB image has three intensities per pixel, originally integers
0--255. The baseline resizes to 128×128 so its spatial grid and
descriptor length are consistent across images. Fixed size simplifies
the model input and reduces computation. Resizing can distort aspect
ratio and remove tiny objects, so it is a trade-off rather than a
guarantee of improvement.

== 5.2 HSV: colour proportions
<hsv>
#link(<g-hsv>)[HSV] separates colour family (hue), colour saturation and
brightness. `extract_features()` computes three separate histograms, not
object identities or a joint three-dimensional histogram.

```python
img = img.convert("RGB").resize((size, size), Image.BILINEAR)
hsv = np.asarray(img.convert("HSV"))
for ch, bins in enumerate(hsv_bins):
    h, _ = np.histogram(hsv[..., ch], bins=bins, range=(0, 256))
    hists.append(h / h.sum())
```

If four of ten illustrative pixels fall in one colour interval, that
bin's proportion is 0.4. Dividing counts by their total describes
proportions instead of image-dependent raw counts. The 16 hue bins plus
8 saturation bins plus 8 brightness bins give #strong[32 values].
Histograms lose detailed spatial placement: similar colour proportions
do not prove similar objects.

=== See what hue, saturation and value mean
<see-what-hue-saturation-and-value-mean>
The implementation uses #strong[HSV, not HSL]. Hue is colour family
(red, yellow, green and so on); saturation is how grey or vivid a colour
is; value is dark-to-bright intensity. These controlled swatches vary
just one component at a time. HSV value and HSL lightness are different
definitions. Hue is not a reliable colour cue for nearly grey pixels.

#figure(image("../visual_assets/hsv_meaning.svg", alt: "Controlled HSV swatches: vary one component while holding the other two fixed."),
  caption: [
    Controlled HSV swatches: vary one component while holding the other
    two fixed.
  ]
)
<v-hsv>

=== Follow an actual pixel into its bins
<follow-an-actual-pixel-into-its-bins>
The following measurements come from the validation fire
`fire/fire_image0009.jpg`, after the baseline's bilinear resize to
128×128. Coordinates are zero-based in that resized image. #strong[Pixel
A at (86,74)] has RGB `[255,218,59]`\; Pillow converts it to HSV bytes
`[34,196,255]`.

#figure(image("../visual_assets/pixels_to_bins.svg", alt: "Selected real pixels A, B and C, and their measured contributions to three colour histograms."),
  caption: [
    Selected real pixels A, B and C, and their measured contributions to
    three colour histograms.
  ]
)
<v-pixel>

For a byte value `v` and `b` equal-width bins, the zero-based bin is
`floor(v*b/256)`. Hue has 16 bins, each spanning 16 byte values.
Saturation and value have 8 bins each, spanning 32 values. Pixel A
therefore enters H bin #strong[2] (32--47), S bin #strong[6] (192--223)
and V bin #strong[7] (224--255). Pillow encodes all three channels as
bytes 0--255; hue is not printed here as an angle in degrees.

The pixel adds #strong[one count to each of three separate histograms].
It is not assigned a fire label. Iterate over all 16,384 pixels, then
divide each histogram's counts by 16,384. Each channel's histogram sums
to one. Their concatenation has 32 entries and sums to three. For
example, 307 pixels enter hue bin 2, so that feature is
`307/16384 = 0.0187378`. This is a colour proportion, not a disaster
probability.

#figure(image("../visual_assets/hsv_histograms.svg", alt: "The actual validation fire’s H, S and V histograms; outlined bins receive pixel A."),
  caption: [
    The actual validation fire's H, S and V histograms; outlined bins
    receive pixel A.
  ]
)
<v-hist>

The histogram makes the code loop visible: `np.histogram` assigns byte
values to intervals, `h/h.sum()` gives proportions, and concatenation
places the three histograms at the start of the feature vector. Pixel
positions disappear in this summary. In
#link("PIXEL_TO_PREDICTION_EXPLORER.html")[the offline explorer], moving
the selection highlights different bins while the whole-image histograms
and prediction remain unchanged.

== 5.3 HOG: what each transformation is for
<hog>
#link(<g-hog>)[HOG] summarises local brightness-change directions. Edges
such as road boundaries or rubble textures can contribute useful
patterns, but HOG itself does not know what a road or rubble is.

#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([Operation], [Why do it?], [Exact configuration here],),
    table.hline(),
    [Convert to grayscale], [Describe shape/texture using brightness
    changes; colour is already represented by
    HSV.], [`img.convert("L")`],
    [Divide by 255], [Express intensities on a consistent floating-point
    scale.], [float32 values roughly 0--1],
    [Compute gradients], [Capture direction and strength of local
    intensity change.], [Done inside `skimage.feature.hog`.],
    [Group into cells], [Keep some local spatial structure and summarise
    nearby gradients.], [16×16 pixels per cell; 8×8 cells.],
    [Use orientation bins], [Compress many gradient angles into a stable
    fixed-length description.], [9 bins per cell.],
    [Group neighbouring cells into blocks], [Normalise relative edge
    strength in a local neighbourhood.], [2×2 cells per block.],
    [Slide by one cell], [Preserve overlapping local context; a cell
    participates in multiple blocks.], [7 positions along each axis.],
    [Apply L2-Hys], [Reduce sensitivity to local contrast
    differences.], [Normalise, clip large components, renormalise.],
    [Flatten and concatenate], [Produce the fixed vector sklearn
    expects.], [HOG 1764 + HSV 32 = 1796.],
  )]
  , kind: table
  )

These are deliberate descriptor choices in the config, not universally
optimal constants. A different image/cell/block size changes the
representation and its length. Nine bins are an angular quantisation
choice, not the number of classes. With the default unsigned 0--180°
orientation range, nine bins correspond to roughly 20° intervals.

#figure(image("../assets/09_hsv_hog.svg", alt: "Why overlapping cells and blocks produce 1764 HOG values and 1796 combined features."),
  caption: [
    Why overlapping cells and blocks produce 1764 HOG values and 1796
    combined features.
  ]
)
<d09>

The count is `128/16 = 8` cells across; with two-cell blocks there are
`8-2+1 = 7` positions. Each block contributes `2×2×9 = 36` values. Thus
#strong[7×7×36 = 1764]. Each image becomes one float32 vector of length
\1796.

```python
gray = np.asarray(img.convert("L"), dtype=np.float32) / 255.0
hog_vec = hog(gray, orientations=orientations,
              pixels_per_cell=(pixels_per_cell, pixels_per_cell),
              cells_per_block=(cells_per_block, cells_per_block),
              block_norm="L2-Hys", feature_vector=True)
return np.concatenate(hists + [hog_vec]).astype(np.float32)
```

=== See the actual edge representation
<see-the-actual-edge-representation>
#figure(image("../visual_assets/hog_process.svg", alt: "HOG operations and their purpose: brightness gradients, orientation bins, overlapping normalised blocks."),
  caption: [
    HOG operations and their purpose: brightness gradients, orientation
    bins, overlapping normalised blocks.
  ]
)
<v-hog>

The #link("VISUAL_EXPLAINER_EN.pdf")[visual companion] places the actual
grayscale fire, its cell/block grid and its HOG drawing side by side.
The drawing is contrast-rescaled for visibility and visualises gradient
directions and strengths; the SVM receives the numerical vector, not
that drawing. HOG is not a fire segmentation mask or a CNN feature map.
The #link("PIXEL_TO_PREDICTION_EXPLORER.html")[explorer] lets you
inspect the grid for each of five validation examples.

== 5.4 What is a fitted scaler?
<scaler>
A #link(<g-scaler>)[scaler], not a scalar, adjusts feature magnitudes.
HSV and HOG columns have different distributions; SVM distances can be
dominated by columns with larger variation. `StandardScaler` learns a
mean and standard deviation for every column #strong[from training
data].

Toy single-column example: training values `[2,4,6]` have mean 4 and
standard deviation about 1.633. The transformed training values are
approximately `[-1.225,0,1.225]`. A later validation value 8 becomes
`(8-4)/1.633 ≈ 2.449`, using the #strong[same training statistics]. We
do not recalculate the mean from that validation value.

"Fitted" means the statistics have been learned and stored. The scaler
does not learn which class is fire; the classifier learns that
association from scaled features and labels. HOG's local block
normalisation and StandardScaler's column-wise dataset scaling are
separate operations.

== 5.5 CNN preprocessing and MobileNetV3-Small, briefly
<cnn-route>
#link(<g-mobilenet>)[MobileNetV3-Small] is a compact CNN architecture
from `torchvision.models`. It transforms image tensors through learned
filters and a classification head. It is a model design, not a dataset
or a scaling function. #link(<g-imagenet>)[ImageNet] is the earlier
training dataset from which its starting #link(<g-weights>)[weights]
were learned.

CNN preprocessing makes input match the selected training recipe: resize
to 224×224; augment only train; `ToTensor()` converts H×W×3 RGB bytes
into float32 `[3,224,224]` values scaled to 0--1; `Normalize()`
subtracts fixed ImageNet channel means and divides by fixed channel
standard deviations. Values can then be negative. These fixed channel
statistics differ from an AIDER-fitted feature scaler.

`AerialDataset.__getitem__()` returns one transformed image and class
ID. `DataLoader` stacks them into `x[B,3,224,224]` and `y[B]`. The model
returns #link(<g-loss>)[logits] `[B,5]`. The label is a target, never an
extra image channel.

#strong[Implementation nuance:] `make_loader()` caches resized PIL
images before transforms; evaluation then resizes again to the same
size. Demo inference directly resizes the original PIL image. Both aim
for the same size/normalisation, but bit-for-bit equality has not been
verified. Training augmentations operate on the already resized cached
image.

= 6. SVM: what it is and where it learns
<svm>
Yes: this project uses the library model
#strong[`from sklearn.svm import SVC`]. #link(<g-svm>)[SVM] is the
algorithm family; SVC is a classification implementation.
`class SoftmaxSVC(SVC)` inherits its fitting algorithm and adds
project-specific prediction/display behaviour.

The SVM learns boundaries between categories in a feature space. Imagine
a two-dimensional plot with colour proportion and edge density as axes:
labelled examples guide where to separate classes. The real descriptor
has 1796 coordinates. The #link(<g-svm>)[RBF kernel] measures nonlinear
similarity between vectors, enabling curved boundaries in that feature
space. Support vectors are training vectors that contribute to the
learned boundaries.

Why use it? It gives a classical reference using fixed, interpretable
descriptor choices before comparing with learned CNN features. It can
show how far colour and local edge patterns get us. It is not a
hand-written rule saying "red means fire," and it is not guaranteed to
be the best classifier for this dataset.

```python
clf = SoftmaxSVC(C=C, kernel="rbf", gamma="scale",
                class_weight="balanced", random_state=seed)
return Pipeline([("scaler", StandardScaler()), ("clf", clf)])
```

The sklearn #link(<g-pipeline>)[Pipeline] first scales descriptors, then
fits/predicts with the classifier. `C` adjusts the penalty on training
errors relative to regularisation. Balanced class weights increase the
relative cost of mistakes on minority classes; they do not create new
images.

#figure(image("../assets/22_svm_and_scores.svg", alt: "Library SVC, fitted preprocessing, multiclass evidence and final displayed scores."),
  caption: [
    Library SVC, fitted preprocessing, multiclass evidence and final
    displayed scores.
  ]
)
<d22>

#figure(image("../assets/25_svm_geometry.svg", alt: "Conceptual two-feature SVM sketch: labelled vectors, nonlinear boundary and support-vector intuition. This is not a fitted AIDER boundary."),
  caption: [
    Conceptual two-feature SVM sketch: labelled vectors, nonlinear
    boundary and support-vector intuition. This is not a fitted AIDER
    boundary.
  ]
)
<d25>

The sketch compresses the idea into two coordinates so it can be drawn.
Actual fitting uses the complete 1796-dimensional vectors. A point's
position in this drawing represents descriptor values, not a pixel
location in the original photograph.

== 6.1 Ten pairwise comparisons become five scores
<scores>
An SVM is naturally a binary comparison. With five classes, SVC trains
ten pairwise comparisons internally: collapsed vs fire, collapsed vs
flooded, fire vs normal, and so on. This is #link(<g-ovo>)[one-vs-one],
because `5×4/2 = 10` pairs.

At prediction, SVC's default `decision_function_shape="ovr"` aggregates
the pairwise evidence into #strong[one score for each of the five
classes]. This output shape resembles one-vs-rest; it does not mean the
training algorithm used five independent one-vs-rest classifiers. Scores
encode decision evidence, not validated probabilities.

`SoftmaxSVC` changes `predict()` to explicitly take the
#link(<g-argmax>)[argmax] of those five scores and map its position back
through `classes_`. Ordinary library SVC prediction uses its voting/tie
behaviour; this wrapper deliberately uses the score argmax. It does not
replace SVM fitting with a neural network.

```python
def predict(self, X):
    return self.classes_[np.argmax(self.decision_function(X), axis=1)]
```

For display/API output, `predict_proba()` uses
#link(<g-softmax>)[softmax]:

```python
d = self.decision_function(X)
d = d - d.max(axis=1, keepdims=True)  # stable exponentiation, same ordering
e = np.exp(d)
return e / e.sum(axis=1, keepdims=True)
```

Toy five-class scores `[-1.0,2.0,-0.5,0.8,-0.8]` select index 1, `fire`.
Softmax makes positive values summing to 1 while keeping the same
winner. It does not learn from calibration data.
#link(<g-calibration>)[Platt calibration] would fit an additional
score-to-probability mapping; that is not implemented in this wrapper.

A score of 0.95 is not a guarantee of correctness. Calibration asks
whether groups of similarly confident predictions agree with observed
correctness frequencies. A single confident error does not by itself
prove miscalibration. The supplied earlier calibrated-SVM attempt
performed poorly; imbalance was proposed as a possible explanation, not
isolated as a proven cause.

== 6.2 One complete, measured classification
<one-complete-measured-classification>
#figure(image("../visual_assets/classification_story.svg", alt: "The measured validation fire passes through fixed descriptors, stored scaling and the fitted local SVM to produce one whole-image result."),
  caption: [
    The measured validation fire passes through fixed descriptors,
    stored scaling and the fitted local SVM to produce one whole-image
    result.
  ]
)
<v-classification>

This is a prediction by the separately reproduced local baseline in
`models_m1/`, not a training step. `extract_features()` makes a
`[1,1796]` row; the saved scaler applies its training means/stds; the
SVM returns five decision scores. The custom display normalisation
yields a largest score of #strong[0.670967 for fire]. `argmax` selects
its class ID and the stored class list supplies the name. The number is
not an established 67.1% guarantee. Full vectors, the scaler example and
the observed serial call trace are in
#link("LOCAL_RUN_WALKTHROUGH_EN.pdf")[the actual-run walkthrough].

= 7. Five candidates: algorithms, C values and validation scores
<selection>
The baseline is #strong[a selection procedure], not automatically "SVM"
before running. It trains logistic-regression and RBF-SVM candidates.
The reference run selected RBF-SVM C=1 because that candidate obtained
the highest validation macro-F1.

#link(<g-logreg>)[Logistic regression] is another supervised classifier.
Despite "regression" in its name, it predicts these class categories. It
learns weighted combinations of descriptors with linear decision
boundaries in the scaled feature space; this RBF-SVM permits nonlinear
boundaries. They are alternative algorithms evaluated with the same
metric.

The config defines exactly five candidate settings:

#figure(
  align(center)[#table(
    columns: (30%, 40%, 30%),
    align: (auto,right,auto,),
    table.header([Candidate setting], [Reference validation
      macro-F1], [How to read the row],),
    table.hline(),
    [Logistic regression, C=0.01], [0.5274], [Fit that classifier on
    train; average its five class F1 values on validation.],
    [Logistic regression, C=0.1], [0.5139], [Same algorithm, different
    regularisation setting; lower observed validation score.],
    [Logistic regression, C=1], [0.4972], [Another setting; not an
    accuracy of 49.72%.],
    [RBF-SVM, C=1], [#strong[0.6175]], [Highest validation score among
    these five; selected fitted object.],
    [RBF-SVM, C=10], [0.5777], [Increasing C did not improve this
    validation result.],
  )]
  , kind: table
  )

#strong["Validation macro-F1" is not a special model.] Logistic
regression/SVM describe the algorithm. C describes a setting. Validation
describes the subset. Macro-F1 describes the performance measure. A
value such as 0.5274 describes the observed score, not a training
option.

== 7.1 What happens in each loop iteration?
<what-happens-in-each-loop-iteration>
```python
pipe = make_classifier(cand["model"], float(cand["C"]), seed).fit(Xtr, ytr)
f1 = f1_score(yva, pipe.predict(Xva), average="macro")
if best is None or f1 > best[1]["val_macro_f1"]:
    best = (pipe, row)
```

`row` is constructed just before the conditional and stores that
candidate's settings/score/time. The first line creates a #strong[new
Pipeline object for this candidate]. Its scaler learns train column
statistics; its classifier learns from `Xtr,ytr`. The second line
predicts all 965 validation images, compares with `yva`, computes F1 per
class and averages them.

The `best` variable stores a tuple: #strong[\(fitted Pipeline object,
result-row dictionary)]. It starts as `None`, so the first fitted model
becomes best. The next two candidates score lower, so the first object
stays. The fourth scores 0.6175 and replaces it. The fifth is lower, so
the fourth object is retained. The function returns the winning object,
its settings and the table of all comparisons.

#figure(image("../assets/23_candidate_selection.svg", alt: "The five iterations, measured scores and the exact object retained as best."),
  caption: [
    The five iterations, measured scores and the exact object retained
    as best.
  ]
)
<d23>

Saving `best[0]` preserves the actual learned scaler/classifier state;
saving just `0.6175` would not let you predict another image. There is
no final train+val refit in this implementation. Validation selects the
winner without becoming training data, and test images are not used in
this loop.

#figure(image("../assets/02_baseline_calls.svg", alt: "The baseline function call graph: paths, feature extraction, candidate fitting, scoring and saved artifacts."),
  caption: [
    The baseline function call graph: paths, feature extraction,
    candidate fitting, scoring and saved artifacts.
  ]
)
<d02>

= 8. What macro-F1 actually means
<metrics>
For each class, imagine it versus all other classes.
#link(<g-f1>)[Precision, recall and F1] answer related but different
questions. #link(<g-macro-f1>)[Macro-F1] is the equal-weight average of
the five class F1 scores, not the percentage of images correct.

From the saved baseline #strong[validation] matrix, fire has 78 actual
images, 64 total predictions of fire, and 37 correct fire predictions:

- Precision = `37/64 = 0.5781`: when predicted fire, how often correct?
- Recall = `37/78 = 0.4744`: of all real fires, how many found?
- F1 = `2×37/(78+64) = 0.5211`: harmonic balance of these two.
- Macro-F1 = mean of all five class F1 values, here #strong[0.6175].
- Accuracy = `740/965 = 0.7668`: overall fraction correct.

#figure(image("../assets/24_macro_f1.svg", alt: "Worked fire precision/recall/F1 and the five-class macro average."),
  caption: [
    Worked fire precision/recall/F1 and the five-class macro average.
  ]
)
<d24>

The class F1 values are approximately 0.5846, 0.5211, 0.5541, 0.8668 and
0.5612. Their arithmetic mean is 0.6175. Macro does not average
precision first and recall first, and it does not weight the normal
class by its large support.

Always predicting normal gives `659/965 = 0.6829` validation accuracy
but only about #strong[0.1623 macro-F1]: emergency-class F1 values are
zero. This explains why a high accuracy alone can hide a weak emergency
classifier.

#figure(image("../assets/08_baseline_validation.svg", alt: "Saved validation confusion matrix: true classes on rows, predictions on columns."),
  caption: [
    Saved validation confusion matrix: true classes on rows, predictions
    on columns.
  ]
)
<d08>

The fire row shows 20 fires predicted normal. All emergency→normal
errors total #strong[81] on validation; normal→emergency errors total
#strong[93]\; other emergency-class confusions total 51. The total is
225 errors. These are validation counts, not the different test counts
in the original report.

`metrics.compute_metrics()` receives true/predicted labels and builds
`n`, `accuracy`, `macro_f1`, per-class precision/recall/F1/support and
the confusion matrix. The pipeline chooses which subset reaches it; the
metric function is reused for validation and test.

= 9. Transfer learning and CNN training
<transfer>
A #link(<g-cnn>)[CNN] has an architecture and learned
#link(<g-weights>)[weights]. Convolution filters reuse their parameters
at many image positions. Their activation maps are combined through
layers. "Edges → textures → structures" is a useful intuition, not a
guaranteed semantic label for each filter.

#link(<g-transfer>)[Transfer learning] means reusing starting parameters
learned on an earlier task. #link(<g-imagenet>)[ImageNet] is the earlier
dataset; MobileNetV3-Small is the architecture. "ImageNet weights" means
numbers learned from those earlier images, not per-image importance
weights and not photographs copied into AIDER.

```python
m = models.mobilenet_v3_small(
    weights=models.MobileNet_V3_Small_Weights.IMAGENET1K_V1 if pretrained else None)
m.classifier[3] = nn.Linear(m.classifier[3].in_features, num_classes)
```

The first call loads pretrained architecture/parameters. The second
replaces the last layer: 1024 inputs → 1000 ImageNet classes becomes
1024 inputs → 5 AIDER classes. The new head starts randomly; earlier
layers initially retain their pretrained weights. The supplied log
records 1,522,981 parameters with this new head.

#figure(image("../assets/05_transfer_learning.svg", alt: "What is transferred, the new head and the forward/loss/gradient/update sequence."),
  caption: [
    What is transferred, the new head and the
    forward/loss/gradient/update sequence.
  ]
)
<d05>

All network parameters are passed to `AdamW(model.parameters(), ...)`,
with no frozen-backbone setting. Thus this code performs #strong[full
fine-tuning]. A frozen extractor plus a new head would be a different
transfer-learning strategy.

== 9.1 See actual intermediate CNN responses
<cnn-visual>
#figure(image("../visual_assets/cnn_feature_responses.png", alt: "Actual early and late MobileNetV3-Small feature responses for the validation fire, using the supplied saved checkpoint."),
  caption: [
    Actual early and late MobileNetV3-Small feature responses for the
    validation fire, using the supplied saved checkpoint.
  ]
)
<v-cnn>

This illustration uses #strong[one inference pass with the supplied
`models/model_improved.pt` checkpoint], not a locally retrained CNN. The
original checkpoint hash was checked unchanged. The input goes through
the demo's `eval_transform(224)` (resize, tensor conversion, ImageNet
channel normalisation), then `model.eval()` and `torch.no_grad()`.
Forward hooks record `model.features[0]` and `model.features[-1]`\; the
classifier continues normally.

The early tensor is `[1,16,112,112]`\; the late tensor is `[1,576,7,7]`.
The figure shows channels 0--3 of each stage, enlarged with a separate
min--max colour scale per tile. A #strong[channel] is one learned
feature response over spatial positions. A darker patch means a larger
response within that tile's scale. It does not mean a greater fire
probability, and comparing darkness across tiles is misleading. Do not
claim a channel detects a named object without additional evidence.
These are intermediate activations, not attention or class segmentation
maps.

Later pooling reduces each late channel spatially, and the classifier
produces five logits. MobileNet blocks also contain nonlinearities,
depthwise convolutions and channel operations; the two snapshots do not
depict every internal operation. The architecture is not the TinyVGG
used by
#link("https://poloclub.github.io/cnn-explainer/")[CNN Explainer]. Its
interaction pattern inspired the study material, not a claim of
identical models.
#link("https://playground.tensorflow.org/")[TensorFlow Playground] is
another useful toy neural-network illustration, with different data and
architecture.

The offline pixel explorer concentrates on #strong[HSV/HOG/SVM]\; it
does not execute MobileNet in the browser. Reproduce the one-image
activation illustration explicitly with `build_cnn_visual.py` in the
project virtual environment. This is optional diagnostic inference on
validation; the main presentation's numerical results remain the locally
reproduced baseline results.

== 9.2 Why four operations in the training loop?
<training>
```python
opt.zero_grad()                  # discard previous gradients
loss = criterion(model(x), y)     # forward logits + loss against true labels
loss.backward()                  # compute gradients
opt.step()                       # update parameters using those gradients
```

#link(<g-loss>)[Cross-entropy] receives logits directly and integer
class IDs; do not insert softmax before it. Backpropagation computes how
the loss responds to parameters. The optimiser uses those gradients to
change weights. A forward pass alone does not train.

Class-weighted loss uses `n/(k*n_c)`, so rare-class errors contribute
relatively more. These loss weights differ from the CNN's learned
connection weights. Learning rate controls update scale; AdamW adds
adaptive updates and weight decay, while the cosine scheduler changes
the rate across epochs.

Augmentation randomly crops, flips, rotates and changes colour for train
images. It produces input variations on the fly, without adding rows to
the split CSV. This aims to improve tolerance to variation but may also
remove important tiny details. Validation/test transforms remain
deterministic.

After each epoch, `predict_loader()` uses `model.eval()` and
`torch.no_grad()`: no weight updates, with evaluation behaviour for
layers such as dropout/batch normalisation. Improved validation macro-F1
triggers a copy of `state_dict`\; four non-improving epochs trigger
stopping. The best stored weights are restored before saving, rather
than automatically using the final epoch.

In the reference run, the best epoch was 11 with validation macro-F1
0.9427; 15 epochs were executed. This is context for the full project,
not a new reproduced CNN result. Falling train loss with stagnant
validation can indicate overfitting, but train loss and validation F1
have different scales; their numeric gap is not itself an overfitting
measure.

= 10. Inference and later evaluation
<inference>
#figure(image("../assets/06_inference.svg", alt: "App startup loads once; each click preprocesses one image and returns a prediction dictionary."),
  caption: [
    App startup loads once; each click preprocesses one image and
    returns a prediction dictionary.
  ]
)
<d06>

`Predictor` loads one model at startup. Baseline `.joblib` stores the
fitted pipeline, class names and feature settings. CNN `.pt` stores
named learned tensors/buffers plus architecture, classes and image size;
`load_cnn()` rebuilds the architecture without an ImageNet download and
then loads the AIDER state.

The click path is `run(img)` → `predict(img)` → `predict_proba(img)` →
preprocess → model → argmax → class name. It returns `label`, `score`,
`probabilities`, `warning`. The API field name `probabilities` does not
establish calibration. No `backward()` or optimiser update occurs, so
repeated predictions are not retraining.

=== How the local browser gets its result
<gradio-visual>
#figure(image("../visual_assets/gradio_route.svg", alt: "The local Gradio interface connects a browser upload to a Python callback, the loaded classifier and the screen components."),
  caption: [
    The local Gradio interface connects a browser upload to a Python
    callback, the loaded classifier and the screen components.
  ]
)
<v-gradio>

#strong[Gradio is a Python UI library.] `build_demo(kind)` constructs
the interface and loads one `Predictor`. `gr.Image(type="pil")` supplies
a PIL image to the nested `run(img)` callback. The Classify button is
bound with `.click(run, inp, [out, txt])`. The callback calls
`pred.predict(img)` and returns two outputs: the class-score dictionary
for `gr.Label`, and label/warning text for `gr.Markdown`. Gradio
transports those values back to the browser and updates the components.

`launch(server_name="127.0.0.1", server_port=7860)` starts a web server
#strong[on the laptop]\; the browser connects to that local address.
This is a UI around inference. It does not add a drone stream,
geolocation, remote alert delivery or a physical action. The diagram is
an architecture illustration, not a screenshot of a live deployment. The
existing app's UI strings remain in the supplied language; the new study
materials are English.

The current app's CLI selects `models/model_baseline.joblib` or
`models/model_improved.pt`\; it does #strong[not] accept
`--model-path`/`--config`. The reproduced `models_m1` baseline will not
automatically be demonstrated by the existing app command.

Robustness tests apply fixed blur, brightness or JPEG changes and repeat
inference. They are not a replacement for evaluation on independently
collected events. Latency is mean single-image load/preprocess/predict
time, not initial model-load time. The reference timing used 200 images
on CPU; it is hardware-dependent, not a laptop guarantee.

= 11. Inside every pipeline step
<step-atlas>
Each diagram names the stage's actual helper functions, inputs, output
files and reasons. Repeated helpers: `_p(cfg)` derives output paths;
`_logger()` creates a log; `_load_split()` reads split rows and class
order; `_paths()` combines image root and relative names; `_timing()`
updates timing JSON. These are orchestration helpers, not classifiers.

== Download: get the source observations
<d14>
#figure(image("../assets/14_step_download.svg", alt: "step_download: checksum, download and extraction."),
  caption: [
    step\_download: checksum, download and extraction.
  ]
)

== Check: verify integrity and form duplicate groups
<d15>
#figure(image("../assets/15_step_check.svg", alt: "step_check: manifest, exact/perceptual hashes, clusters and summaries."),
  caption: [
    step\_check: manifest, exact/perceptual hashes, clusters and
    summaries.
  ]
)

== Split: assign whole groups and check overlap
<d16>
#figure(image("../assets/16_step_split.svg", alt: "step_split: readable rows, grouped stratification, leakage checks and shared assignments."),
  caption: [
    step\_split: readable rows, grouped stratification, leakage checks
    and shared assignments.
  ]
)

== Baseline: descriptors, candidate fitting and validation selection
<d17>
#figure(image("../assets/17_step_baseline.svg", alt: "step_baseline: each internal stage and why it exists."),
  caption: [
    step\_baseline: each internal stage and why it exists.
  ]
)

== Improved: tensors, fine-tuning and validation checkpoint selection
<d18>
#figure(image("../assets/18_step_improved.svg", alt: "step_improved: DataLoaders, model construction, training and saved history."),
  caption: [
    step\_improved: DataLoaders, model construction, training and saved
    history.
  ]
)

== Evaluate: both chosen models on the held-out partition
<d19>
#figure(image("../assets/19_step_evaluate.svg", alt: "step_evaluate: guard, saved-model inference, errors, metrics and timings."),
  caption: [
    step\_evaluate: guard, saved-model inference, errors, metrics and
    timings.
  ]
)

The test-use guard belongs to the configured results directory, not to a
global registry of dataset use. Repeating deterministic evaluation for
verification does not mathematically change weights; the methodological
problem is using test results to guide later choices. Preserve the
final-test role and document exceptions.

== Robustness: fixed corruptions and performance changes
<d20>
#figure(image("../assets/20_step_robustness.svg", alt: "step_robustness: condition construction, image changes, inference and drops."),
  caption: [
    step\_robustness: condition construction, image changes, inference
    and drops.
  ]
)

== Gallery: show saved mistakes for human inspection
<d21>
#figure(image("../assets/21_step_gallery.svg", alt: "step_gallery: saved error rows become small labelled JPEGs."),
  caption: [
    step\_gallery: saved error rows become small labelled JPEGs.
  ]
)

= 12. Diagram catalogue: jump from a concept to its flow
<diagram-catalogue>
#figure(
  align(center)[#table(
    columns: (50%, 50%),
    align: (auto,auto,),
    table.header([Concept / question], [Diagram and guide location],),
    table.hline(),
    [How do the major modules fit?], [#link(<d01>)[01 --- overview]],
    [Who calls what during
    baseline?], [#link(<d02>)[02 --- baseline call graph]],
    [What Python/data objects
    exist?], [#link(<d03>)[03 --- data model]],
    [How does an image become
    numbers?], [#link(<d04>)[04 --- two numerical routes]],
    [What is transferred during
    fine-tuning?], [#link(<d05>)[05 --- transfer/training]],
    [What does an app click call?], [#link(<d06>)[06 --- inference]],
    [Which classes dominate?], [#link(<d07>)[07 --- data counts]],
    [What does a confusion matrix cell
    mean?], [#link(<d08>)[08 --- validation matrix]],
    [Why 1764 HOG / 1796
    total?], [#link(<d09>)[09 --- descriptor construction]],
    [What do real source images look
    like?], [#link(<d10>)[10 --- labelled error examples]],
    [What does every line of main
    orchestrate?], [#link(<d11>)[11 --- main run modes]],
    [Why does the execution order
    matter?], [#link(<d12>)[12 --- full-run dependencies]],
    [Which config values go where; why
    seed?], [#link(<d13>)[13 --- settings and randomness]],
    [What is inside
    download/check/split?], [#link(<d14>)[14 --- download],
    #link(<d15>)[15 --- check], #link(<d16>)[16 --- split]],
    [What is inside model training?], [#link(<d17>)[17 --- baseline],
    #link(<d18>)[18 --- improved]],
    [What happens after choosing the
    models?], [#link(<d19>)[19 --- evaluate],
    #link(<d20>)[20 --- robustness], #link(<d21>)[21 --- gallery]],
    [Is SVM a library model; what are its
    scores?], [#link(<d22>)[22 --- SVC/scaler/scores]],
    [What is retained after five
    candidates?], [#link(<d23>)[23 --- selection objects]],
    [What does validation macro-F1
    mean?], [#link(<d24>)[24 --- worked metric]],
    [What is the geometric idea behind an
    SVM?], [#link(<d25>)[25 --- conceptual boundary]],
    [What do hue, saturation and value look
    like?], [#link(<v-hsv>)[Visual --- controlled HSV swatches]],
    [Where do actual pixel values
    go?], [#link(<v-pixel>)[Visual --- measured pixel-to-bin mapping]],
    [What proportions does the full image
    contain?], [#link(<v-hist>)[Visual --- measured HSV histograms]],
    [Why do grayscale, gradients and
    normalisation?], [#link(<v-hog>)[Visual --- HOG operations]],
    [How does this specific image get its
    label?], [#link(<v-classification>)[Visual --- actual local SVM prediction]],
    [What are actual CNN feature
    maps?], [#link(<v-cnn>)[Visual --- supplied CNN activations]],
    [How does the browser receive a classifier
    output?], [#link(<v-gradio>)[Visual --- Gradio callback route]],
    [What is the intended drone-to-review use
    case?], [#link(<story01>)[Story 01 --- high-level application],
    #link(<story11>)[Story 11 --- scene-to-human review]],
    [How does main.py trigger the pipeline
    stages?], [#link(<story10>)[Story 10 --- dispatch and all command responsibilities]],
    [What is actually implemented
    locally?], [#link(<story02>)[Story 02 --- local prototype]],
    [What is the approach, before
    details?], [#link(<story03>)[Story 03 --- preparation, model routes and use]],
    [Where does AIDER come
    from?], [#link(<story04>)[Story 04 --- data provenance]],
    [What is held-out
    test?], [#link(<story05>)[Story 05 --- subset roles]],
    [What do the two models
    learn?], [#link(<story06>)[Story 06 --- model responsibilities]],
    [How was the local baseline
    trained?], [#link(<story07>)[Story 07 --- fit and select]],
    [What is the CNN training
    recipe?], [#link(<story08>)[Story 08 --- transfer learning]],
    [What is the class
    balance?], [#link(<story09>)[Story 09 --- dataset proportions]],
  )]
  , kind: table
  )

Diagrams are supplied as English SVG/PNG assets; actual-image diagnostic
figures are PNG. The
#link("VISUAL_EXPLAINER_EN.pdf")[optional visual companion] collects the
new illustrations, PEAS and a worked macro-F1 explanation.
`06_DIAGRAMS_OBSIDIAN.md` provides editable Mermaid versions of the main
concepts and stage internals. `01_FILE_MAP_EN.md` maps modules and
function line numbers; `FILE_INVENTORY.csv` gives one-line purposes for
every original file.

= 13. What to explain in ten minutes
<presentation-focus>
#figure(
  align(center)[#table(
    columns: (50%, 50%),
    align: (auto,auto,),
    table.header([Include in M1], [Keep for questions/deeper study],),
    table.hline(),
    [Task, five classes, operator and limitations], [PEAS details;
    classification versus segmentation.],
    [Class imbalance and duplicate-aware split], [pHash, union-find,
    grouped greedy assignment.],
    [HSV/HOG → scaler → selected classifier], [HOG formula; C; pairwise
    SVC scoring.],
    [Validation selection and one concrete error], [Precision/recall/F1
    arithmetic and object shapes.],
    [Next model and realistic plan], [Tensor training loop,
    transfer/head details, calibration.],
  )]
  , kind: table
  )

The M1 guide requires a ten-minute talk on problem, data, first model
and plan; the detailed live application belongs to later milestones. The
local run now verifies execution in this environment; the team should
review and rerun it itself. Follow `03_RUN_AND_OBSERVE_EN.md`, inspect
outputs, then update figures and provenance together.

Self-check: explain why baseline cannot prepare its own missing split;
distinguish settings from weights; trace `fit` versus `predict`\; define
macro-F1; explain why ImageNet is a dataset and MobileNet is an
architecture; distinguish `backward` from `step`.

= 14. Sources and verification boundaries
<sources>
Project-specific explanations/diagrams are derived from local source and
saved CSV/JSON artifacts. The supplied course guide was checked visually
for M1 scope/marks and attribution requirements. CosmosAI informed the
visual study structure; private material was not copied. The local
baseline reproduction is documented separately; this conceptual guide
does not imply a new real AIDER CNN run or test-set evaluation.

Visual references:
#link("https://poloclub.github.io/cnn-explainer/")[CNN Explainer]
(TinyVGG; different architecture) and
#link("https://playground.tensorflow.org/")[TensorFlow Playground] (toy
neural network, not this SVM). No teaching code was copied. HSV byte
encoding follows
#link("https://pillow.readthedocs.io/en/stable/handbook/concepts.html#modes")[Pillow modes].

Primary documentation:
#link("https://scikit-learn.org/stable/modules/generated/sklearn.svm.SVC.html")[SVC],
#link("https://scikit-learn.org/stable/modules/svm.html")[multiclass SVM behaviour],
#link("https://scikit-learn.org/stable/modules/generated/sklearn.metrics.f1_score.html")[F1],
#link("https://scikit-learn.org/stable/modules/generated/sklearn.preprocessing.StandardScaler.html")[StandardScaler],
#link("https://scikit-image.org/docs/stable/auto_examples/features_detection/plot_hog.html")[HOG],
#link("https://docs.pytorch.org/vision/stable/models/generated/torchvision.models.mobilenet_v3_small.html")[MobileNetV3-Small],
#link("https://docs.pytorch.org/tutorials/beginner/transfer_learning_tutorial.html")[transfer learning],
#link("https://zenodo.org/records/3888300")[AIDER].

The #link(<glossary>)[glossary] follows, so its definitions are
clickable inside this same PDF.

= 15. Presentation story: problem, approach, data and models
<presentation-story>
The revised English deck has 17 visual slides with an optional
ten-minute rehearsal route. Slides 1--3 explain the problem and PEAS,
slide 4 the approach, slide 5 the code pipeline, slides 6--8 data,
slides 9--14 models, slides 15--16 results, and slide 17 the plan. The
following original SVG/PNG diagrams also appear in the diagram atlas.
#link("M1_PRESENTATION_EN.pdf")[Presentation] ·
#link("M1_SPEAKER_NOTES_EN.pdf")[speaker notes] ·
#link("EXECUTION_STATUS_EN.pdf")[execution status].

== Intended application: drone scene to human review
<story01>
#figure(image("../story_assets/01_drone_to_review.svg", alt: "A camera supplies an image; the classifier chooses one of five scenes; an operator reviews the prediction."),
  caption: [
    A camera supplies an image; the classifier chooses one of five
    scenes; an operator reviews the prediction.
  ]
)

This illustrates the intended application. Live drone transfer and
delivery to a remote operator server are future integration. The diagram
does not specify whether inference would run onboard or on a server.

== Scene prediction and the human operator
<story11>
#figure(image("../story_assets/11_scene_review.svg", alt: "An aerial image reaches a scene classifier, which supplies a category and scores for an operator to review."),
  caption: [
    An aerial image reaches a scene classifier, which supplies a
    category and scores for an operator to review.
  ]
)

This is the audience-facing problem diagram. Implementation tools and
manual image selection belong to the process explanation. In the current
demo the operator selects a saved file; automatic drone image transfer
is not implemented.

== How main.py dispatches a stage
<story10>
#figure(image("../story_assets/10_code_pipeline.svg", alt: "The main function reads settings and dispatches a named command to pipeline.py; command cards summarise all eight responsibilities."),
  caption: [
    The main function reads settings and dispatches a named command to
    pipeline.py; command cards summarise all eight responsibilities.
  ]
)

For example, `main.py baseline` loads configuration, sets the seed, and
calls `STEPS["baseline"](cfg)`, mapped to `pipeline.step_baseline(cfg)`.
That stage reads a saved split, extracts features, fits/validates
candidates and writes the model/metrics. It does not prepare its own
missing manifest or split. The Gradio app is a separate entry point. The
full eight stage-internal diagrams remain in chapter 11.

== Implemented local prototype
<story02>
#figure(image("../story_assets/02_local_prototype.svg", alt: "Image upload reaches a local Python classifier; Gradio presents the returned label and scores in a browser."),
  caption: [
    Image upload reaches a local Python classifier; Gradio presents the
    returned label and scores in a browser.
  ]
)

The server is a process on the laptop. Gradio connects inputs, a Python
callback and UI components. The picture illustrates the connection; it
is not a captured live UI session. The score example comes from the
local baseline's validation prediction. The existing app's default model
paths point to the supplied `models/` directory.

== Overview: shared preparation, alternative models
<story03>
#figure(image("../story_assets/03_approach_pipeline.svg", alt: "Acquire, check and split; then two alternative model routes, validation selection, final test and saved-model inference."),
  caption: [
    Acquire, check and split; then two alternative model routes,
    validation selection, final test and saved-model inference.
  ]
)

The SVM does not feed the CNN. Both use the shared data split. Dashed
CNN-training and final-test boxes mark local work still planned.
Inference reuses a saved model; it does not repeat training each time an
image is uploaded.

== Data provenance
<story04>
#figure(image("../story_assets/04_data_origin.svg", alt: "The published AIDER archive supplies five labelled folders; our integrity checks create metadata for the split."),
  caption: [
    The published AIDER archive supplies five labelled folders; our
    integrity checks create metadata for the split.
  ]
)

The #link("https://zenodo.org/records/3888300")[AIDER publisher]
describes an online collection of aerial images, video and news
material. Labels come from its class folders. We use the published
collection rather than claiming a new drone-flight dataset. Local count:
6433 readable RGB images.

== Data subset roles and held-out test
<story05>
#figure(image("../story_assets/05_split_roles.svg", alt: "Train learns, validation selects, and the 962-image test subset is set aside for final comparison."),
  caption: [
    Train learns, validation selects, and the 962-image test subset is
    set aside for final comparison.
  ]
)

Held-out is a #strong[role assigned to part of the same dataset]. The
current local run trained and validated its baseline; it did not
evaluate that final test subset. The supplied reference already contains
older test metrics. Duplicate grouping limits copy leakage, not unknown
event overlap.

== Model responsibilities and execution status
<story06>
#figure(image("../story_assets/06_two_models.svg", alt: "The baseline learns scaling and class boundaries; the CNN learns visual filters and a classification head."),
  caption: [
    The baseline learns scaling and class boundaries; the CNN learns
    visual filters and a classification head.
  ]
)

We fitted the local baseline from scratch after fixed HSV/HOG
extraction. The supplied CNN checkpoint was already fitted; loading it
for one image applies its stored weights. Both routes classify whole
images into the same five classes.

== Baseline training and selection
<story07>
#figure(image("../story_assets/07_baseline_training.svg", alt: "Five fresh scaler/classifier pipelines learn on training features, predict validation and compete by macro-F1."),
  caption: [
    Five fresh scaler/classifier pipelines learn on training features,
    predict validation and compete by macro-F1.
  ]
)

A "candidate" is a classifier choice plus its C setting. Logistic
regression contributes three settings and RBF-SVM two. The best
validation score keeps that already-fitted pipeline; the loop does not
refit it on train plus validation.

== CNN training recipe
<story08>
#figure(image("../story_assets/08_cnn_training.svg", alt: "ImageNet starting weights, a new five-class output and full fine-tuning on AIDER form the implemented training recipe."),
  caption: [
    ImageNet starting weights, a new five-class output and full
    fine-tuning on AIDER form the implemented training recipe.
  ]
)

This explains what `train_model()` does, not a claim that its AIDER
training was repeated locally. Our additional CNN illustration was one
validation-image forward pass of the supplied checkpoint with no weight
updates.

== Class proportions
<story09>
#figure(image("../story_assets/09_class_balance.svg", alt: "The full dataset is dominated by the normal class; counts are from the local integrity check."),
  caption: [
    The full dataset is dominated by the normal class; counts are from
    the local integrity check.
  ]
)

Normal scenes account for 4390/6433, about 68.2%. Macro-F1 gives equal
weight to each class's F1 instead of letting its image count determine
that weight. The colour bar represents dataset labels, not model
probabilities.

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
recipes/settings, not trained weights. See #link(<main-flow>)[main flow]
and #link(<d13>)[configuration diagram].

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
terminal arguments. See #link(<main-flow>)[main flow].

== Seed / pseudo-random generator
<g-seed>
A seed initialises a repeatable sequence of pseudo-random choices.
`set_seed(42)` seeds Python, NumPy and PyTorch generators, helping
repeat splitting, shuffling, new-layer initialisation and augmentation.
It does not guarantee equal results across every device/library version
or improve accuracy by itself. `PYTHONHASHSEED` set inside a running
process does not reset that process's existing hash randomisation. See
#link(<config-seed>)[configuration and seed].

== AIDER
<g-aider>
Aerial Image Dataset for Emergency Response applications: images
labelled with four emergency categories and a normal category. This
project's saved manifest has 6433 rows. It is the target dataset used to
train/validate/test these classifiers. See #link(<data>)[data].

== Label / target / class ID
<g-label>
The reference category, taken from an image's folder. `classes` stores
names alphabetically; `classes.index(label)` converts them to IDs 0--4,
with `fire=1` and `normal=3`. Labels teach/evaluate the model; they are
not additional image pixels. See
#link(<representation>)[data representation].

== Feature / descriptor / feature vector
<g-feature>
A numerical description of an image used by a classifier. The baseline
concatenates fixed colour and edge descriptors into a 1796-number
vector; a CNN learns internal features. `features.extract_features()`
creates the fixed vector. See #link(<image-numbers>)[image to numbers].

== HSV / histogram / bin
<g-hsv>
HSV represents hue (colour family), saturation (grey to vivid) and value
(dark to bright). It differs from HSL lightness. A histogram counts
values falling in fixed intervals called bins; dividing by the total
turns counts into proportions. This code uses three separate histograms
with 16, 8 and 8 bins, giving 32 values. These bins describe colours,
not disaster classes. See #link(<hsv>)[HSV explanation],
#link(<v-hsv>)[swatches] and #link(<v-pixel>)[actual pixel bins].

== Gradient / HOG / cell / block
<g-hog>
A gradient measures local brightness change. HOG summarises gradient
directions in small spatial cells, then normalises groups of
neighbouring cells called blocks. This code uses 16×16-pixel cells and
overlapping 2×2-cell blocks. The 1764 HOG values summarise edges, not
detected object identities. See #link(<hog>)[HOG choices and formula]
and #link(<d09>)[diagram].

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
#link(<scaler>)[worked example].

== SVM / SVC / RBF
<g-svm>
Support Vector Machine is a supervised algorithm that learns decision
boundaries from labelled numerical examples. Support Vector
Classification (`SVC`) is scikit-learn's implementation for categories.
The RBF kernel measures nonlinear similarity between feature vectors,
allowing curved class boundaries. This project subclasses `SVC` as
`SoftmaxSVC`\; the library still performs fitting. See
#link(<svm>)[SVM explanation] and #link(<d22>)[SVM diagram].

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
#link(<selection>)[candidate selection].

== Logistic regression
<g-logreg>
A supervised #strong[classification] model despite its name. It learns
class scores from weighted sums of input features; the multiclass model
uses them to distinguish categories. Unlike this RBF-SVM, its decision
boundaries in the scaled descriptor space are linear. In
`make_classifier()`, `LogisticRegression(...)` is a competing baseline
algorithm, not a metric. See
#link(<selection>)[the five-row results table].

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
#link(<scores>)[multiclass scoring].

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
probability calibration. See #link(<scores>)[scores].

== Calibration / Platt calibration
<g-calibration>
Calibration concerns whether stated probabilities agree with observed
frequencies across many examples. Platt-style calibration fits a mapping
from decision scores using labelled calibration data; multiclass
handling can add combination steps. This `SoftmaxSVC` has no fitted
calibrator: it only exponentiates scores. A high-confidence mistake
shows that confidence can fail, but alone does not prove poor
calibration. See #link(<scores>)[score interpretation].

== Precision / recall / F1
<g-f1>
Precision asks how often predictions of a class are correct; recall asks
how much of that true class was recovered. With true positives TP, false
positives FP and false negatives FN: precision = TP/(TP+FP), recall =
TP/(TP+FN), F1 = 2TP/(2TP+FP+FN). The guide works through the `fire`
class. See #link(<metrics>)[metrics].

== Macro-F1 / validation macro-F1
<g-macro-f1>
Calculate F1 separately for each class and average those F1 values with
equal class weights. "Validation" tells you #strong[which subset] was
scored. A validation macro-F1 of 0.5274 means the mean class F1 on the
validation images was 0.5274; it does not mean 52.74% of images were
correct. `select_and_train()` uses it to compare candidates. See
#link(<d24>)[worked diagram].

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
containing AIDER labels. See #link(<transfer>)[transfer learning].

== Weights / pretrained weights / parameters
<g-weights>
Learned numerical parameters controlling a model's calculations.
"ImageNet weights" means parameter values obtained from training on
ImageNet, not weights assigned to individual image files. `torchvision`
loads those starting values; AIDER training can then change them. The
new five-output head starts randomly. See
#link(<d05>)[transfer diagram].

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
#link(<v-cnn>)[actual early and late MobileNet responses]\; each
displayed tile has its own colour scale.

== Gradio / local browser interface
<g-gradio>
Gradio is a Python UI library. This app starts a local web server,
receives an uploaded PIL image in a callback, calls the loaded
classifier and updates browser components with scores and text. See
#link(<gradio-visual>)[the exact callback route]. The interface does not
provide a live drone stream or remote alarm service.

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
`Linear(1024,5)`. See #link(<cnn-route>)[CNN route].

== Transfer learning / fine-tuning
<g-transfer>
Reuse parameters learned on an earlier task, then adapt to the target
task. This project loads ImageNet weights, replaces the last layer and
trains #strong[all] layers on AIDER. Fine-tuning means updating the
reused weights too; freezing the backbone would be a different strategy.
See #link(<transfer>)[transfer section].

== Tensor / preprocessing / normalisation
<g-tensor>
A tensor is a numerical array. One CNN image is float32 `[3,224,224]`\;
a batch is `[B,3,224,224]`. Preprocessing changes pixels into the format
expected by the model. `ToTensor` converts/scales RGB bytes; `Normalize`
applies fixed ImageNet per-channel means/stds. These statistics are not
fitted on AIDER here and differ from StandardScaler on HOG/HSV features.
See #link(<cnn-route>)[CNN input].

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
#link(<training>)[training loop].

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
#link(<preparation>)[preparation].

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
#link(<inference>)[inference] and #link(<d20>)[robustness step].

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
