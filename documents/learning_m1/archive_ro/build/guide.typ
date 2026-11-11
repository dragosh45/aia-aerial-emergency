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
  title: [AIDER --- de la fișiere la predicție],
  subtitle: [Ghid de înțelegere • pregătire pentru M1],
  lang: "ro",
  abstract-title: [Rezumat],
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
  depth: 3
);

= 1. Ce trebuie să poți explica în 30 de secunde
<ce-trebuie-să-poți-explica-în-30-de-secunde>
Primim #strong[o imagine aeriană RGB] și alegem una dintre cinci clase:
clădire prăbușită, incendiu, zonă inundată, scenă normală, accident
rutier. Eticheta privește imaginea întreagă: nu desenăm chenare în jurul
obiectelor și nu colorăm fiecare pixel.

Baseline-ul transformă imaginea în #strong[1796 de numere calculate prin
reguli fixe] și învață un clasificator SVM. Modelul îmbunătățit învață
reprezentările vizuale printr-o rețea CNN, pornind de la ponderi
ImageNet. Pipeline-ul pregătește datele, antrenează, alege modelele pe
validare și salvează obiectele necesare predicției.

#strong[Pentru M1:] explici problema, datele, primul model și planul. Nu
trebuie să prezinți toate conceptele CNN în cele 10 minute. Acest ghid
explică și etapa următoare, pentru a vedea întregul proiect.

#strong[Proveniență:] proiectul a fost primit de la coleg; documentele
existente atribuie rularea de referință unui instrument AI, la 4
noiembrie 2026. Aici explicăm codul și recalculăm metrici din fișiere.
Nu am antrenat modele, descărcat date sau reprodus acea rulare.
Materialele noi sunt ajutor de studiu generat cu AI; verifică-le și
păstrează atribuirea în livrabile.

= 2. Harta mentală: trei lucruri separate
<harta-mentală-trei-lucruri-separate>
#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([Lucru], [Exemplu concret], [Ce înseamnă],),
    table.hline(),
    [Date], [`fire/fire_imageXXXX.jpg`], [Pixelii și eticheta adevărată
    folosită la antrenare.],
    [Cod + configurație], [`features.py`, `baseline.py`,
    `config.yaml`], [Rețeta de transformare și algoritmul de învățare.],
    [Model antrenat], [`model_baseline.joblib`], [Parametrii învățați,
    necesari pentru imagini noi.],
  )]
  , kind: table
  )

Un model nu este același lucru cu fișierul Python. Codul spune
#strong[cum] se calculează; modelul salvat păstrează #strong[ce a
învățat]. Un CSV nu conține modelul: conține rânduri de metadate sau
rezultate.

#figure(image("../assets/03_data_model.svg", alt: "Modelul datelor: fișiere, obiecte Python și modele salvate."),
  caption: [
    Modelul datelor: fișiere, obiecte Python și modele salvate.
  ]
)

#strong[Ordinea de citire a codului:] `main.py` →
`pipeline.step_baseline()` → `features.extract_features()` →
`baseline.make_classifier()` și `select_and_train()` →
`metrics.compute_metrics()`. Abia apoi: `datasets.py` → `transforms.py`
→ `cnn.py` → `predict.py` → `app/app.py`.

Harta tuturor modulelor și indexul funcțiilor se află în
`01_FILE_MAP_RO.md`. Inventarul fiecărui fișier original se află în
`FILE_INVENTORY.csv`.

= 3. Cum pornește și cum curge codul
<cum-pornește-și-cum-curge-codul>
#figure(image("../assets/01_code_flow.svg", alt: "Comandă, orchestrare și module specializate."),
  caption: [
    Comandă, orchestrare și module specializate.
  ]
)

La `python main.py baseline`, Python importă modulele și execută blocul
`if __name__ == "__main__"`. `main()` citește argumentele, încarcă YAML
într-un `dict` numit `cfg` și fixează seed-ul. Dicționarul `STEPS`
asociază textul `baseline` cu funcția `pipeline.step_baseline`.

```python
cfg = load_config(args.config)
# ... eventual suprascriere data_root și setare seed ...
STEPS[s](cfg)
```

