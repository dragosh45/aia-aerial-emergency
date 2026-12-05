# Gate M2 & Final Defence Study Guide: Transfer Learning, Robustness, Explainability & Safety (`documents/learning_m2/01_CNN_AND_IMPROVED_MODEL_GUIDE_EN.md`)

> **Purpose:** This guide prepares both team members (**Răzvan Goga** and **Dragoș Preda**) to explain **every line of the improved CNN pipeline, evaluation, robustness, Grad-CAM explainability, and safety architecture** during **Milestone 2 (W12)** and the **W14 Final Defence / Oral Exam** (where individual answers + course theory account for **12/40** defence points and **100%** of the course exam grade per `Fișa disciplinei` §9).

---

## 1. Why Move From Fixed Features (M1 Baseline) to a CNN (M2 Improved)?

| Dimension | M1 Baseline (`functions/features.py` + `baseline.py`) | M2 Improved CNN (`functions/cnn.py`) |
|---|---|---|
| **Input representation** | Resized `128 × 128` RGB + grayscale | Resized `224 × 224` RGB normalized with ImageNet mean/std |
| **Feature extraction** | Fixed hand-crafted rules: 32 HSV bins + 1,764 HOG values = `1,796` static numbers | Learned hierarchical convolutional filters (early edges/colours → mid textures → high-level scene semantics) |
| **Spatial awareness** | HSV discards pixel coordinates; HOG uses fixed `16 × 16` cell grids | Multi-scale receptive fields capture smoke plumes, collapsed debris geometry, flood reflections, and road/vehicle layouts anywhere in the frame |
| **What training learns** | Only `StandardScaler` means/stds + RBF-SVM support vectors and weights | All backbone convolutional filters **and** the new 5-class linear classification head (`AdamW`, full fine-tuning) |
| **Why ImageNet pretraining helps** | Not applicable | Reuses general visual filters learned from 1.2M images instead of learning edges from only ~350 AIDER images per emergency class |

---

## 2. Line-by-Line Engineering Walkthrough of `functions/cnn.py`

### 2.1 Transfer Learning & Head Replacement (`build_model`)
- **Primary architecture (`mobilenet_v3_small`):** `1,522,981` trainable parameters (~`6.2 MB` checkpoint). Designed specifically for mobile/edge CPUs using **depthwise separable convolutions**, **inverted residual bottlenecks**, **Squeeze-and-Excitation (SE)** channel attention, and **Hard-Swish** activations (Howard et al., ICCV 2019).
- **Comparison architecture (`efficientnet_b0`):** `4,013,953` trainable parameters (~`16.3 MB` checkpoint). Compound-scaled mobile CNN used in W9 variant comparison to test whether a larger backbone earns a meaningful validation macro-F1 gain over MobileNetV3-Small.
- **Replacing the classification head:**
  - Pretrained ImageNet classifiers end with a 1,000-class `nn.Linear` layer.
  - `mobilenet_v3_small`: replaces `m.classifier[3]` (`Linear(1024, 1000)` → `Linear(1024, 5)`).
  - `efficientnet_b0`: replaces `m.classifier[1]` (`Linear(1280, 1000)` → `Linear(1280, 5)`).
  - The backbone starts from pretrained ImageNet weights; the new 5-class head starts randomly initialized.
- **Course connection (`Fișa disciplinei`):** Directly mirrors **Lecture C7** (CNNs for images) and **Lab L7** (transfer learning in MATLAB with `imagePretrainedNetwork(..., NumClasses=...)`).

### 2.2 Handling the 68.2% Class Imbalance (`class_weights`)
In AIDER, `normal` accounts for `4,390 / 6,433` (**68.2%**) of images, while each emergency class has only `485–526` images (~7.5–8.2%).
Without class weighting, standard cross-entropy minimizes total errors by favoring `normal`.

`functions/cnn.py :: class_weights()` computes inverse-frequency weights identical to `scikit-learn`'s `class_weight="balanced"`:

$$w_c = \frac{N}{K \cdot N_c}$$

