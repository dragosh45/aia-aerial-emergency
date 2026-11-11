# 00 – Matrice de conformitate cu Proiect.pdf

**Proiect:** Clasificarea cu ajutorul inteligenței artificiale a situațiilor de urgență din imagini aeriene (set de date AIDER)
**Echipa:** Răzvan Goga, Dragoș Preda · **Disciplina:** Aplicații ale Inteligenței Artificiale (AAIMR, anul 1) · **Coordonator:** Prof. Cristina Floriana Pană

> ⚠️ **Citiți înainte de orice.** Codul, rezultatele din `results/` și documentele-schiță din acest repository au fost **generate de un instrument AI**
> (codul și experimentele rulate efectiv la 2026-11-04, vezi `RUN_EVIDENCE.md`). Conform Proiect.pdf p. 14, **predarea lor neschimbată ca muncă proprie
> ar încălca regulamentul** (consecință: anularea proiectului). Echipa trebuie să studieze, să reruleze, să verifice, să modifice și să-și asume lucrarea,
> să declare onest instrumentul AI (inclusiv faptul că pipeline-ul a fost generat de AI) și **recomandăm informarea transparentă a coordonatoarei**.

## Legendă status
| Cod | Semnificație |
|---|---|
| ✅ **DONE (AI, verificat)** | realizat de instrumentul AI și verificat prin rulare/fișiere reale în `results/` – echipa trebuie totuși să reproducă și să înțeleagă |
| 📝 **TEMPLATE (echipa)** | există schiță/șablon; **trebuie completat, rescris sau validat de echipă** |
| ⛔ **NU SE POATE (AI)** | nu poate fi făcut de un instrument AI (prezentare, încărcare pe e-learning, filmare, evaluare colegială, răspunsuri la întrebări) |

## A. Cerințe generale (p. 4, 5, 7)
| # | Cerință (Proiect.pdf) | Pag. | Fișier în repo | Dovadă | Status |
|---|---|---|---|---|---|
| A1 | Echipe de 2–3 studenți, roluri: date / modele / integrare | 4 | `documents/W01_Fisa_echipa.md` | 2 membri (Răzvan Goga, Dragoș Preda); roluri **propuse** | 📝 echipa confirmă rolurile |
| A2 | Temă proprie (T14) aprobată până în W2 | 5 | `documents/W01_Fisa_echipa.md` | coordonatoarea a răspuns pe e-mail că schimbarea temei nu e o problemă | 📝 de confirmat explicit: titlul final + acceptarea **Python** în loc de MATLAB |
| A3 | Problemă definită | 7 | `documents/W03_Fisa_specificatii.md`, raport §1, §3 | text + PEAS | 📝 echipa rescrie în cuvinte proprii |
| A4 | Date descrise | 7 | `data/README.md`, `results/data_checks/data_summary.json`, raport §4 | 6433 imagini, 5 clase, 0 corupte, duplicate raportate | ✅ (date) / 📝 (text) |
| A5 | Baseline + model îmbunătățit pe **același** set de test | 7 | `results/metrics/comparison_test.csv` | ambele n_test = 962 | ✅ |
| A6 | Set de test separat | 7 | `results/splits/split_report.json`, `results/metrics/TEST_SET_USED.json` | suprapunere 0 (cale, SHA-256, cluster); test evaluat o dată | ✅ |
| A7 | Matrice de confuzie / analiză erori | 7 | `results/figures/confusion_*_test.png`, `results/metrics/misclassified_test.csv` | 253 erori baseline, 34 îmbunătățit | ✅ (cifre) / 📝 (interpretare) |
| A8 | Demo funcțional | 7 | `app/app.py` | verificat automat (HTTP 200 + o predicție) la rularea AI | ✅ automat / 📝 test manual de echipă |
| A9 | Limitări | 7 | `README.md` §5, raport §8 | listă limitări | ✅ schiță / 📝 echipa discută |

