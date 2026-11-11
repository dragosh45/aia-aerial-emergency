# Execuție reală făcută de INSTRUMENTUL AI – 2026-11-04

> **Atribuire:** tot ce este listat aici a fost făcut de un **instrument AI (agent de programare)** la 2026-11-04, **nu** de Răzvan Goga sau Dragoș Preda.
> Nu se distribuie pe săptămânile W1–W14 și nu se raportează ca activitate a echipei. Se declară în raport (tabelul de utilizare AI, p. 14).
> Sursa completă: [`RUN_EVIDENCE.md`](../../RUN_EVIDENCE.md). Toate cifrele de mai jos provin din fișierele din `results/`.

## Ce a făcut instrumentul AI
| # | Acțiune | Dovadă |
|---|---|---|
| 1 | A generat întregul cod (`main.py`, `functions/`, `app/`, `tests/`, `configs/config.yaml`, `data/download_aider.py`) și README-urile | istoricul git (commit-ul inițial) |
| 2 | A descărcat AIDER de pe Zenodo, MD5 `1ad4eb02ed156e8dfa19986ff382e58b` identic | `RUN_EVIDENCE.md` §2, `results/logs/stdout/download_curl.log` |
| 3 | `python main.py check` – 6433 imagini, 0 corupte, 2 perechi exacte (între clase), 567 perechi aproape-duplicate, 217 clustere / 627 imagini | `results/data_checks/data_summary.json`, `duplicate_pairs.csv` |
| 4 | `python main.py split` – seed 42, train 4506 / val 965 / test 962, suprapunere 0 | `results/splits/split_report.json`, `split_table.csv` |
| 5 | `python main.py baseline` – ales `svm_rbf` C=1 pe validare (macro-F1 0.6175); 246.8 s | `results/metrics/baseline_val.json`, `results/logs/baseline.log` |
| 6 | `python main.py improved` – MobileNetV3-Small, cea mai bună epocă 11 (val macro-F1 0.9427); 1015.9 s | `results/metrics/improved_val.json`, `improved_history.csv`, `results/figures/improved_training_curve.png` |
| 7 | `python main.py evaluate` – o singură evaluare pe test (962 imagini): baseline acc 0.7370 / macro-F1 0.5809; îmbunătățit acc 0.9647 / macro-F1 0.9451 | `results/metrics/comparison_test.csv`, `TEST_SET_USED.json`, `results/figures/confusion_*_test.png` |
| 8 | `python main.py robustness` – blur, luminozitate, JPEG | `results/metrics/robustness_test.csv` |
| 9 | `python main.py gallery` – miniaturi ale erorilor (ignorate de git) | `results/gallery/` (local) |
| 10 | `python -m pytest -v` – 13 teste trecute | `results/pytest_output.txt` |
| 11 | Demo verificat automat (HTTP 200 + o predicție prin API), **nu** manual în browser | `RUN_EVIDENCE.md` §3, §6 |
| 12 | A redactat schițele de documente din `documents/` (plan, fișe, schelete prezentări, raport DRAFT, ghid) | acest commit |

## Încercări eșuate (raportate onest în `RUN_EVIDENCE.md` §5)
- Baseline cu SVM calibrat (Platt) – macro-F1 de validare 0.2603 → înlocuit înainte de orice evaluare pe test (`results/logs/attempt1/`).
- CNN: eroare de memorie partajată (shm) de două ori → `num_workers: 0`.
- CNN: 32 de fire pe o cotă de 8 nuclee → foarte lent, oprit; folosite 8 fire.
- Prima lansare a baseline-ului a eșuat (`/usr/bin/time` lipsă).

## Ce NU a făcut instrumentul AI
- Nicio activitate atribuibilă studenților; nicio prezentare, încărcare pe e-learning, filmare, evaluare colegială.
- Nicio validare încrucișată / al doilea seed / a doua arhitectură; niciun test pe imagini noi din afara AIDER; nicio evaluare a calibrării.
