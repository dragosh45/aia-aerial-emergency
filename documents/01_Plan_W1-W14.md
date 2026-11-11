# 01 – Plan de lucru W1–W14 (pas cu pas, pe săptămâni și pe membri)

**Proiect:** Clasificarea cu ajutorul inteligenței artificiale a situațiilor de urgență din imagini aeriene (AIDER)
**Echipa:** Răzvan Goga, Dragoș Preda · **Săptămânile sunt relative (W1–W14)**, fără date calendaristice.

> ### ⚠️ Notă onestă – citiți întâi
> Codul și rezultatele din acest repository **există deja** și au fost **generate și rulate de un instrument AI** (2026-11-04, `RUN_EVIDENCE.md`).
> **Nicio activitate a studenților nu a avut loc încă.** De aceea, planul de mai jos nu descrie „ce scriem de la zero”, ci **cum studiază, rerulează,
> verifică, adaptează și extinde echipa** proiectul săptămână de săptămână, astfel încât la final fiecare membru să poată explica orice linie de cod
> și orice rezultat (Proiect.pdf p. 14). Predarea codului neschimbat ca muncă proprie ar încălca p. 14. Instrumentul AI se declară în raport, iar
> recomandarea noastră este informarea transparentă a coordonatoarei încă din W1.
>
> Pentru ca rulările echipei să nu suprascrie dovezile instrumentului AI, echipa lucrează cu o copie a configurației: `configs/config_team.yaml`
> (`results_dir: results_team`, `models_dir: models_team`) – vezi W4.

## Alocarea rolurilor (PROPUNERE – de confirmat de echipă în W1)
Proiect.pdf p. 4 cere roluri de tip date / modele / integrare. Cu 2 membri propunem:

| Membru | Rol principal (propus) | Responsabilități |
|---|---|---|
| **Răzvan Goga** | *Data lead + evaluare + documentație* | descărcarea și verificarea datelor, manifest, duplicate, împărțire, explorare (EDA), metrici, analiza erorilor, teste în condiții noi, coordonarea raportului și a `LOG.md` |
| **Dragoș Preda** | *Models lead + integrare* | baseline, transfer learning, antrenare și variante, aplicația demo, teste automate, reproductibilitate, video |

Reguli comune: code review reciproc pentru fiecare modificare; **ambii** trebuie să poată explica întregul proiect; fiecare își prezintă partea la M1, M2 și la susținere.
Motivul împărțirii: echilibru de volum (datele și evaluarea sunt la fel de laborioase ca modelele) și o separare clară pentru întrebările individuale (p. 12).

## Etape oficiale (Gantt, p. 9)
| Fază | Săptămâni | Puncte de control |
|---|---|---|
| Înțelegerea problemei | W1–W3 | tema aprobată până la W2 |
| Date și primul model | W4–W6 | — |
| Model îmbunătățit | W7–W9 | **M1 în W7** (10 min) |
| Integrare și testare | W10–W12 | **M2 în W12** (demo + erori/riscuri) |
| Raport și demonstrație | W13–W14 | raport + video în W13, **susținere în W14** |

Termene (p. 9): livrabilele se încarcă în folderul proiectului **și** pe platforma e-learning până la începutul ședinței din săptămâna indicată; −1 punct pentru fiecare săptămână de întârziere; absența nemotivată la M1/M2/susținere = 0 puncte.

## Rezumat
| Săpt. | Activitate | Livrabil (p. 9) | Lead |
|---|---|---|---|
| W1 | Prezentarea temelor, formarea echipei, alegerea temei | «Team sheet (members, roles, chosen topic); project folder created.» | ambii |
| W2 | Înțelegerea problemei | «Short text 1–2 pages: how the problem is solved today, what data exist, 3–5 cited sources.» | Răzvan |
| W3 | Fișa de specificații (Anexa A) și planul de lucru | «Specification sheet (Appendix A template) + work plan.» | ambii |
| W4 | Obținerea datelor și descrierea lor | «Available data; description of the data.» | Răzvan |
| W5 | Explorarea și pregătirea datelor | «Exploration plots + training/test split.» (în original: MATLAB Live Script; noi folosim Python) | Răzvan |
| W6 | Primul model (baseline) | «First baseline → results (confusion matrix / error).» | Dragoș |
| W7 | MILESTONE 1 – prezentare 10 minute | «10-minute presentation (problem, data, first model, plan).» | ambii |
| W8 | Alegerea unui model mai bun | «Description of the chosen improved model and the reason.» | Dragoș |
| W9 | Antrenare, îmbunătățire, compararea variantelor | «Comparison table of variants tried.» (în original: Experiment Manager în MATLAB) | Dragoș |
| W10 | Integrarea modelului în aplicație | «Application using the trained model.» | Dragoș |
| W11 | Interfața aplicației și testarea în condiții noi | «Final interface; results of tests in new conditions.» (în original: App Designer în MATLAB) | Răzvan |
| W12 | MILESTONE 2 – sistem funcțional; analiza erorilor și riscurilor | «Demonstration; list of errors and risks.» | ambii |
| W13 | Raportul tehnic, pregătirea demonstrației, video | «Final technical report, project files, 2–3 minute video.» | ambii |
| W14 | Susținerea proiectului | «12–15 min presentation + demonstration + questions.» | ambii |

Fiecare săptămână are un jurnal separat: `documents/logs/W01.md` … `W14.md` (de completat după execuție).

