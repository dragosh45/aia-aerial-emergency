# PEAS — speaker text and slide example

## Speaker explanation

“PEAS helps us describe the task: how we measure performance, the environment, the action and the input. Our environment is varied aerial scenes. The input is an RGB image, and the action is displaying a prediction for human review.

For performance, we use macro-F1 and per-class recall. Precision asks: when we predict a class, how often are we right? Recall asks: of all the real examples of that class, how many do we recognise? F1 combines these two measures into one score. It is high only when both are high.

For example, our validation set contained 78 fire images. The model predicted fire for 64 images, and 37 of those predictions were correct. That gives 57.8% precision, 47.4% recall and a fire F1 of 0.5211.

We calculate F1 separately for each of the five classes and average the five scores. That is macro-F1. Every class contributes equally, so the many normal images cannot dominate the average. Our selected baseline achieved 0.6175 on validation. This measures classification performance; it does not mean 61.75% of images were correct.”

## Short version to say

“Performance is how we measure success. Precision checks whether our predictions are correct; recall checks how many actual cases we recognise. F1 combines both. Macro-F1 averages the F1 scores of all five classes equally, so rare emergency classes matter as much as the common normal class. Our baseline achieved 0.6175 on validation.”

## Text for the PEAS slide

- **P — Performance:** macro-F1 across five classes; recall for each class.
- **E — Environment:** varied aerial scenes, viewpoints and lighting.
- **A — Action:** display a scene prediction for human review.
- **S — Input:** an RGB aerial image.

**Macro-F1:** combine precision and recall for each class, then average all five class scores equally.

## Worked example image

![](peas_assets/macro_f1_example.png)

[Open the standalone example slide](PEAS_PERFORMANCE_EXAMPLE_EN.pdf)

## Remember

- Precision: how many predicted fire images really are fire?
- Recall: how many actual fire images did we recognise?
- F1: balances precision and recall; range 0–1.
- Macro-F1: five class F1 scores, each with 20% weight.
- Validation score, not a final test result or a measure of deployment readiness.

## Possible questions

**Why not just accuracy?** Normal scenes dominate the dataset. A model can get many images right while performing poorly on emergency classes.

**Is macro-F1 the percentage of correct predictions?** No. Accuracy measures that percentage. Macro-F1 averages class F1 scores.

**Why also show recall?** The average can hide a weak class. Fire recall here is only 37/78: 41 fire images received another class label. This does not mean all 41 were labelled normal.

**Did we use it to choose the model?** Yes. Among five baseline candidates, RBF-SVM with C=1 had the highest validation macro-F1.

Source: `../../results_m1/metrics/baseline_val.json`. Class F1 values: collapsed building 0.5846; fire 0.5211; flooded area 0.5541; normal 0.8668; traffic incident 0.5612. Displayed values are rounded; the mean is computed from unrounded values.