## B. Livrabile săptămânale (p. 9)
| Săpt. | Livrabil oficial (p. 9)                                                                                                    | Fișier în repo                                                                      | Dovadă / conținut                            | Status                                                                   |
| ----- | -------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------- | -------------------------------------------- | ------------------------------------------------------------------------ |
| W1    | Fișa echipei (membri, roluri, temă) + folder proiect creat                                                                 | `documents/W01_Fisa_echipa.md`; folderul repo                                       | nume reale, roluri propuse                   | 📝 echipa confirmă; ⛔ încărcarea pe e-learning                           |
| W2    | Text 1–2 pagini: cum se rezolvă azi, ce date există, 3–5 surse citate                                                      | `documents/W02_Problema_azi.md`                                                     | schiță EN + notă RO, surse reale             | 📝 **echipa citește sursele și rescrie**                                 |
| W3    | Fișa de specificații (Anexa A) + plan de lucru                                                                             | `documents/W03_Fisa_specificatii.md`, `documents/01_Plan_W1-W14.md`                 | toate întrebările p. 15 completate           | 📝 echipa validează pragurile și planul                                  |
| W4    | Date disponibile; descrierea datelor                                                                                       | `data/README.md`, `results/data_checks/`                                            | MD5 corect, 6433 imagini                     | ✅ (AI) / 📝 echipa redescarcă și verifică                                |
| W5    | Grafice de explorare + împărțire train/test                                                                                | `results/figures/class_distribution.png`, `results/splits/split_table.csv`          | 4506/965/962                                 | ✅ (AI) / 📝 echipa adaugă explorare proprie (exemple pe clase)           |
| W6    | Primul baseline: rezultate (matrice confuzie / erori)                                                                      | `results/metrics/baseline_val.json`, `results/figures/confusion_baseline_test.png`  | val macro-F1 0.6175; test 0.5809             | ✅ (AI)                                                                   |
| W7    | **M1**: prezentare 10 min                                                                                                  | `documents/M1_Prezentare_10min.md`                                                  | schelet slide cu slide                       | 📝 slide-urile; ⛔ prezentarea                                            |
| W8    | Descrierea modelului îmbunătățit ales și motivul                                                                           | raport §5, `documents/01_Plan_W1-W14.md` (W8)                                       | MobileNetV3-Small                            | ✅ schiță / 📝 echipa justifică                                           |
| W9    | Tabel comparativ variante încercate                                                                                        | raport §7 (tabel variante)                                                          | baseline 5 candidați + 1 config CNN          | 📝 **incomplet**: echipa adaugă variante (ex. EfficientNet-B0, alt seed) |
| W10   | Aplicație care folosește modelul antrenat                                                                                  | `app/app.py`, `functions/predict.py`                                                | Gradio local                                 | ✅ (AI) / 📝 test manual                                                  |
| W11   | Interfață finală; teste în condiții noi                                                                                    | `app/app.py`, `results/metrics/robustness_test.csv`                                 | robustețe sintetică (blur/luminozitate/JPEG) | ✅ parțial; 📝 **teste pe imagini noi (legale/publice) NEEXECUTATE**      |
| W12   | **M2**: demonstrație; listă erori și riscuri                                                                               | `documents/M2_Demonstratie.md`                                                      | erori reale din `results/`                   | 📝; ⛔ demonstrația live                                                  |
| W13   | Raport tehnic final, fișiere proiect, video 2–3 min                                                                        | `documents/report/Final_Report_DRAFT.md/.pdf`, `documents/Scenariu_video_2-3min.md` | DRAFT, nu final                              | 📝 raportul; ⛔ **video nefilmat**                                        |
| W14   | Susținere: prezentare 12–15 min + demo + întrebări                                                                         | `documents/W14_Prezentare_finala.md`                                                | schelet + întrebări probabile                | ⛔ susținerea                                                             |
| —     | Încărcare livrabile în folderul proiectului **și pe e-learning** până la începutul ședinței; −1 punct/săptămână întârziere | —                                                                                   | —                                            | ⛔ de făcut de echipă                                                     |
| —     | Prezență la M1, M2, susținere (absența nemotivată = 0 puncte)                                                              | —                                                                                   | —                                            | ⛔                                                                        |

## C. Raportul tehnic (p. 10)
| Cerință | Fișier | Status |
|---|---|---|
| 15–25 pagini fără anexe, A4, Times New Roman 12, spațiere 1,15, în engleză | `documents/report/Final_Report_DRAFT.pdf` (Liberation Serif = font metric-compatibil cu Times New Roman, folosit pentru că TNR nu e instalat în VM) | 📝 DRAFT – echipa finalizează în Word/LaTeX cu TNR |
| §1 Introducere · §2 Stadiul actual (5–10 surse) · §3 Specificații (PEAS, succes, siguranță) · §4 Date · §5 Modele · §6 Integrare (diagramă) · §7 Rezultate (tabele, matrici, timpi) · §8 Discuție (erori, limite, etică) · §9 Concluzii · §10 Contribuții · §11 Bibliografie IEEE + anexe | același | ✅ structură + cifre reale; 📝 secțiunile marcate `[TO DO BY TEAM]`; §10 **de completat de echipă** |
| Figuri/tabele numerotate, cu titlu, referite; axe etichetate | același | ✅ în draft; 📝 verificare finală |
| Declarație utilizare AI (tabel Instrument / Scop / Exemplu) | raport, secțiunea „AI-use declaration” | ✅ schiță onestă / 📝 echipa completă cu propria utilizare |

