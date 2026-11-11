---
title: "M1 — this local run, illustrated"
subtitle: "Actual commands, code calls, data examples and generated files • 8 November 2026"
lang: en
---

# 1. What we actually executed {#run-scope}

This is a companion to the English learning guide. It documents the real local Mac run, rather than presenting a hypothetical pipeline. The assistant executed the commands in this workspace; the team still needs to inspect and explain them. The supplied reference results remain unchanged under results/ and models/.

**Trained locally:** five fresh baseline pipelines learned on 4,506 real AIDER training images. Validation on 965 other images selected the fitted RBF-SVM. We also installed dependencies, passed 13 synthetic tests, acquired/verified the dataset and ran integrity/split checks.

**Loaded for inference:** the supplied CNN was already trained. We loaded its existing checkpoint for one validation-image feature-map illustration, without updating weights.

**Not repeated locally:** AIDER CNN training and final evaluation on the 962 held-out test images. Held-out means set aside from fitting and model selection; these images are part of the same AIDER dataset. The supplied archive already has older test results, which are distinct from this local run.

The synthetic one-epoch CNN smoke test trains on artificial images; it is not an AIDER CNN result. See [the execution-status explanation](EXECUTION_STATUS_EN.pdf) for a direct baseline/CNN comparison. Live drone transfer and external alarm delivery are future integration.

The first network attempts failed inside the sandbox; the approved network retry installed packages and downloaded AIDER. Pipeline download then verified/reused that matching archive and extracted it. Setup failures and first-import/font-cache overhead are distinct from model-fit time.

# 2. Implemented scope: how an operator receives a result

Today: upload a saved aerial image in a local browser → Python/Gradio inference → displayed class and scores. The user sees the result in that browser. There is no drone feed, remote image upload API integration, geolocated alarm or notification service implemented by this project. A production live-monitoring service would be a separate extension; an edge device could also run inference without a remote server.

![Implemented local image classification versus a possible future live-drone service.](run_assets/prototype_vs_live_system.svg)

# 3. Local paths and configuration {#run-paths}

| Purpose | Actual path relative to this workspace |
|---|---|
| Project root | aia_aerial_emergency/ |
| Virtual environment | aia_aerial_emergency/.venv/ |
| Archive / image root | local_data/AIDER.zip / local_data/AIDER/ |
| Configuration | aia_aerial_emergency/configs/config_m1.yaml |
| New experiment outputs | aia_aerial_emergency/results_m1/ |
| New fitted model | aia_aerial_emergency/models_m1/model_baseline.joblib |
| Preserved supplied outputs | aia_aerial_emergency/results/ and models/ |

The config preserves seed 42, the same HSV/HOG choices, class weights, five candidate/C settings and split fractions. Local baseline.n_jobs is 4; thread environment limits are also set to 4. These affect runtime scheduling, not the intended model definition.

```python
cfg = load_config("configs/config_m1.yaml")
cfg["data"]["data_root"]       # absolute local AIDER folder
cfg["paths"]["results_dir"]   # .../results_m1
cfg["baseline"]["candidates"] # 3 logistic-regression + 2 RBF-SVM settings
```

# 4. Commands and measured wall times {#run-commands}

All commands ran from the project root using its Python 3.12 virtual environment. The wrapper captures the exact underlying command, UTC start/end, exit status and stdout. check/split/baseline were additionally profiled with cProfile; that adds some overhead. Full process wall time includes imports, unlike pipeline-internal timers.

| Stage | Process wall seconds | Exit | Detailed log |
|---|---|---|---|
| download | 49.793 | 0 | `results_m1/logs/stdout/download_local.log` |
| tests | 57.742 | 0 | `results_m1/logs/stdout/tests_local.log` |
| check | 15.758 | 0 | `results_m1/logs/stdout/check_local.log` |
| split | 6.538 | 0 | `results_m1/logs/stdout/split_local.log` |
| baseline | 39.603 | 0 | `results_m1/logs/stdout/baseline_local.log` |

```bash
.venv/bin/python -m pytest -v
.venv/bin/python main.py download --config configs/config_m1.yaml
.venv/bin/python -m cProfile -o results_m1/check_calls.prof \
  main.py check --config configs/config_m1.yaml
.venv/bin/python -m cProfile -o results_m1/split_calls.prof \
  main.py split --config configs/config_m1.yaml
.venv/bin/python -m cProfile -o results_m1/baseline_calls.prof \
  main.py baseline --config configs/config_m1.yaml
```

The complete machine-readable record is results_m1/run_commands.json. The wrapper does not run all or evaluate the real AIDER test set.

# 5. One overview: what calls what and what gets written {#actual-flow}

![Actual preparation/baseline chain and measured artifact sizes/counts.](run_assets/actual_run_flow.svg)

Each invocation enters main(), parses arguments, loads cfg, seeds libraries, creates a one-element steps list, and calls the mapped step function. Inputs written by one invocation are read by the next invocation; the object cfg itself is rebuilt each time.

# 6. Download and check: original files become metadata

