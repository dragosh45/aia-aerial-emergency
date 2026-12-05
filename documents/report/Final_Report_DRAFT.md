# AI-Based Classification of Emergency Situations from Aerial Images

**University of Craiova · Faculty of Automation, Computers and Electronics**  
MSc Programme: *Applied Artificial Intelligence in Mechatronics and Robotics (AAIMR)*, Year I  
Course: *Artificial Intelligence Applications (AIA)* · Coordinator: Prof. Cristina Floriana Pană, PhD Eng.  
**Team:** Răzvan Goga, Dragoș Preda · **Project Folder:** `Project_T14_GogaPreda`  
**Document Status:** Final Technical Report (5 December 2026)

> **Reproducibility & Provenance Notice (`Proiect.pdf` p. 14 & `Fișa disciplinei` §9.6):**
> All reported metrics, tables, and figures come directly from measured local reproducible artifacts in `results_team*/` and `models_team*/` (4–5 Dec 2026, Apple Silicon MPS/CPU), including the 25-image external W11 Wikimedia Commons evaluation and the recorded application walkthrough (`documents/Demo.mp4`). The initial AI starter run (`results/`, 4 Nov 2026) is kept strictly isolated, and all generative AI assistance is transparently disclosed in Section 10 (Table 13).

<!-- TITLE_BREAK -->

## Abstract

Unmanned aerial vehicles (UAVs) can survey disaster zones rapidly, yet human operators remain the bottleneck when inspecting hundreds of aerial frames. We develop and rigorously evaluate a reproducible five-class aerial scene classification system — `collapsed_building`, `fire`, `flooded_areas`, `traffic_incident`, and `normal` — on the public **AIDER** dataset (`6,433` readable RGB images, `68.2%` `normal`). After verifying file integrity (`0` corrupted files) and clustering exact (`SHA-256`) and near-duplicate (`64-bit pHash`, Hamming distance $\le 4$) images via Union-Find so zero duplicate clusters cross subsets, we build a leak-free grouped stratified split (`4,506` train / `965` validation / `962` test). We compare a classical baseline (`32` HSV colour histogram bins + `1,764` HOG descriptors + class-balanced RBF-SVM) against transfer-learning convolutional neural networks (`MobileNetV3-Small` at `224 px` and `160 px`, `EfficientNet-B0` at `224 px`, and a repeated hold-out `seed = 7` stability run). Selected strictly on validation macro-F1, `MobileNetV3-Small (224 px)` achieves **`0.9453`** validation macro-F1 (outperforming `2.6×` larger `EfficientNet-B0` at `0.9408`) and averages `0.9544 ± 0.0091` across seeds `42` and `7`. On the single held-out evaluation of all `962` unseen test images, `MobileNetV3-Small` reaches **`97.19%` accuracy** and **`0.9548` macro-F1** versus **`73.70%` / `0.5809`** for the baseline (**+37.39 percentage points**), reducing total errors by **9.4×** (`253 → 27`) and critical missed emergencies (false negatives) by **9.3×** (`84 → 9` out of `304`), with a `6.22 MB` checkpoint and `11.97 ms/image` single-thread CPU latency. We further quantify score calibration (`Test ECE = 0.0162`, yet `13/27` errors exceed `0.90` confidence), evaluate synthetic robustness across blur, lighting, and JPEG degradations, integrate live **Grad-CAM** visual explanations into an offline Gradio prototype (`app/app.py`), and situate the perception module inside a three-layer robotic safety architecture guarded by a certified flight controller and safety supervisor.

---

## 1. Introduction

### 1.1 Problem Context
Immediately after an earthquake, wildfire, flash flood, or severe highway collision, emergency coordinators must locate affected areas rapidly. Unmanned aerial vehicles (UAVs) can be deployed within minutes over terrain that is blocked or hazardous to ground teams [2], [3]. However, a single flight captures hundreds of frames, most of which depict normal undamaged scenery; manual inspection of every frame introduces operational delay.

This project designs, trains, evaluates, and demonstrates an image-level aerial emergency classifier that maps **one RGB aerial image** to one of five classes: `collapsed_building`, `fire`, `flooded_areas`, `traffic_incident`, or `normal`. The module is intended strictly as a **human-in-the-loop triage assistant** that prioritizes suspected incidents for operator verification rather than triggering autonomous physical intervention.

### 1.2 Operational Motivation
Because `normal` scenes dominate aerial monitoring feeds (`68.2%` of AIDER), overall accuracy can appear deceptively high even when a classifier misses real disasters. False negatives (an actual emergency classified as `normal`) carry the highest operational risk because they may delay emergency response, whereas excessive false positives cause alert fatigue. Evaluating performance primarily via **macro-F1** and **per-class emergency recall** directly aligns model selection with mission priorities.

### 1.3 Project Contributions
1. **Leak-free data curation pipeline (`main.py`):** automated MD5 verification, RGB readability audit, exact (`SHA-256`) and near-duplicate (`pHash ≤ 4`) Union-Find clustering, and grouped stratified `70/15/15` splitting with zero cross-split overlap.
2. **Controlled classical-vs.-deep comparison:** classical `HSV + HOG + RBF-SVM` baseline compared against four transfer-learning CNN variants (`MobileNetV3-Small 224/160/seed 7` and `EfficientNet-B0 224`) strictly on validation before a single guarded held-out test evaluation (`TEST_SET_USED.json`).
3. **Explainability, calibration & robustness audit:** live **Grad-CAM** visual explanations (`functions/predict.py`), Expected Calibration Error (ECE) reliability curves (`functions/calibration.py`), seven-condition synthetic perturbation tests (`robustness`), and an external non-AIDER validation utility (`functions/eval_external.py`).
4. **Offline prototype & robotic safety architecture:** upgraded local Gradio web application (`app/app.py` with `--model-path`, built-in examples, latency display, Grad-CAM toggle, and permanent warning) embedded within a three-layer certified-control + safety-supervisor system architecture (`Fișa disciplinei` §9.6).

---

## 2. How the Problem Is Solved Today

### 2.1 Operational Practice and Aerial Monitoring
Post-disaster damage mapping traditionally relies on satellite imagery reviewed manually by analysts. Although wide-area satellite collections such as xBD [5] support post-event building-damage grading, satellites suffer from revisit delays, lower spatial resolution, and cloud or smoke occlusion. Low-altitude UAV platforms overcome these limitations with rapid on-demand deployment and sub-decimetre ground sampling, motivating lightweight visual perception models that can operate near the sensor or on a ground control station [2], [3], [7].

