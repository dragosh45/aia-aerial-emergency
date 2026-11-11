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


= File and folder map
<file-and-folder-map>
One or two lines per source module. Every original artifact is listed in
`FILE_INVENTORY.csv`.

```text
aia_aerial_emergency/
├── main.py + configs/    command dispatch + settings
├── data/                 source notes/downloader, not the complete image dataset
├── functions/            preparation, features, models, metrics and orchestration
├── models/               fitted model bundles/checkpoints
├── app/                  separate local Gradio interface
├── results/              saved reference artifacts and evidence
├── tests/                unit and synthetic pipeline tests
└── documents/            original plans/report + this English learning package
```

== Source files: what and why
<source-files-what-and-why>
#figure(
  align(center)[#table(
    columns: (50%, 50%),
    align: (auto,auto,),
    table.header([File], [Responsibility / reason],),
    table.hline(),
    [`main.py`], [CLI entry point: parse inputs, load settings, seed
    generators and dispatch stages.],
    [`README.md`], [Original overview, installation instructions,
    commands and reference results.],
    [`LOG.md`], [Original team log; weekly activity fields are still
    templates.],
    [`RUN_EVIDENCE.md`], [Provenance, environment, commands, timing and
    failed attempts of the supplied run.],
    [`requirements.txt`], [Python dependencies and minimum version
    constraints.],
    [`.gitignore`], [Excludes raw data, caches and generated galleries
    from version control.],
    [`configs/config.yaml`], [Default data/output paths, seed, split,
    feature settings and model hyperparameters.],
    [`app/app.py`], [Separate local Gradio entry point; loads a saved
    model and classifies uploaded images.],
    [`data/README.md`], [Original AIDER source, class descriptions,
    citations and dataset limitations.],
    [`data/download_aider.py`], [Alternative CLI entry for downloading
    and verifying the dataset archive.],
    [`models/README.md`], [Describes saved artifacts, metadata and
    alphabetical class order.],
    [`models/model_baseline.joblib`], [Fitted sklearn scaler/classifier
    plus classes and HSV/HOG feature settings.],
    [`models/model_improved.pt`], [CNN state\_dict plus architecture,
    class names and image-size metadata.],
    [`functions/__init__.py`], [Marks functions as a Python package.],
    [`functions/utils.py`], [Read YAML, resolve output paths, seed
    generators, write JSON/logs and capture environment.],
    [`functions/download.py`], [Download AIDER.zip, check its MD5 and
    extract class folders.],
    [`functions/manifest.py`], [Scan images for paths, labels,
    dimensions, readability and exact file hashes.],
    [`functions/duplicates.py`], [Compute exact/perceptual matches and
    join them into union-find clusters.],
    [`functions/split.py`], [Assign whole clusters to subsets and check
    overlaps; approximate class stratification.],
    [`functions/features.py`], [PIL image -\> HSV histograms and HOG -\>
    1796-value NumPy descriptor.],
    [`functions/baseline.py`], [Create fresh scaler/classifier
    candidates, fit on train and select using validation F1.],
    [`functions/cnn.py`], [Construct MobileNet/EfficientNet, fine-tune,
    validate and save/restore model weights.],
    [`functions/datasets.py`], [Paths -\> PIL images -\> tensor/label
    pairs -\> PyTorch DataLoader batches.],
    [`functions/transforms.py`], [Train-only augmentation; evaluation
    resize/normalisation; robustness corruptions.],
    [`functions/metrics.py`], [Accuracy, macro-F1, per-class metrics and
    saved plots.],
    [`functions/pipeline.py`], [Orchestrate each stage and persist its
    artifacts under configured output directories.],
    [`functions/predict.py`], [Predictor loads a fitted model and
    returns class, scores and warning for one image.],
    [`functions/synthetic.py`], [Create artificial images for tests;
    these are not AIDER observations.],
    [`documents/report/build_pdf.py`], [Build the original report
    through pandoc and Playwright/Chromium.],
    [`documents/report/make_figures.py`], [Create original report
    figures from saved experiment metrics.],
    [`documents/report/report.css`], [HTML/PDF styles for the original
    technical report.],
  )]
  , kind: table
  )