Fragmentul reprezintă dispecerizarea; ramura `evaluate` transmite
suplimentar `force`. `main.py` nu implementează SVM-ul. `pipeline.py`
leagă citirea CSV-urilor, funcțiile de prelucrare, învățarea și scrierea
rezultatelor.

#strong[Separarea comenzilor contează:] `check` scrie `manifest.csv`\; o
invocare ulterioară `split` îl citește și scrie `split.csv`\; o altă
invocare `baseline` citește acel split. Legătura dintre comenzi este
adesea #strong[un fișier], nu un obiect rămas în RAM. `all` apelează
etapele 2--7 în același proces, fără download; include și evaluarea
finală, deci nu este comanda de început pentru M1.

#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([Comandă], [Funcția principală], [Citește → produce],),
    table.hline(),
    [`download`], [`step_download`], [URL + MD5 → arhivă și imagini
    externe],
    [`check`], [`step_check`], [imagini → manifest, duplicate, sumar],
    [`split`], [`step_split`], [manifest → split, tabel, verificarea
    suprapunerilor],
    [`baseline`], [`step_baseline`], [train/val → model sklearn, metrici
    de validare],
    [`improved`], [`step_improved`], [train/val → checkpoint CNN,
    istoric],
    [`evaluate`], [`step_evaluate`], [modelele alese + test → comparația
    finală],
    [`robustness`], [`step_robustness`], [test perturbat → metrici, fără
    reantrenare],
    [`gallery`], [`step_gallery`], [lista erorilor + imagini →
    miniaturi],
  )]
  , kind: table
  )

`app/app.py` este o intrare separată pentru inferență. Nu apelează
`main.py` și nu antrenează modelul când apeși butonul.

= 4. Datele: ce avem efectiv și ce lipsește
<datele-ce-avem-efectiv-și-ce-lipsește>
#figure(image("../assets/07_class_counts.svg", alt: "Distribuția claselor din manifestul salvat."),
  caption: [
    Distribuția claselor din manifestul salvat.
  ]
)

AIDER este un set de imagini pentru clasificarea scenelor aeriene de
urgență. Snapshot-ul salvat are 6433 JPEG-uri RGB: 511 collapsed
building, 521 fire, 526 flooded areas, 4390 normal, 485 traffic
incident. Aproximativ #strong[68,2% din întregul set] sunt normale.
Lățimea variază între 123 și 5184 pixeli; înălțimea între 152 și 3456.
Nu sunt detectate imagini corupte în manifest.

#strong[În acest director ai:] manifestul tuturor imaginilor, asignarea
subseturilor, modele și rezultate, 74 de miniaturi ale erorilor.
#strong[Nu ai întregul AIDER.] Calea `/home/ubuntu/aider_data/AIDER` din
configurație este calea vechiului calculator Linux; ea nu este o cale
funcțională implicită pe acest Mac.

O etichetă este răspunsul de referință. Aici provine din numele
subfolderului: un fișier din `fire/` primește eticheta `fire`. Aceasta
nu garantează că eticheta este perfectă: există două perechi cu exact
aceeași imagine în `normal` și `traffic_incident`.

#strong[Ce nu știm:] evenimentul, zborul sau locația fiecărei imagini.
Două fotografii diferite ale aceluiași dezastru pot ajunge în subseturi
diferite. Acest lucru poate face scorurile mai optimiste decât pe
evenimente complet noi.

#figure(image("../assets/10_error_examples.png", alt: "Exemple AIDER din galeria modelului îmbunătățit: etichete reale și predicții greșite. Sursa: galeria locală; AIDER, Kyrkou, Zenodo 3888300."),
  caption: [
    Exemple AIDER din galeria modelului îmbunătățit: etichete reale și
    predicții greșite. Sursa: galeria locală; AIDER, Kyrkou, Zenodo
    \3888300.
  ]
)

Acestea sunt miniaturi ale unor #strong[erori deja salvate], selectate
după eticheta adevărată. Nu sunt un eșantion aleator și nu demonstrează
performanța medie. Observă că scenele pot fi ambigue chiar și pentru om.

= 5. Manifest, duplicate și split: prevenim memorarea copiilor
<manifest-duplicate-și-split-prevenim-memorarea-copiilor>
`manifest.build_manifest()` produce câte un rând per imagine. Exemplu de
schemă, nu un rezultat nou:

```text
rel_path: fire/fire_imageXXXX.jpg
label: fire
size_bytes: numărul de octeți din JPEG
sha256: amprenta exactă a fișierului
readable: True/False
width, height, mode: proprietăți ale imaginii
phash, cluster_id, cluster_size: adăugate după verificarea duplicatelor
```

#strong[MD5 vs.~SHA-256 vs.~pHash:] MD5 verifică arhiva descărcată față
de valoarea așteptată. SHA-256 identifică fișiere identice la nivel de
octeți. pHash rezumă aspectul vizual; o versiune redimensionată ori ușor
modificată poate avea un hash perceptual apropiat chiar dacă SHA-256
diferă.

#strong[Distanță Hamming:] numărul biților diferiți. La 64 de biți,
pragul ≤4 este o regulă practică de apropiere, nu o dovadă că două scene
sunt identice. `duplicates.near_duplicate_pairs()` compară aceste
amprente. Union-find unește relațiile într-un cluster: dacă A seamănă cu
B și B cu C, toate rămân împreună, chiar dacă A și C nu au direct
distanța ≤4.

Referința salvată: #strong[2 perechi exacte + 567 aproape-duplicate],
6023 clustere, 217 clustere cu mai multe imagini, 627 de imagini în
aceste clustere. Numărul perechilor nu este numărul imaginilor
duplicate.

`grouped_stratified_split()`:

+ Determină clasa majoritară a fiecărui cluster; nu schimbă etichetele
  imaginilor.
+ Amestecă grupurile aceleiași clase folosind seed-ul.
+ Asignează grupuri întregi la train, apoi val, apoi test, după numărul
  cumulativ de imagini.
+ `check_no_leakage()` verifică intersecțiile după cale, SHA-256 și
  cluster.

Este o stratificare aproximativă printr-o regulă greedy, nu un
optimizator ce garantează procente exacte. În configurația actuală,
`train` și `val` determină împărțirea; restul devine test, deci câmpul
`split.test` nu este citit direct de algoritm.

#figure(
  align(center)[#table(
    columns: (30%, 40%, 30%),
    align: (auto,right,auto,),
    table.header([Subset], [Imagini], [Rolul său],),
    table.hline(),
    [Train], [4506], [Învață scaler-ul, clasificatorul sau ponderile
    CNN.],
    [Validation], [965], [Alege hiperparametrii/modelul/epoca; nu
    ajustează direct ponderile prin gradient.],
    [Test], [962], [Estimarea finală pentru modelele deja alese.],
  )]
  , kind: table
  )

#strong[Leakage] înseamnă că informația rezervată evaluării influențează
învățarea sau alegerile. Copii în train și test sunt un exemplu. Și
calcularea scaler-ului pe toate imaginile ar fi o formă de leakage.
Codul sklearn evită acest lucru prin `Pipeline.fit(Xtr,ytr)`.

#strong[Seed 42:] inițializează generatoarele pseudoaleatoare, pentru a
controla amestecarea și augmentările. Nu este un hiperparametru care
produce „inteligență" și nu garantează singur reproducere identică pe
orice hardware sau versiune.

= 6. Baseline: ce înseamnă efectiv „imaginea devine numere"
<baseline-ce-înseamnă-efectiv-imaginea-devine-numere>
#figure(image("../assets/04_image_to_numbers.svg", alt: "Două reprezentări numerice ale aceleiași imagini."),
  caption: [
    Două reprezentări numerice ale aceleiași imagini.
  ]
)

O imagine RGB este un tablou H×W×3. Fiecare pixel conține intensități
roșu, verde, albastru în 0…255. Baseline-ul redimensionează imaginea la
128×128 pentru ca toate descrierile să aibă aceeași lungime. Această
redimensionare poate modifica proporțiile scenei.

== 6.1 HSV: distribuția culorilor
<hsv-distribuția-culorilor>
Hue indică familia culorii; Saturation arată intensitatea culorii față
de gri; Value indică luminozitatea. Separarea ajută la descrierea
globală a culorii, dar nu înțelege obiectele.

`features.extract_features()`:

```python
img = img.convert("RGB").resize((size, size), Image.BILINEAR)
hsv = np.asarray(img.convert("HSV"))
for ch, bins in enumerate(hsv_bins):
    h, _ = np.histogram(hsv[..., ch], bins=bins, range=(0, 256))
    hists.append(h / h.sum())
```

