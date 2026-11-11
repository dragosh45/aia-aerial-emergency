# Harta fișierelor / file map

Fiecare modul: ce face și de ce există. Inventarul complet al fișierelor originale este în `FILE_INVENTORY.csv`.

```text
aia_aerial_emergency/
├── main.py + configs/    comandă + setări
├── data/                 instrucțiuni și downloader (nu imaginile complete)
├── functions/            prelucrare, modele, metrici, orchestrare
├── models/               obiectele antrenate salvate
├── app/                  demo Gradio
├── results/              dovezi și rezultate salvate
├── tests/                verificări pe imagini sintetice
└── documents/            plan, raport, șabloane, acest pachet
```

## Fișierele sursă și rolul lor

| Fișier | Ce face / de ce |
|---|---|
| `main.py` | CLI: citește configurația și trimite subcomanda către pipeline. |
| `README.md` | Privire generală, instalare, comenzi și rezultate de referință. |
| `LOG.md` | Jurnalul echipei; intrările săptămânale sunt încă șabloane. |
| `RUN_EVIDENCE.md` | Proveniența rulării salvate, mediu, comenzi, timpi și încercări eșuate. |
| `requirements.txt` | Dependențele Python și limitele minime de versiune. |
| `.gitignore` | Exclude date, cache-uri și galeria din versionare. |
| `configs/config.yaml` | Date, ieșiri, seed, modele, împărțire și hiperparametri. |
| `app/app.py` | Interfața locală Gradio; încarcă un model și clasifică o imagine. |
| `data/README.md` | Sursa AIDER, clasele, citarea și limitele setului. |
| `data/download_aider.py` | Intrare alternativă pentru descărcarea și verificarea arhivei. |
| `models/README.md` | Descrie modelele, metadatele și ordinea claselor. |
| `models/model_baseline.joblib` | Obiect sklearn antrenat: scaler + SVM, clase și parametri HSV/HOG. |
| `models/model_improved.pt` | Checkpoint MobileNet: state_dict + arhitectură, clase și dimensiune. |
| `functions/__init__.py` | Marchează functions ca pachet Python. |
| `functions/utils.py` | Încarcă YAML, rezolvă căi, fixează seed, scrie JSON și loguri. |
| `functions/download.py` | Descarcă AIDER.zip, verifică MD5 și dezarhivează. |
| `functions/manifest.py` | Scanează imaginile; cale, etichetă, dimensiuni, SHA-256 și lizibilitate. |
| `functions/duplicates.py` | SHA-256 + pHash; unește duplicatele în clustere cu union-find. |
| `functions/split.py` | Împarte clusterele pe clase și verifică suprapunerile între subseturi. |
| `functions/features.py` | Imagine PIL -> histograme HSV + HOG -> vector NumPy de 1796 valori. |
| `functions/baseline.py` | Construiește scaler+clasificator, antrenează candidați și alege pe validare. |
| `functions/cnn.py` | Construiește MobileNet/EfficientNet, antrenează, validează și salvează ponderi. |
| `functions/datasets.py` | Dataset/DataLoader; căi -> imagini PIL -> tensor/etichetă -> batch. |
| `functions/transforms.py` | Augmentare train, resize/normalizare evaluare, blur/luminozitate/JPEG. |
| `functions/metrics.py` | Accuracy, macro-F1, metrici pe clase și grafice. |
| `functions/pipeline.py` | Orchestrează fiecare etapă și salvează artefactele în directoarele configurate. |
| `functions/predict.py` | Predictor: încarcă un model și întoarce clasă, scoruri și avertisment. |
| `functions/synthetic.py` | Generează imagini artificiale pentru teste; nu sunt date AIDER. |
| `documents/report/build_pdf.py` | Generează raportul original prin pandoc + Playwright/Chromium. |
| `documents/report/make_figures.py` | Produce graficele raportului original din rezultatele salvate. |
| `documents/report/report.css` | Stilul HTML/PDF al raportului original. |

## Unde găsești funcțiile importante

Liniile de mai jos sunt generate din codul comentat. `Class.method` înseamnă metodă a unei clase.

