# Bigger picture: drone-assisted emergency monitoring

A possible future system around our image-classification module.

![Future drone monitoring system with the scene classifier highlighted as our contribution](slide_assets/12_future_system_scope.svg)

**Răzvan Goga · Dragoș Preda**

Coordinator: Prof. Cristina Floriana Pană

Semester scope: prepare the data, train/evaluate classifiers and demonstrate predictions.

*University of Craiova · AAIMR, Year I · M1 · 11 November 2026 · Application context and possible future integration.*

---

# Our project: aerial-scene classification

Train and evaluate the recognition module: one aerial image → one of five scene classes.

![An aerial image enters the scene classifier and produces a prediction for human review](slide_assets/11_scene_review.svg)

## Why this component matters

In a future camera system, the classifier could flag suspected incidents for human review while keeping live video or recordings available.

*Current contribution: data preparation, classifier training/validation, error analysis and a prediction demonstration.*

---

# Define the task with PEAS

| PEAS | Description |
|---|---|
| **P · Performance** | **Macro-F1:** balanced performance across all five classes. **Recall:** how many cases of each class are recognised? |
| **E · Environment** | Varied aerial scenes: viewpoint, altitude, lighting, weather and incident appearance. |
| **A · Actuator / action** | Display a class, model scores and warning. The operator interprets the result. |
| **S · Sensor / input** | RGB aerial images supplied to the recognition module. |

Success means useful class decisions while keeping missed emergencies visible.

*PEAS: Performance, Environment, Actuators, Sensors · Current agent action: displayed prediction for human review.*

---

# How do we measure success?

**P in PEAS — Performance**

Macro-F1 combines precision and recall for each class, then averages all five class scores equally.

![Worked fire example and the five class F1 scores](peas_assets/macro_f1_example.png)

*Recorded baseline validation: 965 images. Macro-F1 = 0.6175. Each class contributes one fifth.*

---

# Our approach: prepare, learn, compare, review

![Shared preparation, separate SVM and CNN routes, validation selection and final evaluation](slide_assets/03_approach_pipeline.svg)

Compare an SVM classifier using fixed colour/edge features with a CNN that learns visual features. Dashed boxes mark local work still planned. 

*Pipeline: download → check → split → baseline / improved → validation selection → final evaluate · Gradio is a separate inference entry point.*

---

# How the code runs the pipeline

![main.py dispatches a command to pipeline.py; each command has one stage responsibility](slide_assets/10_code_pipeline.svg)

One command runs one stage. Preparation produces files that later stages read.

For M1 we executed download, check, split and baseline. CNN training and final evaluation are later steps.

*Example dispatch verified in main.py and functions/pipeline.py · Single commands use saved prerequisites; app/app.py is a separate entry point.*

---

# Where the data comes from

**AIDER:** Aerial Image Dataset for Emergency Response Applications.

![Published AIDER data becomes five labelled folders and a locally checked image collection](slide_assets/04_data_origin.svg)

The publisher assembled aerial images from online image sources, video and news material. We download the labelled archive, check it, and create our train/validation/test split.

Labels describe complete scenes. We do not have event or flight IDs to verify event-level independence.

