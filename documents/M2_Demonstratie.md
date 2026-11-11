# M2 (W12) – Demonstrație, listă de erori și riscuri

> Livrabil W12 (p. 9): «Demonstration; list of errors and risks». Notare M2: 10 puncte – sistem funcțional cu modelul îmbunătățit, primele concluzii
> despre erori (p. 13). Cifrele de mai jos sunt din rularea **instrumentului AI** (`results/metrics/`); echipa le înlocuiește cu ale sale după reproducere.

## 1. Schelet prezentare + demo (≈ 10 min)
| # | Conținut | Cine | Timp |
|---|---|---|---|
| 1 | Recapitulare: problema, datele, împărțirea (1 slide) | Răzvan | 0:45 |
| 2 | Modelul îmbunătățit: MobileNetV3-Small, ImageNet, 224×224, AdamW lr 5e-4, CE ponderată, early stopping (cea mai bună epocă 11, val macro-F1 0.9427); curba `improved_training_curve.png` | Dragoș | 1:15 |
| 3 | Tabelul de variante (W9) – completat de echipă | Dragoș | 0:45 |
| 4 | Rezultate pe test: baseline 0.7370 / 0.5809 vs. îmbunătățit 0.9647 / 0.9451 (accuracy / macro-F1); cele două matrici de confuzie | Răzvan | 1:15 |
| 5 | **Demo live** (vezi §2) | Dragoș | 3:00 |
| 6 | Lista erorilor (§3) | Răzvan | 1:30 |
| 7 | Lista riscurilor (§4) și pașii următori | ambii | 1:00 |

## 2. Scenariu demo live
1. `python app/app.py` → browser `http://127.0.0.1:7860` (pe laptopul echipei).
2. 5 imagini din test, câte una pe clasă → clasă + scoruri.
3. O eroare cunoscută cu scor mare, de ex. `collapsed_building/collapsed_building_image0007.jpg` prezisă `normal` cu scor 0.9970 (`misclassified_test.csv`) – arată că scorul mare nu garantează corectitudinea.
4. Aceeași imagine comprimată JPEG (calitate 10) sau neclară → scorurile se schimbă.
5. `python app/app.py --model baseline` pe aceeași imagine → comparație.
Rezervă: video scurt înregistrat în W12 + capturi de ecran.

## 3. Lista erorilor (din date reale)
**Model îmbunătățit – 34 erori din 962** (matricea de confuzie din `improved_test.json`, rânduri = adevărat):

| Tip | Număr | Detaliu |
|---|---|---|
| Urgență prezisă „normal” (**FN**, cel mai grav) | 14 din 304 imagini de urgență | traffic_incident→normal 6, fire→normal 4, collapsed_building→normal 2, flooded_areas→normal 2 |
| Normal prezis urgență (**FP**) | 16 din 658 imagini normale | normal→collapsed_building 7, normal→flooded_areas 6, normal→traffic_incident 3 |
| Confuzii între urgențe | 4 | traffic_incident→collapsed_building 2, traffic_incident→flooded_areas 1, collapsed_building→traffic_incident 1 |

- Clasa cea mai slabă: `traffic_incident` (recall 0.875, F1 0.906). `fire`: precision 1.000, recall 0.949.
- 13 din cele 34 erori au scorul clasei prezise ≥ 0.90; 8 au scor < 0.60 → scorurile **nu sunt calibrate**; un prag simplu nu elimină erorile.
- Cauze probabile (ipoteze de verificat vizual în galerie): drumuri/parcări aglomerate fără accident; terenuri arate/umede sau ape naturale confundate cu inundații; zone urbane dense/șantiere confundate cu dărâmături; incendii mici sau fum slab; imagini de pe web cu text/logo-uri.

**Baseline – 253 erori din 962:** urgență→normal 84, normal→urgență 113, între urgențe 56; cele mai frecvente: normal→flooded_areas 44, normal→collapsed_building 35, fire→normal 28.

**Robustețe (macro-F1 test, `robustness_test.csv`):** model îmbunătățit 0.9451 curat → 0.8527 la blur r=3.0 (−0.092) și 0.8553 la JPEG q=10 (−0.090); perturbațiile moderate (blur 1.5, luminozitate ×0.5/×1.5, JPEG 30) scad cu 0.014–0.019.

## 4. Lista riscurilor
| Risc | Efect | Măsură |
|---|---|---|
| Imagini din același eveniment în train și test (fără metadate) | rezultate optimiste | discutat ca limită; teste pe imagini noi (W11) |
| Etichete contradictorii (2 perechi identice normal ↔ traffic_incident) | zgomot în antrenare/evaluare | raportat; păstrate în același subset |
| Distribuție diferită în practică (altitudine, cameră, vreme, noapte) | scădere de performanță | testele de robustețe; avertisment în aplicație |
| Scoruri necalibrate | încredere falsă a operatorului | text de avertisment; extensie: calibrare (W11) |
| Un singur seed / o singură împărțire | nu știm variabilitatea | variante cu alt seed (W9) |
| Folosirea ca sistem operațional | decizii greșite | prototip academic, om în buclă obligatoriu |
| Confidențialitate (imagini aeriene cu persoane/vehicule) | date personale | fără imagini proprii cu persoane identificabile; nu redistribuim AIDER |
| Utilizare AI nedeclarată | anularea proiectului (p. 14) | declarare completă; fiecare membru explică orice linie |