---
## W1 – Prezentarea temelor, formarea echipei, alegerea temei
*Fază: W1–W3 Înțelegerea problemei*

**Obiectiv.** Echipa este formată, tema este confirmată, folderul proiectului există, mediul Python funcționează pe ambele laptopuri.

**Livrabil oficial (Proiect.pdf p. 9):** «Team sheet (members, roles, chosen topic); project folder created.»

**Ce învățăm (concepte + Curs/Laborator):**
- Ce este AI, diferența programare clasică vs. învățare automată (Curs 1, §1.1)
- Cele trei tipuri de învățare – proiectul nostru este **învățare supervizată** (Curs 1, §1.4)
- Etapele unui proiect AI: problemă → date → model → validare/testare → utilizare (Curs 1, §1.7)
- Lab L01 (MATLAB basics, preprocesare) – echivalentul Python: `numpy`, `pandas`, `matplotlib`

**Pași concreți:**
1. Citiți integral Proiect.pdf (p. 4–15), mai ales p. 9 (livrabile), p. 13 (notare) și p. 14 (reguli AI).
2. Trimiteți coordonatoarei un e-mail scurt: titlul final, faptul că folosiți **Python** în loc de MATLAB și că pipeline-ul de pornire a fost generat de un instrument AI (transparență, p. 14).
3. Creați folderul `Project_T14_GogaPreda/` (numărul T de confirmat) și copiați/clonați repo-ul în el; fiecare membru face un commit propriu (de ex. completarea fișei).
4. Instalați mediul (vezi `documents/Ghid_rulare_pas_cu_pas.md`, §3) și rulați testele.
5. Citiți `README.md` și `RUN_EVIDENCE.md` – notați ce nu înțelegeți (listă de întrebări pentru săptămânile următoare).
6. Completați/confirmați `documents/W01_Fisa_echipa.md`; stabiliți ziua fixă de lucru comun și regula de code review reciproc.

**Răzvan Goga:**
- Redactează și trimite e-mailul către coordonatoare (temă, Python, declarația AI).
- Confirmă fișa echipei și creează `LOG.md` real (prima intrare după execuție).
- Citește `data/README.md` și pregătește 3 întrebări despre date.

**Dragoș Preda:**
- Instalează mediul Python pe ambele laptopuri; rulează `python -m pytest -v`.
- Configurează git (ambele conturi, `.gitignore` verificat – fără date AIDER în repo).
- Citește `main.py` și `functions/pipeline.py` – listează pașii pipeline-ului.

| Dependențe | Fișiere / artefacte |
|---|---|
| — | `documents/W01_Fisa_echipa.md`, folderul proiectului, `LOG.md`, `documents/logs/W01.md` |

**Verificare (comandă sau criteriu):**
- `python -m pytest -v` → trebuie să afișeze `13 passed` (rezultatul AI: `results/pytest_output.txt`).
- Fișa echipei are nume, roluri confirmate, tema și numele folderului.

**Risc și plan de rezervă:** Python nu este acceptat → backup: refacerea pașilor esențiali în MATLAB (Lab L07 este analogul direct pentru transfer learning). Instalarea eșuează → varianta CPU a PyTorch (vezi ghidul).

**Punct de control oficial:** —

Jurnal: [`documents/logs/W01.md`](logs/W01.md)

---
## W2 – Înțelegerea problemei
*Fază: W1–W3 Înțelegerea problemei*

**Obiectiv.** Echipa înțelege cum se face azi monitorizarea dezastrelor din aer și ce seturi de date publice există; textul W2 este rescris în cuvinte proprii.

**Livrabil oficial (Proiect.pdf p. 9):** «Short text 1–2 pages: how the problem is solved today, what data exist, 3–5 cited sources.»

**Ce învățăm (concepte + Curs/Laborator):**
- Cum descriem sarcina unui agent inteligent (Curs 1, §1.1.2) – pregătire pentru PEAS
- Cum «vede» calculatorul o imagine: matrice H×W×3 de pixeli (Curs 2, §2.5)
- Citirea unui articol științific: problemă, date, metodă, rezultate, limite
- Citare IEEE

**Pași concreți:**
1. Citiți cel puțin rezumatul + introducerea + secțiunea de date din: Kyrkou & Theocharides CVPRW 2019, Kyrkou & Theocharides JSTARS 2020 (EmergencyNet), pagina Zenodo AIDER, Howard et al. ICCV 2019 (MobileNetV3).
2. Notați pentru fiecare sursă: ce problemă, ce date, ce metodă, ce rezultat, ce limită (fișă de lectură de ½ pagină).
3. Pornind de la schița `documents/W02_Problema_azi.md`, **rescrieți textul în cuvinte proprii** (1–2 pagini); păstrați doar sursele citite efectiv.
4. Discutați: AIDER a fost colectat în mare parte de pe internet (știri, YouTube, motoare de căutare) + dronă proprie – ce implicații are pentru generalizare?

**Răzvan Goga:**
- Secțiunea «ce date există» (AIDER, FloodNet, xBD) – număr imagini, tip, adnotare, licență.
- Verifică formatul IEEE al bibliografiei.

**Dragoș Preda:**
- Secțiunea «cum se rezolvă azi» (inspecție manuală, CNN-uri pe dronă, EmergencyNet, rețele mobile).
- Fișa de lectură MobileNetV3 (de ce e potrivit pentru CPU/embedded).

