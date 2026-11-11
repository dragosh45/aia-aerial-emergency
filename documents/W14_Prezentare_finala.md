# W14 – Susținerea proiectului: prezentare 12–15 min, demo 5–10 min, întrebări

> Format (p. 12): 25–30 min în total – prezentare 12–15 min (**fiecare membru își prezintă partea**), demonstrație 5–10 min (video doar ca rezervă),
> întrebări 5–10 min pentru fiecare membru despre partea proprie, soluția de ansamblu și noțiunile de bază din curs.
> Notare (p. 13): demo 15, prezentare 8, răspunsuri individuale 12, fișiere 5 (minim 20 la susținere pentru promovare).
> **Presentation.pptx NU este produs.** Cifrele trebuie să fie cele reproduse de echipă și din raportul final.

## 1. Prezentare (≈ 14 min)
| # | Slide | Cine | Timp |
|---|---|---|---|
| 1 | Titlu, echipă, roluri | Răzvan | 0:30 |
| 2 | Problema și utilizatorul (prioritizare pentru operator) | Răzvan | 1:00 |
| 3 | Stadiul actual și seturi de date (AIDER, EmergencyNet, FloodNet, xBD) | Răzvan | 1:00 |
| 4 | Specificații: PEAS, macro-F1, soluția trivială (0.684 / 0.162), cerințe de siguranță | Răzvan | 1:00 |
| 5 | Date: clase, dimensiuni, duplicate, explorare | Răzvan | 1:15 |
| 6 | Împărțirea fără scurgeri: grupuri de duplicate, testul folosit o dată | Răzvan | 0:45 |
| 7 | Baseline: HSV + HOG + SVM, selecție pe validare | Dragoș | 1:15 |
| 8 | Model îmbunătățit: transfer learning MobileNetV3-Small, antrenare, curba | Dragoș | 1:30 |
| 9 | Tabelul de variante (EfficientNet-B0, seed-uri – dacă realizate) | Dragoș | 0:45 |
| 10 | Aplicația: diagramă, interfață, timp de inferență (≈11 ms/imagine CPU la rularea AI) | Dragoș | 1:00 |
| 11 | Rezultate pe test: tabel comparativ + matrici de confuzie | Răzvan | 1:15 |
| 12 | Analiza erorilor + robustețe + condiții noi | Răzvan | 1:00 |
| 13 | Limite, etică, siguranță | Dragoș | 0:45 |
| 14 | Concluzii, lucrări viitoare, declarația AI | ambii | 0:45 |
| | **Total** | | **≈ 13:45** |

## 2. Script demo (5–10 min) – Dragoș conduce, Răzvan comentează erorile
1. *(0:30)* Terminal: `python app/app.py` → browser `http://127.0.0.1:7860`. Explicați: modelul se încarcă o dată; fiecare imagine trece prin aceeași preprocesare ca la evaluare (redimensionare 224, normalizare ImageNet).
2. *(2:00)* 5 imagini de test (câte una pe clasă) → clasa + scoruri; comentați avertismentul.
3. *(1:30)* Eroare cunoscută cu scor mare (ex. `collapsed_building_image0007.jpg` → `normal`, 0.997) – de ce scorul nu e probabilitate.
4. *(1:30)* Imagine perturbată (blur / JPEG) → scăderea scorului; legătura cu `robustness_test.csv`.
5. *(1:00)* `--model baseline` pe aceeași imagine → diferența dintre trăsături manuale și CNN.
6. *(1:00, dacă există)* Imagine nouă, legală, din afara AIDER (W11) – rezultatul real, chiar dacă e greșit.
7. *(0:30)* Terminal: `python -m pytest -v` (dovadă că proiectul e rulabil de altcineva).
Rezervă: `documents/Demo.mp4` (de filmat) + capturi.