### 2.2 Classical vs. Deep Visual Classification
Before modern deep learning, aerial image recognition relied on fixed hand-crafted descriptors—such as HSV colour histograms for fire/water cues and Histograms of Oriented Gradients (HOG) [10] for structural edge patterns—paired with margin-based classifiers such as Support Vector Machines (SVMs) [11]. While fast and transparent, fixed descriptors struggle with changes in camera altitude, oblique viewpoints, lighting, and visual clutter.

Convolutional neural networks (CNNs) learn hierarchical multi-scale representations directly from pixels. Kyrkou and Theocharides introduced the AIDER dataset together with compact embedded CNNs [2] and **EmergencyNet** [3], combining atrous (dilated) convolutions with multi-resolution feature fusion for real-time UAV inference. When labelled disaster data are limited (~500 images per emergency class), **transfer learning** from ImageNet [6] allows a pretrained backbone to adapt rapidly without overfitting [12]. Mobile-oriented architectures—notably **MobileNetV3** [4] (depthwise-separable convolutions, inverted residuals, Squeeze-and-Excitation blocks, Hard-Swish) and **EfficientNet** [8] (compound depth/width/resolution scaling)—provide an attractive balance between predictive power, parameter count, and CPU latency.

### 2.3 Public Aerial Disaster Datasets
Table 1 compares the primary public aerial disaster benchmarks considered during project scoping.

**Table 1.** Public aerial and remote-sensing datasets related to emergency response.

| Dataset | Imagery Source | Primary Task | Size (Published) | Used Here |
|---|---|---|---|---|
| **AIDER** [1], [2] | Low-altitude aerial RGB (web + UAV) | 5-class scene classification | 6,433 images (downloaded v1.0) | **Yes** |
| **FloodNet** [7] | UAV, post-Hurricane Harvey | Classification, semantic segmentation, VQA | 2,343 images | No |
| **xBD** [5] | Pre/post-disaster satellite | Multi-class building damage grading | >850,000 building polygons | No |

AIDER directly matches our single-image emergency scene classification task and fits comfortably on laptop CPU/MPS hardware, whereas FloodNet and xBD target pixel-level segmentation or satellite damage grading.

---

## 3. System Specifications

### 3.1 PEAS Task Formulation
Following Russell and Norvig [9] (Course Lecture C1), Table 2 specifies the intelligent agent using the PEAS framework.

**Table 2.** PEAS specification of the aerial emergency recognition agent.

| Element | Specification |
|---|---|
| **P — Performance** | Primary: **macro-F1** on held-out test; secondary: accuracy, per-class emergency recall, single-image CPU latency, model file size, and calibration ECE. |
| **E — Environment** | Unstructured aerial RGB scenes spanning variable altitudes, oblique/nadir viewpoints, weather, lighting, blur, and JPEG compression; `normal` scenes dominate (`68.2%`). |
| **A — Actuators** | Graphical display of predicted scene class, top-5 softmax scores, Grad-CAM visual overlay, CPU latency, and mandatory safety warning (zero direct physical actuation). |
| **S — Sensors** | Aerial RGB camera frames (in the semester prototype, RGB image files uploaded locally to `app/app.py`). |

### 3.2 Success Metrics and Trivial Baseline
Because `658 / 962` (`68.40%`) held-out test images belong to `normal`, a trivial classifier that always predicts `normal` achieves `68.40%` accuracy while obtaining `0.000` F1 on all four emergency classes, yielding a **macro-F1 of `0.1625`** (`0.8123 / 5`). We therefore select **macro-F1**—the unweighted arithmetic mean of the five class F1 scores—as our primary evaluation and model-selection criterion [13]. Table 3 summarizes the team's engineering targets alongside the achieved local outcomes.

**Table 3.** Engineering target thresholds vs. achieved local results (`results_team/`).

| Criterion | Target Threshold | Achieved (`MobileNetV3-Small`) | Status |
|---|---|---|---|
| Baseline test macro-F1 | Clearly above trivial `0.162` | `0.5809` | Met |
| Improved test macro-F1 | $\ge 0.80$ and $\ge +0.10$ over baseline | **`0.9548`** (`+0.3739`) | **Exceeded** |
| Recall on every emergency class | $\ge 0.85$ | **`0.9444 – 0.9615`** | **Exceeded** |
| Single-image CPU inference time | $\le 100\text{ ms}$ | **`11.97 ms`** (1-thread CPU) | **Exceeded** |
| Macro-F1 drop under moderate corruption (`blur 1.5`, `JPEG 30`) | $\le 0.05$ | **`0.0058 – 0.0153`** | **Exceeded** |

### 3.3 Safety Architecture: Certified Control & Safety Supervisor (`Fișa disciplinei` §9.6)
A core requirement of the course (`Fișa disciplinei` §9.6 & Lecture C14) is establishing **where an AI component fits inside a robotic system and why a safety supervisor and certified control level are mandatory**. Figure 1 illustrates our three-layer separation of concerns:

1. **Certified Flight Control Layer (Deterministic):** Attitude stabilization, trajectory tracking, and obstacle avoidance execute exclusively on a deterministic, certifiable flight controller (e.g., PX4). Statistical neural networks cannot provide formal worst-case stability bounds under night illumination, smoke occlusion, defocus, or domain shift, and therefore **never command flight actuators directly**.
2. **Safety Supervisor Layer:** Enforces hard physical safety invariants—geofencing, minimum battery reserve, communication link-loss return-to-home failsafe, and instant manual pilot override—isolating physical flight safety from perception errors.
3. **Advisory AI Perception & Human-in-the-Loop Layer (Our Semester Module):** Runs `eval_transform(224)` → `MobileNetV3-Small` → **Grad-CAM** and presents the predicted class, uncalibrated softmax scores, visual heatmap, and an explicit red safety warning to a **human emergency operator**, who inspects the raw frame and makes every operational or mission decision. This design aligns with **Regulation (EU) 2024/1689 (EU AI Act)** [17] principles of transparency, human oversight, and documented limitations.

![Figure 1. Three-layer robotic safety architecture separating certified flight control and the safety supervisor from our advisory AI perception module and human-in-the-loop operator oversight.](figures/system_safety_arch.png){width=98%}

---

## 4. Data Acquisition, Exploration, and Leak-Free Preparation

