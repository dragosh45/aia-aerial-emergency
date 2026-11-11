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
  title: [M1 presentation --- overall assessment],
  subtitle: [20-slide deck and revised presenter notes • 8 November
2026],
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


= Overall judgement
<overall-judgement>
#strong[The deck covers the four M1 requirements. The main remaining
task is a timed rehearsal.] Its strongest evidence connects real images,
the fitted baseline, validation scores and a concrete error. Keep the
future drone application separate from the implemented module.

This reviews documents and recorded evidence, not an awarded grade or
the presenters' unobserved confidence, pronunciation or question
handling.

= Fit to the M1 rubric
<fit-to-the-m1-rubric>
`Proiect-1.pdf` p.~9 specifies ten minutes for problem, data, first
model and plan. M1 is worth 15 points total on p.~13; the four items
below have no separate point allocations.

#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([Requirement], [Where the deck demonstrates
      it], [Assessment],),
    table.hline(),
    [Problem well described], [Slides 1--3: wider application, current
    classification scope, PEAS.], [Covered. Keep the opening brief;
    drone/Pi deployment remains prospective.],
    [Data prepared], [Slides 6--8: source, five classes, imbalance,
    checks and grouped split.], [Covered with concrete counts and a
    stated event-independence limitation.],
    [First model working], [Slides 13--16: candidate fitting,
    saved-model prediction, validation selection and errors.], [Covered
    by recorded local baseline evidence. This does not claim a newly
    evaluated final test or a live Gradio capture.],
    [Realistic plan], [Slides 17--18 and 20: CNN
    reproduction/comparison, final evaluation and demonstration; slide
    19 closes the M1 result.], [Covered. Optional hardware integration
    is separated from semester commitments.],
  )]
  , kind: table
  )

= Slides: strengths and remaining risks
<slides-strengths-and-remaining-risks>
- #strong[Clear progression:] application → scope → data → baseline →
  results → next model → M1 achievements → plan. Both correct and
  incorrect predictions are shown.
- #strong[Useful illustrations:] measured histograms, HOG, the SVM path
  and actual CNN responses explain distinct stages.
- #strong[Consistent typography:] Arial throughout; exports checked for
  clipping and footer collisions.
- #strong[Pacing risk:] explain one main point per slide and reserve
  preparation answers for questions. Twenty slides leave no time to read
  every box.
- #strong[Point selectively:] slide 5's main call chain, slide 15's
  comparison chart and winner, slide 16's fire row, and slide 19's
  achievements.

= Presenter notes: what changed
<presenter-notes-what-changed>
Every slide now has #emph[Say] (quoted script), #emph[Remember] (three
dash bullets), and #emph[Possible questions / concepts] (brief answers).
Spoken text: #strong[915 words] across 20 slides. The result slide now
explains the logistic-regression and SVM comparison; a separate
achievements slide closes M1 before the plan. Detailed study
explanations remain in the learning guide.

At 110--120 words per minute, the quotes take roughly #strong[7 minutes
38 seconds to 8 minutes 19 seconds], leaving roughly two minutes for
pointing and transitions. This is an estimate, not a measured rehearsal.
Q&A answers are preparation, not additional scripted speech.

= Technical answers to keep precise
<technical-answers-to-keep-precise>
#figure(
  align(center)[#table(
    columns: (50%, 50%),
    align: (auto,auto,),
    table.header([Topic], [Accurate answer to defend],),
    table.hline(),
    [Was regression used?], [Three logistic-regression classifiers and
    two RBF-SVM candidates were fitted. The target was a scene class; no
    continuous-value regression task was performed. RBF-SVM with C = 1
    won on validation macro-F1.],
    [What ran?], [The local run prepared data and fitted five baseline
    candidates. It selected the RBF-SVM. The CNN illustration reused a
    supplied trained checkpoint.],
    [What does fire recall measure?], [37 of 78 fires were correctly
    labelled fire. Of the 41 errors, 20 became normal and 21 became
    other emergency classes. This is class recall, not a measured
    alarm-detection rate. The PEAS slide now uses that distinction.],
    [What does the score mean?], [The SVM's 0.671 is a normalised
    display score. Probability calibration has not been established.],
    [What proves CNN improvement?], [A comparison on the chosen
    validation subset and later the reserved test. One feature-map
    picture does not prove improvement.],
    [What is held out?], [The 962-image test subset was reserved by this
    local run; earlier supplied experiments already contain test
    results.],
    [What would a live demo use?], [The existing app loads supplied
    files in `models/`\; the reproduced baseline is in `models_m1/`. Do
    not describe a browser result as the reproduced model without
    checking that model selection.],
  )]
  , kind: table
  )

= Readiness for delivery
<readiness-for-delivery>
#strong[Material readiness is good; presenter readiness remains to be
demonstrated.] Each team member should be able to explain the following
without reading a paragraph:

- Trace one image through HSV/HOG, the stored scaler and SVM,
  identifying what training learned.
- Distinguish train, validation and test, and explain why the winner was
  selected with macro-F1.
- Read the fire row of the confusion matrix and explain the error
  without confusing class mistakes with missed alarms.
- Separate the working baseline, the supplied CNN demonstration, the
  next experiment and optional drone integration.
- State their own contribution accurately. The recorded run was
  assistant-executed; understanding or presenting supplied work does not
  make it independently implemented work.

Rehearse the quotes with pointing and time the whole run. If late,
shorten the histogram and feature-map commentary; preserve the result,
error, M1 achievements and plan. Then practise questions in a different
order.

If both presenters speak, agree a handover, for example after slide 8.
Choose roles according to actual contributions and preference.

= Course alignment still to confirm if not already agreed
<course-alignment-still-to-confirm-if-not-already-agreed>
The guide names MATLAB/Classification Learner; this project uses Python.
Instructor approval of that alternative is not established by these
documents; confirm the agreement if needed. Hardware is an
extension/bonus, not the current M1 result.

Read alongside #link("M1_PRESENTATION_EN.pdf")[the presentation],
#link("M1_SPEAKER_NOTES_EN.pdf")[concise speaker notes],
#link("EXECUTION_STATUS_EN.pdf")[execution status], and
#link("AIDER_LEARNING_GUIDE_EN.pdf")[the complete learning guide]. This
review and the revised teaching materials are AI-assisted.