where $N = 4{,}506$ training images, $K = 5$ classes, and $N_c$ is the training count for class $c$:
- `normal` ($N_c = 3{,}073$): $w_{\text{normal}} = \frac{4506}{5 \times 3073} \approx \mathbf{0.293}$
- `traffic_incident` ($N_c = 341$): $w_{\text{traffic}} = \frac{4506}{5 \times 341} \approx \mathbf{2.643}$
- `collapsed_building` ($N_c = 358$): $w_{\text{collapsed}} \approx \mathbf{2.517}$
- `fire` ($N_c = 365$): $w_{\text{fire}} \approx \mathbf{2.469}$
- `flooded_areas` ($N_c = 369$): $w_{\text{flood}} \approx \mathbf{2.442}$

**Effect:** Missing an emergency image incurs roughly **8.5–9× larger loss penalty** than misclassifying a `normal` image.

### 2.3 Training Loop, Optimizer, Schedule & Early Stopping (`train_model`)
1. **Train-only data augmentation (`functions/transforms.py :: train_transform`):**
   - `RandomResizedCrop(size, scale=(0.7, 1.0), ratio=(0.85, 1.15))` — simulates altitude/framing shifts.
   - `RandomHorizontalFlip()` and `RandomVerticalFlip()` — valid because top-down/oblique aerial views have no single canonical orientation.
   - `RandomRotation(15)` + mild `ColorJitter(0.2, 0.2, 0.15, 0.02)` — simulates roll/yaw and illumination changes.
   - Validation and test use **deterministic** `eval_transform` (`Resize` + `ToTensor` + `Normalize`) so metrics are repeatable.
2. **Optimizer & LR schedule:**
   - `AdamW(lr=5e-4, weight_decay=1e-4)` updates **all** layers (full fine-tuning) with decoupled L2 regularization (`weight_decay`) to curb overfitting.
   - `CosineAnnealingLR(T_max=15)` smoothly decays the learning rate from `5e-4` toward `0` over 15 epochs so later epochs settle cleanly into a flatter minimum.
3. **Validation & Early Stopping on Macro-F1:**
   - After every epoch, `model.eval()` + `@torch.no_grad()` disables dropout and batch-norm running-stat updates and evaluates the `965` validation images.
   - Whenever `val_macro_f1 > best_f1`, `copy.deepcopy(model.state_dict())` saves the best weights and resets `bad = 0`.
   - If `patience = 4` consecutive epochs fail to improve validation macro-F1, training stops early and restores `best_state`.

---

## 3. Experimental Discipline & Test-Set Protection

1. **Duplicate-clustered split (`functions/duplicates.py` + `split.py`):** Exact copies (`SHA-256`) and near-duplicates (`64-bit pHash`, Hamming distance $\le 4$) are merged via Union-Find **before** splitting (`70 / 15 / 15`), guaranteeing `0` path/hash/cluster overlap across train (`4,506`), val (`965`), and test (`962`).
2. **Variant comparison strictly on validation (W9 / P9):** All model candidates (5 baseline configs + 4 CNN variants: `MobileNetV3-Small 224px`, `EfficientNet-B0 224px`, `MobileNetV3-Small 160px`, and `seed=7` stability check) are compared **only** on validation macro-F1, latency, and checkpoint size.
3. **One-shot held-out test guard (`TEST_SET_USED.json`):** `step_evaluate()` writes `TEST_SET_USED.json` after evaluating the frozen baseline and chosen CNN on the 962 test images and raises `RuntimeError` if invoked again without `--force`.

---

## 4. Measured Results Summary (Team Local Reproduction — `results_team/`)

> *(Populated automatically after the local MPS experiments and single test evaluation complete — see §4.1–4.3 below.)*

### 4.1 W9 Validation Variant Comparison Table (`results_team*` — Local Apple Silicon MPS Run, 4 Dec 2026)