Un bin este un interval de valori. În exemplul didactic cu 10 pixeli,
dacă 4 au nuanța în același interval, acel bin are proporția 0,4.
Histograma spune #strong[cât] din fiecare interval apare, fără să spună
#strong[unde] apare. Codul construiește trei histograme separate: 16
valori H + 8 S + 8 V = #strong[32 valori], nu 16×8×8.

== 6.2 HOG: tipare locale ale marginilor
<hog-tipare-locale-ale-marginilor>
Gradientul măsoară cât și în ce direcție se schimbă luminozitatea între
pixeli vecini. O margine de drum produce schimbări de intensitate; HOG
grupează direcțiile gradientului în histograme locale, cu contribuții
ponderate de intensitatea schimbării.

#figure(image("../assets/09_hsv_hog.svg", alt: "Calculul dimensiunii HSV + HOG."),
  caption: [
    Calculul dimensiunii HSV + HOG.
  ]
)

În implementare: grayscale 128×128 → celule 16×16 pixeli → 8×8 celule.
Un bloc acoperă 2×2 celule și se deplasează cu o celulă: 7×7 poziții.
Fiecare celulă are 9 bin-uri de orientare. Rezultă #strong[7×7×2×2×9 =
1764 valori]. Normalizarea pe bloc (`L2-Hys`) reduce influența
contrastului local.

```python
gray = np.asarray(img.convert("L"), dtype=np.float32) / 255.0
hog_vec = hog(gray, orientations=orientations,
              pixels_per_cell=(pixels_per_cell, pixels_per_cell),
              cells_per_block=(cells_per_block, cells_per_block),
              block_norm="L2-Hys", feature_vector=True)
return np.concatenate(hists + [hog_vec]).astype(np.float32)
```

#strong[Vectorul final:] 32 + 1764 = #strong[1796 numere float32].
Acestea sunt caracteristici ale imaginii, nu probabilități ale claselor.
Pentru 4506 imagini: `Xtr.shape == (4506,1796)`. `ytr.shape == (4506,)`
conține etichetele numerice.

== 6.3 StandardScaler și SVM: unde are loc învățarea
<standardscaler-și-svm-unde-are-loc-învățarea>
Caracteristicile pot avea intervale diferite. `StandardScaler` învață
media și deviația standard pe fiecare coloană de train și aplică
`(x - media_train) / std_train` și pe val/test. Nu recalculează
statistici din validare.

SVM-ul învață granițe de decizie în spațiul caracteristicilor. O
analogie cu două numere este o hartă cu axele „proporție de roșu" și
„densitate de margini"; aici există 1796 de coordonate. Kernel-ul RBF
modelează similaritatea neliniară între vectori. SVM-ul nu este un set
de reguli precum „dacă e roșu, e incendiu".

```python
clf = SoftmaxSVC(C=C, kernel="rbf", gamma="scale",
                class_weight="balanced", random_state=seed)
return Pipeline([("scaler", StandardScaler()), ("clf", clf)])
```

`C` controlează compromisul dintre penalizarea erorilor de train și
regularizare. Un C mai mare pune mai mult accent pe corectarea erorilor
de train; nu garantează rezultate mai bune pe imagini noi.
`class_weight="balanced"` mărește costul erorilor pe clase rare, fără să
genereze imagini suplimentare. SVC folosește intern clasificări perechi
de clase; ieșirea standard `decision_function` este prezentată în cinci
scoruri tip one-vs-rest.

#strong[Scorurile baseline-ului:] clasa `SoftmaxSVC` suprascrie
`predict()` cu argmax al scorurilor de decizie și transformă aceste
scoruri în softmax pentru UI. Nu este calibrare Platt. Un softmax are
suma 1; această proprietate nu îl face automat o probabilitate
calibrată.

== 6.4 Cele cinci încercări și alegerea modelului
<cele-cinci-încercări-și-alegerea-modelului>
#figure(image("../assets/02_baseline_calls.svg", alt: "Apelurile reale ale comenzii baseline."),
  caption: [
    Apelurile reale ale comenzii baseline.
  ]
)