== Function navigation
<function-navigation>
Line numbers are generated from the currently annotated code.
`Class.method` denotes an instance method. They are navigation aids, not
the execution order. Start with main flow in the learning guide.

#figure(
  align(center)[#table(
    columns: 3,
    align: (auto,auto,auto,),
    table.header([Module], [Function / class], [Line],),
    table.hline(),
    [`main.py`], [`main`], [36],
    [`functions/baseline.py`], [`SoftmaxSVC`], [16],
    [`functions/baseline.py`], [`SoftmaxSVC.predict_proba`], [24],
    [`functions/baseline.py`], [`SoftmaxSVC.predict`], [31],
    [`functions/baseline.py`], [`make_classifier`], [36],
    [`functions/baseline.py`], [`select_and_train`], [48],
    [`functions/baseline.py`], [`save_baseline`], [70],
    [`functions/baseline.py`], [`load_baseline`], [75],
    [`functions/baseline.py`], [`predict_proba`], [80],
    [`functions/cnn.py`], [`build_model`], [14],
    [`functions/cnn.py`], [`get_device`], [28],
    [`functions/cnn.py`], [`class_weights`], [35],
    [`functions/cnn.py`], [`predict_loader`], [43],
    [`functions/cnn.py`], [`train_model`], [53],
    [`functions/cnn.py`], [`save_cnn`], [104],
    [`functions/cnn.py`], [`load_cnn`], [109],
    [`functions/datasets.py`], [`load_rgb`], [16],
    [`functions/datasets.py`], [`AerialDataset`], [22],
    [`functions/datasets.py`], [`AerialDataset.__init__`], [30],
    [`functions/datasets.py`], [`AerialDataset._load`], [44],
    [`functions/datasets.py`], [`AerialDataset.__len__`], [48],
    [`functions/datasets.py`], [`AerialDataset.__getitem__`], [51],
    [`functions/datasets.py`], [`_worker_init`], [57],
    [`functions/datasets.py`], [`make_loader`], [61],
    [`functions/download.py`], [`md5_file`], [10],
    [`functions/download.py`], [`download_and_extract`], [19],
    [`functions/duplicates.py`], [`UnionFind`], [13],
    [`functions/duplicates.py`], [`UnionFind.__init__`], [16],
    [`functions/duplicates.py`], [`UnionFind.find`], [19],
    [`functions/duplicates.py`], [`UnionFind.union`], [25],
    [`functions/duplicates.py`], [`phash_of`], [31],
    [`functions/duplicates.py`], [`compute_phashes`], [37],
    [`functions/duplicates.py`], [`_hex_to_bits`], [43],
    [`functions/duplicates.py`], [`near_duplicate_pairs`], [49],
    [`functions/duplicates.py`], [`find_duplicate_clusters`], [65],
    [`functions/duplicates.py`], [`duplicate_summary`], [100],
    [`functions/features.py`], [`extract_features`], [12],
    [`functions/features.py`], [`_one`], [32],
    [`functions/features.py`], [`feature_params`], [39],
    [`functions/features.py`], [`extract_many`], [50],
    [`functions/manifest.py`], [`sha256_file`], [14],
    [`functions/manifest.py`], [`find_class_dirs`], [23],
    [`functions/manifest.py`], [`check_image`], [36],
    [`functions/manifest.py`], [`_row`], [48],
    [`functions/manifest.py`], [`build_manifest`], [60],
    [`functions/manifest.py`], [`class_names`], [75],
    [`functions/metrics.py`], [`compute_metrics`], [15],
    [`functions/metrics.py`], [`per_class_table`], [29],
    [`functions/metrics.py`], [`plot_confusion`], [35],
    [`functions/metrics.py`], [`plot_class_distribution`], [59],
    [`functions/metrics.py`], [`plot_history`], [73],
    [`functions/pipeline.py`], [`_p`], [27],
    [`functions/pipeline.py`], [`_logger`], [38],
    [`functions/pipeline.py`], [`_load_split`], [42],
    [`functions/pipeline.py`], [`_paths`], [48],
    [`functions/pipeline.py`], [`_timing`], [53],
    [`functions/pipeline.py`], [`step_download`], [62],
    [`functions/pipeline.py`], [`step_check`], [70],
    [`functions/pipeline.py`], [`step_split`], [105],
    [`functions/pipeline.py`], [`step_baseline`], [129],
    [`functions/pipeline.py`], [`step_improved`], [159],
    [`functions/pipeline.py`], [`_baseline_test_probs`], [191],
    [`functions/pipeline.py`], [`_cnn_test_probs`], [197],
    [`functions/pipeline.py`], [`_time_inference`], [207],
    [`functions/pipeline.py`], [`step_evaluate`], [231],
    [`functions/pipeline.py`], [`step_robustness`], [276],
    [`functions/pipeline.py`], [`step_gallery`], [303],
    [`functions/predict.py`], [`Predictor`], [19],
    [`functions/predict.py`], [`Predictor.__init__`], [22],
    [`functions/predict.py`], [`Predictor.predict_proba`], [36],
    [`functions/predict.py`], [`Predictor.predict`], [43],
    [`functions/split.py`], [`grouped_stratified_split`], [8],
    [`functions/split.py`], [`check_no_leakage`], [45],
    [`functions/split.py`], [`split_table`], [57],
    [`functions/synthetic.py`], [`_make`], [14],
    [`functions/synthetic.py`], [`make_synthetic_dataset`], [30],
    [`functions/transforms.py`], [`train_transform`], [13],
    [`functions/transforms.py`], [`eval_transform`], [28],
    [`functions/transforms.py`], [`gaussian_blur`], [33],
    [`functions/transforms.py`], [`brightness`], [38],
    [`functions/transforms.py`], [`jpeg_compress`], [43],
    [`functions/transforms.py`], [`corruption_fn`], [51],
    [`functions/utils.py`], [`load_config`], [19],
    [`functions/utils.py`], [`resolve_paths`], [29],
    [`functions/utils.py`], [`set_seed`], [38],
    [`functions/utils.py`], [`get_logger`], [55],
    [`functions/utils.py`], [`save_json`], [75],
    [`functions/utils.py`], [`load_json`], [82],
    [`functions/utils.py`], [`environment_info`], [88],
    [`app/app.py`], [`build_demo`], [17],
  )]
  , kind: table
  )