| Dependențe | Fișiere / artefacte |
|---|---|
| W1 (temă confirmată) | `documents/W02_Problema_azi.md` (versiunea echipei), fișe de lectură |

**Verificare (comandă sau criteriu):**
- Text de 1–2 pagini, 3–5 surse reale, fiecare citată în text [1]…[5].
- Fiecare membru poate rezuma oral, în 1 minut, două dintre surse.

**Risc și plan de rezervă:** Articol inaccesibil (paywall) → versiunile open access (CVF Open Access pentru CVPRW, Zenodo pentru AIDER, arXiv).

**Punct de control oficial:** Tema proprie trebuie aprobată până la W2 (p. 5).

Jurnal: [`documents/logs/W02.md`](logs/W02.md)

---
## W3 – Fișa de specificații (Anexa A) și planul de lucru
*Fază: W1–W3 Înțelegerea problemei*

**Obiectiv.** Fișa de specificații este validată de echipă (PEAS, date, criterii de succes, erori, demo, riscuri) și planul W1–W14 este asumat.

**Livrabil oficial (Proiect.pdf p. 9):** «Specification sheet (Appendix A template) + work plan.»

**Ce învățăm (concepte + Curs/Laborator):**
- PEAS – Performance, Environment, Actuators, Sensors (Curs 1, §1.1.2; Russell & Norvig, cap. 2)
- Tipul problemei: clasificare supervizată multi-clasă, dezechilibrată
- Măsuri de succes: accuracy vs. macro-F1; de ce accuracy înșală la clase dezechilibrate (Curs 4)
- Soluția trivială (clasa majoritară) ca referință minimă

**Pași concreți:**
1. Citiți `documents/W03_Fisa_specificatii.md` și modificați orice nu vă reprezintă.
2. Recalculați singuri soluția trivială din `results/splits/split_table.csv` (658/962 = 0.684 accuracy; macro-F1 0.162) – cu creionul sau cu un script de 5 rânduri.
3. Stabiliți pragurile-țintă ale echipei (ex. macro-F1 test ≥ 0.80 pentru modelul îmbunătățit, recall ≥ 0.85 pe fiecare clasă de urgență) **înainte** de a vă uita la rezultatele finale proprii.
4. Discutați consecințele FN vs. FP pentru fiecare clasă și cum le limitează aplicația (avertisment, prag, om în buclă).
5. Revizuiți `documents/01_Plan_W1-W14.md`; ajustați rolurile dacă e cazul.

**Răzvan Goga:**
- Secțiunile date, criterii de succes, soluție trivială.
- Coordonează planul de lucru și împărțirea pe săptămâni.

**Dragoș Preda:**
- Secțiunile scenariu demo, riscuri și plan de rezervă.
- Verifică fezabilitatea timpului de antrenare pe laptopurile echipei (CPU/GPU).

| Dependențe | Fișiere / artefacte |
|---|---|
| W2 | `documents/W03_Fisa_specificatii.md`, `documents/01_Plan_W1-W14.md` |

**Verificare (comandă sau criteriu):**
- Toate cele 10 întrebări din Anexa A (p. 15) au răspuns.
- Calcul independent: `python -c "print(658/962, 2*(658/962)/(1+658/962)/5)"` → 0.684 și 0.162.

**Risc și plan de rezervă:** Praguri nerealiste → se fixează ca «țintă», iar raportul discută onest dacă au fost atinse.

**Punct de control oficial:** —

Jurnal: [`documents/logs/W03.md`](logs/W03.md)

---
## W4 – Obținerea datelor și descrierea lor
*Fază: W4–W6 Date și primul model*

**Obiectiv.** Setul AIDER este descărcat de echipă, verificat (MD5, imagini corupte, duplicate) și descris.

**Livrabil oficial (Proiect.pdf p. 9):** «Available data; description of the data.»

**Ce învățăm (concepte + Curs/Laborator):**
- Tipuri de date și calitatea datelor (Curs 2, §2.1–2.2, §2.5)
- Sume de control (MD5/SHA-256) – verificarea integrității
- Duplicate exacte vs. aproape-duplicate (perceptual hash, distanță Hamming) și de ce contează pentru scurgeri (leakage)
- Licențe pentru date (CC BY 4.0 / GPL-3.0) și citarea setului

**Pași concreți:**
1. `python main.py download` (sau descărcare manuală de pe Zenodo + `md5sum`); dezarhivați **în afara** repo-ului și setați `data.data_root`.
2. Creați o copie de configurare pentru rulările echipei: `cp configs/config.yaml configs/config_team.yaml` și schimbați `paths.results_dir: results_team`, `paths.models_dir: models_team`, `paths.gallery_dir: results_team/gallery` – astfel nu suprascrieți rezultatele instrumentului AI.
3. `python main.py check --config configs/config_team.yaml`; comparați `results_team/data_checks/data_summary.json` cu `results/data_checks/data_summary.json`.
4. Deschideți manual cele 2 perechi de duplicate exacte între clase (`results/data_checks/duplicate_pairs.csv`) și 10 perechi aproape-duplicate – decideți ce înseamnă pentru etichete.
5. Scrieți descrierea datelor (½–1 pagină): sursă, licență, număr de imagini pe clase, dimensiuni, probleme găsite.

