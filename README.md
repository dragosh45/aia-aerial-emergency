# Clasificarea situațiilor de urgență din imagini aeriene cu AI (AIDER)

Proiect pentru disciplina **Aplicații ale Inteligenței Artificiale** (Master AAIMR, anul 1, Universitatea din Craiova).
Echipa: Răzvan Goga, Dragoș Preda. Coordonator: Prof. Cristina Floriana Pană.

> ⚠️ **Notă despre utilizarea AI.** Codul, configurația, testele și documentația din acest repository au fost **generate și rulate
> de un instrument AI** (2026-11-04), nu scrise de studenți. Conform Proiect.pdf (p. 14), echipa trebuie să **declare** această
> utilizare, să **înțeleagă fiecare linie**, să **reruleze** pipeline-ul, să **verifice** cifrele și să **adapteze** codul.
> Rezultatele de mai jos sunt cele măsurate efectiv la rularea instrumentului AI (vezi `RUN_EVIDENCE.md`); nu sunt rezultate ale echipei
> până când echipa nu le reproduce.

## Documentație (ciorne generate de AI — de verificat și asumat de echipă)
- [Matrice de conformitate cu Proiect.pdf](documents/00_Matrice_conformitate.md)
- [Plan W1–W14 cu rolurile Răzvan / Dragoș](documents/01_Plan_W1-W14.md) · [LOG.md](LOG.md) · [jurnale săptămânale](documents/logs/)
- [W1 Fișa echipei](documents/W01_Fisa_echipa.md) · [W2 Problema azi](documents/W02_Problema_azi.md) · [W3 Fișa de specificații](documents/W03_Fisa_specificatii.md)
- [M1 Prezentare 10 min](documents/M1_Prezentare_10min.md) · [M2 Demonstrație](documents/M2_Demonstratie.md) · [W14 Prezentare finală](documents/W14_Prezentare_finala.md) · [Scenariu video](documents/Scenariu_video_2-3min.md)
- [Raport final DRAFT (EN, .md)](documents/report/Final_Report_DRAFT.md) · [PDF](documents/report/Final_Report_DRAFT.pdf)
- [Ghid de rulare pas cu pas](documents/Ghid_rulare_pas_cu_pas.md)
- **NU sunt produse:** `Presentation.pptx` și `Demo.mp4` (există doar schițele de mai sus).

## 1. Scop
Clasificarea unei imagini aeriene (de exemplu de la o dronă) într-una din 5 clase ale setului **AIDER**:
`collapsed_building` (clădire prăbușită / dărâmături), `fire` (incendiu / fum), `flooded_areas` (inundație),
`traffic_incident` (accident rutier), `normal`. Se compară:
- **baseline**: trăsături construite manual (histograme HSV + HOG) + clasificator scikit-learn (SVM / regresie logistică, `class_weight="balanced"`);
- **model îmbunătățit**: transfer learning cu **MobileNetV3-Small** preantrenat pe ImageNet (torchvision), pierdere ponderată pe clase, early stopping pe macro-F1 de validare.

Ambele modele sunt evaluate pe **același set de test**, separat, folosit o singură dată la final. Drona / Raspberry Pi **nu** fac parte din proiect.

## 2. Instalare
```bash
python -m venv .venv && source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu   # varianta doar CPU
pip install -r requirements.txt
```
GPU este opțional (în `configs/config.yaml`: `improved.device: auto`).

## 3. Ordinea de rulare (pas cu pas)
Toate comenzile se rulează din folderul proiectului. Fiecare pas citește rezultatele pasului anterior.