```python
pipe = make_classifier(cand["model"], float(cand["C"]), seed).fit(Xtr, ytr)
f1 = f1_score(yva, pipe.predict(Xva), average="macro")
```

`fit` învață din train; `predict` calculează răspunsuri; `f1_score`
compară răspunsurile cu etichetele ascunse modelului. Bucla repetă acest
lucru pentru cinci candidați și păstrează obiectul cu macro-F1 maxim pe
val. Nu există un refit final pe train+val în implementarea actuală.

#figure(
  align(center)[#table(
    columns: 2,
    align: (auto,right,),
    table.header([Candidat], [Validation macro-F1],),
    table.hline(),
    [Logistic regression C=0,01], [0,5274],
    [Logistic regression C=0,1], [0,5139],
    [Logistic regression C=1], [0,4972],
    [RBF-SVM C=1 --- ales], [#strong[0,6175]],
    [RBF-SVM C=10], [0,5777],
  )]
  , kind: table
  )

Acestea sunt rezultate #strong[de referință salvate], nu rezultate noi
ale utilizatorului. Regresia logistică este un alt clasificator care
învață ponderi pentru clase; „regression" din nume nu înseamnă că
prezice o mărime continuă în acest caz.

= 7. Metricile: citește o eroare înainte să citești scorul global
<metricile-citește-o-eroare-înainte-să-citești-scorul-global>
Matricea de confuzie are #strong[adevărul pe rânduri] și
#strong[predicția pe coloane]. Diagonala conține răspunsurile corecte.
Suportul clasei este suma rândului.

#figure(image("../assets/08_baseline_validation.svg", alt: "Matricea de validare, derivată din baseline_val.json fără reevaluare."),
  caption: [
    Matricea de validare, derivată din baseline\_val.json fără
    reevaluare.
  ]
)

Pentru clasa `fire`: #strong[37] incendii prezise corect, #strong[78]
incendii reale, #strong[64] predicții totale „fire".

- #strong[Recall:] dintre incendiile reale, câte am găsit?
  `37/78 = 0,4744`.
- #strong[Precision:] dintre predicțiile „fire", câte sunt incendii?
  `37/64 = 0,5781`.
- #strong[F1:] echilibrează cele două:
  `2PR/(P+R) = 2×37/(78+64) = 0,5211`.
- #strong[Accuracy:] răspunsurile corecte ale tuturor claselor / toate
  imaginile: `740/965 = 0,7668`.
- #strong[Macro-F1:] calculează F1 pe fiecare dintre cele 5 clase, apoi
  media simplă: `0,6175`.

Un clasificator care răspunde mereu „normal" ar avea pe
#strong[validare] `659/965 = 0,6829` accuracy, dar macro-F1 aproximativ
#strong[0,1623]. Nu învață să găsească urgențele. De aceea accuracy
singură poate induce în eroare. Macro-F1 nu este F1 calculat doar pentru
o clasă și nici media ponderată după numărul imaginilor.

`metrics.compute_metrics()` apelează funcțiile sklearn și construiește
un dicționar cu `n`, `accuracy`, `macro_f1`, `per_class`,
`confusion_matrix`. Se folosește atât pentru val, cât și pentru test;
subsetul este ales de funcția din pipeline.

#strong[Erori importante în validare:] 20 de incendii, 23 de inundații,
13 clădiri prăbușite și 25 de accidente sunt prezise „normal":
#strong[81 urgențe ratate]. 93 imagini normale sunt prezise ca urgențe.
Restul de 51 greșeli sunt între clase de urgență; total 225 greșeli.
Aceste numere se pot recalcula direct din matrice.

= 8. Transfer learning, fără sărim peste explicația importantă
<transfer-learning-fără-sărim-peste-explicația-importantă>
#figure(image("../assets/05_transfer_learning.svg", alt: "Ponderi preantrenate, strat nou și bucla de învățare."),
  caption: [
    Ponderi preantrenate, strat nou și bucla de învățare.
  ]
)

O rețea neuronală are #strong[arhitectură] (straturi și conexiuni) și
#strong[parametri] (ponderi și bias-uri). Un neuron calculează o sumă
ponderată și aplică o funcție de activare. Într-un CNN, un filtru de
convoluție este aplicat în multe poziții ale imaginii folosind aceleași
ponderi. Produce o hartă de activare; straturile următoare combină
tipare. Interpretarea „margini → texturi → structuri" este utilă ca
intuiție, nu o etichetare garantată a fiecărui filtru.

