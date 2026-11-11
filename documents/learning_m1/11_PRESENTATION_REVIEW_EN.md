---
title: "M1 presentation — overall assessment"
subtitle: "20-slide deck and revised presenter notes • 8 November 2026"
lang: en
---

# Overall judgement

**The deck covers the four M1 requirements. The main remaining task is a timed rehearsal.** Its strongest evidence connects real images, the fitted baseline, validation scores and a concrete error. Keep the future drone application separate from the implemented module.

This reviews documents and recorded evidence, not an awarded grade or the presenters' unobserved confidence, pronunciation or question handling.

# Fit to the M1 rubric

`Proiect-1.pdf` p. 9 specifies ten minutes for problem, data, first model and plan. M1 is worth 15 points total on p. 13; the four items below have no separate point allocations.

| Requirement | Where the deck demonstrates it | Assessment |
|---|---|---|
| Problem well described | Slides 1–3: wider application, current classification scope, PEAS. | Covered. Keep the opening brief; drone/Pi deployment remains prospective. |
| Data prepared | Slides 6–8: source, five classes, imbalance, checks and grouped split. | Covered with concrete counts and a stated event-independence limitation. |
| First model working | Slides 13–16: candidate fitting, saved-model prediction, validation selection and errors. | Covered by recorded local baseline evidence. This does not claim a newly evaluated final test or a live Gradio capture. |
| Realistic plan | Slides 17–18 and 20: CNN reproduction/comparison, final evaluation and demonstration; slide 19 closes the M1 result. | Covered. Optional hardware integration is separated from semester commitments. |

# Slides: strengths and remaining risks

- **Clear progression:** application → scope → data → baseline → results → next model → M1 achievements → plan. Both correct and incorrect predictions are shown.
- **Useful illustrations:** measured histograms, HOG, the SVM path and actual CNN responses explain distinct stages.
- **Consistent typography:** Arial throughout; exports checked for clipping and footer collisions.
- **Pacing risk:** explain one main point per slide and reserve preparation answers for questions. Twenty slides leave no time to read every box.
- **Point selectively:** slide 5's main call chain, slide 15's comparison chart and winner, slide 16's fire row, and slide 19's achievements.

# Presenter notes: what changed

Every slide now has *Say* (quoted script), *Remember* (three dash bullets), and *Possible questions / concepts* (brief answers). Spoken text: **915 words** across 20 slides. The result slide now explains the logistic-regression and SVM comparison; a separate achievements slide closes M1 before the plan. Detailed study explanations remain in the learning guide.

At 110–120 words per minute, the quotes take roughly **7 minutes 38 seconds to 8 minutes 19 seconds**, leaving roughly two minutes for pointing and transitions. This is an estimate, not a measured rehearsal. Q&A answers are preparation, not additional scripted speech.

# Technical answers to keep precise

| Topic | Accurate answer to defend |
|---|---|
| Was regression used? | Three logistic-regression classifiers and two RBF-SVM candidates were fitted. The target was a scene class; no continuous-value regression task was performed. RBF-SVM with C = 1 won on validation macro-F1. |
| What ran? | The local run prepared data and fitted five baseline candidates. It selected the RBF-SVM. The CNN illustration reused a supplied trained checkpoint. |
| What does fire recall measure? | 37 of 78 fires were correctly labelled fire. Of the 41 errors, 20 became normal and 21 became other emergency classes. This is class recall, not a measured alarm-detection rate. The PEAS slide now uses that distinction. |
| What does the score mean? | The SVM's 0.671 is a normalised display score. Probability calibration has not been established. |
| What proves CNN improvement? | A comparison on the chosen validation subset and later the reserved test. One feature-map picture does not prove improvement. |
| What is held out? | The 962-image test subset was reserved by this local run; earlier supplied experiments already contain test results. |
| What would a live demo use? | The existing app loads supplied files in `models/`; the reproduced baseline is in `models_m1/`. Do not describe a browser result as the reproduced model without checking that model selection. |

# Readiness for delivery

**Material readiness is good; presenter readiness remains to be demonstrated.** Each team member should be able to explain the following without reading a paragraph:

- Trace one image through HSV/HOG, the stored scaler and SVM, identifying what training learned.
- Distinguish train, validation and test, and explain why the winner was selected with macro-F1.
- Read the fire row of the confusion matrix and explain the error without confusing class mistakes with missed alarms.
- Separate the working baseline, the supplied CNN demonstration, the next experiment and optional drone integration.
- State their own contribution accurately. The recorded run was assistant-executed; understanding or presenting supplied work does not make it independently implemented work.

Rehearse the quotes with pointing and time the whole run. If late, shorten the histogram and feature-map commentary; preserve the result, error, M1 achievements and plan. Then practise questions in a different order.

If both presenters speak, agree a handover, for example after slide 8. Choose roles according to actual contributions and preference.

# Course alignment still to confirm if not already agreed

The guide names MATLAB/Classification Learner; this project uses Python. Instructor approval of that alternative is not established by these documents; confirm the agreement if needed. Hardware is an extension/bonus, not the current M1 result.

Read alongside [the presentation](M1_PRESENTATION_EN.pdf), [concise speaker notes](M1_SPEAKER_NOTES_EN.pdf), [execution status](EXECUTION_STATUS_EN.pdf), and [the complete learning guide](AIDER_LEARNING_GUIDE_EN.pdf). This review and the revised teaching materials are AI-assisted.
