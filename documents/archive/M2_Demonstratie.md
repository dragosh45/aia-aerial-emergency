# M2 (W12) – Demonstrație, listă de erori și riscuri

> Livrabil W12 (p. 9): «Demonstration; list of errors and risks». Notare M2: 10 puncte – sistem funcțional cu modelul îmbunătățit, primele concluzii despre erori (p. 13).
> **Notă de proveniență:** Cifrele de mai jos provin din rularea locală reproductibilă din `results_team/` și `models_team/` (Apple Silicon MPS, 2026-12-04, asistată AI — de validat și asumat de echipă; referința AI inițială din 2026-11-04 rămâne separată în `results/`).

## 1. Schelet prezentare + demo (≈ 10 min)
| # | Conținut | Cine | Timp |
|---|---|---|---|
| 1 | Recapitulare: problema, PEAS, date AIDER (6433 imagini), împărțirea fără scurgeri (`4506 / 965 / 962`) | Răzvan | 0:45 |
| 2 | Modelul îmbunătățit: `MobileNetV3-Small`, ImageNet, 224×224, `AdamW` lr `5e-4`, cosine schedule, CE ponderată pe clase, early stopping pe val macro-F1 (epoca optimă 11, val macro-F1 **`0.9453`**) | Dragoș | 1:15 |
| 3 | **Tabelul de variante (W9, doar pe validare):** `MobileNetV3-Small 224px` (`0.9453`, `6.22 MB`) vs. `EfficientNet-B0` (`0.9408`, `16.29 MB`) vs. `MobileNetV3-Small 160px` (`0.9401`) + stabilitate `seed=7` (`0.9635`) | Dragoș | 1:00 |
| 4 | Rezultate pe test (962 imagini, evaluat o dată): baseline **`0.7370` / `0.5809`** vs. îmbunătățit **`0.9719` / `0.9548`** (accuracy / macro-F1); ambele matrici de confuzie | Răzvan | 1:15 |
| 5 | **Demo live offline cu Grad-CAM** (`app/app.py --model-path models_team/model_improved.pt`) | Dragoș | 3:00 |
| 6 | Lista erorilor (27/962 CNN vs. 253/962 baseline) + robustețe (§3) | Răzvan | 1:30 |
| 7 | Lista riscurilor, supervisor de siguranță (`Fișa disciplinei` §9.6) și pașii W13–W14 (§4) | ambii | 1:00 |

## 2. Scenariu demo live
1. `python app/app.py --model improved --model-path models_team/model_improved.pt` → browser `http://127.0.0.1:7860` (rulează **complet offline**).
2. 5 imagini de test (câte una per clasă) → clasă prezisă + scoruri softmax + **hartă Grad-CAM** + latență.
3. O eroare cunoscută cu scor mare din `results_team/metrics/misclassified_test.csv`: **`fire/fire_image0159.jpg`** prezisă `normal` cu scor **`0.9999`** (sau `traffic_incident/traffic_incident_image0246.jpg` → `collapsed_building`, `0.9968`) — demonstrează vizual de ce scorul mare nu garantează corectitudinea.
4. Aceeași imagine degradată (blur `r=3.0` sau JPEG `q=10`) → scorurile scad conform `robustness_test.csv`.
5. `python app/app.py --model baseline --model-path models_team/model_baseline.joblib --port 7861` → comparație directă cu baseline-ul HSV+HOG+SVM.
Rezervă: video scurt înregistrat + capturi de ecran.

## 3. Lista erorilor (din `results_team/metrics/improved_test.json` și `misclassified_test.csv`)
**Model îmbunătățit (`MobileNetV3-Small`) – 27 erori din 962** (vs. **253 erori din 962** la baseline — reducere de **9,4×**):

| Tip de eroare | Baseline (`253` erori) | Îmbunătățit (`27` erori) | Detaliu model îmbunătățit |
|---|---:|---:|---|
| **Urgență prezisă `normal` (FN — cel mai grav)** | `84 / 304` (`27.6%`) | **`9 / 304` (`2.96%`)** | `flooded_areas→normal` 3, `collapsed_building→normal` 2, `fire→normal` 2, `traffic_incident→normal` 2 |
| **Normal prezis urgență (FP)** | `113 / 658` (`17.2%`) | **`13 / 658` (`1.98%`)** | `normal→collapsed_building` 6, `normal→flooded_areas` 4, `normal→traffic_incident` 2, `normal→fire` 1 |
| **Confuzii între clase de urgență** | `56` | **`5`** | `collapsed→fire` 1, `collapsed→traffic` 1, `fire→traffic` 1, `traffic→collapsed` 1, `traffic→flood` 1 |

- **Performanță per clasă (toate clasele de urgență au Recall ≥ 94,4% și F1 ≥ 0,929):**
  - `collapsed_building`: P `91.1%`, R `94.7%`, F1 **`0.9290`** (`72/76`)
  - `fire`: P `97.4%`, R `96.2%`, F1 **`0.9677`** (`75/78`, față de `43.6%` recall la baseline!)
  - `flooded_areas`: P `93.8%`, R `96.2%`, F1 **`0.9494`** (`75/78`)
  - `traffic_incident`: P `94.4%`, R `94.4%`, F1 **`0.9444`** (`68/72`)
  - `normal`: P `98.6%`, R `98.0%`, F1 **`0.9832`** (`645/658`)
- **Necălare (overconfidence):** **13 din cele 27 erori (48,1%)** au scor softmax $\ge 0.90$ → scorurile **nu sunt probabilități calibrate**; un prag fix nu elimină erorile critice.
- **Robustețe (`results_team/metrics/robustness_test.csv`):** macro-F1 curat **`0.9548`** → perturbații moderate (`JPEG q=30` `0.9490`, `dark ×0.5` `0.9423`, `blur r=1.5` `0.9395`, `bright ×1.5` `0.9355`) scad sub `2 pp`; degradări severe (`JPEG q=10` `0.8891`, `blur r=3.0` `0.8864`) scad cu `~6,6–6,8 pp`, rămânând cu peste `30 pp` peste baseline-ul curat (`0.5809`).

## 4. Lista riscurilor și arhitectura de siguranță (`Fișa disciplinei` §9.6)
| Risc | Efect | Măsură tehnică / de siguranță |
|---|---|---|
| Imagini din același eveniment în train și test (AIDER nu are ID de eveniment) | estimare optimistă | raportat onest; completat cu test pe 20–50 imagini externe legale (W11) |
| Etichete contradictorii (2 perechi identice `normal ↔ traffic_incident`) | zgomot etichete | detectate cu SHA-256 și izolate în același subset |
| Distribuție diferită în zbor real (altitudine, noapte, ceață, blur) | scădere performanță | test de robustețe + avertisment vizibil în UI |
| Scoruri softmax necalibrate (13/27 erori cu scor ≥ 0.90) | încredere falsă a operatorului | avertisment explicit + hartă Grad-CAM pentru inspecție vizuală umană |
| Acționare directă a dronei de către CNN | risc de siguranță fizică | **interzis**: AI doar în stratul de percepție/triaj; controlul zborului rămâne pe autopilot certificat (PX4) cu **safety supervisor** (geofence, baterie, failsafe, override uman) |
| Confidențialitate și reglementare (EU AI Act 2024/1689) | date personale / uz neautorizat | prototip academic, om în buclă obligatoriu, imaginile AIDER nu se redistribuie |
| Utilizare AI nedeclarată | anularea proiectului (`Proiect.pdf` p. 14) | declarare explicită în raport și prezentare; ambii membri pot explica fiecare linie |