### 4.1 Origin, Integrity, and Licence
The **AIDER v1.0** archive (`275,701,096` bytes) was downloaded from Zenodo [1] and verified against its published MD5 checksum (`1ad4eb02ed156e8dfa19986ff382e58b`). Zenodo specifies a **CC BY 4.0** licence while the author's GitHub repository notes **GPL-3.0**; we cite the dataset properly and **never redistribute raw AIDER images** in Git (`local_data/` is gitignored).

Running `python main.py check --config configs/config_team.yaml` verified **`6,433` readable RGB JPEG images** and **`0` corrupted files** (`results_team/data_checks/data_summary.json`). Image dimensions vary widely—width `123–5,184 px` (median `400 px`) and height `152–3,456 px` (median `360 px`)—reflecting AIDER's heterogeneous web and UAV origins (Figure 2). Representative training examples from all five classes are shown in Figure 3.

![Figure 2. Width and height distributions across all 6,433 readable AIDER RGB images (generated via functions/eda_extra.py from results_team/data_checks/manifest.csv).](figures/image_size_histograms.png){width=94%}

![Figure 3. Representative AIDER training images across all five scene classes with total dataset counts and native pixel resolutions (source: Kyrkou [1]).](figures/class_examples_grid.png){width=98%}

### 4.2 Exact and Near-Duplicate Detection Before Splitting
Web-curated datasets frequently contain repeated or cropped frames that cause severe **data leakage** if placed in both training and test subsets. Before splitting, `functions/duplicates.py` computes both cryptographic **SHA-256** file hashes and **64-bit perceptual hashes (pHash)**, grouping any pair with Hamming distance $\le 4$ via Union-Find:

- **2 exact duplicate pairs (SHA-256)**—notably, **both cross classes** (`normal/normal_image2148.jpg` $\equiv$ `traffic_incident/traffic_incident_image0411.jpg`, and `normal/normal_image2334.jpg` $\equiv$ `traffic_incident/traffic_incident_image0119.jpg`), revealing minor label noise in published AIDER.
- **567 near-duplicate pairs** (`pHash` Hamming $\le 4$), collapsing into **`6,023` total clusters** (`217` multi-image clusters covering `627` images, max cluster size `16`, of which `623` reside in `normal`).

### 4.3 Grouped Stratified Split and Data Augmentation
`functions/split.py :: grouped_stratified_split()` assigns every duplicate cluster atomically to one subset (`70 / 15 / 15`, `seed = 42`), preserving class proportions while guaranteeing **zero overlap** across `train`, `val`, and `test` by relative path, SHA-256 hash, or cluster ID (`results_team/splits/split_report.json`: `leakage_check.ok = true`). Table 4 and Figure 4 report the exact subset counts.

**Table 4.** Grouped stratified split counts across subsets (`results_team/splits/split_table.csv`, `seed = 42`).

| Class | Train (70%) | Validation (15%) | Test (15%) | Total | Share |
|---|---:|---:|---:|---:|---:|
| `collapsed_building` | 358 | 77 | 76 | 511 | 7.9% |
| `fire` | 365 | 78 | 78 | 521 | 8.1% |
| `flooded_areas` | 369 | 79 | 78 | 526 | 8.2% |
| `normal` | 3,073 | 659 | 658 | 4,390 | 68.2% |
| `traffic_incident` | 341 | 72 | 72 | 485 | 7.5% |
| **Total** | **4,506** | **965** | **962** | **6,433** | **100.0%** |

![Figure 4. Image count distribution across classes and train/validation/test subsets (results_team/figures/class_distribution.png).](../../results_team/figures/class_distribution.png){width=76%}

**Preprocessing & Augmentation (`functions/transforms.py`):**

- **CNN training only (`train_transform`):** `RandomResizedCrop(size, scale=(0.7, 1.0), ratio=(0.85, 1.15))`, horizontal and vertical flips (valid for top-down/oblique aerial views), random rotation ($\pm 15^\circ$), mild `ColorJitter(0.2, 0.2, 0.15, 0.02)`, tensor scaling, and ImageNet channel normalization.
- **CNN validation, test & demo (`eval_transform`):** strictly deterministic resize to `size × size` + ImageNet normalization so serving matches evaluation identically.
- **Baseline (`features.py`):** deterministic resize to `128 × 128` prior to HSV and HOG extraction.

---

## 5. Models and Validation Variant Selection

### 5.1 Classical Baseline: HSV + HOG + Balanced RBF-SVM
Each image is converted into a fixed **`1,796`-dimensional feature vector** (`functions/features.py`):

- **Colour (`32` features):** normalized histograms of Pillow HSV channels (`16` Hue, `8` Saturation, `8` Value bins), capturing coarse fire/water/vegetation colour proportions while discarding spatial coordinates.
- **Shape / Local Edges (`1,764` features):** grayscale HOG descriptor [10] (`9` orientation bins, `16 × 16` pixel cells, `2 × 2` cell overlapping blocks, `L2-Hys` normalization; $7 \times 7 \times 4 \times 9 = 1{,}764$).

Features are standardized using training-only statistics (`StandardScaler`) and passed to five candidate `scikit-learn` pipelines (`class_weight="balanced"`): Logistic Regression ($C \in \{0.01, 0.1, 1.0\}$) and RBF-SVM [11] ($C \in \{1.0, 10.0\}$). Selected strictly on validation macro-F1, **RBF-SVM ($C = 1.0$)** achieved **`0.6175`** validation macro-F1 (`76.68%` validation accuracy) in `27.8 s` total (`12.22 s` fit). As documented in `RUN_EVIDENCE.md` §5, an initial attempt wrapping SVM in Platt calibration (`CalibratedClassifierCV`) collapsed to `0.2603` validation macro-F1 because probability recalibration on imbalanced folds suppressed minority class weights; replacing it with balanced `SoftmaxSVC` resolved the issue prior to any test evaluation.

### 5.2 Improved Models: Deep Transfer Learning (`functions/cnn.py`)
Rather than relying on fixed descriptors, we fine-tune ImageNet-pretrained mobile CNNs by replacing the 1,000-class output layer with a randomly initialized 5-class linear head:

- **`MobileNetV3-Small` [4]:** `1,522,981` parameters (`6.22 MB` `.pt` checkpoint); replaces `classifier[3]` (`Linear(1024, 5)`).
- **`EfficientNet-B0` [8]:** `4,013,953` parameters (`16.29 MB` `.pt` checkpoint); replaces `classifier[1]` (`Linear(1280, 5)`).

