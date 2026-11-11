# W3 – Fișa de specificații (Anexa A, Proiect.pdf p. 15)

> Livrabil W3 (p. 9): «Specification sheet (Appendix A template) + work plan». Planul de lucru: [`01_Plan_W1-W14.md`](01_Plan_W1-W14.md).
> Schiță redactată de un instrument AI; cifrele sunt citite din `results/` (rularea AI din 2026-11-04). **Echipa validează, modifică și își asumă**
> fiecare răspuns; pragurile sunt **ținte propuse ale echipei**, nu cerințe ale cursului.

## 1. Titlul proiectului și echipa
**Clasificarea cu ajutorul inteligenței artificiale a situațiilor de urgență din imagini aeriene** – Răzvan Goga, Dragoș Preda (temă proprie, T14 de confirmat).

## 2. Ce problemă rezolvăm (3–4 propoziții)
După un dezastru, dronele pot fotografia rapid o zonă mare, dar un operator trebuie să analizeze manual fiecare imagine. Sistemul nostru primește
o imagine aeriană și o încadrează automat într-una din 5 clase: clădire prăbușită, incendiu, zonă inundată, accident rutier sau scenă normală.
Scopul este **prioritizarea** imaginilor pentru operator (cele cu posibile urgențe primele), nu luarea automată a deciziilor de intervenție.
Comparăm un model clasic (trăsături de culoare și formă + SVM) cu o rețea neuronală convoluțională preantrenată (transfer learning).

## 3. Cine folosește sistemul
Operatori din centre de coordonare a intervențiilor (ISU / dispecerat) sau piloți de dronă care monitorizează o zonă afectată; ca prototip academic –
echipa și evaluatorii. Sistemul **asistă** omul; decizia rămâne la operator.

## 4. PEAS
| Element | Descriere |
|---|---|
| **P – Performance** | macro-F1 pe setul de test (principal), accuracy, recall pe fiecare clasă de urgență, timp de inferență / imagine, mărimea modelului |
| **E – Environment** | imagini aeriene RGB (dronă / elicopter / web), altitudini, unghiuri, iluminare, rezoluții diferite (123–5184 px lățime în AIDER); clasa normală dominantă |
| **A – Actuators** | afișarea clasei prezise, a scorurilor pe clase și a unui avertisment în interfața Gradio (fără acțiune fizică) |
| **S – Sensors** | camera RGB a dronei (în proiect: fișiere imagine încărcate de utilizator) |

## 5. Tipul problemei de învățare
**Învățare supervizată – clasificare multi-clasă (5 clase), dezechilibrată**, la nivel de imagine întreagă (nu detecție, nu segmentare).
Baseline: trăsături manuale (histograme HSV + HOG) + SVM RBF / regresie logistică. Model îmbunătățit: transfer learning cu MobileNetV3-Small preantrenat pe ImageNet.

## 6. Ce date folosim
- **Sursa:** AIDER, Zenodo doi:10.5281/zenodo.3888300 (Kyrkou & Theocharides); licență CC BY 4.0 conform Zenodo (GPL-3.0 pe GitHub-ul autorului). Imaginile **nu** se pun în repo.
- **Număr și clase** (`results/data_checks/data_summary.json`): 6433 imagini RGB, 0 corupte – collapsed_building 511, fire 521, flooded_areas 526, normal 4390, traffic_incident 485.
- **Calitate:** 2 perechi de duplicate exacte, ambele între clase diferite (normal ↔ traffic_incident); 567 perechi aproape-duplicate (pHash, Hamming ≤ 4); 217 clustere cu ≥ 2 imagini (627 imagini).
- **Împărțire** (seed 42, stratificată, pe grupuri – clusterele de duplicate rămân în același subset; `results/splits/split_table.csv`):

| clasă | train | val | test | total |
|---|---|---|---|---|
| collapsed_building | 358 | 77 | 76 | 511 |
| fire | 365 | 78 | 78 | 521 |
| flooded_areas | 369 | 79 | 78 | 526 |
| normal | 3073 | 659 | 658 | 4390 |
| traffic_incident | 341 | 72 | 72 | 485 |
| **total** | **4506** | **965** | **962** | **6433** |

Verificare scurgeri (`split_report.json`): 0 suprapuneri pe cale, SHA-256 și cluster. Limită: lipsesc metadatele de eveniment.

## 7. Cum măsurăm succesul
**Metrica principală: macro-F1 pe test** (media F1 pe cele 5 clase – fiecare clasă contează egal, indiferent de mărime). Secundar: accuracy, recall pe clasă, timp/imagine.