**Răzvan Goga:**
- Lead: descărcare, MD5, `check`, descrierea datelor.
- Inspecția vizuală a duplicatelor și notarea concluziilor.

**Dragoș Preda:**
- Citește și explică `functions/manifest.py` și `functions/duplicates.py` (SHA-256, pHash, union-find).
- Rulează testele `test_duplicates_exact_and_near` și `test_near_duplicate_pairs_and_unionfind` și explică ce verifică.

| Dependențe | Fișiere / artefacte |
|---|---|
| W1 (mediu instalat) | `results_team/data_checks/*`, descrierea datelor (în raport §4 și în `data/README.md`) |

**Verificare (comandă sau criteriu):**
- MD5 = `1ad4eb02ed156e8dfa19986ff382e58b`.
- Clase: collapsed_building 511, fire 521, flooded_areas 526, normal 4390, traffic_incident 485 (total 6433); `n_corrupted` 0; 2 perechi exacte; 567 perechi aproape-duplicate.

**Risc și plan de rezervă:** Descărcarea Zenodo eșuează sau e lentă → descărcare manuală din browser, reluare cu `curl -C -`; ca ultimă soluție, depozitul GitHub al autorului (`ckyrkou/AIDER`) – verificați că e aceeași versiune (număr de imagini).

**Punct de control oficial:** —

Jurnal: [`documents/logs/W04.md`](logs/W04.md)

---
## W5 – Explorarea și pregătirea datelor
*Fază: W4–W6 Date și primul model*

**Obiectiv.** Grafice de explorare și o împărțire train/validare/test reproductibilă, fără scurgeri între subseturi.

**Livrabil oficial (Proiect.pdf p. 9):** «Exploration plots + training/test split.» (în original: MATLAB Live Script; noi folosim Python)

**Ce învățăm (concepte + Curs/Laborator):**
- Împărțirea corectă a datelor (Curs 2, §2.6.2; Curs 3): train pentru învățare, validare pentru alegeri, **test folosit o singură dată**
- Scurgerea de informație (leakage): ca la ferestrele din aceeași înregistrare (Curs 4, k-fold) – aici: duplicate / același eveniment
- Stratificare și dezechilibrul claselor (normal = 68%)
- Augmentare doar pe train (Lab L07, `imageDataAugmenter` ↔ `torchvision.transforms`)

**Pași concreți:**
1. `python main.py split --config configs/config_team.yaml`; verificați `leakage_check.ok = true` în `split_report.json`.
2. Comparați `results_team/splits/split.csv` cu `results/splits/split.csv` (aceeași împărțire dacă seed = 42): `python -c "import pandas as p;a=p.read_csv('results/splits/split.csv');b=p.read_csv('results_team/splits/split.csv');print((a.sort_values('rel_path').split.values==b.sort_values('rel_path').split.values).all())"`.
3. Extensie proprie: un script mic (de ex. `functions/eda_extra.py`) care salvează o grilă de 5×5 exemple pe clasă și histograma dimensiunilor imaginilor (din `manifest.csv`).
4. Notați limita: AIDER nu are metadate de eveniment → imagini din același eveniment pot fi în train și test.

**Răzvan Goga:**
- Lead: împărțirea, verificarea scurgerilor, graficele de explorare, textul despre dezechilibru.
- Scrie extensia EDA (grilă exemple + histograme).

**Dragoș Preda:**
- Citește `functions/split.py` și `functions/transforms.py`; explică de ce augmentarea se aplică doar pe train.
- Code review pe scriptul EDA al lui Răzvan.

| Dependențe | Fișiere / artefacte |
|---|---|
| W4 | `results_team/splits/*`, `results_team/figures/class_distribution.png`, figuri EDA proprii |

**Verificare (comandă sau criteriu):**
- `split_table.csv`: train 4506 / val 965 / test 962; suprapunere 0 pe cale, SHA-256 și cluster.
- Comanda de comparație de mai sus afișează `True`.

**Risc și plan de rezervă:** Împărțire diferită pe alt calculator (altă versiune numpy) → se documentează diferența și se folosește consecvent împărțirea echipei.

**Punct de control oficial:** —

Jurnal: [`documents/logs/W05.md`](logs/W05.md)

---
## W6 – Primul model (baseline)
*Fază: W4–W6 Date și primul model*

**Obiectiv.** Baseline-ul HSV + HOG + SVM/regresie logistică este antrenat de echipă și analizat **pe validare**.

**Livrabil oficial (Proiect.pdf p. 9):** «First baseline → results (confusion matrix / error).»

**Ce învățăm (concepte + Curs/Laborator):**
- Trăsături (features) construite manual (Curs 2, §2.7): histograme de culoare HSV, HOG (Dalal & Triggs)
- Clasificatoare: SVM cu nucleu RBF, regresie logistică; `class_weight='balanced'`; standardizare
- Selecția modelului **doar pe validare** (Curs 3); matrice de confuzie, precision, recall, macro-F1 (Curs 4)
- Lab L02 (trăsături EMG) și L04 (clasificare gesturi) – aceeași logică «trăsături + clasificator»

