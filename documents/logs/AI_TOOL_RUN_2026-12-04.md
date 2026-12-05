# Execuție locală asistată de instrument AI – 2026-12-04 (Gate M2 & Final Package)

> **Atribuire transparentă (Proiect.pdf p. 14 & Fișa disciplinei §9.6):**
> Acțiunile de mai jos au fost executate local pe mașina echipei (macOS Apple Silicon `arm64`, 14 nuclee, PyTorch `2.15.0` MPS/CPU) cu asistența agentului AI (`Antigravity`), în directoare complet izolate (`results_team*/`, `models_team*/`), fără a suprascrie rularea AI de referință din 2026-11-04 (`results/`) sau rularea M1 (`results_m1/`).
> `LOG.md` rămâne necompletat pentru înregistrările datate ale studenților; prezentul fișier servește ca dovadă auditabilă pentru declarația de utilizare AI.

## Ce s-a executat și verificat (2026-12-04)

| # | Acțiune | Rezultat măsurat / Artefact |
|---|---|---|
| 1 | Creare configurații izolate W8–W9 (`configs/config_team*.yaml`) cu accelerare MPS | `config_team.yaml`, `config_team_effnet.yaml`, `config_team_160.yaml`, `config_team_seed7.yaml` |
| 2 | Corectare bug `plot_history()` (creare automată folder părinte) | `functions/metrics.py` |
| 3 | Reproducere locală `check`, `split`, `baseline` (`seed=42`) | `6433` imagini (`0` corupte), `4506/965/962`, `leakage_check.ok=True`, baseline val macro-F1 **`0.6175`** (`results_team/`) |
| 4 | Antrenare și comparare 4 variante CNN pe validare (W9) | `MobileNetV3-Small 224px` **`0.9453`** (ales, ep 11, `6.22 MB`) > `EfficientNet-B0` `0.9408` (`16.29 MB`) > `160px` `0.9401`; hold-out `seed=7` **`0.9635`** (media `0.9544 ± 0.0091`) |
| 5 | Evaluare finală **unică** pe setul de test (`962` imagini, protejat `TEST_SET_USED.json`) | Baseline `0.7370` / `0.5809` vs. `MobileNetV3-Small` **`0.9719` / `0.9548`** (+37.39 pp macro-F1); `27` erori vs `253`; **`9/304` FN** vs `84/304`; `11.97 ms` (1 fir CPU) |
| 6 | Robustețe (`7` condiții) + galerie erori | Perturbații moderate `< 2 pp` (`0.9355–0.9490`); `blur r=3.0` `0.8864`, `JPEG q=10` `0.8891` (`results_team/metrics/robustness_test.csv`) |
| 7 | Extensii W5 / W10 / W11: EDA, calibrare ECE, Grad-CAM, `--model-path`, script extern W11 | `functions/{eda_extra,calibration,eval_external,predict}.py`, `app/app.py`, `data/external_template.csv`; `Val ECE=0.0169`, `Test ECE=0.0162` (`13/27` erori ≥ `0.90`) |
| 8 | Pachet studiu, diagrame Obsidian & prezentări PDF fără modificarea M1 | `documents/learning_m2/`, `documents/M2_CONTINUATION_PRESENTATION_EN.pdf` (11 slide-uri), `documents/FULL_PRESENTATION_M1_PLUS_M2_EN.pdf` (M1 1–20 + 11 continuare = 31 slide-uri) |
| 9 | Actualizare raport tehnic DRAFT cu toate cele 14 figuri/ilustrații (A4, Times New Roman 12pt) | `documents/report/Final_Report_DRAFT.pdf` & `documents/Final_Report_DRAFT.pdf` (**23 pagini corp** fără anexe, 25 total) |
| 10 | Script verificare predare + teste automate `pytest` | `scripts/verify_submission.py`, `documents/SUBMISSION_CHECKLIST.md`, **`16/16` teste trecute** |

## Ce NU a fost făcut de instrumentul AI (rămâne strict în sarcina echipei)
- Completarea `LOG.md` și `documents/logs/W01.md`–`W14.md` cu activitatea datată a studenților.
- Colectarea a 20–50 de imagini aeriene legale din afara AIDER (W11) și rularea `functions/eval_external.py`.
- Rescrierea/confirmarea finală a secțiunilor `[TO DO BY TEAM]` din raport (inclusiv §10 Contribuții) și a declarației AI.
- Înregistrarea video `documents/Demo.mp4` (2–3 min) și susținerea orală individuală (W12 / W14).