To counter the `68.2%` `normal` class majority, `functions/cnn.py :: class_weights()` applies inverse-frequency weights $w_c = N / (K \cdot N_c)$ inside `nn.CrossEntropyLoss(weight=w)`, yielding $w_{\text{normal}} \approx 0.293$ versus $w_{\text{emergency}} \approx 2.44\text{–}2.64$ (**$\approx 8.5\times$ higher loss penalty** on missed emergencies). This PyTorch workflow is the direct counterpart of **Course Lab L7** (MATLAB transfer learning with `imagePretrainedNetwork`). Table 5 lists the exact training hyperparameters.

**Table 5.** Training hyperparameters for the selected `MobileNetV3-Small` model (`results_team/metrics/improved_val.json`).

| Hyperparameter | Configured Value |
|---|---|
| Backbone & Pretraining | `mobilenet_v3_small`, ImageNet-1K (`IMAGENET1K_V1`), full fine-tuning |
| Input Resolution & Normalization | `224 × 224` RGB, ImageNet mean `[0.485, 0.456, 0.406]`, std `[0.229, 0.224, 0.225]` |
| Loss Function | Inverse-frequency class-weighted `CrossEntropyLoss` |
| Optimizer & LR Schedule | `AdamW` (`lr = 5e-4`, `weight_decay = 1e-4`) + `CosineAnnealingLR(T_max = 15)` |
| Batch Size / Max Epochs / Patience | `32` / `15` / `4` (early stopping on **validation macro-F1**) |
| Best Restored Epoch | **Epoch 11** (`val_macro_f1 = 0.9453`, `val_acc = 96.79%`) |
| Local Hardware & Seed | Apple Silicon MPS (`device: mps`), `seed = 42` |

### 5.3 W9 Variant Comparison (Validation Set Only)
Fulfilling **W9 / P9** (the Python equivalent of MATLAB Experiment Manager), we trained and compared **nine total configurations strictly on validation** before touching the held-out test set: five classical baseline candidates, the discarded calibrated SVM attempt, `MobileNetV3-Small (224 px)`, `EfficientNet-B0 (224 px)`, `MobileNetV3-Small (160 px)` (speed-vs.-accuracy trade-off), and a repeated hold-out run of `MobileNetV3-Small (224 px)` on an independent `seed = 7` grouped split. Results are summarized in Table 6 and Figure 5.

**Table 6.** Complete validation comparison of all classical and CNN variants (`results_team*`, `965` val images for `seed = 42`; `964` for `seed = 7`).

| Family | Variant | Split Seed | Params / Size | Best Ep | Train Time | Val Acc | **Val Macro-F1** |
|---|---|---:|---:|---:|---:|---:|---:|
| Baseline | Logistic Regression, $C = 0.01$ | 42 | — | — | 0.36 s fit | — | 0.5274 |
| Baseline | Logistic Regression, $C = 0.1$ | 42 | — | — | 0.46 s fit | — | 0.5146 |
| Baseline | Logistic Regression, $C = 1.0$ | 42 | — | — | 0.43 s fit | — | 0.4950 |
| Baseline | **RBF-SVM, $C = 1.0$ (selected baseline)** | 42 | 30.96 MB | — | 12.22 s fit | 76.68% | **0.6175** |
| Baseline | RBF-SVM, $C = 10.0$ | 42 | — | — | 10.05 s fit | — | 0.5777 |
| Baseline | RBF-SVM + Platt calibration *(Attempt 1, discarded)* | 42 | — | — | — | — | 0.2603 |
| CNN | **`MobileNetV3-Small`, `224 px` (selected CNN)** | **42** | **1.52M / 6.22 MB** | **11 / 15** | **220.2 s (MPS)** | **96.79%** | **0.9453** |
| CNN | `EfficientNet-B0` [8], `224 px` | 42 | 4.01M / 16.29 MB | 3 / 7 (ES) | 337.3 s (MPS) | 96.17% | 0.9408 |
| CNN | `MobileNetV3-Small`, `160 px` (fast) | 42 | 1.52M / 6.22 MB | 14 / 15 | 123.9 s (MPS) | 96.58% | 0.9401 |
| CNN | `MobileNetV3-Small`, `224 px` *(repeated hold-out)* | 7 | 1.52M / 6.22 MB | 13 / 15 | 163.0 s (MPS) | 97.61% | 0.9635 |

![Figure 5. Validation macro-F1 comparison across the classical baseline and all four W9 CNN variants (results_team*).](figures/variant_comparison.png){width=94%}

**Selection Rationale:** On the identical `seed = 42` validation split, **`MobileNetV3-Small (224 px)`** wins outright (`0.9453` > `0.9408` for `EfficientNet-B0`, which peaked early at Epoch 3 and triggered early stopping at Epoch 7 with `2.6×` more parameters and `2.6×` larger storage). Downscaling to `160 px` cuts training time by `44%` (`123.9 s`) for only `-0.52 pp` val macro-F1 (`0.9401`). Across the two independent grouped splits (`seed = 42` and `seed = 7`), `MobileNetV3-Small (224 px)` achieves **`0.9544 ± 0.0091`** validation macro-F1, confirming strong split stability.

---

## 6. Application and Integration

Figure 6 illustrates how the offline training pipeline (`main.py`) feeds the frozen winning checkpoint (`models_team/model_improved.pt`) into our local offline Gradio demonstration interface (`app/app.py`).

![Figure 6. End-to-end offline training pipeline (top) and upgraded Gradio + Grad-CAM operator triage application (bottom).](figures/pipeline_diagram.png){width=98%}

**Key Application Features (`app/app.py` & `functions/predict.py`):**

