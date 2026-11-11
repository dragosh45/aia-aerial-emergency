---
title: "Milestone 1 — Presenter notes"
subtitle: "20 slides • Say → Remember → Possible questions / concepts"
lang: en
---

# Slide 1 — Bigger picture: drone-assisted emergency monitoring


**Can Say**

- The drone’s camera captures images. A trained model could classify them on an onboard computer, or on a ground computer if the wireless connection is fast and reliable enough to transmit the images. An alert system could then send suspected incidents to an operator for review
- The teal section shows the part we focus on in this project: training and evaluating the image classifier. The dashed orange sections show possible future integration, such as connecting the drone camera, running the model onboard and sending alerts to an operator
- 

**Possible questions / concepts**

- **Where does the model run now?** On the laptop. Raspberry Pi is a possible future host; this model's onboard speed and power use are untested.
- **Who flies the drone?** The flight controller handles flight and stabilisation. A companion computer could run image classification as a separate task; this classifier does not control the aircraft.
- **How do camera images reach the model?** A camera can record or stream video. Future software would sample frames, preprocess them and call the loaded model; the sampling rate would need testing.
- **Does every prediction become an alert?** Separate rules would decide when to flag an incident and suppress repeated alerts, then attach time, telemetry/GPS and an image for transmission.
- **What if the wireless link is lost?** With power and camera input available, onboard analysis could continue. A future buffering mechanism could hold results, but alert delivery would wait for connectivity. Flight behaviour remains the flight controller's responsibility.
- **Does GPS locate the incident exactly?** Drone position at capture is available in principle; locating the incident on the ground needs additional camera geometry.

# Slide 2 — Our project: aerial-scene classification

**Can Say **

 “We classify one aerial image into five scene categories. For Milestone 1 we prepared data, trained a baseline and measured its errors.
  In a future live feed, predictions could flag frames for operator review while video or recordings remain available. Automatic camera transfer and alerts require integration.”

**Remember**

- One image → one scene label and scores.
- Current deliverable: data + working first model.
- Future flags guide attention; the operator still reviews the imagery.

**Possible questions / concepts**

- **Who supplies the demo image?** A person selects a saved file in a browser. This tests the classifier; a future camera connection would automate input.
- **Why classify if the operator already sees live video?** Flags could draw attention to candidate incidents during a longer feed and help locate moments for review. Their usefulness must be tested on actual footage.
- **Why retain video or recordings rather than only positive predictions?** The model can miss cases. In validation, 20 of 78 fire images were called normal. Keeping imagery available for review preserves context that an alert-only view could hide; see slide 17.
- **Does it locate individual fires or vehicles?** No. It classifies the whole scene; object detection and segmentation are different tasks.

# Slide 3 — Define the task with PEAS

**Say · 0:25**

> “PEAS describes the recognition task. 
> Performance means balanced classification across classes. 
> The environment is varied aerial scenes. 
> The action is displaying a prediction for review, and the input is an RGB image.
	Macro-F1 calculates an F1 score for each class, balancing **precision**—how many predictions for that class are correct—and **recall**—how many actual examples of that class we find. It then adds the five F1 scores and divides by five, giving every class equal importance”

**Remember**

- P: performance; E: environment.
- A: displayed result; S: image input.
- Point to each card once.

**Possible questions / concepts**

- **Why call the display an actuator?** It is the software agent's output action; it does not control a drone motor.
- **What does recall mean here?** Correct predictions of a class divided by all real cases of that class. It is not a measured end-to-end alarm-detection rate.
- **Does PEAS describe the whole drone?** Here it describes the recognition component. Flight control and alert delivery are outside that boundary.

# Slide 4 — How do we measure success?

**Say · 0:45**

> “Performance is how we measure success. Precision asks whether our predictions are correct; recall asks how many actual cases we recognise. F1 combines both.
>
> In validation, there were 78 actual fire images. The model predicted fire for 64 images, and 37 predictions were correct. That gives 57.8% precision, 47.4% recall and a fire F1 of 0.5211.
>
> Macro-F1 averages the five class F1 scores equally. Every class matters equally, even though normal scenes are much more common. Our baseline achieved 0.6175 on validation.”

**Remember**