| Pas | Comandă | Ce face | Ieșiri principale |
|---|---|---|---|
| 0 | `python -m pytest -v` | teste unitare + test complet pe date **SINTETICE** | toate testele trebuie să treacă |
| 1 | `python main.py download` | descarcă `AIDER.zip`, verifică MD5, dezarhivează (în afara proiectului) | folderul `data.download_dir` |
| 2 | `python main.py check` | manifest (cale, clasă, mărime, SHA-256), imagini corupte, duplicate exacte + aproape-duplicate (pHash) | `results/data_checks/` |
| 3 | `python main.py split` | împărțire stratificată pe grupuri 70/15/15 (clusterele de duplicate rămân în același subset) | `results/splits/split.csv`, `results/figures/class_distribution.png` |
| 4 | `python main.py baseline` | trăsături HSV+HOG, alegerea clasificatorului **doar pe validare** | `models/model_baseline.joblib`, `results/metrics/baseline_val.json` |
| 5 | `python main.py improved` | transfer learning MobileNetV3-Small | `models/model_improved.pt`, `results/metrics/improved_val.json`, curba de antrenare |
| 6 | `python main.py evaluate` | evaluarea FINALĂ pe test (o singură dată; a doua rulare e blocată fără `--force`) | `results/metrics/*_test.json`, `per_class_test.csv`, `comparison_test.csv`, matrici de confuzie, `misclassified_test.csv`, `inference_time.json` |
| 7 | `python main.py robustness` | test cu blur gaussian, luminozitate, compresie JPEG | `results/metrics/robustness_test.csv` |
| opț. | `python main.py gallery` | miniaturi ale erorilor în `results/gallery/` (ignorat de git, nu se predă) | |
| demo | `python app/app.py` | interfață locală Gradio: încărcare imagine → clasă + scoruri | http://127.0.0.1:7860 pe calculatorul local |

`python main.py all` rulează pașii 2–7. Calea datelor se poate schimba în `configs/config.yaml` (`data.data_root`) sau cu `--data-root`.
Seed-ul fix (`seed: 42`) este setat la pornire pentru python, numpy și torch.

## 4. Rezultate (măsurate efectiv de instrumentul AI la 2026-11-04, CPU, 8 nuclee efective)
Date: AIDER, 6433 imagini (0 corupte). Împărțire: train 4506 / val 965 / test 962.

**Comparație pe setul de test (962 imagini):**

| Model | Accuracy | Macro-F1 | Timp inferență / imagine (CPU, batch 1) | Mărime fișier |
|---|---|---|---|---|
| Baseline: HSV + HOG + SVM-RBF (C=1) | 0.7370 | 0.5809 | 10.4 ms | 30.96 MB |
| Îmbunătățit: MobileNetV3-Small (transfer learning) | 0.9647 | 0.9451 | 11.0 ms | 6.22 MB |

**F1 pe clase (test):**

| Clasă | Suport | Baseline P / R / F1 | Îmbunătățit P / R / F1 |
|---|---|---|---|
| collapsed_building | 76 | 0.463 / 0.658 / 0.543 | 0.890 / 0.961 / 0.924 |
| fire | 78 | 0.607 / 0.436 / 0.507 | 1.000 / 0.949 / 0.974 |
| flooded_areas | 78 | 0.441 / 0.526 / 0.480 | 0.916 / 0.974 / 0.944 |
| normal | 658 | 0.866 / 0.828 / 0.847 | 0.979 / 0.976 / 0.977 |
| traffic_incident | 72 | 0.513 / 0.542 / 0.527 | 0.940 / 0.875 / 0.906 |

Erori pe test: baseline 253, îmbunătățit 34 (lista: `results/metrics/misclassified_test.csv`).
Cea mai slabă clasă pentru modelul îmbunătățit: `traffic_incident` (recall 0.875; 6 imagini confundate cu `normal`).

**Robustețe pe test (macro-F1; scădere față de imaginile curate):**

| Condiție | Baseline | Îmbunătățit |
|---|---|---|
| curat | 0.5809 | 0.9451 |
| blur gaussian r=1.5 | 0.5802 (−0.001) | 0.9288 (−0.016) |
| blur gaussian r=3.0 | 0.5169 (−0.064) | 0.8527 (−0.092) |
| luminozitate ×0.5 | 0.5845 (+0.004) | 0.9258 (−0.019) |
| luminozitate ×1.5 | 0.5747 (−0.006) | 0.9294 (−0.016) |
| JPEG calitate 30 | 0.5765 (−0.004) | 0.9308 (−0.014) |
| JPEG calitate 10 | 0.5525 (−0.028) | 0.8553 (−0.090) |

Timp de antrenare: baseline 246.8 s (extragere trăsături + 5 candidați), MobileNetV3-Small 1015.9 s (15 epoci, cea mai bună epoca 11, val macro-F1 0.9427).
Detalii complete, comenzi exacte și jurnale: `RUN_EVIDENCE.md` și `results/`.

## 5. Limitări (de discutat în raport)
- AIDER nu are metadate de eveniment / zbor / locație: **independența pe eveniment nu poate fi verificată**; imagini din același
  eveniment pot fi în train și în test, deci rezultatele pot fi optimiste. Au fost grupate doar duplicatele exacte și aproape-duplicatele (pHash, distanță Hamming ≤ 4).