**Pași concreți:**
1. `python main.py baseline --config configs/config_team.yaml` (pe 8 nuclee a durat 246.8 s la rularea AI; setați `baseline.n_jobs` la nucleele voastre).
2. Citiți `results_team/metrics/baseline_val.json`: candidații, macro-F1 pe validare, matricea de confuzie de validare.
3. Desenați matricea de confuzie de validare (rânduri = adevărat) și identificați cele mai frecvente confuzii.
4. Citiți `RUN_EVIDENCE.md` §5: de ce SVM calibrat (Platt) a eșuat pe date dezechilibrate – explicați cu cuvintele voastre.
5. **Nu** rulați încă `evaluate` (testul se folosește o singură dată, după alegerea modelului final).

**Răzvan Goga:**
- Analiza erorilor pe validare: matricea de confuzie, clase confundate, exemple vizuale.
- Text pentru M1: rezultatele baseline-ului.

**Dragoș Preda:**
- Lead: rularea baseline, explicarea `functions/features.py` și `functions/baseline.py` (SoftmaxSVC).
- Extensie opțională: încă un candidat (ex. `svm_rbf C=3`) – ales tot doar pe validare.

| Dependențe | Fișiere / artefacte |
|---|---|
| W5 | `models_team/model_baseline.joblib`, `results_team/metrics/baseline_val.json` |

**Verificare (comandă sau criteriu):**
- Candidatul ales la rularea AI: `svm_rbf`, C=1.0, val macro-F1 0.6175, val accuracy 0.7668 (`results/metrics/baseline_val.json`). Diferențe mici sunt posibile.

**Risc și plan de rezervă:** Antrenare lentă → reduceți grila de candidați sau `baseline.image_size`; backup: doar regresia logistică.

**Punct de control oficial:** Pregătire M1 (W7).

Jurnal: [`documents/logs/W06.md`](logs/W06.md)

---
## W7 – MILESTONE 1 – prezentare 10 minute
*Fază: W7–W9 Model îmbunătățit*

**Obiectiv.** Prezentarea M1 susținută de ambii membri, cu cifre reproduse de echipă.

**Livrabil oficial (Proiect.pdf p. 9):** «10-minute presentation (problem, data, first model, plan).»

**Ce învățăm (concepte + Curs/Laborator):**
- Recapitulare: împărțirea datelor (Curs 3), metrici (Curs 4)
- Comunicare tehnică: un mesaj pe slide, axe etichetate

**Pași concreți:**
1. Construiți slide-urile pornind de la `documents/M1_Prezentare_10min.md` (Presentation.pptx NU există – îl face echipa).
2. Folosiți **doar** cifrele reproduse de voi în W4–W6 (din `results_team/`).
3. Repetați de 2 ori cu cronometru (≤ 10 min); fiecare prezintă partea proprie.
4. Pregătiți răspunsuri la întrebări de bază (overfitting, leakage, macro-F1).

**Răzvan Goga:**
- Prezintă: problema, datele, explorarea, împărțirea (≈5 min).

**Dragoș Preda:**
- Prezintă: baseline-ul, rezultatele pe validare, planul W8–W14 (≈5 min).

| Dependențe | Fișiere / artefacte |
|---|---|
| W1–W6 | slide-uri M1 (de creat), `documents/M1_Prezentare_10min.md` |

**Verificare (comandă sau criteriu):**
- Durata repetiției ≤ 10 min; fiecare cifră de pe slide are fișier-sursă în `results_team/`.

**Risc și plan de rezervă:** Absență nemotivată la M1 = 0 puncte (p. 9) → ambii membri pregătesc întreaga prezentare.

**Punct de control oficial:** **M1 (15 puncte)**: problemă bine descrisă, date pregătite, primul model funcțional, plan realist (p. 13).

Jurnal: [`documents/logs/W07.md`](logs/W07.md)

---
## W8 – Alegerea unui model mai bun
*Fază: W7–W9 Model îmbunătățit*

**Obiectiv.** Echipa înțelege și justifică alegerea MobileNetV3-Small cu transfer learning.

**Livrabil oficial (Proiect.pdf p. 9):** «Description of the chosen improved model and the reason.»

**Ce învățăm (concepte + Curs/Laborator):**
- Rețele neuronale și CNN: convoluție, pooling, straturi complet conectate (Lab L06 – rețea neuronală)
- Transfer learning: ponderi preantrenate pe ImageNet, înlocuirea ultimului strat (Lab L07 – ResNet-18 în MATLAB, `imagePretrainedNetwork(...,NumClasses=2)`)
- MobileNetV3: convoluții separabile în adâncime, rețea mică pentru dispozitive mobile (Howard et al., 2019)
- Pierdere cross-entropy ponderată pe clase, AdamW, early stopping pe macro-F1 de validare

**Pași concreți:**
1. Citiți `functions/cnn.py` (build_model, class_weights, train_model) și `functions/datasets.py`.
2. Comparați cu Lab L07 (MATLAB): ce corespunde lui `trainingOptions`, `augmentedImageDatastore`, `imagePretrainedNetwork`.
3. Scrieți descrierea modelului ales (½–1 pagină): arhitectură, număr de parametri (calculați cu `sum(p.numel() for p in model.parameters())`), de ce e potrivit (CPU, embedded, ca motivația EmergencyNet), ce alternative există (EfficientNet-B0, ResNet-18).
4. Rulați testul `python -m pytest tests/test_units.py::test_model_forward_shape -v`.

**Răzvan Goga:**
- Explică ponderile pe clase (`class_weights`) și de ce early stopping-ul folosește macro-F1.
- Pregătește tabelul de variante (gol) pentru W9.