- Precision: 37 correct / 64 fire predictions.
- Recall: 37 recognised / 78 actual fire images.
- F1 combines precision and recall; macro-F1 averages five class F1 scores.
- Point from the fire example to the five bars and their average.

**Possible questions / concepts**

- **How is F1 calculated?** 2 × precision × recall / (precision + recall). It ranges from 0 to 1 and requires both measures to be high for a high score.
- **Why not accuracy alone?** Normal scenes dominate the dataset. Accuracy can hide weak emergency-class performance.
- **Does 0.6175 mean 61.75% correct?** No. That would be accuracy. Macro-F1 averages the five class F1 scores.
- **Why also inspect recall?** The average can hide a weak class. Only 37 of 78 fire images were correctly labelled fire; the other 41 received other labels, including 20 labelled normal.
- **How did we use macro-F1?** We selected the baseline candidate with the highest validation macro-F1: RBF-SVM, C=1. This is not a final test result.

# Slide 5 — Our approach: prepare, learn, compare, review

**Say · 0:30**

> “First we acquire and check the images, then split them. We compare two routes: fixed colour and edge features with an SVM, or features learned by a CNN. Validation chooses settings. Final testing follows selection. A saved model can then classify new images.”

**Remember**

- Preparation first; two independent model routes.
- Validation selects; test evaluates after selection.
- Dashed boxes = local work still planned.

**Possible questions / concepts**

- **What are HSV and HOG?** HSV describes colour proportions; HOG summarises local edge directions.
- **What are SVM and CNN?** SVM learns boundaries between feature vectors; a CNN learns visual filters from image pixels.
- **Does the SVM feed the CNN?** No. They solve the same task using different representations and the same split.

# Slide 6 — How the code runs the pipeline

**Say · 0:30**

> “The command enters main.py, which loads the settings and sets the random seed. Its mapping selects a function in pipeline.py. For baseline, that function reads the prepared split, extracts features, trains candidates and saves the validation winner. Saved files connect the stages; earlier commands are not run automatically.”

**Remember**

- Point to the top call chain; avoid reading all eight cards.
- download → check → split → baseline.
- Configuration → settings; files → stage dependencies.

**Possible questions / concepts**

- **What are config, seed and ap?** Config holds paths, split ratios and model settings. The seed helps repeat random choices. `ap` is the command-line argument parser.
- **What does all do?** check → split → baseline → improved → evaluate → robustness. It excludes download, gallery and the app; it includes later training/testing.
- **What does Gradio do?** It connects a browser image input and button to Python prediction, then shows the label, scores and warning. Prediction is inference, not training.
- **Which model does the app load?** The supplied app loads `models/`; our reproduced baseline is in `models_m1/`. The slides show recorded predictions, not a captured browser session.

# Slide 7 — Where the data comes from

**Say · 0:25**

> “We use AIDER, the Aerial Image Dataset for Emergency Response Applications. It contains published aerial imagery gathered from online images, video and news sources. Folder names provide the scene labels. Our local check found 6433 readable RGB images, from which we prepared the training, validation and test subsets.”

**Remember**

- Published dataset, not footage collected by our team.
- Folder name = label.
- Varied sizes, viewpoints and lighting.

**Possible questions / concepts**

- **Who published it?** Christos Kyrkou; the archive used here is on Zenodo, published in 2020.
- **How are images labelled?** Each class folder assigns one whole-image scene label.
- **What metadata is missing?** Event/flight identifiers are unavailable for our grouping checks, so different views of one event may cross subsets.

# Slide 8 — Meet the five classes — and the imbalance

**Say · 0:30**

> “The five classes are collapsed building, fire, flood, normal scene and traffic incident. About 68 percent of the images are normal. Accuracy alone can therefore hide missed emergencies. Macro-F1 balances precision and recall for each class, then averages the five class scores equally.”

**Remember**

- Point to five photos, then the large normal segment.
- Imbalance explains our metric choice.
- Photos are dataset examples, not prediction results.

**Possible questions / concepts**

- **Precision versus recall?** Precision asks how often a predicted class is correct. Recall asks how many real cases of that class we find.
- **How is macro-F1 calculated?** Compute F1 for each class, then average: (0.5846 + 0.5211 + 0.5541 + 0.8668 + 0.5612) / 5 ≈ **0.6175** for our validation predictions.
- **Why not just accuracy?** Always predicting normal already gives **68.29% validation accuracy**, but macro-F1 is only **0.1623**. The full-dataset normal share is a separate 68.2% figure.