The archive is 275701096 bytes and MD5 is 1ad4eb02ed156e8dfa19986ff382e58b, matching the config. There are 6433 readable RGB images. build_manifest() calls the image checks/hash functions per file; find_duplicate_clusters() groups exact/perceptual matches.

| Class | Images |
|---|---|
| collapsed_building | 511 |
| fire | 521 |
| flooded_areas | 526 |
| normal | 4390 |
| traffic_incident | 485 |

![Five labelled training-set examples. These illustrate scene appearance, not random evaluation performance. Source: AIDER, Kyrkou, Zenodo 3888300.](run_assets/five_training_scenes.png)

For the exact validation example used later, the manifest contains:

```json
{
  "rel_path": "fire/fire_image0009.jpg",
  "label": "fire",
  "size_bytes": "15317",
  "sha256": "89f463d40e38928ef5a654701d66359d3a997302bd83b44a78c9933bb9560a91",
  "readable": "True",
  "width": "360",
  "height": "360",
  "mode": "RGB",
  "error": "",
  "phash": "966b29d78c2dd291",
  "cluster_id": "519",
  "cluster_size": "1"
}
```

The JPEG remains on disk. This row stores its metadata; it is not a pixel array or a fitted classifier. Source labels can be noisy. The check found 2 exact duplicate pairs and 567 near-duplicate pairs, with 6023 total clusters.

# 7. Split: metadata gains a role in learning

step_split() filters readable rows and passes whole duplicate clusters to grouped_stratified_split(). It writes 4506 training, 965 validation and 962 test assignments. Zero overlap was measured by path, SHA-256 and cluster between subsets.

The same example now has this split row:

```json
{
  "rel_path": "fire/fire_image0009.jpg",
  "label": "fire",
  "sha256": "89f463d40e38928ef5a654701d66359d3a997302bd83b44a78c9933bb9560a91",
  "cluster_id": "519",
  "cluster_size": "1",
  "split": "val"
}
```

The split column controls whether its pixels can fit parameters (train), choose settings (val), or remain for the final comparison (test). baseline selects train/val rows only. It does not automatically rerun download/check/split.

# 8. Baseline: files become matrices and fitted objects

step_baseline() → _load_split() → class names and subset rows → _paths() → extract_many() → _one() → load_rgb() → extract_features(). The actual run used the following dimensions:

| Object | Shape / contents | Meaning |
|---|---|---|
| Xtr | [4506,1796] float descriptors | Training observations; HSV 32 + HOG 1764 |
| ytr | [4506] integer IDs | Training reference classes |
| Xva | [965,1796] float descriptors | Validation observations, never passed to fit |
| yva | [965] integer IDs | Reference classes used only for scoring |
| StandardScaler.mean_ / scale_ | [1796] each | Learned train-column statistics |
| SVM support_vectors_ | (3873, 1796) | Stored scaled training vectors defining decisions |

These dimensions are checked using the split, feature settings, baseline log and fitted artifact. The pipeline does not save the complete Xtr/Xva arrays to disk. The worked one-image arrays below are saved separately for inspection.

```python
pipe = make_classifier(cand["model"], float(cand["C"]), seed).fit(Xtr, ytr)
f1 = f1_score(yva, pipe.predict(Xva), average="macro")
# Keep the fitted pipe object when its validation score becomes the highest.
```

# 9. Actual candidate selection and validation results {#actual-results}

| Candidate | Validation macro-F1 | Fit seconds |
|---|---|---|
| logreg C=0.01 | 0.527401 | 0.34 |
| logreg C=0.1 | 0.514619 | 0.43 |
| logreg C=1.0 | 0.494996 | 0.43 |
| svm_rbf C=1.0 | 0.617543 | 12.09 |
| svm_rbf C=10.0 | 0.577749 | 9.61 |

The selected model is svm_rbf C=1.0. Validation accuracy is **0.766839** and macro-F1 is **0.617543**, on 965 validation images. Pipeline-internal baseline training/feature/selection time was **34.0 seconds**.

![The five locally fitted candidates and their validation scores.](run_assets/local_candidate_scores.png)

![Confusion matrix from this local validation run, not the AIDER held-out test.](../../results_m1/figures/confusion_baseline_validation.png)

| Class | Precision | Recall | F1 | Support |
|---|---|---|---|---|
| collapsed_building | 0.4831 | 0.7403 | 0.5846 | 77 |
| fire | 0.5781 | 0.4744 | 0.5211 | 78 |
| flooded_areas | 0.5942 | 0.5190 | 0.5541 | 79 |
| normal | 0.8748 | 0.8589 | 0.8668 | 659 |
| traffic_incident | 0.5821 | 0.5417 | 0.5612 | 72 |

The supplied reference validation macro-F1 was 0.617543; this local run obtained 0.617543. Treat any equality or difference as an observation under recorded versions, not a promise across every machine. We did not tune from test outcomes.

# 10. Follow one real image through the fitted model {#worked-image}

The image was selected as the first fire-labelled validation row in saved file order, before checking correctness. Its outcome is shown honestly, whether correct or wrong.