**Dragoș Preda:**
- Lead: descrierea arhitecturii și a transfer learning-ului; numărul de parametri.
- Corespondența cu Lab L07 (MATLAB ↔ PyTorch).

| Dependențe | Fișiere / artefacte |
|---|---|
| W6, W7 | descrierea modelului (raport §5) |

**Verificare (comandă sau criteriu):**
- Testul de formă a ieșirii trece; descrierea conține motivul alegerii și cel puțin o alternativă.

**Risc și plan de rezervă:** Ponderile ImageNet nu se descarcă (fără internet) → descărcare manuală în cache-ul torch; pentru teste `pretrained: false`.

**Punct de control oficial:** —

Jurnal: [`documents/logs/W08.md`](logs/W08.md)

---
## W9 – Antrenare, îmbunătățire, compararea variantelor
*Fază: W7–W9 Model îmbunătățit*

**Obiectiv.** Modelul îmbunătățit este antrenat de echipă; cel puțin 3 variante sunt comparate **pe validare** într-un tabel.

**Livrabil oficial (Proiect.pdf p. 9):** «Comparison table of variants tried.» (în original: Experiment Manager în MATLAB)

**Ce învățăm (concepte + Curs/Laborator):**
- Hiperparametri: rată de învățare, epoci, batch, dimensiunea imaginii
- Curbe de antrenare, overfitting, early stopping (Curs 3)
- Variabilitate: alt seed, validare încrucișată (Curs 3) – de ce un singur rezultat nu e suficient
- Experiment Manager (MATLAB) ↔ tabel de variante + configurații separate

**Pași concreți:**
1. Varianta de referință: `python main.py improved --config configs/config_team.yaml` (≈17 min pe 8 nuclee CPU la rularea AI).
2. Variantă 2 (extensie proprie): `improved.architecture: efficientnet_b0` într-o configurație separată (alt `results_dir`/`models_dir`).
3. Variantă 3 (extensie proprie): alt seed (ex. `seed: 7`) – atenție: seed-ul schimbă și împărțirea, deci comparația e de tip «repeated hold-out»; raportați media ± abaterea pe validare.
4. Variantă 4 opțională: `image_size: 160` (mai rapid) sau fără ponderi pe clase.
5. Completați tabelul de variante (val accuracy, val macro-F1, epoca cea mai bună, timp, mărime model) și **alegeți varianta finală doar pe validare**.

**Răzvan Goga:**
- Tabelul de variante, curbele de antrenare, analiza seed-urilor.
- Extensie: validare încrucișată 5-fold pentru baseline (opțional).

**Dragoș Preda:**
- Lead: rulările CNN, configurațiile variantelor, monitorizarea timpului.
- Extensie: EfficientNet-B0.

| Dependențe | Fișiere / artefacte |
|---|---|
| W8 | `results_team*/metrics/improved_val.json`, `improved_history.csv`, figura curbei, tabelul de variante |

**Verificare (comandă sau criteriu):**
- Referința AI: cea mai bună epocă 11, val accuracy 0.9658, val macro-F1 0.9427 (`results/metrics/improved_val.json`).
- Tabelul are ≥ 3 rânduri, toate pe validare; testul NU a fost folosit pentru alegere.

**Risc și plan de rezervă:** CPU prea lent → `image_size: 160`, `epochs: 8`, sau GPU (laborator/Colab, de declarat); backup: varianta de referință ca model final.

**Punct de control oficial:** —

Jurnal: [`documents/logs/W09.md`](logs/W09.md)

---
## W10 – Integrarea modelului în aplicație
*Fază: W10–W12 Integrare și testare*

**Obiectiv.** Evaluarea finală pe test (o singură dată) a modelelor alese și o aplicație locală care folosește modelul antrenat.

**Livrabil oficial (Proiect.pdf p. 9):** «Application using the trained model.»

**Ce învățăm (concepte + Curs/Laborator):**
- Pipeline de inferență: aceeași preprocesare la antrenare și la utilizare
- Latență și mărimea modelului (Lab L12 – timp real; Lab L13 – implementare embedded)
- De ce testul se folosește o singură dată (protecția `TEST_SET_USED.json`)

**Pași concreți:**
1. Evaluarea FINALĂ a modelelor echipei: `python main.py evaluate --config configs/config_team.yaml` (o singură dată; fără `--force`).
2. Comparați cu `results/metrics/comparison_test.csv` (rularea AI) și explicați diferențele.
3. Pornire demo: `python app/app.py` (implicit modelul `models/model_improved.pt`) și `python app/app.py --model baseline`.
4. Extensie proprie: adăugați în `app/app.py` un argument `--model-path` ca demo-ul să poată încărca `models_team/model_improved.pt`.
5. Desenați diagrama aplicației (imagine → preprocesare → model → scoruri → afișare + avertisment) pentru raport §6.

**Răzvan Goga:**
- Rulează evaluarea finală, salvează matricile de confuzie, începe analiza erorilor pe test.
- Diagrama aplicației pentru raport.

**Dragoș Preda:**
- Lead: integrarea în aplicație, argumentul `--model-path`, testarea manuală în browser.
- Măsoară timpul de inferență (`inference_time.json`).

| Dependențe | Fișiere / artefacte |
|---|---|
| W9 (model final ales) | `results_team/metrics/*_test.json`, `comparison_test.csv`, matrici de confuzie, `app/app.py` |

