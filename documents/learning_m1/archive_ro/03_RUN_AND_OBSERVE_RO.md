# Rulare și observare — după citirea ghidului

Aceste comenzi sunt pregătite pentru etapa următoare. **Nu au fost executate pentru antrenarea modelelor în această sesiune.** Rularea originală din `results/` rămâne referința. Începe cu baseline-ul pentru M1; CNN-ul și testul final pot aștepta.

## 1. Pregătește mediul pe acest Mac

Din Terminal, intră în proiect:

```bash
cd "/Users/h1dr0g3n/pdqRepo/aia-aerial-emergency"
python3 --version
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

Folosește un Python instalat compatibil cu dependențele. Referința a folosit Python 3.11; pe acest calculator, comanda `python` din afara unui venv nu are versiune selectată în mise. Nu copia automat comanda cu indexul PyTorch Linux CPU pentru macOS: instalarea standard din requirements permite alegerea pachetelor potrivite platformei.

## 2. Creează o configurație locală, fără să suprascrii referința

```bash
cp configs/config.yaml configs/config_study.yaml
```

Editează în copie, înlocuind valorile existente din secțiunile corespunzătoare. Nu adăuga a doua cheie `data`/`paths` în YAML:

```yaml
data:
  data_root: /Users/h1dr0g3n/pdqRepo/aia-aerial-emergency/local_data/AIDER
  download_dir: /Users/h1dr0g3n/pdqRepo/aia-aerial-emergency/local_data
  # păstrează url, md5 și image_extensions din configurația originală
paths:
  results_dir: results_study
  models_dir: models_study
  gallery_dir: results_study/gallery
# păstrează celelalte secțiuni originale
```

Ca punct de început pe laptop, poți reduce `baseline.n_jobs` și `improved.torch_threads` la 4; notează valorile folosite. Sunt setări de calcul, nu rezultate promise. `device: auto` alege în cod CUDA sau CPU; nu selectează automat Apple MPS.

## 3. Teste sintetice, apoi date reale

```bash
python -m pytest -v
python main.py download --config configs/config_study.yaml
python main.py check --config configs/config_study.yaml
python main.py split --config configs/config_study.yaml
python main.py baseline --config configs/config_study.yaml
```

`download` are nevoie de internet și scrie arhiva/imaginile în directorul ales. Testele folosesc imagini artificiale: faptul că trec verifică funcționarea componentelor, nu calitatea pe AIDER. Referința are 13 teste trecute; află rezultatul propriei rulări.

## 4. Oprește-te și citește rezultatul fiecărei etape

| După | Deschide în `results_study/` | Întrebarea la care răspunzi |
|---|---|---|
| check | `data_checks/data_summary.json` | Avem 6433 imagini, aceleași clase, 0 corupte? |
| check | `data_checks/duplicate_pairs.csv` | Care perechi au etichete diferite? |
| split | `splits/split_table.csv`, `split_report.json` | Câte imagini sunt în fiecare subset? Există suprapuneri? |
| baseline | `metrics/baseline_val.json` | Care candidat a câștigat? Care e F1 pe fiecare clasă? |
| baseline | `logs/baseline.log`, `timings.json` | Cât a durat pe laptop și ce versiuni am folosit? |

Nu modifica hiperparametrii pentru a reproduce cu orice preț o anumită cifră. Dacă apar diferențe, păstrează logul și investighează configurația, datele și versiunile.

Pentru a regenera matricea de **validare a propriei rulări**, fără test final:

```bash
python documents/learning_m1/render_validation.py --results results_study
```

Scriptul citește `baseline_val.json` și produce un SVG. Nu încarcă modele și nu face predicții noi. Pentru prezentare, înlocuiește cifra și figura de referință doar cu rezultatul verificat al rulării proprii și actualizează eticheta de proveniență.

## 5. Demo și pașii următori

`python app/app.py --model baseline` folosește **modelul original din `models/`**, nu modelul din `models_study/`. Aplicația nu are momentan argument `--config` sau `--model-path`. Nu spune că demonstrezi modelul reantrenat dacă ai pornit această comandă nemodificată. Adăugarea selectării căii este o extensie mică pentru etapa de integrare.

După alegerea variantelor pe validare: `improved`, apoi evaluarea finală pe test pentru modelele alese. Nu rula acum `all` doar pentru comoditate: include `evaluate` și `robustness`.

**Nuanță metodologică:** repetarea unei evaluări deterministe doar pentru verificare nu modifică matematic modelul. Problema apare dacă rezultatele de test ghidează ulterior alegerea modelelor, pragurilor sau hiperparametrilor. Fișierul `TEST_SET_USED.json` este o protecție practică pe directorul de rezultate, nu o garanție globală. Păstrează testul pentru comparația finală și documentează orice reevaluare.

## 6. Până miercuri, 11 noiembrie 2026

1. Citește ghidul §1–7 și urmărește baseline-ul în cod; explică-l cu propriile cuvinte.
2. Pregătește mediul, rulează check/split/baseline și compară validarea.
3. Înlocuiește în prezentare referințele cu rezultatele tale numai după verificare.
4. Repetă cele 10 slide-uri cu cronometru; nu citi tabelele integral.
5. Păstrează pentru întrebări definițiile metricilor, diferența train/val/test și transfer learning.

Aceasta este o ordine practică pentru obiectivul tău, nu obligația de a reconstitui artificial activități în 14 jurnale.