- **Flexible Checkpoints & Side-by-Side Comparison:** Automatically prefers team checkpoints in `models_team/` (with explicit `--model-path` override) and supports three interactive modes: `MobileNetV3-Small (CNN + Grad-CAM)`, `Baseline Clasic (HSV + HOG + SVM)`, and live **side-by-side comparison** running both pretrained models on the identical frame in one click.
- **Zero Train/Serve Skew:** Reuses the exact `eval_transform(224)` pipeline from validation/test.
- **Multi-Layer Grad-CAM Explainability (Lab L14):** `Predictor.explain_gradcam()` attaches forward and backward hooks to a selectable convolutional block (`features[3]` early edges, `features[8]` mid-level parts, `features[-1]` semantic `576 × 7 × 7` block, or a 3-layer comparative strip), computes channel-averaged logit gradients $\alpha_k^c$, forms $\text{ReLU}(\sum_k \alpha_k^c A^k)$, and blends the `inferno` heatmap (`alpha = 0.45`) onto the aerial frame [14].
- **Unseen Demo Examples & Human-in-the-Loop Triage:** Bundles 3 unseen external Wikimedia Commons aerial scenes (`0%` AIDER overlap) plus 5 unseen held-out AIDER test images (`split == 'test'`), displays single-image CPU latency, states explicit human-review guidance for every predicted incident, and documents the UAV → ground-station / future Raspberry Pi 5 edge workflow. A full screen-recorded walkthrough is provided in `documents/Demo.mp4`.
- **Automated Verification:** `python -m pytest -v` passes **`16 / 16` tests** (manifest, SHA-256, corruption check, duplicate clustering, zero leakage, transforms, feature lengths, CNN shape, Grad-CAM output shape/mode, ECE calibration, external pHash overlap, class weights, metrics, and end-to-end synthetic smoke test).

---

## 7. Experimental Results

All test results below come from the **single guarded held-out evaluation** of the `962` unseen test images (`results_team/metrics/TEST_SET_USED.json`, executed on 4 Dec 2026 after all model selections were frozen).

### 7.1 Overall Held-Out Test Comparison
**Table 7.** Final test-set performance comparison (`962` images; `results_team/metrics/comparison_test.csv` & `inference_time.json`).

| Model | Test Accuracy | **Test Macro-F1** | Total Errors | Missed Emergencies (FN / 304) | CPU Latency (Batch 1) | Model Size |
|---|---:|---:|---:|---:|---:|---:|
| Trivial "always `normal`" | `68.40%` | `0.1625` | `304` | `304 (100.0%)` | — | — |
| Baseline (`HSV + HOG + RBF-SVM`) | `73.70%` | `0.5809` | `253` | `84 (27.6%)` | `6.52 ms` | `30.96 MB` |
| **Improved (`MobileNetV3-Small 224 px`)** | **`97.19%`** | **`0.9548`** | **`27`** | **`9 (2.96%)`** | **`11.97 ms` (1-thr)\*** | **`6.22 MB`** |

*\*Latency note:* Measuring batch-1 CPU inference on macOS ARM64 with `torch_threads = 8` (`inference_time.json`) yielded `71.09 ms/image` due to multi-thread synchronization overhead on tiny MobileNetV3 tensors; setting `torch.set_num_threads(1)` measured **`11.97 ms/image` (`≈ 83 FPS`)**, confirming real-time edge suitability.

### 7.2 Per-Class Test Performance
**Table 8.** Per-class Precision (P), Recall (R), and F1 on the held-out test set (`results_team/metrics/per_class_test.csv`).

| Class | Support | Base P | Base R | Base F1 | **Imp. P** | **Imp. R** | **Imp. F1** | F1 Gain |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `collapsed_building` | 76 | 0.463 | 0.658 | 0.543 | 0.911 | 0.947 | **0.929** | +0.386 |
| `fire` | 78 | 0.607 | 0.436 | 0.507 | 0.974 | 0.962 | **0.968** | +0.460 |
| `flooded_areas` | 78 | 0.441 | 0.526 | 0.480 | 0.938 | 0.962 | **0.949** | +0.470 |
| `traffic_incident` | 72 | 0.513 | 0.542 | 0.527 | 0.944 | 0.944 | **0.944** | +0.417 |
| `normal` | 658 | 0.866 | 0.828 | 0.847 | 0.986 | 0.980 | **0.983** | +0.136 |

![Figure 7. Held-out test F1 score by class: classical baseline vs. MobileNetV3-Small (962 unseen test images).](figures/per_class_f1.png){width=86%}

Every emergency class leaps by **+38.6 to +47.0 F1 points**, surpassing **`0.929` F1** and **`94.4%` recall** across all four disaster categories (exceeding the `0.85` recall target in Table 3 by nearly 10 percentage points).

### 7.3 Confusion Matrices
Figures 8 and 9 display the full held-out test confusion matrices (rows = true class, columns = predicted class).

![Figure 8. Held-out test confusion matrix of the classical baseline (253 errors; 84 emergencies missed as normal).](../../results_team/figures/confusion_baseline_test.png){width=96%}

![Figure 9. Held-out test confusion matrix of MobileNetV3-Small (27 errors; only 9 emergencies missed as normal).](../../results_team/figures/confusion_improved_test.png){width=96%}

### 7.4 Training Dynamics
Figure 10 plots weighted cross-entropy training loss alongside validation macro-F1 across all 15 epochs (`results_team/metrics/improved_history.csv`). Training loss falls smoothly from `0.4590` (Epoch 1) to `0.0373` at **Epoch 11**, where validation macro-F1 peaks at **`0.9453`** (`96.79%` accuracy). Epochs 12–15 continue lowering training loss (`0.0184`) without improving validation macro-F1, triggering early stopping (`patience = 4`) and restoring the optimal Epoch 11 checkpoint.

![Figure 10. Training loss and validation macro-F1 curve for MobileNetV3-Small (224 px, seed 42, MPS), highlighting the restored Epoch 11 checkpoint.](figures/training_curve_clean.png){width=80%}

### 7.5 Visual Explainability (Grad-CAM) and Score Calibration
Figure 11 presents real Grad-CAM overlays generated by our winning model (`models_team/model_improved.pt`) on four held-out emergency test images. In each case, the highest activations concentrate on semantically relevant evidence—collapsed rubble, active flames/smoke, standing floodwater around homes, and emergency vehicles on the roadway—rather than image borders or background artifacts.

![Figure 11. Real Grad-CAM visual explanations on four held-out AIDER emergency test scenes (top: original RGB; bottom: features[-1] Grad-CAM overlay).](figures/gradcam_correct_panel.png){width=96%}

To quantify score reliability [16], `functions/calibration.py` evaluates top-label **Expected Calibration Error (ECE)** across 10 confidence bins (Figure 12). Overall ECE is low (`0.0169` on validation, `0.0162` on test) because `909 / 962` test predictions fall in the `[0.9, 1.0]` bin with high accuracy. Critically, however, **13 of the 27 test errors (`48.1%`)** also lie in the `≥ 0.90` bin (including a missed fire scored `0.9999` for `normal`), demonstrating **tail overconfidence** and proving why a naive confidence threshold cannot replace human inspection.

