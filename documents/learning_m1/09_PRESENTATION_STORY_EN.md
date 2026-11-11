# 15. Presentation story: problem, approach, data and models {#presentation-story}

The revised English deck has 17 visual slides with an optional ten-minute rehearsal route. Slides 1–3 explain the problem and PEAS, slide 4 the approach, slide 5 the code pipeline, slides 6–8 data, slides 9–14 models, slides 15–16 results, and slide 17 the plan. The following original SVG/PNG diagrams also appear in the diagram atlas. [Presentation](M1_PRESENTATION_EN.pdf) · [speaker notes](M1_SPEAKER_NOTES_EN.pdf) · [execution status](EXECUTION_STATUS_EN.pdf).

## Intended application: drone scene to human review {#story01}

![A camera supplies an image; the classifier chooses one of five scenes; an operator reviews the prediction.](story_assets/01_drone_to_review.svg)

This illustrates the intended application. Live drone transfer and delivery to a remote operator server are future integration. The diagram does not specify whether inference would run onboard or on a server.

## Scene prediction and the human operator {#story11}

![An aerial image reaches a scene classifier, which supplies a category and scores for an operator to review.](story_assets/11_scene_review.svg)

This is the audience-facing problem diagram. Implementation tools and manual image selection belong to the process explanation. In the current demo the operator selects a saved file; automatic drone image transfer is not implemented.

## How main.py dispatches a stage {#story10}

![The main function reads settings and dispatches a named command to pipeline.py; command cards summarise all eight responsibilities.](story_assets/10_code_pipeline.svg)

For example, `main.py baseline` loads configuration, sets the seed, and calls `STEPS["baseline"](cfg)`, mapped to `pipeline.step_baseline(cfg)`. That stage reads a saved split, extracts features, fits/validates candidates and writes the model/metrics. It does not prepare its own missing manifest or split. The Gradio app is a separate entry point. The full eight stage-internal diagrams remain in chapter 11.

## Implemented local prototype {#story02}

![Image upload reaches a local Python classifier; Gradio presents the returned label and scores in a browser.](story_assets/02_local_prototype.svg)

The server is a process on the laptop. Gradio connects inputs, a Python callback and UI components. The picture illustrates the connection; it is not a captured live UI session. The score example comes from the local baseline's validation prediction. The existing app's default model paths point to the supplied `models/` directory.

## Overview: shared preparation, alternative models {#story03}

![Acquire, check and split; then two alternative model routes, validation selection, final test and saved-model inference.](story_assets/03_approach_pipeline.svg)

The SVM does not feed the CNN. Both use the shared data split. Dashed CNN-training and final-test boxes mark local work still planned. Inference reuses a saved model; it does not repeat training each time an image is uploaded.

## Data provenance {#story04}

![The published AIDER archive supplies five labelled folders; our integrity checks create metadata for the split.](story_assets/04_data_origin.svg)

The [AIDER publisher](https://zenodo.org/records/3888300) describes an online collection of aerial images, video and news material. Labels come from its class folders. We use the published collection rather than claiming a new drone-flight dataset. Local count: 6433 readable RGB images.

## Data subset roles and held-out test {#story05}

![Train learns, validation selects, and the 962-image test subset is set aside for final comparison.](story_assets/05_split_roles.svg)

Held-out is a **role assigned to part of the same dataset**. The current local run trained and validated its baseline; it did not evaluate that final test subset. The supplied reference already contains older test metrics. Duplicate grouping limits copy leakage, not unknown event overlap.

## Model responsibilities and execution status {#story06}

![The baseline learns scaling and class boundaries; the CNN learns visual filters and a classification head.](story_assets/06_two_models.svg)

We fitted the local baseline from scratch after fixed HSV/HOG extraction. The supplied CNN checkpoint was already fitted; loading it for one image applies its stored weights. Both routes classify whole images into the same five classes.

## Baseline training and selection {#story07}

![Five fresh scaler/classifier pipelines learn on training features, predict validation and compete by macro-F1.](story_assets/07_baseline_training.svg)

A “candidate” is a classifier choice plus its C setting. Logistic regression contributes three settings and RBF-SVM two. The best validation score keeps that already-fitted pipeline; the loop does not refit it on train plus validation.

## CNN training recipe {#story08}

![ImageNet starting weights, a new five-class output and full fine-tuning on AIDER form the implemented training recipe.](story_assets/08_cnn_training.svg)

This explains what `train_model()` does, not a claim that its AIDER training was repeated locally. Our additional CNN illustration was one validation-image forward pass of the supplied checkpoint with no weight updates.

## Class proportions {#story09}

![The full dataset is dominated by the normal class; counts are from the local integrity check.](story_assets/09_class_balance.svg)

Normal scenes account for 4390/6433, about 68.2%. Macro-F1 gives equal weight to each class's F1 instead of letting its image count determine that weight. The colour bar represents dataset labels, not model probabilities.