# Slide 9 — Separate learning, model choice and final testing

**Say · 0:30**

> “The 4506 training images teach the model. We use 965 validation images to choose settings and reserve 962 test images for the final comparison. Duplicate groups stay together to reduce leakage. Our local run trained and validated the baseline; it has not evaluated that held-out test.”

**Remember**

- Train learns; validation chooses; test checks afterwards.
- Held out = reserved from fitting and selection.
- No overlap does not prove complete event independence.

**Possible questions / concepts**

- **Is the test a different dataset?** No. It is a reserved part of the same AIDER dataset.
- **How were duplicates handled?** Exact hashes and perceptual hashes form groups kept in one subset. Checks found two exact pairs, 567 near pairs and zero path/hash/group overlap across subsets.
- **Has nobody evaluated these images before?** The supplied project contains older test results. Our new local run reserved the test; distinguish the two histories.

# Slide 10 — Why a baseline first, then a CNN?

**Say · 0:30**

> “The baseline gives us a measured reference and a training pipeline we can trace. HSV and HOG stay fixed; the SVM learns from their measurements. A CNN can instead learn visual patterns from pixels. We will test whether that flexibility improves results using the same split and metrics.”

**Remember**

- Baseline = reference, not an untrained model.
- Fixed measurements versus learned visual features.
- More complexity needs measured benefit.

**Possible questions / concepts**

- **What learns in the baseline?** The scaler learns feature statistics; the classifier learns relationships between features and labels. HSV/HOG rules remain fixed.
- **Why might a CNN help?** Learned filters can capture useful patterns that the chosen descriptors miss; improvement is a hypothesis, not a guarantee.
- **What exists already?** The local SVM is trained. CNN code and a supplied trained checkpoint exist; reproducing CNN training and comparing models are next.

# Slide 11 — Colour: one pixel contributes to three bins

**Say · 0:30**

> “HSV separates colour family, saturation and brightness. Pixel A has HSV values 34, 196 and 255, so it contributes to bins two, six and seven. Every pixel contributes once to each channel histogram. These bins describe colour; they do not classify individual pixels as fire.”

**Remember**

- H = colour family; S = grey to vivid; V = dark to bright.
- Point to pixel A, swatches, then three bin numbers.
- Colour bin is not a disaster class.

**Possible questions / concepts**

- **HSV or HSL?** This code uses HSV; value and HSL lightness are different quantities.
- **Why values up to 255?** Pillow encodes each HSV component as a byte here. Bin numbers start at zero.
- **Why resize first?** The baseline uses a consistent 128 × 128 input, giving fixed descriptor dimensions; resizing can alter scene proportions.

# Slide 12 — Counting pixels produces 32 colour features

**Say · 0:30**

> “Now count all 16,384 pixels. Each bar is a bin count divided by that total. Sixteen hue bins plus eight saturation and eight brightness bins give 32 features. The orange outlines mark pixel A's bins. This describes the colour mixture, but loses the positions of those colours.”

**Remember**

- Bar height = fraction of pixels.
- 16 + 8 + 8 = 32 features.
- Losing position motivates adding HOG.

**Possible questions / concepts**

- **Why does the vector sum to three?** H, S and V are three separately normalised histograms; each sums to one. These are not scene probabilities.
- **Show one calculation?** Hue bin 2 contains 307 pixels: **307 / 16,384 ≈ 0.01874**. Pixel A contributes one of those counts.
- **Can different scenes have similar histograms?** Yes. Similar colours arranged differently can yield similar proportions.

# Slide 13 — Edges: HOG summarises local directions

**Say · 0:30**

> “HOG measures local brightness changes in grayscale. Cells collect edge directions, and overlapping blocks are normalised to reduce contrast sensitivity. The drawing shows those edge patterns. Our settings produce 1764 HOG values. Together with 32 colour features, one image becomes a vector of 1796 numbers.”

**Remember**

- Grayscale → edge directions → cells and blocks.
- Point to the highlighted block and HOG drawing.
- Fixed measurements; no learned CNN filters here.

**Possible questions / concepts**