![Original validation observation, resized grayscale input and HOG visualisation.](run_assets/worked_image_hog.png)

![Exact path, dimensions, representative values, learned scaling and SVM output.](run_assets/worked_image_flow.svg)

The image is `fire/fire_image0009.jpg`. Its original RGB size is (360, 360). It becomes a float32 vector (1796,), then a batch (1, 1796). Label fire maps to ID 1.

```text
features[0:8] = [3.580933e-01 1.051636e-01 1.873779e-02 9.765625e-04 2.441406e-04
 6.103516e-05 1.831055e-04 0.000000e+00]
train mean[0:4] = [0.1143   0.166875 0.084659 0.079755]
train std [0:4] = [0.152464 0.195484 0.106578 0.115017]
scaled [0:8] = [ 1.599019 -0.315685 -0.618526 -0.684927 -0.529402 -0.566352 -0.566323
 -0.479195]
```

Those scaler statistics were learned from train, not this validation example. The SVM receives the scaled vector. Five decision scores are aggregated from pairwise comparisons; argmax selects the class. Softmax produces normalised display values, not verified calibration.

| Class | Decision score | Display score |
|---|---|---|
| collapsed_building | 3.212465 | 0.234787 |
| fire | 4.262505 | 0.670967 |
| flooded_areas | -0.269381 | 0.007220 |
| normal | 1.932355 | 0.065272 |
| traffic_incident | 0.833563 | 0.021754 |

Prediction: **fire**; reference class: **fire**; correct: **True**. No fitting, gradient update or new candidate choice occurs during this diagnostic. The data are preserved in worked_validation_example.json and validation_example_arrays.npz.

# 11. Observed calls for this exact validation image {#observed-calls}

A serial runtime tracer recorded the following selected function entries while Predictor.predict processed fire/fire_image0009.jpg. It did not fit a model or use test images. Library/decorator frames are filtered; caller means the nearest selected enclosing function, not every intermediate Python frame.

| Order | Selected enclosing caller | Function entered |
|---|---|---|
| 1 | diagnostic entry | Predictor.predict |
| 2 | Predictor.predict | Predictor.predict_proba |
| 3 | Predictor.predict_proba | extract_features |
| 4 | Predictor.predict_proba | Pipeline.predict_proba |
| 5 | Pipeline.predict_proba | StandardScaler.transform |
| 6 | Pipeline.predict_proba | SoftmaxSVC.predict_proba |
| 7 | SoftmaxSVC.predict_proba | SoftmaxSVC.decision_function |

![Observed function-entry sequence and the purpose of each call.](run_assets/observed_prediction_calls.svg)

Full trace: results_m1/serial_validation_call_trace.json. The output label and scores agree with the independently inspected fitted pipeline.

The raw check/split/baseline cProfile files are also retained as diagnostics. Threaded image work and joblib generator continuations make some parent/call-count attribution incomplete; those profile counts are not used here as an authoritative full call graph. Training diagrams are checked against source and generated artifacts.

# 12. What was generated, and what to inspect next

| Artifact | What to inspect |
|---|---|
| results_m1/data_checks/manifest.csv | 6433 rows; real paths, labels, readability and cluster IDs |
| results_m1/data_checks/duplicate_pairs.csv | The exact and visually similar pairs; conflicting labels |
| results_m1/splits/split.csv | Subset assignment for every readable image |
| results_m1/splits/split_report.json | Seed/fractions and zero overlap checks |
| models_m1/model_baseline.joblib | Fitted scaler + selected SVM + feature recipe/classes |
| results_m1/metrics/baseline_val.json | All five candidates and complete winning validation metrics |
| results_m1/environment.json | Actual software and platform |
| results_m1/requirements.lock.txt | Exact installed dependency versions |
| results_m1/run_commands.json | Commands, times, exit status and log references |
| results_m1/worked_validation_example.json | Exact one-image trace values |
| results_m1/observed_project_calls.json | Observed project call relationships |

Open the worked-image JSON, identify the class order and largest decision score, then trace its operations in features.py and baseline.py. For M1, explain this training/validation loop and one error, rather than trying to narrate every function.

# 13. Environment and honest limits

```json
{
  "python": "3.12.14",
  "platform": "macOS-15.8.2-arm64-arm-64bit",
  "cpu_count": 14,
  "numpy": "2.5.4",
  "pandas": "3.1.1",
  "sklearn": "1.9.1",
  "skimage": "0.26.0",
  "PIL": "12.3.0",
  "imagehash": "4.3.2",
  "torch": "2.15.0",
  "torchvision": "0.29.2",
  "matplotlib": "3.11.2",
  "gradio": "6.31.0",
  "cuda_available": false,
  "torch_num_threads": 4
}
```

This was executed locally by the assistant on 8 November 2026. It is now local execution evidence, but not evidence that either team member independently ran the commands or wrote the original implementation. Dataset event independence remains unknown; labels can conflict; no repeated real AIDER CNN training, independent external-image evaluation, calibrated alert policy or drone communication system was added. New per-image diagnostic inference is confined to validation; the actual AIDER held-out test remains unused by this run.