| Variant | Split Seed | Parameters | Checkpoint Size | Best Epoch | Train Time | Val Accuracy | **Val Macro-F1** | Selection Decision |
|---|---|---:|---:|---:|---:|---:|---:|---|
| Baseline: `HSV + HOG + RBF-SVM (C=1)` | `42` (`965` val) | — | `30.96 MB` | — | `27.8 s` (CPU) | `76.68%` | `0.6175` | Reference baseline |
| **`MobileNetV3-Small` (`224 px`)** | **`42`** (`965` val) | **`1,522,981`** | **`6.22 MB`** | **11 / 15** | **`220.2 s`** (MPS) | **`96.79%`** | **`0.9453`** | **SELECTED (highest `seed=42` val macro-F1 & smallest size)** |
| `EfficientNet-B0` (`224 px`) | `42` (`965` val) | `4,013,953` | `16.29 MB` | 3 / 7 (early stop) | `337.3 s` (MPS) | `96.17%` | `0.9408` | Rejected: 2.6× larger, slightly lower val macro-F1 |
| `MobileNetV3-Small` (`160 px`) | `42` (`965` val) | `1,522,981` | `6.22 MB` | 14 / 15 | `123.9 s` (MPS) | `96.58%` | `0.9401` | Fast alternative (`-44%` train time, `-0.52 pp` F1) |
| `MobileNetV3-Small` (`224 px`, repeated hold-out) | `7` (`964` val) | `1,522,981` | `6.22 MB` | 13 / 15 | `163.0 s` (MPS) | `97.61%` | `0.9635` | Stability check (mean across seeds 42 & 7: **`0.9544 ± 0.0091`**) |

### 4.2 Final Held-Out Test Comparison (`962` Images — Evaluated Once, `results_team/metrics/`)

| Metric / Class (`support`) | Baseline (`HSV + HOG + RBF-SVM`) | Improved (`MobileNetV3-Small 224 px`) | Improvement |
|---|---:|---:|---:|
| **Overall Test Macro-F1 (Primary)** | `0.5809` | **`0.9548`** | **+37.39 pp** |
| **Overall Test Accuracy** | `73.70%` | **`97.19%`** | **+23.49 pp** |
| **Total Misclassified Images** | `253 / 962` | **`27 / 962`** | **9.4× fewer errors** |
| **Critical False Negatives (Emergency → `normal`)** | `84 / 304` (`27.6%`) | **`9 / 304` (`2.96%`)** | **9.3× fewer missed emergencies** |
| `collapsed_building` (`76`) — P / R / **F1** | `46.3%` / `65.8%` / `0.5435` | `91.1%` / `94.7%` / **`0.9290`** | +38.55 pp F1 |
| `fire` (`78`) — P / R / **F1** | `60.7%` / `43.6%` / `0.5075` | `97.4%` / `96.2%` / **`0.9677`** | +46.02 pp F1 |
| `flooded_areas` (`78`) — P / R / **F1** | `44.1%` / `52.6%` / `0.4795` | `93.8%` / `96.2%` / **`0.9494`** | +46.99 pp F1 |
| `traffic_incident` (`72`) — P / R / **F1** | `51.3%` / `54.2%` / `0.5270` | `94.4%` / `94.4%` / **`0.9444`** | +41.74 pp F1 |
| `normal` (`658`) — P / R / **F1** | `86.6%` / `82.8%` / `0.8469` | `98.6%` / `98.0%` / **`0.9832`** | +13.63 pp F1 |
| **Model Checkpoint Size** | `30.96 MB` | **`6.22 MB`** | **5.0× smaller** |

*Overconfidence finding:* **13 of the 27 CNN test errors (48.1%)** had softmax score $\ge 0.90$ (including `fire/fire_image0159.jpg` predicted `normal` with score `0.9999`), empirically proving that softmax scores are **uncalibrated** and require human review.

### 4.3 Robustness Under Synthetic Degradations (`results_team/metrics/robustness_test.csv`)

| Perturbation Condition | Baseline Macro-F1 | Improved CNN Macro-F1 | CNN Macro-F1 Drop vs. Clean |
|---|---:|---:|---:|
| **Clean (no perturbation)** | `0.5809` | **`0.9548`** | `0.0000` |
| JPEG Compression (`quality = 30`) | `0.5765` | `0.9490` | `-0.0058` |
| Darkness (`brightness × 0.5`) | `0.5845` | `0.9423` | `-0.0125` |
| Moderate Gaussian Blur (`radius = 1.5`) | `0.5802` | `0.9395` | `-0.0153` |
| Brightness (`brightness × 1.5`) | `0.5747` | `0.9355` | `-0.0193` |
| Heavy JPEG Compression (`quality = 10`) | `0.5525` | `0.8891` | `-0.0657` |
| Strong Gaussian Blur (`radius = 3.0`) | `0.5169` | `0.8864` | `-0.0684` |

