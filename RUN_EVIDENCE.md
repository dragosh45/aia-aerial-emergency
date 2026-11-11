# RUN_EVIDENCE – dovada rulării

**Data: 2026-11-04 (UTC). Executat de: instrumentul AI (agent de programare), NU de studenți.**
Echipa trebuie să reruleze pașii pe calculatorul propriu și să compare cifrele; diferențe mici sunt posibile (alt CPU, alte versiuni de biblioteci).

## 1. Mediu
- VM Linux (`Linux-6.17.0-1019-aws-x86_64`), Python 3.11.17, **fără GPU**.
- `nproc` = 32, dar cota cgroup `/sys/fs/cgroup/cpu.max` = `8000000 1000000` → **8 nuclee efective**.
- torch 2.14.1+cpu, torchvision 0.29.1+cpu, scikit-learn 1.9.1, scikit-image 0.26.0, Pillow 12.3.0, ImageHash 4.3.2, numpy 1.26.4, pandas 2.3.3, gradio 6.31.0.
  Complet: `results/environment.json`.

## 2. Date
- Descărcat `AIDER.zip` de la `https://zenodo.org/records/3888300/files/AIDER.zip?download=1` cu `curl` (prima încercare reușită, ~2 min 47 s),
  275 701 096 octeți, **MD5 `1ad4eb02ed156e8dfa19986ff382e58b` – identic cu valoarea Zenodo**. Dezarhivat în `/home/ubuntu/aider_data/AIDER` (în afara proiectului).
- Foldere reale: `collapsed_building` 511, `fire` 521, `flooded_areas` 526, `normal` 4390, `traffic_incident` 485 → **6433** imagini `.jpg`.
- Imagini corupte: **0**. Lățime 123–5184 px (mediană 400), înălțime 152–… px (mediană 360) – vezi `results/data_checks/data_summary.json`.
- Duplicate (înainte de împărțire): **2 perechi exacte** (SHA-256), ambele **între clase diferite** (`normal/normal_image2148.jpg` = `traffic_incident/traffic_incident_image0411.jpg`;
  `normal/normal_image2334.jpg` = `traffic_incident/traffic_incident_image0119.jpg`); **567 perechi aproape-duplicate** (pHash 64 biți, Hamming ≤ 4).
  6023 clustere în total, 217 clustere cu ≥2 imagini (627 imagini; cluster maxim 16 imagini). 623 din cele 627 sunt în clasa `normal`.
- Împărțire (seed 42, stratificată pe grupuri): train 4506 / val 965 / test 962; suprapunere 0 pe cale, SHA-256 și cluster între oricare două subseturi.

| clasă | train | val | test | total |
|---|---|---|---|---|
| collapsed_building | 358 | 77 | 76 | 511 |
| fire | 365 | 78 | 78 | 521 |
| flooded_areas | 369 | 79 | 78 | 526 |
| normal | 3073 | 659 | 658 | 4390 |
| traffic_incident | 341 | 72 | 72 | 485 |

Notă: nu există metadate de eveniment/zbor → independența pe eveniment nu a fost verificată.

## 3. Comenzi exacte (în ordinea rulării finale) și durate
```bash
cd /home/ubuntu/aia_aerial_emergency
curl -L --retry 2 -o /home/ubuntu/aider_data/AIDER.zip "https://zenodo.org/records/3888300/files/AIDER.zip?download=1"
md5sum /home/ubuntu/aider_data/AIDER.zip && unzip -q -o AIDER.zip     # în /home/ubuntu/aider_data
python main.py check        # 30.0 s real (23.6 s intern)
python main.py split        # câteva secunde
python main.py baseline     # 246.8 s (rulat cu baseline.n_jobs=32, vezi §5)
python main.py improved     # 1015.9 s (17 min 0.7 s real), 8 fire torch
python main.py evaluate     # 15.4 s intern (21.0 s real) – PRIMA și singura evaluare pe test
python main.py robustness   # 83.7 s intern (89.0 s real)
python main.py gallery      # miniaturi în results/gallery (ignorat de git)
python -m pytest -v         # 13 passed in 12.75 s
python app/app.py --port 7860   # verificat: HTTP 200 + predicție prin gradio_client, apoi oprit
```
Jurnale: `results/logs/*.log` (logger) și `results/logs/stdout/*.log` (ieșirea consolei). Timpi: `results/timings.json`.