*Source: Kyrkou, [AIDER v1.0 (2020), Zenodo doi:10.5281/zenodo.3888300](https://zenodo.org/records/3888300) · Counts checked locally in results_m1/data_checks/data_summary.json.*

---

# Meet the five classes — and the imbalance

| Collapsed building | Fire | Flooded area | Normal scene | Traffic incident |
|---|---|---|---|---|
| ![Collapsed building training example](run_assets/scene_collapsed_building.jpg) | ![Fire training example](run_assets/scene_fire.jpg) | ![Flooded area training example](run_assets/scene_flooded_areas.jpg) | ![Normal scene training example](run_assets/scene_normal.jpg) | ![Traffic incident training example](run_assets/scene_traffic_incident.jpg) |
| 511 images | 521 images | 526 images | 4390 images | 485 images |

![Class balance across all 6433 images](slide_assets/09_class_balance.svg)

**68.2% are normal scenes.** A model can look accurate while missing emergencies.

Macro-F1 averages five class F1 scores equally; recall shows how many true cases of each class are found.

*AIDER: one actual training image per class, not model predictions · Counts: local integrity check, 6433 readable RGB images.*

---

# Separate learning, model choice and final testing

![Training learns from 4506 images, validation selects on 965, and 962 are held out for final testing](slide_assets/05_split_roles.svg)

SHA-256 finds exact copies; perceptual hashes group visually similar images. Keep every duplicate cluster in one subset.

2 exact duplicate pairs · 567 near-duplicate pairs · 0 overlap by path, exact hash or cluster. Different views of one event can still cross subsets.

*Local split: results_m1/splits/split_table.csv and split_report.json · Grouped split, approximately 70% / 15% / 15%.*

---

# Why a baseline first, then a CNN?

![The baseline learns from fixed measurements while the CNN learns visual features](slide_assets/06_two_models.svg)

| Why baseline first? | Why CNN next? |
|---|---|
| A quick, inspectable reference. Fixed colour and edge measurements let us check the data and evaluation pipeline. | Learn visual patterns that fixed features may miss. Compare on the same split; extra complexity must earn better results. |

*Baseline: functions/features.py + baseline.py · CNN: functions/cnn.py · Same task, labels and split; separate model routes.*

---

# Colour: one pixel contributes to three bins

| Image and measured pixel | Hue, saturation and value |
|---|---|
| ![Validation fire image with measured pixel A highlighted](visual_assets/fire_pixel_locations.png) | ![HSV swatches illustrating colour family, saturation and brightness](visual_assets/hsv_slide_swatches.svg) |

Pixel A at (86,74): RGB (255,218,59).

A becomes HSV **(34,196,255)**.

| Channel | Value | Bin | Inclusive range |
|---|---:|---:|---|
| H | 34 | **2** | 32–47 |
| S | 196 | **6** | 192–223 |
| V | 255 | **7** | 224–255 |

Count all 16,384 pixels, then divide each bin count by 16,384. H: 16 bins; S: 8; V: 8 → **32 colour proportions**.

These bins describe colour. The SVM later assigns the whole image a scene class.

*Measured on the resized validation image fire/fire_image0009.jpg · Pillow HSV bytes, not HSL · Zero-based bin numbers.*

---

# Counting pixels produces 32 colour features

Bar height = pixel count / 16,384. Orange outlines mark pixel A's bins: H2, S6 and V7.

![Measured HSV histograms with pixel A's hue, saturation and value bins outlined](model_slide_assets/01_hsv_histograms.svg)

16 hue + 8 saturation + 8 value bins = **32 colour features**. Each histogram sums to 1; the combined vector sums to 3.

These proportions summarise colour, but lose pixel positions. HOG adds local edge patterns.

*Same validation fire and pixel A as the previous slide · Saved measured counts: visual_assets/pixel_evidence.json · functions/features.py.*

---

# Edges: HOG summarises local directions

| Grayscale cells and blocks | HOG visualisation |
|---|---|
| ![Grayscale image with 16 by 16 cells and one highlighted two-by-two block](visual_assets/hog_cell_block.png) | ![Actual HOG drawing of local edge directions and strength](visual_assets/fire_hog.png) |
| 128 × 128 grayscale. Blue: 16 × 16 cells. Orange: one 2 × 2 block. | HOG drawing: local edge directions and strength; not a fire mask. |

1. Brightness changes → edges.
2. Collect 9 direction bins per cell.
3. Normalise overlapping blocks.

**7 × 7 × 4 × 9 = 1764 values**

32 HSV + 1764 HOG = **1796 numbers per image**.

*Actual grayscale image and HOG visualisation from the same validation fire · functions/features.py · This is not a CNN activation map.*

---

# How the baseline is trained and selected

![Fit fresh scaler and classifier candidates on training features, then select the validation winner](slide_assets/07_baseline_training.svg)

**SVM:** a support vector machine learns boundaries between labelled feature vectors. Its RBF kernel supports nonlinear boundaries.

Logistic regression is the linear classification alternative. Fit uses training data; validation chooses settings; the best fitted pipeline is saved.

*Actual local run: 4506 train / 965 validation · select_and_train fits five fresh sklearn pipelines and retains the validation winner.*

---

# The fitted SVM classifies the whole image

![Actual image-to-feature-to-scaler-to-SVM flow and the recorded fire prediction](model_slide_assets/02_svm_prediction.svg)

**SVM = support vector machine.** It learns boundaries between labelled image-feature vectors. The RBF kernel allows nonlinear boundaries.

The 1796 measurements describe one image. HSV/HOG measure colour and edges; the fitted classifier assigns the scene class.

Inference reuses the fitted model. The display score is not a calibrated probability.

*Measured validation example: fire/fire_image0009.jpg · models_m1/model_baseline.joblib · SoftmaxSVC extends scikit-learn SVC.*

---

# Choose the baseline using validation macro-F1

**4506 training images** → fit five candidates → compare on **965 validation images**.

![Comparison of five trained baseline candidates by validation macro-F1](model_slide_assets/05_baseline_comparison.svg)

Select the highest **macro-F1**: each class contributes equally. Accuracy reports the overall proportion of correct predictions.

34.0 s for features, candidate fitting and saved outputs. The 962 test images were not evaluated in this local run.

*Measured locally, 8 Nov 2026 · results_m1/metrics/baseline_val.json · All five candidates use the same training and validation images.*

---

# Read the validation errors

Rows: true class · Columns: predicted class

| True class | Coll. | Fire | Flood | Norm. | Traffic |
|---|---:|---:|---:|---:|---:|
| Coll. | **57** | 5 | 2 | 13 | 0 |
| Fire | 14 | **37** | 1 | 20 | 6 |
| Flood | 8 | 3 | **41** | 23 | 4 |
| Normal | 34 | 16 | 25 | **566** | 18 |
| Traffic | 5 | 3 | 0 | 25 | **39** |

Fire recall: 37 / 78 = 47.4%

20 fires were predicted normal.

![Validation fire image incorrectly classified as normal](run_assets/validation_fire_missed.jpg)

True: fire · Predicted: normal

Always predicting normal: 68.29% accuracy, but only 0.1623 macro-F1.

The local baseline improves on that trivial model, but still misses emergencies.

*Local validation: 965 images · results_m1/metrics/baseline_val.json · Image: AIDER validation example predicted normal.*

---

# Next model: CNN features and transfer learning

**Why CNN?** Learned filters can adapt to patterns that fixed colour and edge rules miss. A better result must be demonstrated.

![MobileNet transfer learning from ImageNet weights to five AIDER classes and full fine-tuning](model_slide_assets/04_cnn_training_steps.svg)

Convolutions produce feature maps. Later layers combine them; pooling and a five-class output layer turn the representation into scene scores.

The CNN code and supplied trained checkpoint exist. Reproducing its training and comparing it with our baseline are the next local steps.

*Code: cnn.build_model() → train_model() · MobileNetV3-Small · Local plan: reproduce fine-tuning, select on validation, then compare on the held-out test.*

---

# Inside the CNN: actual feature maps

![Actual early and late feature responses from the supplied CNN for the validation fire](model_slide_assets/03_cnn_feature_maps.svg)

Each tile is a learned filter response. Early layers retain more spatial detail; later layers combine responses into a smaller, richer representation.

Four channels shown at each stage, each with its own colour scale. These are feature responses, not incident masks. This illustration reuses a supplied model; it is not a new training result.

*One previously recorded inference on validation fire/fire_image0009.jpg · Supplied MobileNetV3-Small checkpoint · visual_assets/cnn_activation_evidence.json.*

---

# M1 achieved: prepared data and a working baseline

We now have a reproducible starting point for five-class aerial-scene classification.

| Prepared data | Trained baseline | Measured result |
|---|---|---|
| **6433** readable RGB images. | HSV/HOG → scaler → classifier. | **0.6175** validation macro-F1. |
| **4506** train · **965** validation. | **Five candidates fitted**. | **76.68%** validation accuracy. |
| **962** reserved for final testing. | Selected **RBF-SVM, C=1**. | Errors inspected by class. |
| No duplicate-cluster overlap. | Fitted model saved for reuse. | |

## Working first model, with a clear limitation

Only **37 of 78** validation fires were labelled fire (**47.4% recall**). The next experiment tests whether a fine-tuned CNN improves class performance.

*M1: problem, prepared data, first model and realistic plan · Local evidence: results_m1/ and models_m1/model_baseline.joblib.*

---

# Semester plan and possible future extension

| Next work | Future: where to run it? |
|---|---|
| **W8–W9:** reproduce CNN fine-tuning; compare settings on validation. | **Onboard:** a Raspberry Pi could classify frames and send image alerts. Adds payload and power use. |
| **W10–W12:** freeze model choices, evaluate the held-out test, prepare the demo and M2. | **Ground:** the operator's computer could classify received video. Needs a usable video link. |
| **W13–W14:** report, video and final defence. | |

**Next experiment:** fine-tune MobileNetV3-Small on the same training split, then compare validation macro-F1 and per-class recall with the saved baseline.

*Milestones: Proiect-1.pdf pp. 9, 13 · Future architecture: [PX4 companion computers](https://docs.px4.io/main/en/companion_computer/) · Deployment choice remains open.*