## D. Fișiere proiect (p. 11)
| Cerință | Fișier | Status |
|---|---|---|
| Folder `Project_T<nr>_<echipa>/` | repo actual `aia_aerial_emergency/` | 📝 **de redenumit** în `Project_T14_GogaPreda/` (T14 = temă proprie; **numărul T nu e confirmat** – de verificat cu coordonatoarea) |
| `README.md` | `README.md` | ✅ |
| `LOG.md` (Săptămână \| Ce am făcut \| Pași următori \| Probleme) | `LOG.md` + `documents/logs/W01.md`…`W14.md` | 📝 câmpuri goale, de completat după execuție |
| script principal | `main.py` | ✅ |
| `data/`, `functions/`, `models/`, `app/` | există | ✅ |
| `simulink/` (dacă e cazul) | — | nu se aplică (fără simulare dinamică) |
| `documents/Final_Report.pdf` | `documents/report/Final_Report_DRAFT.pdf` | 📝 DRAFT |
| `documents/Presentation.pptx` | — (schelete: `M1_…`, `M2_…`, `W14_…`) | ⛔/📝 **NEPRODUS** – de făcut de echipă |
| `documents/Demo.mp4` | — (scenariu: `Scenariu_video_2-3min.md`) | ⛔ **NEPRODUS** – de filmat de echipă |
| seed, cod comentat, fără date personale | `configs/config.yaml` (`seed: 42`), docstring-uri | ✅ |

## E. Susținere și notare (p. 12, 13)
| Element | Pondere | Ce pregătește repo-ul | Status |
|---|---|---|---|
| A. Evaluare continuă (M1 15, M2 10, livrabile săptămânale 5) | 30 | planuri, schelete, LOG | ⛔ prezentările / 📝 LOG la timp |
| B. Raport (problemă 6, date & metode 8, rezultate 10, redactare 6) | 30 | DRAFT cu cifre reale | 📝 |
| C. Susținere (demo 15, prezentare 8, răspunsuri individuale 12, fișiere 5) | 40 | `W14_Prezentare_finala.md` (întrebări + răspunsuri scurte), `Ghid_rulare_pas_cu_pas.md` | ⛔ răspunsurile sunt individuale |
| Ajustare individuală ±2 (contribuție, răspunsuri, evaluare colegială confidențială) | — | — | ⛔ |
| Bonus până la 10 (hardware real / conferință științifică studențească) | — | — | ⛔ nu e planificat (dronă/RPi în afara scopului) |

## F. Utilizarea AI (p. 14) – obligatoriu
| Cerință | Unde | Status |
|---|---|---|
| Declararea instrumentelor și scopului (tabel Instrument / Scop / Exemplu) | raport (AI-use declaration), `README.md`, `RUN_EVIDENCE.md`, `documents/logs/AI_TOOL_RUN_2026-11-04.md` | ✅ schiță / 📝 echipa completează |
| Nu se prezintă conținut AI ca propriu; nu se inventează/ajustează rezultate | toate documentele marchează sursa AI | 📝 **responsabilitatea echipei** |
| Fiecare membru poate explica orice linie de cod și orice rezultat | `Ghid_rulare_pas_cu_pas.md`, `W14_Prezentare_finala.md` | ⛔ doar prin studiu propriu |

## G. Anexa A (p. 15)
Toate cele 10 întrebări sunt completate în `documents/W03_Fisa_specificatii.md` (📝 echipa validează).

## Puncte deschise de confirmat cu coordonatoarea
1. Acceptarea **Python** (PyTorch / scikit-learn / Gradio) în locul MATLAB (Live Script, Experiment Manager, App Designer).
2. Numărul temei și numele folderului (`Project_T14_GogaPreda`?).
3. Faptul că pipeline-ul inițial a fost generat de un instrument AI și cum trebuie declarat/adaptat.
4. Licența AIDER: Zenodo indică CC BY 4.0, depozitul GitHub al autorului indică GPL-3.0 – de menționat ambele, imaginile nu se redistribuie.