== Original documents and generated results
<original-documents-and-generated-results>
#figure(
  align(center)[#table(
    columns: (50%, 50%),
    align: (auto,auto,),
    table.header([Group], [Role],),
    table.hline(),
    [`documents/00_*`, `01_*`], [Compliance matrix and W1--W14 plan;
    plans are not proof of completed work.],
    [`W01_*`, `W02_*`, `W03_*`], [Original team sheet, problem
    background and specification/PEAS draft.],
    [`M1_*`, `M2_*`, `W14_*`, `Scenariu_video_*`], [Original
    milestone/defence/video outlines.],
    [`documents/logs/W01.md` … `W14.md`], [Fourteen weekly templates,
    not recorded execution evidence.],
    [`documents/logs/AI_TOOL_RUN_*`], [Attribution of the original
    AI-tool reference run, distinct from team work.],
    [`results/data_checks/`], [6433-row manifest; 569 duplicate pairs;
    empty corrupted-images table; summary JSON.],
    [`results/splits/`], [6433 subset assignments, count table and
    zero-overlap report.],
    [`results/metrics/`], [Model selection, histories, validation/test
    metrics, errors, robustness, timing and test-use guard.],
    [`results/figures/`, `documents/report/figures/`], [Original report
    charts; test confusion matrices differ from validation matrices.],
    [`results/gallery/`], [40 baseline and 34 improved error thumbnails,
    not the full dataset.],
    [`results/logs/`], [Stage logs; attempt1 retains earlier
    unsuccessful attempts.],
  )]
  , kind: table
  )

The outer report PDF and two confusion PNGs are identical copies of
their project versions. `AIA_*_Ghid.pdf` is the original Romanian
guide/plan. `.obsidian/` is vault configuration. Original
colleague-supplied documents are not rewritten here; this package is the
English explanation of them.