![Figure 12. Reliability diagrams and Expected Calibration Error (ECE) on validation (left) and held-out test (right) for MobileNetV3-Small.](figures/calibration_reliability.png){width=92%}

### 7.6 Robustness Under Synthetic Image Degradations
Without retraining, we re-evaluated both frozen models on the `962` test images under six deterministic image corruptions simulating defocused optics, lighting shifts, and low-bitrate drone video links (`results_team/metrics/robustness_test.csv`, Table 9, Figure 13).

**Table 9.** Held-out test macro-F1 under synthetic image degradations (drop vs. clean in parentheses).

| Perturbation Condition | Baseline (`HSV+HOG+SVM`) | **Improved (`MobileNetV3-Small`)** |
|---|---:|---:|
| **Clean (no perturbation)** | `0.5809` | **`0.9548`** |
| JPEG Compression (`quality = 30`) | `0.5765` (`−0.0044`) | `0.9490` (`−0.0058`) |
| Darkness (`brightness × 0.5`) | `0.5845` (`+0.0036`) | `0.9423` (`−0.0125`) |
| Moderate Gaussian Blur (`radius = 1.5`) | `0.5802` (`−0.0007`) | `0.9395` (`−0.0153`) |
| Brightness (`brightness × 1.5`) | `0.5747` (`−0.0062`) | `0.9355` (`−0.0193`) |
| Heavy JPEG Compression (`quality = 10`) | `0.5525` (`−0.0284`) | `0.8891` (`−0.0657`) |
| Strong Gaussian Blur (`radius = 3.0`) | `0.5169` (`−0.0640`) | `0.8864` (`−0.0684`) |

![Figure 13. Held-out test macro-F1 across clean and synthetically degraded aerial scenes.](figures/robustness.png){width=88%}

Under moderate shifts, `MobileNetV3-Small` loses `< 0.02` macro-F1 (comfortably beating the `≤ 0.05` target). Severe blur (`r = 3.0`) and heavy JPEG compression (`q = 10`) reduce macro-F1 by `~0.066–0.068`, yet even the harshest degradation (`0.8864`) still exceeds the clean baseline (`0.5809`) by **`+30.5 pp`**.

### 7.7 Tests in New Conditions (W11 External Generalization Outside AIDER)
To measure true out-of-distribution generalization on unseen disaster events without any possible same-event correlation with AIDER, we assembled an external test set of **25 visually audited, openly licensed aerial/overhead photographs** from Wikimedia Commons (`5` per class; `Public Domain`, `CC0`, `CC BY 2.0`, `CC BY 2.5`, `CC BY-SA 2.0`, and `CC BY-SA 4.0`, stored locally in `local_data/external_w11_final/` with full URLs and licences in `results_team/external_w11/external_predictions.csv`). Using `functions/eval_external.py`, every external image was pHash-checked against all `6,433` hashes in `results_team/data_checks/manifest.csv`: **`0 / 25` images overlapped AIDER** (minimum Hamming distance = **`12`**, far above the duplicate threshold of `4`). Table 10 and Figure 14 report the resulting baseline-vs.-CNN generalization metrics and per-image predictions.

**Table 10.** External "new conditions" generalization comparison (`25` unseen Wikimedia Commons aerial images, `0` AIDER overlap).

| Model | External Accuracy | **External Macro-F1** | Correct / 25 | Per-Class Hits (`Coll / Fire / Flood / Traf / Norm`) |
|---|---:|---:|---:|---|
| Baseline (`HSV + HOG + RBF-SVM`) | `32.00%` | `0.3406` | `8 / 25` | `0/5 · 2/5 · 2/5 · 3/5 · 1/5` |
| **Improved (`MobileNetV3-Small 224 px`)** | **`72.00%`** | **`0.7321`** | **`18 / 25`** | **`3/5 · 5/5 · 2/5 · 4/5 · 4/5`** |

![Figure 14. W11 external generalization test on 25 openly licensed Wikimedia Commons aerial images (0 AIDER overlap, min pHash distance 12), showing MobileNetV3-Small predictions, softmax confidence, and licences.](figures/external_w11_panel.png){width=96%}

**Honest Domain-Shift Analysis:** On completely unseen events, camera altitudes, and geographical regions, `MobileNetV3-Small` still outperforms the classical baseline by **+39.15 macro-F1 points** (`0.7321` vs. `0.3406`) and recognizes **`5/5` wildfires**, **`4/5` highway traffic crashes**, and **`4/5` normal urban scenes**. At the same time, macro-F1 drops by `~22.3 pp` relative to the AIDER test split (`0.9548 → 0.7321`), empirically confirming our Section 8.2 hypothesis that AIDER test scores are optimistic for novel events. The seven errors reflect clear domain shifts: wide-angle UK river-flood panoramas resembling normal rivers (`3/5` floods missed), a dark night-time CCTV highway pileup (`ext_traffic_05.jpg` predicted `normal` at `0.9996`), partially intact earthquake structures surrounded by foliage (`2/5` collapsed), and one dense town-centre roof scene (`ext_normal_01.jpg` predicted `collapsed_building` at `0.5322`).

### 7.8 Pipeline Computation Times
Table 11 summarizes end-to-end wall-clock execution times measured across every pipeline stage on our Apple Silicon workstation.

**Table 11.** Measured wall-clock runtimes (`results_team/timings.json` & W9 logs, Apple Silicon M-series 14-core CPU / MPS).

| Pipeline Stage | Hardware | Wall-Clock Time |
|---|---|---:|
| Integrity & duplicate check (`6,433` images) | CPU (8 jobs) | `7.1 s` |
| Grouped stratified split (`seed = 42`) | CPU | `~1.0 s` |
| Baseline feature extraction + 5 candidates | CPU (8 jobs) | `27.8 s` |
| `MobileNetV3-Small` (`224 px`, 15 epochs) | Apple Silicon MPS | `220.2 s` (`3.7 min`) |
| `EfficientNet-B0` (`224 px`, 7 epochs early stop) | Apple Silicon MPS | `337.3 s` (`5.6 min`) |
| `MobileNetV3-Small` (`160 px`, 15 epochs) | Apple Silicon MPS | `123.9 s` (`2.1 min`) |
| Final test evaluation (`evaluate`, both models + timing) | MPS + CPU | `~20 s` |
| Synthetic robustness suite (`7` conditions × `2` models) | MPS + CPU | `~42 s` |

---

## 8. Discussion