## 3. Întrebări probabile și răspunsuri scurte
### Pentru Răzvan (date, evaluare)
| Întrebare | Răspuns scurt |
|---|---|
| Ce este train / validation / test? | Train: modelul învață ponderile. Validare: alegem hiperparametri/modelul. Test: estimare finală onestă, folosit o singură dată (Curs 3). |
| Ce este data leakage? Cum l-ați evitat? | Informație din test ajunsă în antrenare (ex. aceeași imagine sau aproape aceeași în ambele). Am grupat duplicatele exacte (SHA-256) și aproape-duplicatele (pHash, Hamming ≤ 4); un grup merge într-un singur subset. Echivalent cu ferestrele din aceeași înregistrare (Curs 4). |
| Ce scurgere rămâne posibilă? | Imagini diferite din același eveniment – AIDER nu are metadate de eveniment, deci nu putem grupa pe eveniment. |
| Ce sunt precision și recall? | Precision = din ce am prezis clasa X, cât e corect. Recall = din toate imaginile reale X, câte am găsit. |
| De ce macro-F1? | F1 = media armonică a P și R; macro = media pe clase, fiecare clasă egală. Cu 68% „normal”, accuracy ar fi înșelătoare. |
| Cum citești matricea de confuzie? | Rânduri = clasa adevărată, coloane = clasa prezisă; diagonala = corecte. Ex.: 6 imagini traffic_incident prezise normal. |
| Ce faceți cu dezechilibrul claselor? | Împărțire stratificată, ponderi pe clase în pierdere/SVM, metrică macro-F1, raportare per clasă. |
| Care e cea mai gravă eroare? | FN – urgență prezisă normal (14 la modelul îmbunătățit, 84 la baseline, rulare AI). |

### Pentru Dragoș (modele, aplicație)
| Întrebare | Răspuns scurt |
|---|---|
| Ce este overfitting? Cum îl vedeți? | Modelul memorează antrenarea și generalizează slab: pierderea pe train scade, dar performanța pe validare stagnează/scade. Am folosit augmentare, weight decay și early stopping pe macro-F1 de validare. |
| Ce este transfer learning? | Pornim de la o rețea antrenată pe ImageNet (trăsături generale: margini, texturi) și o adaptăm la 5 clase; necesită mai puține date și timp (ca Lab L07 cu ResNet-18). |
| De ce MobileNetV3-Small? | Mică (fișier 6.22 MB) și rapidă pe CPU (~11 ms/imagine la rularea AI), potrivită pentru drone/edge, ca motivația EmergencyNet. |
| Ce face baseline-ul? | Histograme de culoare HSV (32 valori) + HOG (1764 valori) → standardizare → SVM RBF; C ales pe validare. |
| De ce a eșuat SVM calibrat? | Calibrarea pe date dezechilibrate a anulat efectul ponderilor de clasă: aproape totul prezis „normal” (val macro-F1 0.26). |
| Ce înseamnă scorul afișat? | Ieșirea softmax; nu e o probabilitate calibrată – 13 din 34 erori au scor ≥ 0.90. |
| Cum ați asigurat reproductibilitatea? | Seed 42 (python, numpy, torch), configurație YAML, teste pytest pe date sintetice, protecție la reevaluarea testului. |
| Ce ați face mai departe? | Mai multe seed-uri/validare încrucișată, calibrare, Grad-CAM, date noi cu metadate de eveniment, rulare pe Raspberry Pi/dronă. |

### Pentru ambii (soluția de ansamblu)
| Întrebare | Răspuns scurt |
|---|---|
| Ce ați făcut voi și ce a făcut instrumentul AI? | Răspuns onest conform declarației din raport și LOG: codul inițial și prima rulare au fost generate de AI; noi am reprodus, verificat, modificat și extins (enumerați concret). |
| Explicați linia X din cod. | Fiecare membru trebuie să poată explica orice fișier din `functions/` (p. 14). |
| Este sistemul gata de folosit în realitate? | Nu – prototip academic; date de pe web, scoruri necalibrate, nevalidat pe evenimente noi; omul decide. |