- **Where does 1764 come from?** 128/16 = 8 cells per axis; 2 × 2 blocks have 7 × 7 positions. **7 × 7 × 4 × 9 = 1764**.
- **Why overlap and normalise?** Overlap retains neighbouring context; block normalisation reduces sensitivity to local contrast.
- **Is the drawing fed to the model?** No. The input is the numerical descriptor; the picture only visualises it.

# Slide 14 — How the baseline is trained and selected

**Say · 0:35**

> “We train five fresh candidate pipelines. Each scaler learns from the training features, then its classifier learns from the scene labels. We predict the validation images and compare macro-F1. The best fitted pipeline is saved. The candidates are three logistic-regression settings and two RBF-SVM settings.”

**Remember**

- Fit on train; predict on validation; compare macro-F1.
- Five separate fits; save the winner.
- Test images do not select the model.

**Possible questions / concepts**

- **What is logistic regression?** A linear classification algorithm despite its name. It provides another baseline candidate.
- **What does C mean?** It controls regularisation in these classifiers; smaller C generally means stronger regularisation. Validation chooses among the configured values.
- **Is the winner retrained on train + validation?** No. This code retains the already fitted winning object. Balanced class weights give rare-class errors more relative weight during fitting.

# Slide 15 — The fitted SVM classifies the whole image

**Say · 0:30**

> “Follow this image through the saved model. Fixed HSV and HOG produce 1796 measurements. The stored scaler transforms them, and the fitted support vector machine produces class scores. The largest score selects fire. The displayed 0.671 is a model score, not an established probability of being correct.”

**Remember**

- Image → features → stored scaler → SVM → class.
- Inference reuses what training learned.
- One whole-image prediction, not pixel votes.

**Possible questions / concepts**

- **What does the scaler do?** It subtracts each training-feature mean and divides by its training scale. No statistics are refitted on this image.
- **What are support vectors and RBF?** Support vectors are selected training feature vectors used in the decision function. The RBF similarity kernel supports nonlinear class boundaries.
- **Did we implement SVM from scratch?** No. The project fits scikit-learn `SVC` through `SoftmaxSVC`. It selects the largest aggregated decision score and applies softmax for display; that is not probability calibration.

# Slide 16 — Choose the baseline using validation macro-F1

**Say · 0:35**

> “The chart compares three logistic-regression classifiers and two RBF-SVMs. All use the same 4506 training and 965 validation images. RBF-SVM with C equal to one wins: macro-F1 0.6175 and accuracy 76.68 percent. These validation results select the baseline; final test evaluation comes later.”

**Remember**

- Point to the winning bar: RBF-SVM, C = 1.
- Same training and validation split for all five candidates.
- Macro-F1 selects; accuracy adds context.

**Possible questions / concepts**

- **Why include logistic regression?** It is a linear classifier despite its name. Its three regularisation settings provide classification baselines alongside the two RBF-SVM candidates.
- **What does C control?** Regularisation: smaller C generally means stronger regularisation. Validation compares the configured settings; a larger value is not automatically better.
- **Why not the SVM with C = 10?** Its validation macro-F1 was 0.5777, below the winning C = 1 result of 0.6175.
- **Where is the evidence?** `results_m1/metrics/baseline_val.json`; the fitted model is `models_m1/model_baseline.joblib`. The saved winner was fitted on train, not refitted on train plus validation.
- **How long did it take?** The recorded baseline pipeline took 34.0 seconds, including features and five candidates. The complete process took 39.6 seconds; these describe this local run.

# Slide 17 — Read the validation errors

**Say · 0:35**

> “Rows are true classes and columns are predictions. This fire image was classified as normal. Only 37 of 78 fires were correctly classified as fire: 47.4 percent fire recall. Twenty were called normal. This shows why accuracy alone is insufficient and why we need error analysis and further comparison.”

**Remember**

- Read the fire row; point to 37 and 20.
- Correct fire label versus any emergency label are different targets.
- Errors motivate the next experiment.

**Possible questions / concepts**

- **Recall, precision and F1 for fire?** Recall = **37/78 = 47.4%**; precision = **37/64 = 57.8%**; F1 = **2 × 37 / (78 + 64) = 0.5211**.
- **Were all missed fire labels called normal?** No. Of 41 misclassified fires, twenty became normal and 21 became other emergency classes. Do not call all 41 missed alarms.
- **Does this make the model useless?** It is a working reference that exposes limitations. It has not demonstrated readiness for autonomous incident alerts.