| Modul | Funcție / clasă | Linia |
|---|---|---|
| `main.py` | `main` | 35 |
| `functions/baseline.py` | `SoftmaxSVC` | 15 |
| `functions/baseline.py` | `SoftmaxSVC.predict_proba` | 23 |
| `functions/baseline.py` | `SoftmaxSVC.predict` | 30 |
| `functions/baseline.py` | `make_classifier` | 34 |
| `functions/baseline.py` | `select_and_train` | 46 |
| `functions/baseline.py` | `save_baseline` | 64 |
| `functions/baseline.py` | `load_baseline` | 69 |
| `functions/baseline.py` | `predict_proba` | 74 |
| `functions/cnn.py` | `build_model` | 14 |
| `functions/cnn.py` | `get_device` | 28 |
| `functions/cnn.py` | `class_weights` | 35 |
| `functions/cnn.py` | `predict_loader` | 43 |
| `functions/cnn.py` | `train_model` | 53 |
| `functions/cnn.py` | `save_cnn` | 104 |
| `functions/cnn.py` | `load_cnn` | 109 |
| `functions/datasets.py` | `load_rgb` | 16 |
| `functions/datasets.py` | `AerialDataset` | 22 |
| `functions/datasets.py` | `AerialDataset.__init__` | 30 |
| `functions/datasets.py` | `AerialDataset._load` | 44 |
| `functions/datasets.py` | `AerialDataset.__len__` | 48 |
| `functions/datasets.py` | `AerialDataset.__getitem__` | 51 |
| `functions/datasets.py` | `_worker_init` | 57 |
| `functions/datasets.py` | `make_loader` | 61 |
| `functions/download.py` | `md5_file` | 10 |
| `functions/download.py` | `download_and_extract` | 19 |
| `functions/duplicates.py` | `UnionFind` | 13 |
| `functions/duplicates.py` | `UnionFind.__init__` | 16 |
| `functions/duplicates.py` | `UnionFind.find` | 19 |
| `functions/duplicates.py` | `UnionFind.union` | 25 |
| `functions/duplicates.py` | `phash_of` | 31 |
| `functions/duplicates.py` | `compute_phashes` | 37 |
| `functions/duplicates.py` | `_hex_to_bits` | 43 |
| `functions/duplicates.py` | `near_duplicate_pairs` | 49 |
| `functions/duplicates.py` | `find_duplicate_clusters` | 65 |
| `functions/duplicates.py` | `duplicate_summary` | 100 |
| `functions/features.py` | `extract_features` | 12 |
| `functions/features.py` | `_one` | 32 |
| `functions/features.py` | `feature_params` | 39 |
| `functions/features.py` | `extract_many` | 50 |
| `functions/manifest.py` | `sha256_file` | 14 |
| `functions/manifest.py` | `find_class_dirs` | 23 |
| `functions/manifest.py` | `check_image` | 36 |
| `functions/manifest.py` | `_row` | 48 |
| `functions/manifest.py` | `build_manifest` | 60 |
| `functions/manifest.py` | `class_names` | 75 |
| `functions/metrics.py` | `compute_metrics` | 15 |
| `functions/metrics.py` | `per_class_table` | 29 |
| `functions/metrics.py` | `plot_confusion` | 35 |
| `functions/metrics.py` | `plot_class_distribution` | 59 |
| `functions/metrics.py` | `plot_history` | 73 |
| `functions/pipeline.py` | `_p` | 27 |
| `functions/pipeline.py` | `_logger` | 38 |
| `functions/pipeline.py` | `_load_split` | 42 |
| `functions/pipeline.py` | `_paths` | 48 |
| `functions/pipeline.py` | `_timing` | 53 |
| `functions/pipeline.py` | `step_download` | 61 |
| `functions/pipeline.py` | `step_check` | 68 |
| `functions/pipeline.py` | `step_split` | 102 |
| `functions/pipeline.py` | `step_baseline` | 125 |
| `functions/pipeline.py` | `step_improved` | 154 |
| `functions/pipeline.py` | `_baseline_test_probs` | 186 |
| `functions/pipeline.py` | `_cnn_test_probs` | 192 |
| `functions/pipeline.py` | `_time_inference` | 202 |
| `functions/pipeline.py` | `step_evaluate` | 225 |
| `functions/pipeline.py` | `step_robustness` | 269 |
| `functions/pipeline.py` | `step_gallery` | 295 |
| `functions/predict.py` | `Predictor` | 19 |
| `functions/predict.py` | `Predictor.__init__` | 22 |
| `functions/predict.py` | `Predictor.predict_proba` | 36 |
| `functions/predict.py` | `Predictor.predict` | 43 |
| `functions/split.py` | `grouped_stratified_split` | 8 |
| `functions/split.py` | `check_no_leakage` | 45 |
| `functions/split.py` | `split_table` | 57 |
| `functions/synthetic.py` | `_make` | 14 |
| `functions/synthetic.py` | `make_synthetic_dataset` | 30 |
| `functions/transforms.py` | `train_transform` | 13 |
| `functions/transforms.py` | `eval_transform` | 28 |
| `functions/transforms.py` | `gaussian_blur` | 33 |
| `functions/transforms.py` | `brightness` | 38 |
| `functions/transforms.py` | `jpeg_compress` | 43 |
| `functions/transforms.py` | `corruption_fn` | 51 |
| `functions/utils.py` | `load_config` | 19 |
| `functions/utils.py` | `resolve_paths` | 27 |
| `functions/utils.py` | `set_seed` | 36 |
| `functions/utils.py` | `get_logger` | 50 |
| `functions/utils.py` | `save_json` | 70 |
| `functions/utils.py` | `load_json` | 77 |
| `functions/utils.py` | `environment_info` | 83 |
| `app/app.py` | `build_demo` | 17 |

## Documente și rezultate

| Grup | Rol |
|---|---|
| `documents/00_*`, `01_*` | Matrice de conformitate și planul W1–W14; consultă-le ca plan, nu ca dovadă de execuție. |
| `W01_*`, `W02_*`, `W03_*` | Echipă, contextul problemei, specificațiile/PEAS. |
| `M1_*`, `M2_*`, `W14_*`, `Scenariu_video_*` | Schițe pentru etapele de prezentare. |
| `documents/logs/W01.md` … `W14.md` | 14 șabloane săptămânale; nu demonstrează activitate deja făcută. |
| `documents/logs/AI_TOOL_RUN_*` | Atribuirea rulării originale, separată de activitatea echipei. |
| `results/data_checks/` | Manifest de 6433 rânduri, 569 perechi de duplicate, fișier corupte gol, sumar JSON. |
| `results/splits/` | 6433 asignări la subseturi; tabel pe clase; raport cu 0 suprapuneri. |
| `results/metrics/` | Selecția modelelor, istoric, metrici val/test, erori, robustețe, timpi, guard de test. |
| `results/figures/`, `documents/report/figures/` | Figuri pentru raport; două matrici de test nu sunt matrici de validare. |
| `results/gallery/` | 40 miniaturi baseline + 34 improved; nu întregul set AIDER. |
| `results/logs/` | Loguri ale etapelor; `attempt1/` păstrează încercările nereușite. |

Cele două PNG-uri și PDF-ul raportului din directorul exterior sunt copii identice cu cele din proiect. PDF-ul `AIA_*_Ghid.pdf` reunește ghidul și planul. `.obsidian/` este configurația vault-ului.