### 8.1 Error Analysis and Visual Failure Modes
Inspecting all **27 held-out test errors** of `MobileNetV3-Small` (`results_team/metrics/misclassified_test.csv` & `results_team/gallery/improved/`) reveals three clear categories (compared to `253` baseline errors):

- **Critical False Negatives (`9 / 304` emergencies predicted `normal`, `2.96%`):** `3` flooded areas, `2` collapsed buildings, `2` fires, and `2` traffic incidents. As seen in Figure 15 (left), night-time fires surrounded by city lights (`fire/fire_image0159.jpg`) can draw CNN attention toward urban lighting rather than the central blaze, producing a high-confidence `normal` error (`0.9999`).
- **False Positives (`13 / 658` normal scenes flagged as emergencies, `1.98%`):** dense rooftops/construction sites resembling rubble (`6`), dark agricultural/river scenes resembling floodwater (`4`), busy multi-lane highways resembling traffic incidents (`2`, Figure 15 centre), and warm evening illumination resembling fire (`1`).
- **Inter-Emergency Confusions (`5` cases):** scenes with overlapping visual cues, such as an overturned truck surrounded by debris next to urban roofs (`traffic_incident/traffic_incident_image0246.jpg` predicted `collapsed_building` at `0.9968`, Figure 15 right).

![Figure 15. Three representative high-confidence held-out test errors of MobileNetV3-Small with Grad-CAM overlays, demonstrating visual ambiguity and softmax overconfidence.](figures/gradcam_errors_panel.png){width=94%}

### 8.2 Project Limitations
1. **Possible same-event correlation:** AIDER provides no event, flight, or GPS IDs. Although exact and near-duplicate clusters are isolated (`0` overlap), distinct viewpoints of the same real-world disaster event may still span train and test, making test scores potentially optimistic relative to completely unseen disasters.
2. **Web-curated domain bias:** News and online video frames often contain dramatic framing or watermarks that differ from raw nadir drone streams.
3. **Minor published label noise:** Two exact SHA-256 identical files carry conflicting labels (`normal` vs. `traffic_incident`).
4. **Tail overconfidence:** Despite low overall ECE (`0.0162`), `48.1%` of misclassifications exceed `0.90` softmax confidence; post-hoc temperature scaling [16] remains future work.
5. **No physical UAV flight test:** All inference and latency figures were measured on laptop CPU/MPS, not on an airborne Raspberry Pi or Jetson companion computer.

### 8.3 Ethics, Safety, and Regulatory Alignment
Under **Regulation (EU) 2024/1689 (EU AI Act)** [17], AI systems assisting emergency response demand transparency, robustness evaluation, human oversight, and strict scoping of intended use. Our prototype enforces human-in-the-loop review, displays explicit uncalibrated-score warnings alongside Grad-CAM evidence, isolates flight control behind a deterministic certified autopilot and safety supervisor (Section 3.3), avoids collecting identifiable personal data, and respects AIDER's non-redistribution boundaries.

---

## 9. Conclusions and Future Work

On the `6,433`-image AIDER dataset under strict duplicate-clustered splitting and one-shot test protection, full transfer learning with **`MobileNetV3-Small (224 px)`** decisively outperforms a classical `HSV + HOG + RBF-SVM` baseline: held-out test **macro-F1 jumps from `0.5809` to `0.9548`** (`+37.39 pp`), accuracy rises from `73.70%` to `97.19%`, critical missed emergencies drop **9.3× (`84 → 9`)**, and every emergency class exceeds `94.4%` recall—while shrinking the model file **5× (`6.22 MB`)** and running in **`11.97 ms/image`** on a single CPU thread. Validation comparison against `EfficientNet-B0` (`0.9408`), a `160 px` variant (`0.9401`), and a repeated hold-out `seed = 7` run (`0.9635`) confirms that `MobileNetV3-Small (224 px)` delivers the strongest accuracy-efficiency trade-off. Integrating live **Grad-CAM** explanations and explicit safety-supervisor separation makes the prototype transparent and aligned with responsible-AI standards.

**Future engineering steps:** expand the external W11 test set with multi-weather and night-time drone streams, calibrate softmax probabilities via temperature scaling on validation [16], and benchmark INT8/ONNX inference on a Raspberry Pi 5 or Jetson Orin Nano behind a PX4 safety supervisor.

---

## 10. Team Contributions and Mandatory AI-Use Declaration

Table 12 summarizes team responsibilities across data curation, modelling, evaluation, integration, and documentation (aligned with `LOG.md`), while Table 13 provides the mandatory course AI-use disclosure.

**Table 12.** Team member roles and contributions.

| Student | Main Role | Verified Activities |
|---|---|---|
| **Răzvan Goga** | Data lead, evaluation, error analysis & documentation | Problem framing & PEAS specification, AIDER curation & duplicate/leakage audit, baseline vs. CNN error analysis, W11 external dataset review, M1/final presentation & report coordination. |
| **Dragoș Preda** | Models lead, integration, explainability & demo | Local reproduction & W9 CNN variant experiments (`MobileNetV3-Small`, `EfficientNet-B0`, `160 px`, `seed 7`), Gradio + multi-layer Grad-CAM UI integration, `16/16 pytest` verification, `LOG.md` & `documents/Demo.mp4` recording. |

### AI-Use Declaration (`Proiect.pdf` p. 14 & `Fișa disciplinei` §9.6)
**Table 13.** Transparent declaration of all generative AI assistance used in this project.

| Tool | Purpose | Concrete Artifacts & Team Accountability |
|---|---|---|
| AI coding agent (`Abacus.AI`, 4 Nov 2026) | Generated initial starter codebase, reference CPU benchmark (`results/`), and first draft documents. | Isolated in `results/`, `RUN_EVIDENCE.md`, and `documents/logs/AI_TOOL_RUN_2026-11-04.md`; never submitted as unverified student work. |
| AI coding & study assistants (`Antigravity / Codex`, Nov–Dec 2026) | Assisted with M1/M2 study guides, Obsidian diagrams, W9 MPS variant configs, Grad-CAM/calibration/W11 scripts, bugfix in `metrics.py`, Gradio comparison UI, presentation Typst decks, and report compilation. | Documented in `documents/logs/AI_TOOL_RUN_2026-12-04.md`; all new runs reproduced locally in `results_team*` and verified via `16/16 pytest`. |
| **Student team (Răzvan Goga & Dragoș Preda)** | Topic framing, local verification, W11 external sample audit, live Gradio testing & `Demo.mp4` recording, report/presentation review, and oral defence mastery. | Every team member can explain `main.py`, `functions/*.py`, and `app/app.py`, and takes full responsibility for all reported results. |

