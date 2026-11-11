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
  abstract-title: [Abstract],
  margin: (x: 18mm,y: 19mm,),
  paper: "a4",
  font: ("Arial",),
  fontsize: 10.5pt,
  pagenumbering: "1",
  cols: 1,
  doc,
)


= Rulare și observare --- după citirea ghidului
<rulare-și-observare-după-citirea-ghidului>
Aceste comenzi sunt pregătite pentru etapa următoare. #strong[Nu au fost
executate pentru antrenarea modelelor în această sesiune.] Rularea
originală din `results/` rămâne referința. Începe cu baseline-ul pentru
M1; CNN-ul și testul final pot aștepta.

== 1. Pregătește mediul pe acest Mac
<pregătește-mediul-pe-acest-mac>
Din Terminal, intră în proiect:

```bash
cd "/Users/h1dr0g3n/pdqRepo/aia-aerial-emergency"
python3 --version
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

Folosește un Python instalat compatibil cu dependențele. Referința a
folosit Python 3.11; pe acest calculator, comanda `python` din afara
unui venv nu are versiune selectată în mise. Nu copia automat comanda cu
indexul PyTorch Linux CPU pentru macOS: instalarea standard din
requirements permite alegerea pachetelor potrivite platformei.

== 2. Creează o configurație locală, fără să suprascrii referința
<creează-o-configurație-locală-fără-să-suprascrii-referința>
```bash
cp configs/config.yaml configs/config_study.yaml
```

Editează în copie, înlocuind valorile existente din secțiunile
corespunzătoare. Nu adăuga a doua cheie `data`/`paths` în YAML:

```yaml
data:
  data_root: /Users/h1dr0g3n/pdqRepo/aia-aerial-emergency/local_data/AIDER
  download_dir: /Users/h1dr0g3n/pdqRepo/aia-aerial-emergency/local_data
  # păstrează url, md5 și image_extensions din configurația originală
paths:
  results_dir: results_study
  models_dir: models_study
  gallery_dir: results_study/gallery
# păstrează celelalte secțiuni originale
```

Ca punct de început pe laptop, poți reduce `baseline.n_jobs` și
`improved.torch_threads` la 4; notează valorile folosite. Sunt setări de
calcul, nu rezultate promise. `device: auto` alege în cod CUDA sau CPU;
nu selectează automat Apple MPS.

== 3. Teste sintetice, apoi date reale
<teste-sintetice-apoi-date-reale>
```bash
python -m pytest -v
python main.py download --config configs/config_study.yaml
python main.py check --config configs/config_study.yaml
python main.py split --config configs/config_study.yaml
python main.py baseline --config configs/config_study.yaml
```

`download` are nevoie de internet și scrie arhiva/imaginile în
directorul ales. Testele folosesc imagini artificiale: faptul că trec
verifică funcționarea componentelor, nu calitatea pe AIDER. Referința
are 13 teste trecute; află rezultatul propriei rulări.

== 4. Oprește-te și citește rezultatul fiecărei etape
<oprește-te-și-citește-rezultatul-fiecărei-etape>
#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([După], [Deschide în `results_study/`], [Întrebarea la
      care răspunzi],),
    table.hline(),
    [check], [`data_checks/data_summary.json`], [Avem 6433 imagini,
    aceleași clase, 0 corupte?],
    [check], [`data_checks/duplicate_pairs.csv`], [Care perechi au
    etichete diferite?],
    [split], [`splits/split_table.csv`, `split_report.json`], [Câte
    imagini sunt în fiecare subset? Există suprapuneri?],
    [baseline], [`metrics/baseline_val.json`], [Care candidat a
    câștigat? Care e F1 pe fiecare clasă?],
    [baseline], [`logs/baseline.log`, `timings.json`], [Cât a durat pe
    laptop și ce versiuni am folosit?],
  )]
  , kind: table
  )

Nu modifica hiperparametrii pentru a reproduce cu orice preț o anumită
cifră. Dacă apar diferențe, păstrează logul și investighează
configurația, datele și versiunile.

Pentru a regenera matricea de #strong[validare a propriei rulări], fără
test final:

```bash
python documents/learning_m1/render_validation.py --results results_study
```

Scriptul citește `baseline_val.json` și produce un SVG. Nu încarcă
modele și nu face predicții noi. Pentru prezentare, înlocuiește cifra și
figura de referință doar cu rezultatul verificat al rulării proprii și
actualizează eticheta de proveniență.

== 5. Demo și pașii următori
<demo-și-pașii-următori>
`python app/app.py --model baseline` folosește #strong[modelul original
din `models/`], nu modelul din `models_study/`. Aplicația nu are
momentan argument `--config` sau `--model-path`. Nu spune că demonstrezi
modelul reantrenat dacă ai pornit această comandă nemodificată.
Adăugarea selectării căii este o extensie mică pentru etapa de
integrare.

După alegerea variantelor pe validare: `improved`, apoi evaluarea finală
pe test pentru modelele alese. Nu rula acum `all` doar pentru
comoditate: include `evaluate` și `robustness`.

#strong[Nuanță metodologică:] repetarea unei evaluări deterministe doar
pentru verificare nu modifică matematic modelul. Problema apare dacă
rezultatele de test ghidează ulterior alegerea modelelor, pragurilor sau
hiperparametrilor. Fișierul `TEST_SET_USED.json` este o protecție
practică pe directorul de rezultate, nu o garanție globală. Păstrează
testul pentru comparația finală și documentează orice reevaluare.

== 6. Până miercuri, 11 noiembrie 2026
<până-miercuri-11-noiembrie-2026>
+ Citește ghidul §1--7 și urmărește baseline-ul în cod; explică-l cu
  propriile cuvinte.
+ Pregătește mediul, rulează check/split/baseline și compară validarea.
+ Înlocuiește în prezentare referințele cu rezultatele tale numai după
  verificare.
+ Repetă cele 10 slide-uri cu cronometru; nu citi tabelele integral.
+ Păstrează pentru întrebări definițiile metricilor, diferența
  train/val/test și transfer learning.

Aceasta este o ordine practică pentru obiectivul tău, nu obligația de a
reconstitui artificial activități în 14 jurnale.