# Slide 18 — Next model: CNN features and transfer learning

**Say · 0:40**

> “A CNN learns visual features from pixels. MobileNet starts with ImageNet weights; we replace its output with five classes and fine-tune all layers. Validation selects the best epoch. The code and trained checkpoint exist. Next we will reproduce training and measure whether this improves on the baseline.”

**Remember**

- ImageNet starting weights → five-class head → fine-tuning.
- Learned filters replace the fixed-descriptor route.
- Existing implementation; new local training/comparison still planned.

**Possible questions / concepts**

- **What are ImageNet weights?** Learned numerical parameters from a large labelled image dataset, not stored training pictures. They provide a starting point for transfer learning.
- **What is a CNN / MobileNetV3-Small?** A convolutional neural network learns visual filters. MobileNetV3-Small is the compact architecture selected here.
- **What updates during training?** All layers. Each batch produces predictions and loss; backpropagation computes gradients, and AdamW updates parameters. An epoch is one pass through the training data.

# Slide 19 — Inside the CNN: actual feature maps

**Say · 0:30**

> “These are real intermediate responses from the supplied CNN for the validation fire image. Early maps retain more spatial detail; later maps combine responses on a coarser grid. Pooling and the head produce five scores. This illustrates learned features, but it does not establish better classification performance.”

**Remember**

- RGB → early maps → late maps → scores.
- Four channels shown from each stage.
- Existing checkpoint, one recorded inference.

**Possible questions / concepts**

- **What are the dimensions?** Input: 3 × 224 × 224. Early: 16 channels of 112 × 112. Late: 576 channels of 7 × 7; only channels 0–3 are pictured.
- **Are dark squares detected fire?** No. They are activation values, separately colour-scaled per tile. They are not masks, attention maps or comparable probabilities across tiles.
- **What does pooling do?** It averages spatial positions within each final channel; the head maps the resulting representation to five scores. This picture involved no weight update or test evaluation.

# Slide 20 — M1 achieved: prepared data and a working baseline

**Say · 0:25**

> “For M1, we prepared 6433 images, created the split and trained five candidates. The selected SVM is a working baseline with measured validation results and inspected errors, including 47.4 percent fire recall. This gives us a concrete first model and a clear next experiment.”

**Remember**

- Prepared data: 6433 images → 4506 train / 965 validation / 962 test.
- Five trained candidates → selected RBF-SVM, C = 1.
- Measured results and errors: 37 of 78 fires correctly classified.

**Possible questions / concepts**

- **What demonstrates the first model works?** The saved fitted pipeline makes scene predictions; its recorded validation macro-F1 is 0.6175 and accuracy is 76.68%.
- **What does 47.4% fire recall mean?** Of 78 true fire images in validation, 37 received the correct fire label. The confusion matrix shows where the other predictions went.
- **What remains after M1?** Reproduce the CNN's training, compare models and complete final held-out test evaluation. The CNN code and supplied checkpoint exist, but these next local experiments are not part of the completed baseline result.

# Slide 21 — Semester plan and possible future extension

**Say · 0:25**

> “Next we will reproduce CNN training, compare models and complete evaluation. For future integration, onboard processing could reduce image transmission when continuous streaming is unnecessary. Ground processing could analyse an existing live feed without adding onboard inference hardware. Either route needs a tested camera-to-alert pipeline.”

**Remember**

- Next experiment: reproduce CNN training and compare with the baseline.
- Two future locations: onboard computer or ground computer receiving video.
- Compare connectivity needs with added payload, power and cooling.

**Possible questions / concepts**

- **What changes between the two options?** Onboard inference uses local camera frames; ground inference uses frames received over a link. The classifier's image-to-label task is the same.
- **Does onboard inference always save bandwidth?** No. It could send selected alerts and previews when a continuous stream is unnecessary. If the operator still needs the full live video, that stream's bandwidth remains.
- **What does ground processing gain and require?** It can reuse an accessible live feed without adding inference hardware to the drone, but depends on video connectivity, frame quality and transmission delay.
- **What must be tested onboard?** Payload, power supply, cooling, sustained inference speed and image quality. Our model has no demonstrated Raspberry Pi performance yet.
- **Is hardware required now?** The guide lists hardware as an extension/bonus. The semester work remains classifier comparison, final evaluation and a working demonstration.
- **How will the models be compared?** Use the same split, validation metric and class-level error analysis to select settings, then evaluate the selected models on the same reserved test subset.

