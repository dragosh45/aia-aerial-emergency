---
title: "What was trained, loaded and evaluated?"
subtitle: "AIDER local execution — baseline, CNN and held-out test explained"
lang: en
---

# Yes: a model was trained locally

We trained the **baseline** on real AIDER images. We also used an **already trained CNN** for an illustration. These are two different model routes, not two names for the same model.

| Model / activity | What happened in this local session? | What was learned or reused? |
|---|---|---|
| Baseline scaler + classifier | Five fresh pipelines were fitted on 4,506 training images. | New train-column means/stds and new classifier parameters. HSV/HOG calculations stayed fixed. |
| Baseline selection | Each candidate predicted 965 validation images; macro-F1 selected RBF-SVM C=1. | We kept the fitted winner. The validation images selected it but did not fit its parameters. |
| Baseline later predictions | We loaded our saved local winner for worked validation examples. | Its learned parameters were reused without updates. |
| Supplied CNN | We loaded an existing MobileNetV3-Small checkpoint and ran one validation image through it for feature-map illustrations. | Existing AIDER-fitted neural weights were reused. We did not repeat AIDER CNN training. |
| Synthetic CNN smoke test | A tiny one-epoch test trained on artificial images. | This checks the code path; it is not an AIDER CNN experiment. |
| Local final AIDER test evaluation | Not run. | No new local test scores were generated. |

**So the answer is both:** we trained a baseline, and we loaded an already trained CNN. The presentation's new numerical results belong to baseline training and validation.

# What was already trained in the supplied CNN?

There are three distinct stages:

1. **ImageNet pretraining:** an earlier model learned generic visual weights on a different large image dataset.
2. **AIDER fine-tuning:** the supplied project replaced the final 1000-category layer with five outputs and trained all layers on AIDER. Its saved checkpoint arrived with the project. We have not reproduced that training locally.
3. **Our inference illustration:** load that checkpoint, preprocess one AIDER validation image and run a forward pass. This produces predictions and intermediate feature maps without changing weights.

Loading a checkpoint does not mean it is being trained again. Training updates parameters using labels and loss; inference applies stored parameters to an image.

# What is the AIDER held-out test?

AIDER is the **Aerial Image Dataset for Emergency Response Applications**, published by Christos Kyrkou through Zenodo. Its five scene labels cover collapsed buildings, fire, flooding, normal scenes and traffic incidents. The original collection used online aerial imagery from image sources, video and news material. [AIDER publisher](https://zenodo.org/records/3888300).

Our code divided the downloaded AIDER images into three groups. **The held-out test is part of AIDER, not another dataset.**

![Training learns parameters, validation chooses the model, and test is set aside for the final comparison.](story_assets/05_split_roles.svg)

A helpful analogy: training is studying examples; validation is practice that helps choose your approach; the held-out test is the final exam after those choices. A score used to keep changing the model becomes part of development instead of an untouched final assessment.

The 962 test images were assigned their role by our saved `split.csv`; they do not come from a separate official AIDER test download. Duplicate clusters were grouped before assigning subsets. That limits copy leakage, but does not guarantee all photographs of the same event stay together because event IDs are unavailable.

# Earlier reference results and this local run

The supplied project already contains older test metrics in `results/`. Those came with the project. Our current local outputs are in `results_m1/`; its fitted baseline is in `models_m1/`. We did not execute a new final AIDER test evaluation in that local run. “Held out locally” must not be read as “nobody has ever evaluated these images.”

The baseline results shown in the presentation are **validation** accuracy 76.68% and macro-F1 0.6175. The CNN feature-map picture is an **inference illustration** from the supplied checkpoint, not a new training run or performance estimate.

# Where to verify this

- `results_m1/run_commands.json`: the actual download, tests, check, split and baseline invocations.
- `results_m1/metrics/baseline_val.json`: candidate scores and selected model.
- `models_m1/model_baseline.joblib`: newly fitted local pipeline.
- `results_m1/splits/split_table.csv`: 4,506 train / 965 validation / 962 test.
- `visual_assets/cnn_activation_evidence.json`: supplied checkpoint hash, image and layer shapes from the one CNN forward pass.
- `models/` and `results/`: preserved supplied models and reference results.

See [the full local run walkthrough](LOCAL_RUN_WALKTHROUGH_EN.pdf) for commands and code/data flow. The assistant executed the recorded run during preparation; students should accurately describe their own subsequent review, reruns and contributions.
