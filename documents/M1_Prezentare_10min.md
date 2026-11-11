# M1 (W7) – Prezentare 10 minute: schelet slide cu slide

> Livrabil W7 (p. 9): «10-minute presentation (problem, data, first model, plan)». Notare M1: 15 puncte – problemă bine descrisă, date pregătite,
> primul model funcțional, plan realist (p. 13). **Presentation.pptx NU este produs** – slide-urile le face echipa după acest schelet.
> Folosiți pe slide-uri **doar cifre reproduse de echipă** (`results_team/`); valorile de mai jos sunt cele ale rulării AI (`results/`), ca referință.

| # | Slide | Conținut | Cine | Timp |
|---|---|---|---|---|
| 1 | Titlu | titlul temei, echipa, disciplina, coordonatoarea; o imagine aeriană exemplu (din AIDER, cu citare) | Răzvan | 0:20 |
| 2 | Problema | dronele produc multe imagini; operatorul nu le poate vedea pe toate; obiectiv: **prioritizare** automată în 5 clase | Răzvan | 1:00 |
| 3 | Cum se face azi | inspecție manuală; CNN-uri ușoare pentru drone (Kyrkou & Theocharides 2019, EmergencyNet 2020); transfer learning | Răzvan | 1:00 |
| 4 | PEAS + tip problemă | tabelul PEAS; clasificare supervizată multi-clasă dezechilibrată | Răzvan | 0:45 |
| 5 | Datele | AIDER: 6433 imagini; collapsed_building 511, fire 521, flooded_areas 526, normal 4390, traffic_incident 485; 0 corupte; figura `class_distribution.png` | Răzvan | 1:00 |
| 6 | Calitatea datelor | 2 perechi exacte între clase (etichete contradictorii), 567 perechi aproape-duplicate, 217 clustere; de ce contează (leakage) | Răzvan | 0:45 |
| 7 | Împărțirea | train 4506 / val 965 / test 962, stratificat pe grupuri, suprapunere 0; testul se folosește o singură dată | Răzvan | 0:30 |
| 8 | Măsura succesului | macro-F1; soluția trivială „totul normal”: accuracy 0.684, macro-F1 0.162; ținte propuse | Dragoș | 0:45 |
| 9 | Baseline | HSV (32) + HOG (1764) = 1796 trăsături; standardizare; SVM RBF / regresie logistică cu `class_weight='balanced'`; alegere pe validare | Dragoș | 1:00 |
| 10 | Rezultate baseline (validare) | tabel candidați (svm_rbf C=1: val macro-F1 0.6175, val accuracy 0.7668); matricea de confuzie de **validare**; confuzia dominantă: urgențe ↔ normal | Dragoș | 1:00 |
| 11 | Ce am învățat din eșec | SVM calibrat (Platt) a prezis aproape totul „normal” (val macro-F1 0.2603) → lecția despre dezechilibru | Dragoș | 0:30 |
| 12 | Plan W8–W14 | MobileNetV3-Small (transfer learning), variante (EfficientNet-B0, alt seed), aplicație, teste în condiții noi, M2, raport | Dragoș | 0:45 |
| 13 | Utilizarea AI + întrebări | declarația onestă: pipeline-ul inițial generat de un instrument AI; ce am verificat/reprodus noi; întrebări | ambii | 0:20 |
| | **Total** | | | **≈ 9:40** |

## Reguli
- Un mesaj pe slide; axe etichetate; 3–4 zecimale maxim.
- Nu arătați încă rezultate pe test pentru modelul vostru (testul se folosește după alegerea finală, W10). Dacă arătați cifrele AI pe test, marcați-le clar „rulare instrument AI, nereprodus încă”.
- Repetiție de 2 ori cu cronometru; fiecare știe și partea celuilalt.

## Întrebări probabile la M1
| Întrebare | Răspuns scurt |
|---|---|
| De ce macro-F1 și nu accuracy? | 68% din imagini sunt „normal”; un model care spune mereu „normal” are 0.684 accuracy dar macro-F1 0.162. |
| De ce validare separată de test? | Alegerile (C, model) se fac pe validare; testul rămâne neatins ca estimare onestă. |
| Ce faceți cu duplicatele? | Le grupăm (SHA-256 + pHash) și tot grupul merge în același subset → fără scurgeri. |
| De ce nu MATLAB? | (De confirmat cu coordonatoarea) – PyTorch/torchvision au MobileNetV3 preantrenat; logica e aceeași ca în Lab L07. |