**Takeaway:** Under moderate camera/lighting/compression changes, MobileNetV3-Small loses less than `2 pp` macro-F1; under severe defocus blur (`r=3.0`) or extreme compression (`q=10`), it drops `~6.6–6.8 pp` yet still exceeds the clean baseline by **`>30 pp`**.

---

## 5. Explainability (Grad-CAM) & Score Calibration

### 5.1 How Grad-CAM Works in `functions/predict.py :: explain_gradcam()`
Directly aligned with **Lab L14 (`gradCAM`)** and **Lecture C14 (Responsible AI)**:
1. A forward hook captures the final convolutional feature maps $A^k \in \mathbb{R}^{7 \times 7}$ from `model.features[-1]` ($k = 1 \dots C$, where $C = 576$ for MobileNetV3-Small).
2. Backpropagating the predicted class logit $y^c$ captures the gradients $\frac{\partial y^c}{\partial A^k}$.
3. Global-average-pooling those gradients yields importance weight $\alpha_k^c = \frac{1}{H W} \sum_{i,j} \frac{\partial y^c}{\partial A_{i,j}^k}$ per channel.
4. The class-discriminative heatmap is $L_{\text{Grad-CAM}}^c = \text{ReLU}\left(\sum_k \alpha_k^c A^k\right)$, normalized to $[0,1]$, bilinearly upsampled to the original image dimensions, and blended (`alpha = 0.45`) using the `inferno` colormap.
5. **Crucial caveat for defence:** Grad-CAM highlights *regions that most increased the predicted class logit*—it is **not** a calibrated segmentation mask or proof of correctness.

### 5.2 Why Softmax Scores Are Not Calibrated Probabilities
Modern neural networks tend to be **overconfident** (Guo et al., 2017): softmax stretches logit differences exponentially so even misclassified scenes frequently output scores $\ge 0.90$. Therefore:
- A simple confidence threshold cannot eliminate all false negatives or false positives.
- The Gradio UI (`app/app.py`) prominently displays `WARNING_TEXT` reminding the operator that scores are uncalibrated and require human visual verification.

---

## 6. Safety Supervisor & Certified Control Level (`Fișa disciplinei` §9.6)

A mandatory minimum-performance standard in **Fișa disciplinei §9.6** is:
> *"Ability to explain where an AI component fits in a robotic system and why a safety supervisor and a certified control level are required."*

**Exact defence answer:**
1. **Where our AI sits:** Strictly inside the **perception / advisory triage layer**—it maps an RGB frame to a class label, uncalibrated softmax scores, and a Grad-CAM visual cue for a human operator.
2. **Why a certified control level is required:** A drone's flight stability, attitude control, obstacle avoidance, and return-to-home behavior must execute on a **deterministic, certifiable flight controller (e.g., PX4)** with bounded latency and formal safety guarantees. A statistical CNN cannot provide formal worst-case guarantees under unseen lighting, smoke occlusion, blur, or adversarial/corrupted frames.
3. **Why a safety supervisor is required:** Between perception/mission logic and actuation, a **safety supervisor** enforces hard physical invariants (geofencing, minimum battery reserve, telemetry link-loss failsafe, and human override). In our emergency-monitoring architecture, **AI never commands actuators directly**—a human operator reviews the flagged image + Grad-CAM before dispatching responders or changing mission waypoints.
4. **Regulatory link (Lecture C14):** Under **EU Regulation 2024/1689 (EU AI Act)**, AI used in emergency-response triage requires transparency, human oversight, robustness testing, and clear documentation of intended use and limitations.

---

## 7. Tough Oral Defence Questions & Crisp Answers (C1–C14 + Code)