---

## 11. References

[1] C. Kyrkou, "AIDER: Aerial Image Dataset for Emergency Response Applications," Zenodo, 2020, doi: 10.5281/zenodo.3888300.

[2] C. Kyrkou and T. Theocharides, "Deep-learning-based aerial image classification for emergency response applications using unmanned aerial vehicles," in *Proc. IEEE/CVF Conf. Computer Vision and Pattern Recognition Workshops (CVPRW)*, 2019, pp. 517–525, doi: 10.1109/CVPRW.2019.00077.

[3] C. Kyrkou and T. Theocharides, "EmergencyNet: Efficient aerial image classification for drone-based emergency monitoring using atrous convolutional feature fusion," *IEEE J. Sel. Topics Appl. Earth Observ. Remote Sens.*, vol. 13, pp. 1687–1699, 2020, doi: 10.1109/JSTARS.2020.2969809.

[4] A. Howard *et al.*, "Searching for MobileNetV3," in *Proc. IEEE/CVF Int. Conf. Computer Vision (ICCV)*, 2019, pp. 1314–1324.

[5] R. Gupta *et al.*, "Creating xBD: A dataset for assessing building damage from satellite imagery," in *Proc. IEEE/CVF Conf. Computer Vision and Pattern Recognition Workshops (CVPRW)*, 2019.

[6] J. Deng, W. Dong, R. Socher, L.-J. Li, K. Li, and L. Fei-Fei, "ImageNet: A large-scale hierarchical image database," in *Proc. IEEE Conf. Computer Vision and Pattern Recognition (CVPR)*, 2009, pp. 248–255.

[7] M. Rahnemoonfar *et al.*, "FloodNet: A high resolution aerial imagery dataset for post flood scene understanding," *IEEE Access*, vol. 9, pp. 89644–89654, 2021, doi: 10.1109/ACCESS.2021.3090981.

[8] M. Tan and Q. V. Le, "EfficientNet: Rethinking model scaling for convolutional neural networks," in *Proc. 36th Int. Conf. Machine Learning (ICML)*, 2019, pp. 6105–6114.

[9] S. Russell and P. Norvig, *Artificial Intelligence: A Modern Approach*, 4th ed. Hoboken, NJ, USA: Pearson, 2021.

[10] N. Dalal and B. Triggs, "Histograms of oriented gradients for human detection," in *Proc. IEEE Conf. Computer Vision and Pattern Recognition (CVPR)*, 2005, pp. 886–893.

[11] C. Cortes and V. Vapnik, "Support-vector networks," *Machine Learning*, vol. 20, no. 3, pp. 273–297, 1995.

[12] A. Géron, *Hands-On Machine Learning with Scikit-Learn, Keras, and TensorFlow*, 3rd ed. Sebastopol, CA, USA: O'Reilly, 2022.

[13] T. Fawcett, "An introduction to ROC analysis," *Pattern Recognition Letters*, vol. 27, no. 8, pp. 861–874, 2006.

[14] R. R. Selvaraju *et al.*, "Grad-CAM: Visual explanations from deep networks via gradient-based localization," in *Proc. IEEE Int. Conf. Computer Vision (ICCV)*, 2017, pp. 618–626.

[15] G. James, D. Witten, T. Hastie, and R. Tibshirani, *An Introduction to Statistical Learning*, 2nd ed. New York, NY, USA: Springer, 2021.

[16] C. Guo, G. Pleiss, Y. Sun, and K. Q. Weinberger, "On calibration of modern neural networks," in *Proc. 34th Int. Conf. Machine Learning (ICML)*, 2017, pp. 1321–1330.

[17] European Parliament and Council, *Regulation (EU) 2024/1689 laying down harmonised rules on artificial intelligence (Artificial Intelligence Act)*, Official Journal of the European Union, 2024.

<!-- APPENDIX_BREAK -->

## Appendix A. Reproducible Execution Commands

Requirements: Python 3.10+ (verified on Python 3.12.14, macOS arm64), ~1 GB free disk space for `AIDER.zip` and extracted folders (kept outside Git in `local_data/AIDER`).

```bash
source .venv/bin/activate
python -m pytest -v                                                # 16/16 unit + Grad-CAM + calibration + E2E tests

# Core local reproduction (isolated in results_team/ & models_team/)
python main.py check --config configs/config_team.yaml             # manifest, 0 corrupt, SHA-256 + pHash clusters
python main.py split --config configs/config_team.yaml             # grouped stratified 4506 / 965 / 962 split
python main.py baseline --config configs/config_team.yaml          # HSV + HOG + 5 classical candidates
python main.py improved --config configs/config_team.yaml          # MobileNetV3-Small 224px (selected, val 0.9453)

# W9 validation variants (isolated directories)
python main.py improved --config configs/config_team_effnet.yaml   # EfficientNet-B0 224px (val 0.9408)
python main.py improved --config configs/config_team_160.yaml      # MobileNetV3-Small 160px (val 0.9401)
python main.py split --config configs/config_team_seed7.yaml && \
python main.py improved --config configs/config_team_seed7.yaml    # MobileNetV3-Small seed 7 (val 0.9635)

# Single held-out test evaluation, robustness, gallery, calibration & EDA
python main.py evaluate --config configs/config_team.yaml          # ONCE on 962 test images (TEST_SET_USED.json)
python main.py robustness --config configs/config_team.yaml        # 7 clean + perturbed test conditions
python main.py gallery --config configs/config_team.yaml           # visual error thumbnails (gitignored)
python functions/eda_extra.py && python functions/calibration.py   # EDA plots + ECE reliability curves

# Offline Gradio + Grad-CAM demo
python app/app.py --model improved --model-path models_team/model_improved.pt
python app/app.py --model baseline --model-path models_team/model_baseline.joblib --port 7861
```

## Appendix B. Software & Hardware Environment of the Reported Run

- **Platform:** macOS Apple Silicon (`arm64`, 14 CPU cores, Metal Performance Shaders `mps: True`)
- **Runtime:** Python `3.12.14`, PyTorch `2.15.0` (MPS training / CPU inference), `torchvision`, `scikit-learn`, `scikit-image`, `Pillow`, `ImageHash`, `numpy`, `pandas`, `matplotlib`, `gradio`, `pytest 9.2.0` (`14 passed in 11.58 s`).
- **Full environment snapshot:** `results_team/environment.json`.