- 2 perechi de imagini identice apar în clase diferite (`normal` vs `traffic_incident`) – etichete contradictorii în setul original.
- Clasa `normal` este dominantă (68%); de aceea raportăm macro-F1, nu doar accuracy.
- Scorurile modelelor **nu sunt probabilități calibrate**. Demo-ul este un prototip academic, **nu** pentru decizii operaționale.
- Rezultate obținute cu un singur seed și o singură împărțire; nu există interval de încredere.

## 6. Lista fișierelor
```
README.md            acest fișier
LOG.md               jurnalul echipei W1–W14 (tabel + legături spre documents/logs/; PLANIFICAT, de completat de studenți)
RUN_EVIDENCE.md      dovada rulării de către instrumentul AI (comenzi, timpi, mediu, încercări eșuate)
main.py              scriptul principal (subcomenzi pentru fiecare pas)
configs/config.yaml  cale date, seed, hiperparametri
requirements.txt     dependențe
data/                README.md (sursă, licență, citare) + download_aider.py (fără imagini!)
functions/           module Python, fiecare cu o descriere scurtă:
  utils.py           config, seed, logging, info mediu
  download.py        descărcare + MD5 + dezarhivare
  manifest.py        manifest + verificare imagini corupte
  duplicates.py      duplicate exacte (SHA-256) + aproape-duplicate (pHash) + clustere
  split.py           împărțire stratificată pe grupuri + verificare scurgeri (leakage)
  transforms.py      augmentare (doar train), transformări evaluare, perturbații de robustețe
  datasets.py        Dataset / DataLoader PyTorch
  features.py        trăsături HSV + HOG
  baseline.py        clasificatori scikit-learn pentru baseline
  cnn.py             model MobileNetV3/EfficientNet, antrenare, early stopping
  metrics.py         metrici și figuri
  pipeline.py        pașii pipeline-ului apelați din main.py
  predict.py         inferență pe o imagine (folosit de demo)
  synthetic.py       generator de date SINTETICE pentru teste
models/              model_baseline.joblib, model_improved.pt, README.md
app/app.py           demo Gradio local
results/             metrici JSON/CSV, figuri, jurnale, împărțirea (doar căi relative, fără imagini)
documents/           documentele proiectului (index: documents/README.md); Presentation.pptx și Demo.mp4 NU sunt produse
tests/               teste pytest
```

## 7. Dependențe
Python 3.10+ (testat 3.11.17), torch 2.14.1+cpu, torchvision 0.29.1, scikit-learn 1.9.1, scikit-image 0.26.0, Pillow, ImageHash 4.3.2,
pandas, numpy, matplotlib, PyYAML, joblib, gradio 6.31.0, pytest. Versiunile exacte folosite: `results/environment.json`.

## 8. Probleme frecvente
- **`data_root does not exist`** – rulați `python main.py download` și verificați `data.data_root` (folderul cu cele 5 subfoldere).
- **Antrenare foarte lentă pe CPU** – setați `improved.torch_threads` la numărul REAL de nuclee disponibile. În containere, `nproc` poate
  raporta mai multe nuclee decât cota (`/sys/fs/cgroup/cpu.max`); la rularea AI, 32 de fire pe o cotă de 8 nuclee au făcut un batch de ~24 s.
  Reduceți și `improved.image_size` (ex. 160) sau `improved.epochs`.
- **`unable to allocate shared memory (shm)`** – lăsați `improved.num_workers: 0` (imaginile sunt păstrate redimensionate în RAM).
- **`Test set already evaluated`** – protecție intenționată: setul de test se folosește o singură dată. `--force` doar dacă înțelegeți consecințele.
- **Lipsă memorie** – reduceți `improved.batch_size`.
- **Descărcarea ponderilor ImageNet eșuează** – este nevoie de internet la primul `improved`; pentru teste se folosește `pretrained: false`.

## 9. Citare set de date
C. Kyrkou and T. Theocharides, "EmergencyNet: Efficient aerial image classification for drone-based emergency monitoring using atrous
convolutional feature fusion," *IEEE JSTARS*, vol. 13, pp. 1687–1699, 2020, doi: 10.1109/JSTARS.2020.2969809.
Set de date: Zenodo, doi: 10.5281/zenodo.3888300, licență CC BY 4.0. Imaginile nu sunt redistribuite în acest repository.