#strong[Transfer learning:] refolosim ponderi care au învățat tipare pe
altă sarcină, aici ImageNet. Nu transferăm fotografiile ImageNet în
AIDER și nu copiem etichetele sale în cele cinci clase.

În `cnn.build_model()` chiar se întâmplă două lucruri distincte:

```python
m = models.mobilenet_v3_small(
    weights=models.MobileNet_V3_Small_Weights.IMAGENET1K_V1 if pretrained else None)
m.classifier[3] = nn.Linear(m.classifier[3].in_features, num_classes)
```

Prima linie încarcă arhitectura și ponderile ImageNet. A doua
înlocuiește ultimul strat: din #strong[1024 intrări → 1000 clase
ImageNet] devine #strong[1024 intrări → 5 clase AIDER]. Stratul nou
pornește cu parametri aleatori, fiindcă nu există o corespondență
directă între cele două liste de clase. Blocurile vizuale precedente își
păstrează inițial ponderile preantrenate.

#strong[Ce se reantrenează în proiect:] toate straturile. În
`train_model()` se creează `AdamW(model.parameters(), ...)`, fără
`requires_grad=False` pe backbone. Aceasta este #strong[full
fine-tuning], nu varianta cu extractor înghețat și doar capul antrenat.
Fișierul de configurație alege opțiunile; implementarea conceptului este
în `cnn.py`.

Numărul de parametri cu capul de cinci clase este 1.522.981, conform
logului salvat. Un parametru este un număr învățat, nu o imagine și nu
un neuron numărat direct.

== 8.1 Cum ajunge o imagine la rețea
<cum-ajunge-o-imagine-la-rețea>
`AerialDataset` păstrează căile și etichetele numerice. `__getitem__(i)`
întoarce `(tensor_imagine, eticheta)`. `DataLoader` grupează aceste
perechi în batch-uri și le amestecă doar pentru train.

#figure(
  align(center)[#table(
    columns: (50%, 50%),
    align: (auto,auto,),
    table.header([Etapă], [Reprezentare],),
    table.hline(),
    [JPEG deschis], [PIL RGB, H×W pixeli],
    [Resize/cache], [PIL RGB, 224×224],
    [Augmentare train], [Crop, flips, rotație și variații de culoare],
    [`ToTensor()`], [float32 `[3,224,224]`, valori inițial în 0…1],
    [`Normalize()`], [`(valoare - mean[channel]) / std[channel]`\; poate
    produce valori negative],
    [Batch train], [`x: [B,3,224,224]`, `y: [B]` cu ID-uri 0…4],
    [Rețea], [logits `[B,5]` --- cinci scoruri brute per imagine],
  )]
  , kind: table
  )

`B=32` de obicei; ultimul batch poate fi mai mic (`drop_last=False`).
Eticheta nu intră ca al patrulea canal în imagine. Normalizarea ImageNet
și StandardScaler sunt operații diferite pe reprezentări diferite.

#strong[Augmentarea] generează versiuni ale imaginilor de train în
timpul citirii, fără a schimba numărul rândurilor din CSV. Intenția este
să învățăm tipare care rezistă la variații. Poate și elimina detalii
relevante; nu este automat benefică pentru orice scenă. Pe val/test se
folosesc transformări deterministe.

#strong[Detaliu real al codului:] loader-ul cache-uiește PIL-uri deja
redimensionate, apoi transformarea de evaluare face încă un resize la
aceeași dimensiune. Demo-ul redimensionează direct imaginea originală.
Rețeta urmărește aceeași dimensiune și normalizare, dar nu am verificat
egalitatea numerică exactă. Augmentarea se aplică peste imaginea deja
redimensionată din cache.

== 8.2 Ce înseamnă o epocă și de ce există patru operații
<ce-înseamnă-o-epocă-și-de-ce-există-patru-operații>
O epocă înseamnă o trecere prin setul de train, în batch-uri. Modelul nu
învață dintr-un simplu apel `model(x)`. Învățarea apare prin combinația:

```python
opt.zero_grad()                  # șterge gradienții vechi
loss = criterion(model(x), y)     # forward + comparație cu etichetele
loss.backward()                  # calculează gradienții
opt.step()                       # AdamW modifică parametrii
```

Logits sunt scoruri fără constrângerea sumei 1. `CrossEntropyLoss`
primește direct logits și etichetele întregi; gestionează intern
transformarea necesară. #strong[Nu aplicăm softmax înainte de această
pierdere.] Softmax este folosit la predicție și evaluare pentru scoruri
normalizate.

Gradienții descriu sensibilitatea pierderii față de parametri.
`backward()` îi calculează; `step()` îi folosește pentru schimbarea
parametrilor. Learning rate controlează scara actualizărilor. AdamW are
o regulă adaptivă și weight decay; schema cosine schimbă rata pe
parcursul epocilor.

Clasele rare primesc ponderi în pierdere: `n / (k*n_c)`. De exemplu, în
train, `fire` are greutate aproximativ 2,47, iar `normal` 0,293. Acestea
măresc importanța relativă a erorilor pe clasele rare; nu sunt
probabilități și nu garantează recall mare.

== 8.3 Validare, overfitting și checkpoint
<validare-overfitting-și-checkpoint>
`predict_loader()` are `@torch.no_grad()` și apelează `model.eval()`: nu
calculează gradienți și schimbă modul straturilor precum dropout și
batch normalization. După fiecare epocă, codul compară macro-F1 pe
validare. La îmbunătățire copiază `state_dict`\; după patru epoci
consecutive fără îmbunătățire oprește antrenarea și restaurează cea mai
bună copie.

Overfitting înseamnă că potrivirea pe train nu se traduce în performanță
pe date nevăzute. Pierderea train în scădere și validarea stagnantă sunt
un indiciu; train loss și validation F1 au scări și definiții diferite,
deci distanța numerică dintre ele nu este o măsură directă a
overfitting-ului.

În referință, epoca 11 are macro-F1 de validare 0,9427; se rulează 15
epoci, apoi se păstrează ponderile de la 11. Acest rezultat CNN este
context pentru studiul întregului proiect, nu punctul central al
prezentării M1.

= 9. Inferență: ce face butonul aplicației
<inferență-ce-face-butonul-aplicației>
#figure(image("../assets/06_inference.svg", alt: "Un model salvat primește o imagine nouă."),
  caption: [
    Un model salvat primește o imagine nouă.
  ]
)

`Predictor` încarcă o singură dată modelul la pornire. Pentru baseline,
bundle-ul are scaler+SVM, clasele și parametrii descriptorului. Pentru
CNN, `load_cnn()` reconstruiește arhitectura fără download ImageNet,
apoi încarcă ponderile AIDER din `state_dict`.

La click: `run(img)` → `pred.predict(img)` → `predict_proba(img)` →
preprocesare → model → scoruri → `argmax` → numele clasei. Dicționarul
rezultat conține `label`, `score`, `probabilities`, `warning`. Numele
câmpului `probabilities` nu dovedește calibrare.

#strong[Calibrare:] între exemplele cărora le dăm scor aproape de 0,8,
aproximativ 80% ar trebui să fie corecte, dacă vorbim despre acea
interpretare probabilistă și condițiile evaluate. Suma 1 a scorurilor nu
dovedește acest lucru. O predicție greșită cu scor mare arată că scorul
mare poate greși; singură nu demonstrează matematic lipsa calibrării.
Evaluarea calibrării nu este implementată în proiect.

Încercarea originală cu SVM calibrat a performat slab și a fost
înlocuită înainte de evaluarea finală. Explicația „din cauza
dezechilibrului" este o ipoteză din documente, nu o cauză izolată și
demonstrată experimental.

== 9.1 Robustețe și timp de inferență
<robustețe-și-timp-de-inferență>
Robustețea verifică sensibilitatea la modificări ale aceleiași imagini.
`corruption_fn()` construiește o funcție PIL pentru blur gaussian,
luminozitate sau recomprimare JPEG; `step_robustness()` face predicții
pe testul perturbat și compară macro-F1 cu varianta curată. Nu
antrenează din nou modelul. Acest test sintetic nu înlocuiește evaluarea
pe imagini independente din alte evenimente.