**Verificare (comandă sau criteriu):**
- Rularea AI: baseline accuracy 0.7370 / macro-F1 0.5809; MobileNetV3-Small accuracy 0.9647 / macro-F1 0.9451; 962 imagini de test.
- Demo-ul se deschide la `http://127.0.0.1:7860` (pe calculatorul propriu) și afișează clasa + scorurile.

**Risc și plan de rezervă:** Gradio nu pornește (port ocupat) → `--port 7861`; versiune incompatibilă → `pip install gradio==6.31.0` (versiunea folosită la rularea AI).

**Punct de control oficial:** —

Jurnal: [`documents/logs/W10.md`](logs/W10.md)

---
## W11 – Interfața aplicației și testarea în condiții noi
*Fază: W10–W12 Integrare și testare*

**Obiectiv.** Interfață finală și rezultate pe condiții noi: perturbații sintetice + imagini noi, legale, din afara AIDER.

**Livrabil oficial (Proiect.pdf p. 9):** «Final interface; results of tests in new conditions.» (în original: App Designer în MATLAB)

**Ce învățăm (concepte + Curs/Laborator):**
- Robustețe și schimbarea distribuției datelor (Lab L14 – explicabilitate și robustețe)
- Explicabilitate: Grad-CAM (Selvaraju et al., 2017) – unde «se uită» rețeaua
- Calibrarea scorurilor (scor ≠ probabilitate) – Guo et al., 2017

**Pași concreți:**
1. `python main.py robustness --config configs/config_team.yaml` (blur, luminozitate, JPEG) și comparați cu `results/metrics/robustness_test.csv`.
2. Colectați 20–50 imagini aeriene **noi, legale** (fotografii proprii cu acordul celor implicați sau imagini cu licență deschisă, de ex. Wikimedia Commons); notați sursa și licența fiecăreia; fără persoane identificabile.
3. Verificați că nu sunt deja în AIDER (pHash față de `manifest.csv` – AIDER provine tot de pe internet).
4. Rulați predicțiile, completați un tabel (imagine, sursă, licență, clasă reală, clasă prezisă, scor) și discutați erorile.
5. Interfață: exemple predefinite, top-3 clase, avertisment vizibil, alegerea modelului; extensie opțională: Grad-CAM afișat lângă predicție.

**Răzvan Goga:**
- Lead: testele în condiții noi (colectare legală, verificare duplicate, tabel, analiză).
- Extensie opțională: diagramă de calibrare (reliability diagram) pe validare.

**Dragoș Preda:**
- Lead: interfața finală.
- Extensie opțională: Grad-CAM în demo.

| Dependențe | Fișiere / artefacte |
|---|---|
| W10 | `results_team/metrics/robustness_test.csv`, tabelul «condiții noi», capturi interfață |

**Verificare (comandă sau criteriu):**
- Referința AI (macro-F1 îmbunătățit): curat 0.9451; blur r=3.0 0.8527; JPEG q=10 0.8553 (`results/metrics/robustness_test.csv`).
- Tabelul «condiții noi» are sursa și licența fiecărei imagini. **La rularea AI acest test NU a fost executat.**

**Risc și plan de rezervă:** Imagini fără licență clară → nu se folosesc. Prea puține imagini → se raportează ca test calitativ, nu ca metrică.

**Punct de control oficial:** Pregătire M2.

Jurnal: [`documents/logs/W11.md`](logs/W11.md)

---
## W12 – MILESTONE 2 – sistem funcțional; analiza erorilor și riscurilor
*Fază: W10–W12 Integrare și testare*

**Obiectiv.** Demonstrație live a sistemului și listă argumentată de erori și riscuri.

**Livrabil oficial (Proiect.pdf p. 9):** «Demonstration; list of errors and risks.»

**Ce învățăm (concepte + Curs/Laborator):**
- Analiza erorilor: tipuri de confuzii, cauze probabile
- FN vs. FP în context de urgență; om în buclă
- Etică și siguranță (Curs 1; materiale de reglementare din curs)

**Pași concreți:**
1. Generați galeria erorilor: `python main.py gallery --config configs/config_team.yaml` și grupați erorile pe tipuri.
2. Completați lista de erori și riscuri pornind de la `documents/M2_Demonstratie.md`.
3. Repetați demo-ul (5 imagini pregătite: câte una pe clasă + un caz greșit cunoscut).
4. Înregistrați un video scurt de rezervă al demo-ului (doar backup).

**Răzvan Goga:**
- Lista de erori (din `misclassified_test.csv`) și riscuri; prezintă analiza.

**Dragoș Preda:**
- Demonstrația live; prezintă sistemul și interfața.

| Dependențe | Fișiere / artefacte |
|---|---|
| W10, W11 | `documents/M2_Demonstratie.md` (versiunea echipei), galeria erorilor (local, nu se predă) |

**Verificare (comandă sau criteriu):**
- Demo-ul rulează pe laptopul echipei fără internet (ponderile deja descărcate).
- Lista conține cifre reale din fișierele echipei.

**Risc și plan de rezervă:** Demo eșuează live → video de rezervă + capturi; absența nemotivată = 0 puncte.

**Punct de control oficial:** **M2 (10 puncte)**: sistem funcțional cu modelul îmbunătățit, primele concluzii despre erori (p. 13).

Jurnal: [`documents/logs/W12.md`](logs/W12.md)

