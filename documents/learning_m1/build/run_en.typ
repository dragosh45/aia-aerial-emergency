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
  title: [Run and observe --- after understanding the flow],
  subtitle: [English commands guide • separate outputs • baseline first
for M1],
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


= 1. What has and has not been run
<what-has-and-has-not-been-run>
The commands below are a manual reproduction recipe. A local assisted
run has now been completed using configs/config\_m1.yaml, results\_m1/
and models\_m1/; see LOCAL\_RUN\_WALKTHROUGH\_EN.pdf for its recorded
evidence. `results/` remains supplied reference evidence. For M1, run
preparation and baseline; CNN/final-test execution can wait until
choices are settled.

= 2. Prepare a local Python environment
<prepare-a-local-python-environment>
From Terminal:

```bash
cd "/Users/h1dr0g3n/pdqRepo/aia-aerial-emergency"
python3 --version
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

Use a Python version compatible with the required packages; the
reference used Python 3.11. Outside a venv, `python` on this Mac
previously had no mise version selected. Standard package installation
is appropriate to the platform; do not blindly copy the Linux-only CPU
package-index command into macOS setup.

= 3. Create a separate local config
<create-a-separate-local-config>
```bash
cp configs/config.yaml configs/config_study.yaml
```

Edit existing values in the copy; do not append duplicate YAML sections.
Keep all unspecified settings from the original:

```yaml
data:
  data_root: /Users/h1dr0g3n/pdqRepo/aia-aerial-emergency/local_data/AIDER
  download_dir: /Users/h1dr0g3n/pdqRepo/aia-aerial-emergency/local_data
  # Keep the original url, md5 and image_extensions in this same data section.
paths:
  results_dir: results_study
  models_dir: models_study
  gallery_dir: results_study/gallery
```

These are local paths inside the current workspace. The full images will
occupy additional disk space. You can initially choose
`baseline.n_jobs: 4` and `improved.torch_threads: 4` for a laptop;
record the settings. `device: auto` selects CUDA or CPU in this code,
not automatic Apple MPS.

= 4. Run preparation, then baseline --- separately
<run-preparation-then-baseline-separately>
```bash
python -m pytest -v
python main.py download --config configs/config_study.yaml
python main.py check --config configs/config_study.yaml
python main.py split --config configs/config_study.yaml
python main.py baseline --config configs/config_study.yaml
```

The synthetic tests validate software plumbing, not AIDER accuracy. The
original test-output file records 13 passing tests; observe your actual
current result. Download requires internet. `baseline` itself will not
execute download/check/split if their inputs are missing.

= 5. Pause after each command and inspect its evidence
<pause-after-each-command-and-inspect-its-evidence>
#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([After], [Open under `results_study/`], [Question],),
    table.hline(),
    [check], [`data_checks/data_summary.json`], [Same 6433 readable
    images and class counts?],
    [check], [`data_checks/duplicate_pairs.csv`], [Which pairs have
    conflicting class labels?],
    [split], [`splits/split_table.csv`, `split_report.json`], [Correct
    class/subset counts; any overlap?],
    [baseline], [`metrics/baseline_val.json`], [Which candidate won, and
    what are its class errors?],
    [baseline], [`logs/baseline.log`, `timings.json`], [Actual
    timing/settings on this laptop?],
  )]
  , kind: table
  )

Do not keep changing settings merely to force a specific published
score. Preserve logs and investigate data/config/version differences.
Saved validation macro-F1 is a measured result, not a target value to
insert manually.

Create an SVG of #strong[your saved validation] matrix, without touching
test or loading models:

```bash
python documents/learning_m1/render_validation.py --results results_study
```

It reads `baseline_val.json` and writes
`figures/baseline_validation_study.svg`. Update presentation numbers,
charts and provenance labels together after verifying your run.

= 6. App caveat and later stages
<app-caveat-and-later-stages>
`python app/app.py --model baseline` loads the original model under
`models/`. The current app has no `--config` or `--model-path`\; it will
not automatically use `models_study/`. Do not label that demo as your
newly trained artifact. Selecting a custom model path is a later
integration extension.

After comparing variants on validation, run `improved` and then the
final evaluation for the already chosen models. Avoid `all` as a
convenient first command for M1: it includes final test use and
robustness. `all` excludes download, gallery and the app.

Repeated deterministic evaluation for verification does not itself
change weights. The methodological risk is using test outcomes to choose
models, thresholds or settings. The test-use guard is local to a results
directory; keep the held-out test role and document any exceptions.

= 7. Practical preparation order
<practical-preparation-order>
+ Read the main flow and baseline chapters; explain settings, data
  dependencies and the classifier aloud.
+ Prepare the environment; run check/split/baseline with separate
  outputs.
+ Inspect the actual validation matrix and candidate table, then update
  the English slides.
+ Rehearse the 17-slide M1 deck with its timed English notes.
+ Keep transfer-learning details and the glossary ready for questions.

This is a practical route to your presentation, not a request to invent
fourteen weeks of log entries. The original course uses MATLAB; if
Python acceptance has not already been agreed, that remains an item to
confirm with the instructor.
