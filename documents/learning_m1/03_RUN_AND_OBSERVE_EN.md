---
title: "Run and observe — after understanding the flow"
subtitle: "English commands guide • separate outputs • baseline first for M1"
lang: en
---

# 1. What has and has not been run

The commands below are a manual reproduction recipe. A local assisted run has now been completed using configs/config_m1.yaml, results_m1/ and models_m1/; see LOCAL_RUN_WALKTHROUGH_EN.pdf for its recorded evidence. `results/` remains supplied reference evidence. For M1, run preparation and baseline; CNN/final-test execution can wait until choices are settled.

# 2. Prepare a local Python environment

From Terminal:

```bash
cd "/Users/h1dr0g3n/pdqRepo/aia-aerial-emergency"
python3 --version
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

Use a Python version compatible with the required packages; the reference used Python 3.11. Outside a venv, `python` on this Mac previously had no mise version selected. Standard package installation is appropriate to the platform; do not blindly copy the Linux-only CPU package-index command into macOS setup.

# 3. Create a separate local config

```bash
cp configs/config.yaml configs/config_study.yaml
```

Edit existing values in the copy; do not append duplicate YAML sections. Keep all unspecified settings from the original:

```yaml
data:
  data_root: /Users/h1dr0g3n/pdqRepo/aia-aerial-emergency/local_data/AIDER
  download_dir: /Users/h1dr0g3n/pdqRepo/aia-aerial-emergency/local_data
  # Keep the original url, md5 and image_extensions in this same data section.
paths:
  results_dir: results_study
  models_dir: models_study
  gallery_dir: results_study/gallery
```

These are local paths inside the current workspace. The full images will occupy additional disk space. You can initially choose `baseline.n_jobs: 4` and `improved.torch_threads: 4` for a laptop; record the settings. `device: auto` selects CUDA or CPU in this code, not automatic Apple MPS.

# 4. Run preparation, then baseline — separately

```bash
python -m pytest -v
python main.py download --config configs/config_study.yaml
python main.py check --config configs/config_study.yaml
python main.py split --config configs/config_study.yaml
python main.py baseline --config configs/config_study.yaml
```

The synthetic tests validate software plumbing, not AIDER accuracy. The original test-output file records 13 passing tests; observe your actual current result. Download requires internet. `baseline` itself will not execute download/check/split if their inputs are missing.

# 5. Pause after each command and inspect its evidence

| After | Open under `results_study/` | Question |
|---|---|---|
| check | `data_checks/data_summary.json` | Same 6433 readable images and class counts? |
| check | `data_checks/duplicate_pairs.csv` | Which pairs have conflicting class labels? |
| split | `splits/split_table.csv`, `split_report.json` | Correct class/subset counts; any overlap? |
| baseline | `metrics/baseline_val.json` | Which candidate won, and what are its class errors? |
| baseline | `logs/baseline.log`, `timings.json` | Actual timing/settings on this laptop? |

Do not keep changing settings merely to force a specific published score. Preserve logs and investigate data/config/version differences. Saved validation macro-F1 is a measured result, not a target value to insert manually.

Create an SVG of **your saved validation** matrix, without touching test or loading models:

```bash
python documents/learning_m1/render_validation.py --results results_study
```

It reads `baseline_val.json` and writes `figures/baseline_validation_study.svg`. Update presentation numbers, charts and provenance labels together after verifying your run.

# 6. App caveat and later stages

`python app/app.py --model baseline` loads the original model under `models/`. The current app has no `--config` or `--model-path`; it will not automatically use `models_study/`. Do not label that demo as your newly trained artifact. Selecting a custom model path is a later integration extension.

After comparing variants on validation, run `improved` and then the final evaluation for the already chosen models. Avoid `all` as a convenient first command for M1: it includes final test use and robustness. `all` excludes download, gallery and the app.

Repeated deterministic evaluation for verification does not itself change weights. The methodological risk is using test outcomes to choose models, thresholds or settings. The test-use guard is local to a results directory; keep the held-out test role and document any exceptions.

# 7. Practical preparation order

1. Read the main flow and baseline chapters; explain settings, data dependencies and the classifier aloud.
2. Prepare the environment; run check/split/baseline with separate outputs.
3. Inspect the actual validation matrix and candidate table, then update the English slides.
4. Rehearse the 17-slide M1 deck with its timed English notes.
5. Keep transfer-learning details and the glossary ready for questions.

This is a practical route to your presentation, not a request to invent fourteen weeks of log entries. The original course uses MATLAB; if Python acceptance has not already been agreed, that remains an item to confirm with the instructor.