---
## W13 – Raportul tehnic, pregătirea demonstrației, video
*Fază: W13–W14 Raport și demonstrație*

**Obiectiv.** Raport final (15–25 pagini, engleză), fișiere de proiect ordonate și rulabile de altcineva, video de 2–3 minute.

**Livrabil oficial (Proiect.pdf p. 9):** «Final technical report, project files, 2–3 minute video.»

**Ce învățăm (concepte + Curs/Laborator):**
- Redactare tehnică pentru un coleg inginer
- Bibliografie IEEE
- Reproductibilitate: altcineva rulează proiectul din README

**Pași concreți:**
1. Porniți de la `documents/report/Final_Report_DRAFT.md`; înlocuiți cifrele cu ale echipei; completați toate `[TO DO BY TEAM]`; rescrieți în cuvinte proprii.
2. Formatați în Word/LaTeX: A4, Times New Roman 12, spațiere 1,15; 15–25 pagini fără anexe; salvați ca `documents/Final_Report.pdf`.
3. Completați §10 (contribuții reale) și tabelul de declarare AI (p. 14).
4. Filmați video-ul după `documents/Scenariu_video_2-3min.md` → `documents/Demo.mp4`.
5. Test de reproductibilitate: clonare curată într-un alt folder, instalare, `python -m pytest -v`, `python app/app.py`.
6. Redenumiți folderul în `Project_T14_GogaPreda/` (după confirmare); încărcați pe e-learning.

**Răzvan Goga:**
- Coordonează raportul; scrie §1–4, §7–8; verifică bibliografia.
- Actualizează `LOG.md` complet.

**Dragoș Preda:**
- Scrie §5–6 și anexa de rulare; filmează și montează video-ul.
- Testul de reproductibilitate și curățenia repo-ului.

| Dependențe | Fișiere / artefacte |
|---|---|
| W1–W12 | `documents/Final_Report.pdf`, `documents/Demo.mp4`, `documents/Presentation.pptx`, repo final |

**Verificare (comandă sau criteriu):**
- Număr de pagini 15–25 (fără anexe); toate figurile/tabelele numerotate și referite.
- Clonarea curată: `python -m pytest -v` → toate testele trec.

**Risc și plan de rezervă:** Lipsă de timp → raportul pornește încă din W10; video simplu (captură de ecran + voce).

**Punct de control oficial:** Termen: încărcare până la începutul ședinței W13 (−1 punct/săptămână întârziere).

Jurnal: [`documents/logs/W13.md`](logs/W13.md)

---
## W14 – Susținerea proiectului
*Fază: W13–W14 Raport și demonstrație*

**Obiectiv.** Susținere de 25–30 min: prezentare 12–15 min (fiecare partea sa), demo 5–10 min, întrebări 5–10 min pentru fiecare.

**Livrabil oficial (Proiect.pdf p. 9):** «12–15 min presentation + demonstration + questions.»

**Ce învățăm (concepte + Curs/Laborator):**
- Recapitulare noțiuni de bază: overfitting, train/val/test, leakage, precision/recall, macro-F1, transfer learning, matrice de confuzie, dezechilibru (vezi `documents/W14_Prezentare_finala.md`)

**Pași concreți:**
1. Repetați prezentarea de 2–3 ori cu cronometru.
2. Verificați demo-ul pe laptopul folosit la susținere (fără internet).
3. Fiecare membru exersează răspunsurile la întrebările din `W14_Prezentare_finala.md` – inclusiv despre partea celuilalt.
4. Pregătiți evaluarea colegială confidențială (onest).

**Răzvan Goga:**
- Prezintă: problema, datele, evaluarea, erorile, limitele.

**Dragoș Preda:**
- Prezintă: modelele, aplicația, demo-ul live.

| Dependențe | Fișiere / artefacte |
|---|---|
| W13 | `documents/Presentation.pptx` (de creat), demo funcțional |

**Verificare (comandă sau criteriu):**
- Repetiție completă 25–30 min; fiecare poate explica orice linie de cod și orice cifră.

**Risc și plan de rezervă:** Demo eșuează → video de rezervă (doar backup, p. 12). Minim 20 puncte la susținere pentru promovare.

**Punct de control oficial:** **Susținere (40 puncte)**: demo 15, prezentare 8, răspunsuri individuale 12, fișiere 5.

Jurnal: [`documents/logs/W14.md`](logs/W14.md)

---
## Extensii proprii sugerate (ca proiectul să devină al echipei)
| Extensie | Săpt. | Unde | Valoare |
|---|---|---|---|
| Grilă de exemple pe clase + histograma dimensiunilor | W5 | script nou `functions/eda_extra.py` | explorare proprie |
| Al doilea seed / validare încrucișată | W9 | config separată | variabilitatea rezultatelor (lipsește în rularea AI) |
| EfficientNet-B0 ca a doua arhitectură în tabelul de variante | W9 | `improved.architecture: efficientnet_b0` | comparație de modele |
| `--model-path` în demo | W10 | `app/app.py` | demo cu modelul echipei |
| Teste pe imagini noi, legale/publice | W11 | tabel + `predict.py` | „condiții noi” (neexecutat de AI) |
| Grad-CAM în demo | W11 | `app/app.py` | explicabilitate (Lab L14) |
| Diagramă de calibrare a scorurilor | W11 | script nou | scorurile nu sunt probabilități calibrate |