## 4. Rezultate măsurate
### Baseline – selecție pe validare (965 imagini), 1796 trăsături (32 HSV + 1764 HOG)
| candidat | val macro-F1 | timp fit |
|---|---|---|
| logreg C=0.01 | 0.5274 | 43.7 s |
| logreg C=0.1 | 0.5139 | 68.5 s |
| logreg C=1.0 | 0.4972 | 76.4 s |
| **svm_rbf C=1.0 (ales)** | **0.6175** | 19.2 s |
| svm_rbf C=10.0 | 0.5777 | 15.3 s |

Validare baseline ales: accuracy 0.7668, macro-F1 0.6175.

### Model îmbunătățit – MobileNetV3-Small, ImageNet, 224×224, batch 32, AdamW lr 5e-4, cosine, CE ponderată
Epoci rulate: 15 (maxim configurat); cea mai bună: **epoca 11**, val accuracy 0.9658, val macro-F1 0.9427. Istoric: `results/metrics/improved_history.csv`.

### Test (962 imagini, evaluat o singură dată)
| model | accuracy | macro-F1 | ms/imagine (CPU, batch 1, 200 imagini) |
|---|---|---|---|
| baseline (HSV+HOG+SVM) | 0.7370 | 0.5809 | 10.42 |
| MobileNetV3-Small | 0.9647 | 0.9451 | 11.01 |

Matrici de confuzie (rânduri = adevărat, ordinea: collapsed_building, fire, flooded_areas, normal, traffic_incident):
- baseline: `[[50,3,3,14,6],[11,34,2,28,3],[9,1,41,20,7],[35,13,44,545,21],[3,5,3,22,39]]`
- îmbunătățit: `[[73,0,0,2,1],[0,74,0,4,0],[0,0,76,2,0],[7,0,6,642,3],[2,0,1,6,63]]`

Per clasă: `results/metrics/per_class_test.csv`; robustețe: `results/metrics/robustness_test.csv` (aceleași cifre ca în README).
Robustețea a reutilizat imaginile de test (fără nicio alegere de model pe baza lor).

## 5. Încercări eșuate / abateri (raportate onest)
1. **Baseline, încercarea 1**: SVM cu `CalibratedClassifierCV` (Platt). Pe validare SVM a dat macro-F1 0.2603 (C=1) și 0.2331 (C=10) – aproape totul prezis `normal`;
   s-a ales atunci logreg C=0.1 (0.5139). Cauză probabilă: calibrarea pe date dezechilibrate anulează efectul `class_weight`. S-a înlocuit cu `SoftmaxSVC`
   (decizie SVM echilibrată, scoruri softmax necalibrate) și s-a adăugat logreg C=0.01; baseline-ul a fost reantrenat. Decizia s-a luat **doar pe validare**,
   înainte de orice evaluare pe test. Jurnale: `results/logs/attempt1/`.
2. **Improved, încercările 1–2**: eroare `unable to allocate shared memory (shm)` (/dev/shm = 64 MB în VM) cu `num_workers=8`. Soluție: `num_workers: 0` + cache RAM al imaginilor redimensionate.
3. **Improved, încercarea 3**: 32 de fire torch pe o cotă de 8 nuclee → ~24 s / batch (măsurat); oprit manual după ~9 min fără nicio epocă terminată.
   Cerința inițială „32 threads” nu a fost respectată intenționat: s-au folosit **8 fire** (cota reală). `baseline.n_jobs` a fost schimbat în config la 8 **după** rularea baseline-ului
   (care a rulat cu 32 de procese); modelul rezultat nu depinde de n_jobs, doar timpul.
4. Prima lansare a baseline-ului a eșuat imediat (`/usr/bin/time` inexistent în VM), fără niciun calcul; relansat cu `time` din bash.
5. Hiperparametrii nu au fost optimizați extensiv (o singură configurație CNN, 5 candidați baseline, un singur seed).

## 6. Ce NU a fost executat
- Nicio rulare pe GPU, dronă sau Raspberry Pi.
- Fără validare încrucișată / mai multe seed-uri / intervale de încredere.
- Fără test pe imagini din afara AIDER („condiții noi” – W11) și fără evaluare a calibrării scorurilor.
- Demo-ul a fost verificat doar automat (HTTP 200 + o predicție prin API), nu prin utilizare manuală în browser.