**Ce obține o soluție foarte simplă** (calculat din numărul de imagini de test, `split_table.csv`):
- *Clasa majoritară* („totul este normal”): accuracy = 658 / 962 = **0.684**; F1(normal) = 2·0.684·1 / (0.684 + 1) = 0.812, F1 = 0 pentru celelalte 4 clase → **macro-F1 = 0.812 / 5 = 0.162**. Recall pe toate urgențele = 0.
- *Ghicire aleatoare proporțională cu frecvența claselor*: macro-F1 așteptat ≈ 0.20 (valoare teoretică, nu măsurată).

Deci o accuracy de ~0.68 nu înseamnă nimic aici – de aceea folosim macro-F1.

**Praguri-țintă propuse (de confirmat de echipă, fixate înainte de evaluarea finală proprie):**
| Criteriu | Țintă propusă |
|---|---|
| Baseline – macro-F1 test | > 0.162 (clar peste soluția trivială) |
| Model îmbunătățit – macro-F1 test | ≥ 0.80 și cu cel puțin 0.10 peste baseline |
| Recall pe fiecare clasă de urgență (model îmbunătățit) | ≥ 0.85 |
| Timp de inferență pe CPU | ≤ 100 ms / imagine |
| Scădere macro-F1 la perturbații moderate (blur r=1.5, JPEG q=30) | ≤ 0.05 |

*Pentru referință (NU sunt rezultatele echipei până la reproducere):* la rularea instrumentului AI, baseline-ul a obținut macro-F1 0.5809 și MobileNetV3-Small 0.9451 pe test; recall minim pe urgențe 0.875 (traffic_incident); 11.0 ms/imagine (`results/metrics/`).

## 8. Ce se întâmplă dacă modelul greșește
| Tip de eroare | Exemplu | Consecință | Cum o limităm |
|---|---|---|---|
| **FN – urgență ratată** (urgență prezisă „normal”) | incendiu prezis normal | imaginea ajunge târziu la operator → întârzierea intervenției (**cea mai gravă**) | ponderi pe clase, urmărim recall pe urgențe, afișăm top-3 scoruri, operatorul vede și imaginile „normale” cu scor mic |
| **FP – alarmă falsă** (normal prezis urgență) | teren arat prezis inundație | timp pierdut de operator, oboseală la alarme | operatorul confirmă fiecare alarmă; raportăm precision |
| **Confuzie între urgențe** | accident prezis clădire prăbușită | tip de echipaj greșit trimis | sistemul doar prioritizează; tipul se confirmă vizual |
| **Scor încrezător dar greșit** | scor 0.99 pe o eroare | încredere falsă | avertisment permanent în interfață: scorurile nu sunt probabilități calibrate |

Sistemul este un **prototip academic**, nu un dispozitiv de siguranță; nu se folosește pentru decizii operaționale.

## 9. Ce arătăm la demonstrație
1. Pornirea aplicației: `python app/app.py` (local, http://127.0.0.1:7860 pe laptopul echipei).
2. Câte o imagine din fiecare clasă (din setul de test) → clasa prezisă + scorurile.
3. Un caz greșit cunoscut (din `misclassified_test.csv`) și explicația.
4. Aceeași imagine cu blur / compresie → cum scade încrederea.
5. Comparația baseline vs. model îmbunătățit (`--model baseline`).
6. *(Dacă e realizat în W11)* imagini noi, legale, din afara AIDER.

## 10. Riscuri și plan de rezervă
| Risc | Probabilitate | Plan de rezervă |
|---|---|---|
| Python nu este acceptat în locul MATLAB | medie (de confirmat) | refacerea pașilor esențiali în MATLAB (Lab L07 – transfer learning cu ResNet-18) |
| Descărcarea AIDER eșuează | mică | descărcare manuală din browser; depozitul GitHub al autorului (după verificarea versiunii) |
| Antrenarea CNN prea lentă pe laptop | medie | `image_size: 160`, mai puține epoci, GPU din laborator; ca ultimă soluție doar baseline + modelul de referință declarat |
| Rezultate optimiste din cauza imaginilor din același eveniment | mare (nu se poate verifica) | discutat ca limită; teste pe imagini noi în W11 |
| Demo eșuează la M2 / susținere | mică | video de rezervă + capturi de ecran |
| Membru indisponibil | mică | ambii cunosc tot proiectul; code review reciproc |
| Utilizarea AI nedeclarată / neînțeleasă | — | declarare completă (p. 14), studiu săptămânal al codului, informarea coordonatoarei |