| # | Likely Question from Prof. Pană | Concise, High-Scoring Answer |
|---|---|---|
| 1 | **Why did you use macro-F1 instead of accuracy?** | Because `normal` is 68.2% of AIDER. A trivial classifier predicting only `normal` gets 68.4% accuracy on test (`658/962`) but only `0.162` macro-F1. Macro-F1 weights all 5 classes equally (1/5 each), exposing missed emergencies. |
| 2 | **What is data leakage and what residual leakage remains in AIDER?** | Leakage is when information from test influences training or selection. We eliminated exact (`SHA-256`) and near-duplicate (`pHash ≤ 4`) leakage via Union-Find clustering before splitting. **Residual limitation:** AIDER has no event/flight IDs, so two different angles of the same disaster event could still cross splits—which is why W11 tests on external non-AIDER images are essential. |
| 3 | **Why did the CNN beat HSV+HOG+SVM by >35 macro-F1 points?** | HSV histograms lose spatial layout and HOG uses fixed 16×16 edge grids at 128×128; MobileNetV3-Small transfers rich hierarchical features from ImageNet and fine-tunes multi-scale filters at 224×224 directly for aerial rubble, flames, floodwater, and traffic scenes. |
| 4 | **Why did you compare MobileNetV3-Small with EfficientNet-B0 and another seed?** | To avoid single-config cherry-picking (equivalent to MATLAB Experiment Manager in P9): comparing architectures tests accuracy vs. size/CPU latency trade-offs for edge/drone deployment, and a second seed checks variance across splits. |
| 5 | **Why not freeze the CNN backbone and train only the final layer?** | Aerial emergency scenes differ strongly from ground-level ImageNet photos (top-down geometry, smoke, water reflections). Full fine-tuning (`AdamW`, `lr=5e-4`) lets mid- and high-level filters adapt while cosine decay + augmentation + early stopping prevent overfitting. |
| 6 | **Explain `class_weights()` in `functions/cnn.py`.** | Computes $w_c = N / (K \cdot N_c)$ so rare emergency classes (~350 train images) get ~8.5–9× higher loss weight than `normal` (3,073 images), penalizing missed emergencies heavily. |
| 7 | **Why did calibrated SVM (`CalibratedClassifierCV`) fail in Attempt 1?** | Platt scaling refit probabilities on imbalanced folds, pulling decision thresholds back toward the 68% `normal` prior and collapsing val macro-F1 to `0.26`. Using balanced `SoftmaxSVC` restored `0.6175`. |
| 8 | **What is the most dangerous error in your confusion matrix?** | **False Negatives (FN):** an actual emergency (`fire`, `collapsed_building`, `flooded_areas`, `traffic_incident`) predicted as `normal`, meaning a real incident could be missed by triage. |
| 9 | **What does `robustness` test, and where does the CNN weaken most?** | It applies Gaussian blur (`r=1.5, 3.0`), brightness (`×0.5, ×1.5`), and JPEG compression (`q=30, 10`) to the held-out test images without retraining. Strong blur (`r=3.0`) and heavy JPEG (`q=10`) cause the largest macro-F1 drop (~8–10 pp), showing sensitivity to defocused optics or low-bitrate drone downlinks. |
| 10 | **How does Grad-CAM work, and what are its limits?** | It weights the last convolutional feature maps (`model.features[-1]`) by the global-average-pooled gradients of the winning class logit and applies ReLU. It provides visual sanity checks for the operator, not pixel-accurate segmentation or proof of truth. |
| 11 | **Are the displayed scores true probabilities?** | No. Softmax outputs are uncalibrated confidence scores; multiple misclassified test images still receive scores ≥ 0.90. Temperature scaling on validation would be needed to calibrate them. |
| 12 | **Where does this AI fit in a drone system, and why do you need a safety supervisor?** | Strictly in advisory perception/triage for a human operator. Flight control remains on a deterministic certified autopilot (PX4) guarded by a safety supervisor (geofence, battery, link failsafe, manual override). |
| 13 | **How is this project aligned with the MATLAB course syllabus if written in Python?** | Every pipeline stage maps 1-to-1 to the course labs: `features.py`/`baseline.py` ↔ L2/L4 (`Classification Learner`), `cnn.py` ↔ L7 (Transfer Learning), W9 variant table ↔ P9 (`Experiment Manager`), `app/app.py` ↔ P11 (`App Designer`), `explain_gradcam` ↔ L14 (`gradCAM`). |
| 14 | **What part was done by AI tools vs. your team?** | Answer honestly per `Proiect.pdf` p. 14 & the report's AI-use declaration table: initial starter pipeline & Nov 4 benchmark were AI-generated; our team reproduced the data checks, splits, baseline, W9 CNN variants, test/robustness evaluation, added `--model-path` + Grad-CAM to `app/app.py`, verified all code/tests, and authored our own presentation, report edits, and analysis. |