# Optional rehearsal route — 10 minutes 45 seconds

Read the **quoted Say text** as the spoken core. Use *Remember* to point at the slide; keep *Possible questions / concepts* for preparation and answers. Do not read those answers during the timed talk. Budgets include pointing and transitions; they are targets, not a measured rehearsal.

| Slide | Budget | Finish at |
|---|---:|---:|
| 1. Bigger application context | 0:30 | 0:30 |
| 2. Our recognition contribution | 0:25 | 0:55 |
| 3. PEAS | 0:25 | 1:20 |
| 4. Worked macro-F1 example | 0:45 | 2:05 |
| 5. Approach overview | 0:30 | 2:35 |
| 6. Code pipeline | 0:30 | 3:05 |
| 7. Data origin | 0:25 | 3:30 |
| 8. Classes and macro-F1 | 0:30 | 4:00 |
| 9. Subset roles | 0:30 | 4:30 |
| 10. Why baseline, then CNN | 0:30 | 5:00 |
| 11. HSV pixel example | 0:30 | 5:30 |
| 12. HSV histograms | 0:30 | 6:00 |
| 13. HOG example | 0:30 | 6:30 |
| 14. Baseline training | 0:35 | 7:05 |
| 15. Fitted SVM prediction | 0:30 | 7:35 |
| 16. Validation comparison chart | 0:35 | 8:10 |
| 17. Validation errors | 0:35 | 8:45 |
| 18. CNN training plan | 0:40 | 9:25 |
| 19. Actual CNN feature maps | 0:30 | 9:55 |
| 20. M1 achievements | 0:25 | 10:20 |
| 21. Plan | 0:25 | 10:45 |

The new worked example adds 45 seconds to the previous route. For a strict ten-minute slot, recover that time during rehearsal by shortening repeated definitions and figure descriptions.

**If running late:** use one sentence each on slides 12 and 19, point to the figures, then move on. Preserve the validation result, missed-fire example, M1 achievements and closing plan.

# Assessment and reference material

[Overall assessment of the slides and presenter preparation](M1_PRESENTATION_REVIEW_EN.pdf) checks M1 coverage, pacing and what still needs rehearsal. It does not grade delivery that has not been observed.

Course reference: `Proiect-1.pdf`, pp. 9 and 13 (M1 timing and criteria), p. 14 (AI attribution). Further explanations: [learning guide](AIDER_LEARNING_GUIDE_EN.pdf), [glossary](GLOSSARY_EN.pdf), [execution status](EXECUTION_STATUS_EN.pdf), [local run walkthrough](LOCAL_RUN_WALKTHROUGH_EN.pdf).

Primary references: [AIDER publisher](https://zenodo.org/records/3888300), [Pillow modes](https://pillow.readthedocs.io/en/stable/handbook/concepts.html#modes), [HOG](https://scikit-image.org/docs/stable/auto_examples/features_detection/plot_hog.html), [SVC](https://scikit-learn.org/stable/modules/generated/sklearn.svm.SVC.html), [transfer learning](https://docs.pytorch.org/tutorials/beginner/transfer_learning_tutorial.html), [Raspberry Pi inference example](https://docs.pytorch.org/tutorials/intermediate/realtime_rpi.html), [PX4 companion computers](https://docs.px4.io/main/en/companion_computer/), [PX4 video streaming](https://docs.px4.io/main/en/companion_computer/video_streaming), [QGroundControl video and recording](https://docs.qgroundcontrol.com/master/en/qgc-user-guide/settings_view/video.html).

The two future processing options and their tradeoffs are proposed designs, informed by those architecture/video references; they are not measured deployments of our classifier.

Code/evidence: `main.py`, `functions/pipeline.py`, `features.py`, `baseline.py`, `cnn.py`, `app/app.py`; `results_m1/metrics/baseline_val.json`; `visual_assets/pixel_evidence.json` and `cnn_activation_evidence.json`. Earlier study documents retain the detailed calculations and full function flows.