Latența înseamnă timpul pe imagine pentru încărcare, preprocesare și
predicție, fără timpul de pornire/încărcare inițială a modelului.
`_time_inference()` măsoară o medie pe 200 imagini, batch 1, pe CPU.
Valorile din referință depind de hardware și nu sunt garanții pe laptop.
Aceste concepte aparțin în principal etapelor de după M1.

= 10. Ce păstrăm pentru întrebări, ce spunem pe slide
<ce-păstrăm-pentru-întrebări-ce-spunem-pe-slide>
#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([Concept], [În cele 10 minute], [Pentru întrebări],),
    table.hline(),
    [Sarcină, clase, utilizator], [O imagine → una din cinci clase;
    asistă operatorul.], [Clasificare vs.~detecție/segmentare; PEAS.],
    [Date și split], [6433 imagini, normal dominant,
    4506/965/962.], [Metadate, pHash, union-find, stratificare
    aproximativă.],
    [Baseline], [HSV + HOG → scaler → SVM; 1796
    caracteristici.], [Formula HOG, RBF, C, class weights, schema
    obiectelor.],
    [Validare], [Macro-F1 0,6175 și o confuzie concretă, ca
    referință.], [Precision/recall/F1 cu 37/78 incendii.],
    [Transfer learning], [Următorul model: refolosim ponderi și adaptăm
    la cinci clase.], [Cap nou, fine-tuning complet, tensori și
    gradient.],
    [Limite și plan], [Evenimente necunoscute; reproducere și comparație
    pe validare.], [Calibrare, seed-uri, date noi, robusteză.],
  )]
  , kind: table
  )

M1 nu cere o demonstrație Gradio completă: aceasta aparține integrării
și M2. O comandă baseline și dovada rezultatelor proprii, când există,
susțin afirmația că primul model funcționează. În acest pachet,
rezultatele sunt marcate ca referință până la reproducere.

== Verifică-te fără să citești răspunsul
<verifică-te-fără-să-citești-răspunsul>
+ Unde se calculează cei 1796 de descriptori și cine îi folosește?
+ De ce nu facem `fit` pe `Xva`? Ce ar însemna calcularea scaler-ului pe
  tot setul?
+ De ce folosim macro-F1 dacă avem deja accuracy?
+ Ce înseamnă o celulă din matricea de confuzie în afara diagonalei?
+ Ce rămâne din modelul ImageNet și ce strat se înlocuiește?
+ Care linie actualizează ponderile: `backward` sau `step`?
+ Unde găsești imaginile originale? Sunt ele în fișierul `.pt`?
+ De ce inferența repetată nu înseamnă reantrenare?

#strong[Răspunsuri scurte:] 1 features.py/SVM; 2 ar influența modelul cu
informație de evaluare; 3 clasele rare trebuie să conteze egal; 4 o
confuzie adevăr→predicție; 5 ponderile vizuale, capul final nou; 6 step;
7 în data\_root extern, nu în checkpoint; 8 nu există backward/step.

= 11. Surse și limitele acestui ghid
<surse-și-limitele-acestui-ghid>
Explicațiile specifice sunt derivate din codul local și din
JSON/CSV-urile salvate. Diagramele sunt realizate pentru acest proiect;
CosmosAI a fost consultat ca referință de organizare vizuală, fără
copierea conținutului privat. `Proiect-1.pdf`, pag. 9 și 13: conținutul
și grila M1; pag. 14: utilizarea AI. Acestea sunt cerințe ale cursului,
nu instrucțiuni de executat automat de asistent.

Pentru aprofundare, documentație primară:

- #link("https://docs.pytorch.org/tutorials/beginner/transfer_learning_tutorial.html")[PyTorch: transfer learning, fine-tuning și feature extraction].
- #link("https://scikit-image.org/docs/stable/auto_examples/features_detection/plot_hog.html")[scikit-image: HOG și normalizarea blocurilor].
- #link("https://scikit-learn.org/stable/modules/generated/sklearn.svm.SVC.html")[scikit-learn: SVC, C, class weights și scoruri].
- #link("https://zenodo.org/records/3888300")[AIDER: înregistrarea sursă și arhiva].

Nu este o verificare independentă a provenienței tuturor rezultatelor
originale. Verificările actuale confirmă consistența fișierelor și
formulelor, fără executarea modelelor.
