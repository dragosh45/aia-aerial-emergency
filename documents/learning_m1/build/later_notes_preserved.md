# Slide 8 — Separate learning, model choice and final testing

“The 4506 training images teach parameters. The 965 validation images help choose the classifier and settings. The 962 held-out test images are set aside for the final comparison, after those choices. They are a portion of AIDER, not a different dataset. Duplicate clusters stay together to reduce leakage between these subsets. Our local baseline run trained and validated, but did not evaluate the held-out test.”

Point to each subset and its role. SHA-256 found two exact duplicate pairs; pHash found 567 near-duplicate pairs. Zero overlap was verified by path, exact hash and cluster. Different views of the same event can still cross subsets. Validation influences model selection, even though it does not fit scaler means or classifier parameters. The supplied older reference already contains test metrics; distinguish that history from the local run.

# Slide 9 — Two models: what each learns

“The baseline uses fixed measurements: HSV colour proportions and HOG edge directions. It learns scaling statistics and a classifier's class boundaries. The CNN learns visual filter responses and a classification head from pixels. Both produce the same five scene categories. We reproduced baseline training locally. For the CNN we currently have the supplied trained checkpoint, which we loaded for an illustration.”

A support vector machine is a scikit-learn classifier, not a neural network. RBF is a similarity kernel allowing nonlinear boundaries. MobileNetV3-Small is a compact CNN architecture, not a dataset. Explain the simpler baseline first; the next slides show where its measurements come from.

# Slide 10 — Colour: one pixel contributes to three bins

“The code uses HSV. Hue describes colour family, saturation runs from grey to vivid, and value runs from dark to bright. Here pixel A becomes HSV bytes 34, 196 and 255. Those values enter hue bin two, saturation bin six and value bin seven. Each pixel adds a count to all three channel histograms. Counting all pixels and normalising gives 32 colour proportions. These are measurements; they do not label individual pixels as fire.”

Point to the three swatch rows, pixel A and its bin ranges. Bins are numbered from zero. The implementation uses Pillow HSV byte encoding 0–255, not HSL lightness or a hue angle printed in degrees. For questions: hue bin 2 contains 307 of 16384 pixels, so its feature is approximately 0.01874. Each channel histogram sums to one; concatenating them sums to three. Histograms lose pixel positions.

# Slide 11 — Edges: HOG summarises local directions

“HOG measures local brightness changes in grayscale. Each small cell accumulates edge directions into nine bins. Neighbouring cells form normalised, overlapping blocks, which reduce sensitivity to contrast. The grid shows the cells and one highlighted block; the middle drawing shows the actual edge summary. Our settings give 1764 HOG values, plus 32 HSV values: 1796 measurements per image.”

Point to grayscale → grid/block → edge drawing. The HOG drawing is rescaled for visibility and is not the array fed to the classifier, a fire mask or a CNN activation. Optional derivation: 128/16 = 8 cells across; 2-cell blocks have 7 positions per axis; 7×7×4×9 = 1764.

# Slide 12 — How the baseline is trained and selected

“We fit five fresh pipelines on the training feature vectors. Each scaler learns train-column means and standard deviations. The classifier learns how those scaled measurements relate to the scene labels. Candidates include logistic regression and RBF-SVM with different regularisation settings. Each predicts validation images; macro-F1 compares the predictions with the true labels. We save the best fitted pipeline.”

This is actual training: `select_and_train` → `make_classifier(...).fit(Xtr,ytr)`. Logistic regression is a linear classification algorithm despite its name. C changes regularisation; we compare settings rather than assuming a larger value is better. The code keeps the fitted winner; it does not refit it on train plus validation. Balanced class weights increase the relative penalty of errors on rare classes.

# Slide 13 — How the CNN learns: transfer learning

“MobileNet starts with visual weights learned on ImageNet, a large image dataset. We replace its final thousand-category layer with a five-class layer for AIDER. The code then fine-tunes all layers using labelled training batches: predict, compute loss, calculate gradients and update weights. Validation selects the best epoch. This recipe exists in the supplied implementation; we have not repeated this AIDER CNN training locally.”

Do not imply the existing CNN is untrained: the supplied checkpoint already contains AIDER-fitted weights. Our one-image feature-map illustration reused that checkpoint with evaluation mode and no gradients. The new layer starts randomly during a training run; earlier layers start pretrained. All layers are updated here, not just the new head. Optional real activation images are in the visual companion; they are intermediate responses, not attention or class masks.

# Slide 14 — From image measurements to a scene label

“Here is one actual validation prediction from the locally fitted baseline. Fixed HSV and HOG turn the image into 1796 numbers. The stored scaler transforms them using training statistics, then the fitted SVM produces five decision scores. The largest displayed score belongs to fire, at 0.671. That is a model score; calibration as a probability has not been established.”

Inference does not call `fit`. Code: `Predictor.predict` → `predict_proba` → `extract_features` → sklearn pipeline → `StandardScaler.transform` → `SoftmaxSVC.predict_proba`. Gradio's button callback calls `pred.predict(img)` and returns the score dictionary to `gr.Label` and text to `gr.Markdown`. Selecting a pixel in the teaching explorer explains the fixed image; it does not change its prediction.

# Slide 15 — Choose the baseline using validation macro-F1

“Each row is a separately trained candidate evaluated on the same validation subset. RBF-SVM with C equal to one wins with macro-F1 0.6175 and accuracy 76.68 percent. Macro-F1 gives every class equal importance instead of letting normal scenes dominate. These are validation results used for selection, not the final held-out test estimate.”

Evidence: `results_m1/metrics/baseline_val.json` and `models_m1/model_baseline.joblib`. Internal baseline pipeline time was 34.0 seconds, including feature extraction, five candidates and outputs; complete process time was 39.6 seconds including imports/profiling. Selected scores match the supplied reference; two logistic candidate scores differ slightly. Explain the winning candidate, not every decimal.

# Slide 16 — Read the validation errors

“Rows show true classes; columns show predictions. The photo is a validation fire that the baseline called normal. Only 37 of 78 fires were found, so fire recall is 47.4 percent. Twenty were called normal. This makes the limitation concrete: overall accuracy can look acceptable while emergencies are missed. The result should support human review and motivates richer learned features.”

If asked: 64 images were predicted fire, so precision = 37/64 = 57.8%; recall = 37/78 = 47.4%; fire F1 = 2×37/(64+78) = 52.1%. Macro-F1 averages five class F1 scores. Always-normal gives 68.29% validation accuracy but only 0.1623 macro-F1.

# Slide 17 — A realistic plan and clear limits

“Next, the team reviews and reproduces the recorded baseline, compares CNN variants on validation, and prepares the final test comparison and demonstration. Drone integration and remote alerts remain further work. We will report limitations and accurately disclose the supplied implementation, this AI-assisted preparation and each member's verified contributions.”

The full provenance paragraph is visible on the slide; it need not be read verbatim. The source guide's M1 asks for a described problem, prepared data, a first model and a realistic plan. The Python implementation's acceptance should be checked with the instructor if not already agreed.

