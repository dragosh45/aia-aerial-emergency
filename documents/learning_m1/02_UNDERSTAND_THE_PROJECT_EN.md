---
title: "AIDER — understand the code, data and models"
subtitle: "English learning guide • complete main flow • linked glossary and diagrams"
lang: en
---

# 1. Start here: reading order is not execution order {#start}

This project receives one aerial RGB image and predicts one of five scene classes: collapsed building, fire, flooded area, normal, or traffic incident. It classifies the whole image. It does not detect object locations or segment pixels.

**Start reading at `main.py`, then follow the pipeline. Do not start a fresh run with `baseline`.** The previous guide suggested the baseline as a manageable **reading example**, because it is easier to understand than CNN training. That did not mean it was the first processing step.

For a fresh run, original images must exist before `check`; `check` creates the manifest needed by `split`; `split` creates the assignments needed by `baseline`. The supplied archive already contains these outputs from its reference run. That is evidence of an earlier run, not a command by `baseline` to execute them automatically. You also need the original images at a valid local path: CSVs and model files alone cannot retrain the baseline.

**For M1:** understand the problem, data preparation, first model and realistic plan. Read chapters 1–8 first. CNN training and later stages are provided to explain the whole project; they do not all belong in the ten-minute presentation.

**How to use this PDF:** click blue terms such as [SVM](07_GLOSSARY_EN.md#g-svm), [ImageNet](07_GLOSSARY_EN.md#g-imagenet), [weights](07_GLOSSARY_EN.md#g-weights), [macro-F1](07_GLOSSARY_EN.md#g-macro-f1) or [fitted scaler](07_GLOSSARY_EN.md#g-scaler) to jump to the glossary at the end. The [diagram catalogue](#diagram-catalogue) links every diagram to the concept it explains. The editable English Markdown sources and Mermaid diagrams are supplied alongside the PDFs. The [visual companion](VISUAL_EXPLAINER_EN.pdf) expands the algorithm illustrations; open [the offline pixel explorer](PIXEL_TO_PREDICTION_EXPLORER.html) alongside this guide to inspect five actual validation images. The main presentation remains a timed ten-minute route.

**Evidence status, updated 8 November 2026:** the original guide explains the supplied reference implementation. We have now also executed the local preparation and baseline stages, with 13 passing tests and new evidence in results_m1/ and models_m1/. The selected validation SVM scores match the reference. See the separate [illustrated local run walkthrough](LOCAL_RUN_WALKTHROUGH_EN.pdf) for actual commands, timings, sample rows, fitted-model values and observed calls. **The baseline was trained locally; the supplied trained CNN was loaded for one inference illustration.** We have not repeated the CNN training or evaluated the 962-image final test subset in this local run. [Execution status explained](EXECUTION_STATUS_EN.pdf). The assistant executed the local commands; team verification/contributions must be stated accurately.

## What does “held-out AIDER test” mean?

It is a portion of the same downloaded AIDER dataset, not a different dataset: **4506 train** images fit model parameters; **965 validation** images choose candidates/settings; **962 test** images are reserved for evaluating chosen models. Our local run trained five fresh baseline pipelines and selected an SVM on validation. For the CNN, we reused a checkpoint already supplied with the project. That checkpoint was not created by our one-image illustration. The supplied reference already contains older test metrics; these are separate from our newly recorded baseline validation results.

The revised presentation follows **problem → approach → data → models → results → plan**. Its [story diagrams](#presentation-story) appear in chapter 15 and the full atlas. The drone/operator-server path is the intended application; the implemented prototype uses local image upload and Gradio output.

# 2. The whole of main.py {#main-flow}

![Complete main.py control flow: inputs, configuration, seed, run modes and dispatch.](assets/11_main_run_modes.svg){#d11}

## 2.1 Entry point, parser and parsed values

When executed as a script, Python reaches `if __name__ == "__main__": main()`. When imported, it defines the functions and `STEPS` mapping without calling `main()` from that block. Imports themselves still execute module-level statements.

`ap` abbreviates [argument parser](07_GLOSSARY_EN.md#g-argparse). It defines permitted terminal inputs; `args` holds their supplied values:

```python
ap = argparse.ArgumentParser(description="AIDER emergency classification pipeline")
ap.add_argument("step", choices=list(STEPS) + ["all"])
ap.add_argument("--config", default=None)
ap.add_argument("--data-root", default=None)
ap.add_argument("--force", action="store_true")
args = ap.parse_args(argv)
```

The fragment simplifies help text but preserves the accepted arguments. `argv=None` means read the real terminal arguments. A caller/test can instead pass a list of argument strings to `main(argv)`.

| Terminal input | Value placed in `args` | Purpose |
|---|---|---|
| `baseline` | `args.step == "baseline"` | Select one stage. |
| `--config configs/config_study.yaml` | `args.config` is that filename | Choose a settings file. |
| `--data-root /path/to/AIDER` | `args.data_root` is that path | Override the image root loaded from YAML. |
| `--force` | `args.force is True` | Allow evaluate to bypass its existing-test-use guard. |

Argument parsing can stop before any pipeline step for invalid inputs or `--help`. `main()` then loads configuration, applies the optional data-root override, seeds libraries, builds a list of stages and runs that list.

## 2.2 What configuration are we loading, and why? {#config-seed}

A [configuration](07_GLOSSARY_EN.md#g-config) is a recipe of settings the code reads, so they do not need to be hard-coded into every function. The default is **`configs/config.yaml`**. If you supply `--config`, that file is read instead.

```python
cfg = load_config(args.config)
if args.data_root:
    cfg["data"]["data_root"] = args.data_root
```

Inside `utils.load_config()`:

```python
path = Path(path) if path else PROJECT_ROOT / "configs" / "config.yaml"
with open(path, "r", encoding="utf-8") as f:
    cfg = yaml.safe_load(f)
return resolve_paths(cfg)
```

[YAML](07_GLOSSARY_EN.md#g-yaml) becomes a nested Python `dict`. For example, `baseline.image_size: 128` becomes `cfg["baseline"]["image_size"] == 128`. That value is used to resize images for descriptors, not to choose a class.

| Config section | Actual supplied settings | Who uses them / why |
|---|---|---|
| `data` | Linux `data_root` and `download_dir`, URL, MD5, file extensions | Downloader and image-reading stages locate/verify data. Replace Linux paths for this Mac. |
| `paths` | `results`, `models`, `results/gallery` | `_p(cfg)` builds all experiment output paths. Separate directories preserve reference evidence. |
| `duplicates` | 64-bit pHash, Hamming threshold 4 | `step_check` groups likely copies before splitting. |
| `split` | train .70, val .15, test .15 | `step_split` passes train/val fractions; the algorithm assigns the remainder to test. The `test` field is not directly read by that algorithm. |
| `baseline` | 128px, HSV/HOG choices, jobs, five candidates | Feature extraction and classifier selection. |
| `improved` | MobileNetV3-Small, pretrained true, 224px, batch 32, 15 epochs, lr .0005 | CNN construction/training, threads, workers and device. |
| `evaluation` | 200 timing images, batch 64 | Final model evaluation and latency measurement. |
| `robustness` | blur 1.5/3, brightness .5/1.5, JPEG 30/10 | Fixed corruption conditions for robustness analysis. |
| `seed` | 42 | Controls repeatable pseudo-random choices. |

`resolve_paths()` converts **`paths.*` output paths** to absolute paths relative to the project root. It does not rewrite `data.data_root` or `data.download_dir`; these are used as supplied. A relative `--config` filename is opened relative to your current working directory. Run the documented commands from the project root.

## 2.3 Seeds: repeat choices, not scores

A [seed](07_GLOSSARY_EN.md#g-seed) starts a pseudo-random number generator at a known point. Many operations deliberately use randomness: shuffling duplicate groups, shuffling train batches, initialising a new classifier head and choosing augmentations. Reusing a seed helps reproduce the sequence of choices instead of changing them on every run.

```python
set_seed(cfg["seed"])
```

`set_seed()` calls Python's `random.seed`, NumPy's seed and PyTorch's manual seed functions. It does not make the model accurate, remove all uncertainty or guarantee identical outcomes across devices/library versions. Some steps seed again so that separate command invocations begin from a known state. `make_loader()` also seeds its own PyTorch generator. Setting `PYTHONHASHSEED` inside an already-running interpreter cannot reset that interpreter's existing hash randomisation.

![Configuration sections, their consumers and the purpose of seeding.](assets/13_config_and_seed.svg){#d13}

## 2.4 Run modes: one stage versus all

```python
steps = ["check", "split", "baseline", "improved", "evaluate", "robustness"] \
    if args.step == "all" else [args.step]
for s in steps:
    if s == "evaluate":
        STEPS[s](cfg, force=args.force)
    else:
        STEPS[s](cfg)
```

The list construction is line-wrapped here for readability. `STEPS` maps names to function objects, e.g. `"baseline": pipeline.step_baseline`. `STEPS[s](cfg)` means “look up that function and call it with this settings dictionary.”

- **Single-stage mode:** runs only the requested stage. Missing inputs cause errors; previous stages are not automatically rerun.
- **`all` mode:** runs check, split, baseline, improved, evaluate and robustness. It excludes download, gallery and the Gradio application. An uncaught failure stops execution before later steps.
- **Application mode:** `python app/app.py` starts a separate program. It loads saved models for [inference](07_GLOSSARY_EN.md#g-inference); it is not a special `main.py` subcommand.

The default archive already has `TEST_SET_USED.json`, so `all` with default outputs would eventually encounter that guard. For M1, use separate output paths and execute preparation/baseline stages deliberately, rather than using `all` just for convenience.

# 3. A full-run example and why the order matters {#full-run}

This is an illustrative execution trace, **not a claim that we executed it**. Assume a valid `config_study.yaml` points to real local images and fresh `results_study`/`models_study` outputs.

```bash
python main.py download --config configs/config_study.yaml
python main.py check --config configs/config_study.yaml
python main.py split --config configs/config_study.yaml
python main.py baseline --config configs/config_study.yaml
# Stop and understand the validation outputs for M1.
```

Later, after studying/comparing variants: run `improved`; once models are chosen, run final `evaluate`, then fixed `robustness` analysis and optional `gallery`. Start the Gradio app separately.

![Full run: each stage's required artifact, specialised modules and produced outputs.](assets/12_full_run_example.svg){#d12}

The dependencies explain the order:

1. Without images, `check` cannot inspect pixels/readability or calculate hashes.
2. Without the manifest and duplicate clusters, `split` cannot safely assign images to subsets.
3. Without the split, training cannot consistently know which images may teach the model and which are reserved for selection/evaluation.
4. **Baseline and improved are sibling branches.** They both need `split.csv`; CNN training does not require the SVM model. `all` schedules baseline before improved, but that is not a learned-model dependency.
5. Final `evaluate` loads **both** saved models to compare them on the same test images. It does not train a missing model automatically.
6. `gallery` needs the error list from `evaluate` and the original JPEGs. `robustness` needs models and the split/test images; it can compute clean/corrupted scores itself, although the intended workflow places it after final evaluation.

![Original overview: entry points and major modules. Detailed main flow is in Figure 1.](assets/01_code_flow.svg){#d01}

# 4. Data and Python objects are different things {#data}

[AIDER](07_GLOSSARY_EN.md#g-aider) is the target image dataset. Its saved manifest lists 6433 RGB JPEGs: 511 collapsed building, 521 fire, 526 flooded area, 4390 normal and 485 traffic incident. Normal is 68.2% of the complete set. Image dimensions vary: width 123–5184 pixels and height 152–3456. The saved scan recorded zero unreadable files.

![Class counts from the supplied saved checks.](assets/07_class_counts.svg){#d07}

The full original image dataset is **not bundled** in this project directory. There are metadata tables, fitted model artifacts and 74 error thumbnails. Default data paths refer to the old Linux machine. A `.pt` checkpoint is not a compressed replacement for the training photographs.

A [label](07_GLOSSARY_EN.md#g-label) comes from the class folder, e.g. `fire/`. It is the reference answer for learning/evaluation, not a number hidden in the RGB channels. Some source labels conflict: two byte-identical images appear across `normal` and `traffic_incident`. Event/flight/location identifiers are unavailable, so independence across events cannot be guaranteed.

![Five true classes shown using existing error thumbnails. Every example here was misclassified; this is not a random sample. AIDER attribution: Kyrkou, Zenodo 3888300.](assets/10_error_examples.png){#d10}

## 4.1 What exists on disk and in RAM? {#representation}

![Files, DataFrames, feature arrays, tensors and saved-model dictionaries.](assets/03_data_model.svg){#d03}

| Representation | What it contains | Used for |
|---|---|---|
| JPEG file | Compressed image bytes | Original observation. |
| `PIL.Image` | Decoded RGB pixels | Feature extraction or tensor transforms. |
| Manifest DataFrame | Path, label, bytes, hashes, size, readable flag, cluster | Data checks and split preparation. |
| Split DataFrame | Relative path, label, hash, cluster, subset | Reuse exactly the same partition. |
| `classes: list[str]` | Ordered class names | Translate names ↔ IDs. |
| `Xtr: ndarray[4506,1796]` | One descriptor per training image | Fit baseline. |
| `ytr: ndarray[4506]` | Integer class targets | Tell the classifier the correct answers. |
| CNN batch tensor | `[B,3,224,224]` floats | Feed image pixels to CNN. |
| `cfg: dict` | Settings loaded from YAML | Connect consistent settings across functions. |
| Fitted sklearn Pipeline | Learned scaler and classifier | Predict from descriptors. |
| CNN checkpoint dict | `state_dict`, architecture, classes, input size | Rebuild and load learned network state. |

Class IDs are alphabetic: 0 collapsed, 1 fire, 2 flooded, 3 normal, 4 traffic. The integer 1 is a target class index; it is not a fire probability.

## 4.2 Checks, duplicate grouping and subset roles {#preparation}

`manifest.build_manifest()` scans each class folder. Per image, `check_image()` tries full decoding and `sha256_file()` hashes the bytes. Duplicate analysis adds a visual pHash and cluster information. [SHA-256 and pHash](07_GLOSSARY_EN.md#g-duplicates) answer different questions: exact-byte identity versus approximate visual similarity.

A pHash Hamming threshold of ≤4 is a heuristic. Union-find joins pairwise similarity edges into connected clusters: A and C may share a cluster through B even if their direct distance exceeds four. The saved run has 2 exact pairs, 567 near-duplicate pairs, 6023 clusters, and 627 images in 217 multi-image clusters. Pair counts are not counts of unique duplicate images.

The grouped split assigns whole clusters, approximating class stratification using each cluster's majority label. It does not relabel the individual images. Its greedy cumulative thresholds yield train 4506, validation 965 and test 962. `check_no_leakage()` confirms no cross-subset overlap by relative path, exact hash or cluster. It cannot check unknown event identities.

[Train learns; validation chooses; test evaluates](07_GLOSSARY_EN.md#g-split). The baseline's scaler must also be fitted on train only. Computing scaling statistics from all subsets would allow evaluation information to influence preprocessing. Seeded choices support reproducibility but are not a replacement for independent data.

# 5. One image becomes numbers: explain each box {#image-numbers}

![Two routes from original pixels to class scores; see the linked explanations below for each component.](assets/04_image_to_numbers.svg){#d04}

The baseline route is **fixed descriptors → fitted scaler → SVM**. The CNN route is **image preprocessing → MobileNetV3-Small**. These are alternatives: the CNN does not receive the baseline's HSV/HOG vector.

## 5.1 Pixels and resizing

An RGB image has three intensities per pixel, originally integers 0–255. The baseline resizes to 128×128 so its spatial grid and descriptor length are consistent across images. Fixed size simplifies the model input and reduces computation. Resizing can distort aspect ratio and remove tiny objects, so it is a trade-off rather than a guarantee of improvement.

## 5.2 HSV: colour proportions {#hsv}

[HSV](07_GLOSSARY_EN.md#g-hsv) separates colour family (hue), colour saturation and brightness. `extract_features()` computes three separate histograms, not object identities or a joint three-dimensional histogram.

```python
img = img.convert("RGB").resize((size, size), Image.BILINEAR)
hsv = np.asarray(img.convert("HSV"))
for ch, bins in enumerate(hsv_bins):
    h, _ = np.histogram(hsv[..., ch], bins=bins, range=(0, 256))
    hists.append(h / h.sum())
```

If four of ten illustrative pixels fall in one colour interval, that bin's proportion is 0.4. Dividing counts by their total describes proportions instead of image-dependent raw counts. The 16 hue bins plus 8 saturation bins plus 8 brightness bins give **32 values**. Histograms lose detailed spatial placement: similar colour proportions do not prove similar objects.

### See what hue, saturation and value mean

The implementation uses **HSV, not HSL**. Hue is colour family (red, yellow, green and so on); saturation is how grey or vivid a colour is; value is dark-to-bright intensity. These controlled swatches vary just one component at a time. HSV value and HSL lightness are different definitions. Hue is not a reliable colour cue for nearly grey pixels.

![Controlled HSV swatches: vary one component while holding the other two fixed.](visual_assets/hsv_meaning.svg){#v-hsv}

### Follow an actual pixel into its bins

The following measurements come from the validation fire `fire/fire_image0009.jpg`, after the baseline's bilinear resize to 128×128. Coordinates are zero-based in that resized image. **Pixel A at (86,74)** has RGB `[255,218,59]`; Pillow converts it to HSV bytes `[34,196,255]`.

![Selected real pixels A, B and C, and their measured contributions to three colour histograms.](visual_assets/pixels_to_bins.svg){#v-pixel}

For a byte value `v` and `b` equal-width bins, the zero-based bin is `floor(v*b/256)`. Hue has 16 bins, each spanning 16 byte values. Saturation and value have 8 bins each, spanning 32 values. Pixel A therefore enters H bin **2** (32–47), S bin **6** (192–223) and V bin **7** (224–255). Pillow encodes all three channels as bytes 0–255; hue is not printed here as an angle in degrees.

The pixel adds **one count to each of three separate histograms**. It is not assigned a fire label. Iterate over all 16,384 pixels, then divide each histogram's counts by 16,384. Each channel's histogram sums to one. Their concatenation has 32 entries and sums to three. For example, 307 pixels enter hue bin 2, so that feature is `307/16384 = 0.0187378`. This is a colour proportion, not a disaster probability.

![The actual validation fire's H, S and V histograms; outlined bins receive pixel A.](visual_assets/hsv_histograms.svg){#v-hist}

The histogram makes the code loop visible: `np.histogram` assigns byte values to intervals, `h/h.sum()` gives proportions, and concatenation places the three histograms at the start of the feature vector. Pixel positions disappear in this summary. In [the offline explorer](PIXEL_TO_PREDICTION_EXPLORER.html), moving the selection highlights different bins while the whole-image histograms and prediction remain unchanged.

## 5.3 HOG: what each transformation is for {#hog}

[HOG](07_GLOSSARY_EN.md#g-hog) summarises local brightness-change directions. Edges such as road boundaries or rubble textures can contribute useful patterns, but HOG itself does not know what a road or rubble is.

| Operation | Why do it? | Exact configuration here |
|---|---|---|
| Convert to grayscale | Describe shape/texture using brightness changes; colour is already represented by HSV. | `img.convert("L")` |
| Divide by 255 | Express intensities on a consistent floating-point scale. | float32 values roughly 0–1 |
| Compute gradients | Capture direction and strength of local intensity change. | Done inside `skimage.feature.hog`. |
| Group into cells | Keep some local spatial structure and summarise nearby gradients. | 16×16 pixels per cell; 8×8 cells. |
| Use orientation bins | Compress many gradient angles into a stable fixed-length description. | 9 bins per cell. |
| Group neighbouring cells into blocks | Normalise relative edge strength in a local neighbourhood. | 2×2 cells per block. |
| Slide by one cell | Preserve overlapping local context; a cell participates in multiple blocks. | 7 positions along each axis. |
| Apply L2-Hys | Reduce sensitivity to local contrast differences. | Normalise, clip large components, renormalise. |
| Flatten and concatenate | Produce the fixed vector sklearn expects. | HOG 1764 + HSV 32 = 1796. |

These are deliberate descriptor choices in the config, not universally optimal constants. A different image/cell/block size changes the representation and its length. Nine bins are an angular quantisation choice, not the number of classes. With the default unsigned 0–180° orientation range, nine bins correspond to roughly 20° intervals.

![Why overlapping cells and blocks produce 1764 HOG values and 1796 combined features.](assets/09_hsv_hog.svg){#d09}

The count is `128/16 = 8` cells across; with two-cell blocks there are `8-2+1 = 7` positions. Each block contributes `2×2×9 = 36` values. Thus **7×7×36 = 1764**. Each image becomes one float32 vector of length 1796.

```python
gray = np.asarray(img.convert("L"), dtype=np.float32) / 255.0
hog_vec = hog(gray, orientations=orientations,
              pixels_per_cell=(pixels_per_cell, pixels_per_cell),
              cells_per_block=(cells_per_block, cells_per_block),
              block_norm="L2-Hys", feature_vector=True)
return np.concatenate(hists + [hog_vec]).astype(np.float32)
```

### See the actual edge representation

![HOG operations and their purpose: brightness gradients, orientation bins, overlapping normalised blocks.](visual_assets/hog_process.svg){#v-hog}

The [visual companion](VISUAL_EXPLAINER_EN.pdf) places the actual grayscale fire, its cell/block grid and its HOG drawing side by side. The drawing is contrast-rescaled for visibility and visualises gradient directions and strengths; the SVM receives the numerical vector, not that drawing. HOG is not a fire segmentation mask or a CNN feature map. The [explorer](PIXEL_TO_PREDICTION_EXPLORER.html) lets you inspect the grid for each of five validation examples.

## 5.4 What is a fitted scaler? {#scaler}

A [scaler](07_GLOSSARY_EN.md#g-scaler), not a scalar, adjusts feature magnitudes. HSV and HOG columns have different distributions; SVM distances can be dominated by columns with larger variation. `StandardScaler` learns a mean and standard deviation for every column **from training data**.

Toy single-column example: training values `[2,4,6]` have mean 4 and standard deviation about 1.633. The transformed training values are approximately `[-1.225,0,1.225]`. A later validation value 8 becomes `(8-4)/1.633 ≈ 2.449`, using the **same training statistics**. We do not recalculate the mean from that validation value.

“Fitted” means the statistics have been learned and stored. The scaler does not learn which class is fire; the classifier learns that association from scaled features and labels. HOG's local block normalisation and StandardScaler's column-wise dataset scaling are separate operations.

## 5.5 CNN preprocessing and MobileNetV3-Small, briefly {#cnn-route}

[MobileNetV3-Small](07_GLOSSARY_EN.md#g-mobilenet) is a compact CNN architecture from `torchvision.models`. It transforms image tensors through learned filters and a classification head. It is a model design, not a dataset or a scaling function. [ImageNet](07_GLOSSARY_EN.md#g-imagenet) is the earlier training dataset from which its starting [weights](07_GLOSSARY_EN.md#g-weights) were learned.

CNN preprocessing makes input match the selected training recipe: resize to 224×224; augment only train; `ToTensor()` converts H×W×3 RGB bytes into float32 `[3,224,224]` values scaled to 0–1; `Normalize()` subtracts fixed ImageNet channel means and divides by fixed channel standard deviations. Values can then be negative. These fixed channel statistics differ from an AIDER-fitted feature scaler.

`AerialDataset.__getitem__()` returns one transformed image and class ID. `DataLoader` stacks them into `x[B,3,224,224]` and `y[B]`. The model returns [logits](07_GLOSSARY_EN.md#g-loss) `[B,5]`. The label is a target, never an extra image channel.

**Implementation nuance:** `make_loader()` caches resized PIL images before transforms; evaluation then resizes again to the same size. Demo inference directly resizes the original PIL image. Both aim for the same size/normalisation, but bit-for-bit equality has not been verified. Training augmentations operate on the already resized cached image.

# 6. SVM: what it is and where it learns {#svm}

Yes: this project uses the library model **`from sklearn.svm import SVC`**. [SVM](07_GLOSSARY_EN.md#g-svm) is the algorithm family; SVC is a classification implementation. `class SoftmaxSVC(SVC)` inherits its fitting algorithm and adds project-specific prediction/display behaviour.

The SVM learns boundaries between categories in a feature space. Imagine a two-dimensional plot with colour proportion and edge density as axes: labelled examples guide where to separate classes. The real descriptor has 1796 coordinates. The [RBF kernel](07_GLOSSARY_EN.md#g-svm) measures nonlinear similarity between vectors, enabling curved boundaries in that feature space. Support vectors are training vectors that contribute to the learned boundaries.

Why use it? It gives a classical reference using fixed, interpretable descriptor choices before comparing with learned CNN features. It can show how far colour and local edge patterns get us. It is not a hand-written rule saying “red means fire,” and it is not guaranteed to be the best classifier for this dataset.

```python
clf = SoftmaxSVC(C=C, kernel="rbf", gamma="scale",
                class_weight="balanced", random_state=seed)
return Pipeline([("scaler", StandardScaler()), ("clf", clf)])
```

The sklearn [Pipeline](07_GLOSSARY_EN.md#g-pipeline) first scales descriptors, then fits/predicts with the classifier. `C` adjusts the penalty on training errors relative to regularisation. Balanced class weights increase the relative cost of mistakes on minority classes; they do not create new images.

![Library SVC, fitted preprocessing, multiclass evidence and final displayed scores.](assets/22_svm_and_scores.svg){#d22}

![Conceptual two-feature SVM sketch: labelled vectors, nonlinear boundary and support-vector intuition. This is not a fitted AIDER boundary.](assets/25_svm_geometry.svg){#d25}

The sketch compresses the idea into two coordinates so it can be drawn. Actual fitting uses the complete 1796-dimensional vectors. A point's position in this drawing represents descriptor values, not a pixel location in the original photograph.

## 6.1 Ten pairwise comparisons become five scores {#scores}

An SVM is naturally a binary comparison. With five classes, SVC trains ten pairwise comparisons internally: collapsed vs fire, collapsed vs flooded, fire vs normal, and so on. This is [one-vs-one](07_GLOSSARY_EN.md#g-ovo), because `5×4/2 = 10` pairs.

At prediction, SVC's default `decision_function_shape="ovr"` aggregates the pairwise evidence into **one score for each of the five classes**. This output shape resembles one-vs-rest; it does not mean the training algorithm used five independent one-vs-rest classifiers. Scores encode decision evidence, not validated probabilities.

`SoftmaxSVC` changes `predict()` to explicitly take the [argmax](07_GLOSSARY_EN.md#g-argmax) of those five scores and map its position back through `classes_`. Ordinary library SVC prediction uses its voting/tie behaviour; this wrapper deliberately uses the score argmax. It does not replace SVM fitting with a neural network.

```python
def predict(self, X):
    return self.classes_[np.argmax(self.decision_function(X), axis=1)]
```

For display/API output, `predict_proba()` uses [softmax](07_GLOSSARY_EN.md#g-softmax):

```python
d = self.decision_function(X)
d = d - d.max(axis=1, keepdims=True)  # stable exponentiation, same ordering
e = np.exp(d)
return e / e.sum(axis=1, keepdims=True)
```

Toy five-class scores `[-1.0,2.0,-0.5,0.8,-0.8]` select index 1, `fire`. Softmax makes positive values summing to 1 while keeping the same winner. It does not learn from calibration data. [Platt calibration](07_GLOSSARY_EN.md#g-calibration) would fit an additional score-to-probability mapping; that is not implemented in this wrapper.

A score of 0.95 is not a guarantee of correctness. Calibration asks whether groups of similarly confident predictions agree with observed correctness frequencies. A single confident error does not by itself prove miscalibration. The supplied earlier calibrated-SVM attempt performed poorly; imbalance was proposed as a possible explanation, not isolated as a proven cause.

## 6.2 One complete, measured classification

![The measured validation fire passes through fixed descriptors, stored scaling and the fitted local SVM to produce one whole-image result.](visual_assets/classification_story.svg){#v-classification}

This is a prediction by the separately reproduced local baseline in `models_m1/`, not a training step. `extract_features()` makes a `[1,1796]` row; the saved scaler applies its training means/stds; the SVM returns five decision scores. The custom display normalisation yields a largest score of **0.670967 for fire**. `argmax` selects its class ID and the stored class list supplies the name. The number is not an established 67.1% guarantee. Full vectors, the scaler example and the observed serial call trace are in [the actual-run walkthrough](LOCAL_RUN_WALKTHROUGH_EN.pdf).

# 7. Five candidates: algorithms, C values and validation scores {#selection}

The baseline is **a selection procedure**, not automatically “SVM” before running. It trains logistic-regression and RBF-SVM candidates. The reference run selected RBF-SVM C=1 because that candidate obtained the highest validation macro-F1.

[Logistic regression](07_GLOSSARY_EN.md#g-logreg) is another supervised classifier. Despite “regression” in its name, it predicts these class categories. It learns weighted combinations of descriptors with linear decision boundaries in the scaled feature space; this RBF-SVM permits nonlinear boundaries. They are alternative algorithms evaluated with the same metric.

The config defines exactly five candidate settings:

| Candidate setting | Reference validation macro-F1 | How to read the row |
|---|---:|---|
| Logistic regression, C=0.01 | 0.5274 | Fit that classifier on train; average its five class F1 values on validation. |
| Logistic regression, C=0.1 | 0.5139 | Same algorithm, different regularisation setting; lower observed validation score. |
| Logistic regression, C=1 | 0.4972 | Another setting; not an accuracy of 49.72%. |
| RBF-SVM, C=1 | **0.6175** | Highest validation score among these five; selected fitted object. |
| RBF-SVM, C=10 | 0.5777 | Increasing C did not improve this validation result. |

**“Validation macro-F1” is not a special model.** Logistic regression/SVM describe the algorithm. C describes a setting. Validation describes the subset. Macro-F1 describes the performance measure. A value such as 0.5274 describes the observed score, not a training option.

## 7.1 What happens in each loop iteration?

```python
pipe = make_classifier(cand["model"], float(cand["C"]), seed).fit(Xtr, ytr)
f1 = f1_score(yva, pipe.predict(Xva), average="macro")
if best is None or f1 > best[1]["val_macro_f1"]:
    best = (pipe, row)
```

`row` is constructed just before the conditional and stores that candidate's settings/score/time. The first line creates a **new Pipeline object for this candidate**. Its scaler learns train column statistics; its classifier learns from `Xtr,ytr`. The second line predicts all 965 validation images, compares with `yva`, computes F1 per class and averages them.

The `best` variable stores a tuple: **(fitted Pipeline object, result-row dictionary)**. It starts as `None`, so the first fitted model becomes best. The next two candidates score lower, so the first object stays. The fourth scores 0.6175 and replaces it. The fifth is lower, so the fourth object is retained. The function returns the winning object, its settings and the table of all comparisons.

![The five iterations, measured scores and the exact object retained as best.](assets/23_candidate_selection.svg){#d23}

Saving `best[0]` preserves the actual learned scaler/classifier state; saving just `0.6175` would not let you predict another image. There is no final train+val refit in this implementation. Validation selects the winner without becoming training data, and test images are not used in this loop.

![The baseline function call graph: paths, feature extraction, candidate fitting, scoring and saved artifacts.](assets/02_baseline_calls.svg){#d02}

# 8. What macro-F1 actually means {#metrics}

For each class, imagine it versus all other classes. [Precision, recall and F1](07_GLOSSARY_EN.md#g-f1) answer related but different questions. [Macro-F1](07_GLOSSARY_EN.md#g-macro-f1) is the equal-weight average of the five class F1 scores, not the percentage of images correct.

From the saved baseline **validation** matrix, fire has 78 actual images, 64 total predictions of fire, and 37 correct fire predictions:

- Precision = `37/64 = 0.5781`: when predicted fire, how often correct?
- Recall = `37/78 = 0.4744`: of all real fires, how many found?
- F1 = `2×37/(78+64) = 0.5211`: harmonic balance of these two.
- Macro-F1 = mean of all five class F1 values, here **0.6175**.
- Accuracy = `740/965 = 0.7668`: overall fraction correct.

![Worked fire precision/recall/F1 and the five-class macro average.](assets/24_macro_f1.svg){#d24}

The class F1 values are approximately 0.5846, 0.5211, 0.5541, 0.8668 and 0.5612. Their arithmetic mean is 0.6175. Macro does not average precision first and recall first, and it does not weight the normal class by its large support.

Always predicting normal gives `659/965 = 0.6829` validation accuracy but only about **0.1623 macro-F1**: emergency-class F1 values are zero. This explains why a high accuracy alone can hide a weak emergency classifier.

![Saved validation confusion matrix: true classes on rows, predictions on columns.](assets/08_baseline_validation.svg){#d08}

The fire row shows 20 fires predicted normal. All emergency→normal errors total **81** on validation; normal→emergency errors total **93**; other emergency-class confusions total 51. The total is 225 errors. These are validation counts, not the different test counts in the original report.

`metrics.compute_metrics()` receives true/predicted labels and builds `n`, `accuracy`, `macro_f1`, per-class precision/recall/F1/support and the confusion matrix. The pipeline chooses which subset reaches it; the metric function is reused for validation and test.

# 9. Transfer learning and CNN training {#transfer}

A [CNN](07_GLOSSARY_EN.md#g-cnn) has an architecture and learned [weights](07_GLOSSARY_EN.md#g-weights). Convolution filters reuse their parameters at many image positions. Their activation maps are combined through layers. “Edges → textures → structures” is a useful intuition, not a guaranteed semantic label for each filter.

[Transfer learning](07_GLOSSARY_EN.md#g-transfer) means reusing starting parameters learned on an earlier task. [ImageNet](07_GLOSSARY_EN.md#g-imagenet) is the earlier dataset; MobileNetV3-Small is the architecture. “ImageNet weights” means numbers learned from those earlier images, not per-image importance weights and not photographs copied into AIDER.

```python
m = models.mobilenet_v3_small(
    weights=models.MobileNet_V3_Small_Weights.IMAGENET1K_V1 if pretrained else None)
m.classifier[3] = nn.Linear(m.classifier[3].in_features, num_classes)
```

The first call loads pretrained architecture/parameters. The second replaces the last layer: 1024 inputs → 1000 ImageNet classes becomes 1024 inputs → 5 AIDER classes. The new head starts randomly; earlier layers initially retain their pretrained weights. The supplied log records 1,522,981 parameters with this new head.

![What is transferred, the new head and the forward/loss/gradient/update sequence.](assets/05_transfer_learning.svg){#d05}

All network parameters are passed to `AdamW(model.parameters(), ...)`, with no frozen-backbone setting. Thus this code performs **full fine-tuning**. A frozen extractor plus a new head would be a different transfer-learning strategy.

## 9.1 See actual intermediate CNN responses {#cnn-visual}

![Actual early and late MobileNetV3-Small feature responses for the validation fire, using the supplied saved checkpoint.](visual_assets/cnn_feature_responses.png){#v-cnn}

This illustration uses **one inference pass with the supplied `models/model_improved.pt` checkpoint**, not a locally retrained CNN. The original checkpoint hash was checked unchanged. The input goes through the demo's `eval_transform(224)` (resize, tensor conversion, ImageNet channel normalisation), then `model.eval()` and `torch.no_grad()`. Forward hooks record `model.features[0]` and `model.features[-1]`; the classifier continues normally.

The early tensor is `[1,16,112,112]`; the late tensor is `[1,576,7,7]`. The figure shows channels 0–3 of each stage, enlarged with a separate min–max colour scale per tile. A **channel** is one learned feature response over spatial positions. A darker patch means a larger response within that tile's scale. It does not mean a greater fire probability, and comparing darkness across tiles is misleading. Do not claim a channel detects a named object without additional evidence. These are intermediate activations, not attention or class segmentation maps.

Later pooling reduces each late channel spatially, and the classifier produces five logits. MobileNet blocks also contain nonlinearities, depthwise convolutions and channel operations; the two snapshots do not depict every internal operation. The architecture is not the TinyVGG used by [CNN Explainer](https://poloclub.github.io/cnn-explainer/). Its interaction pattern inspired the study material, not a claim of identical models. [TensorFlow Playground](https://playground.tensorflow.org/) is another useful toy neural-network illustration, with different data and architecture.

The offline pixel explorer concentrates on **HSV/HOG/SVM**; it does not execute MobileNet in the browser. Reproduce the one-image activation illustration explicitly with `build_cnn_visual.py` in the project virtual environment. This is optional diagnostic inference on validation; the main presentation's numerical results remain the locally reproduced baseline results.

## 9.2 Why four operations in the training loop? {#training}

```python
opt.zero_grad()                  # discard previous gradients
loss = criterion(model(x), y)     # forward logits + loss against true labels
loss.backward()                  # compute gradients
opt.step()                       # update parameters using those gradients
```

[Cross-entropy](07_GLOSSARY_EN.md#g-loss) receives logits directly and integer class IDs; do not insert softmax before it. Backpropagation computes how the loss responds to parameters. The optimiser uses those gradients to change weights. A forward pass alone does not train.

Class-weighted loss uses `n/(k*n_c)`, so rare-class errors contribute relatively more. These loss weights differ from the CNN's learned connection weights. Learning rate controls update scale; AdamW adds adaptive updates and weight decay, while the cosine scheduler changes the rate across epochs.

Augmentation randomly crops, flips, rotates and changes colour for train images. It produces input variations on the fly, without adding rows to the split CSV. This aims to improve tolerance to variation but may also remove important tiny details. Validation/test transforms remain deterministic.

After each epoch, `predict_loader()` uses `model.eval()` and `torch.no_grad()`: no weight updates, with evaluation behaviour for layers such as dropout/batch normalisation. Improved validation macro-F1 triggers a copy of `state_dict`; four non-improving epochs trigger stopping. The best stored weights are restored before saving, rather than automatically using the final epoch.

In the reference run, the best epoch was 11 with validation macro-F1 0.9427; 15 epochs were executed. This is context for the full project, not a new reproduced CNN result. Falling train loss with stagnant validation can indicate overfitting, but train loss and validation F1 have different scales; their numeric gap is not itself an overfitting measure.

# 10. Inference and later evaluation {#inference}

![App startup loads once; each click preprocesses one image and returns a prediction dictionary.](assets/06_inference.svg){#d06}

`Predictor` loads one model at startup. Baseline `.joblib` stores the fitted pipeline, class names and feature settings. CNN `.pt` stores named learned tensors/buffers plus architecture, classes and image size; `load_cnn()` rebuilds the architecture without an ImageNet download and then loads the AIDER state.

The click path is `run(img)` → `predict(img)` → `predict_proba(img)` → preprocess → model → argmax → class name. It returns `label`, `score`, `probabilities`, `warning`. The API field name `probabilities` does not establish calibration. No `backward()` or optimiser update occurs, so repeated predictions are not retraining.

### How the local browser gets its result {#gradio-visual}

![The local Gradio interface connects a browser upload to a Python callback, the loaded classifier and the screen components.](visual_assets/gradio_route.svg){#v-gradio}

**Gradio is a Python UI library.** `build_demo(kind)` constructs the interface and loads one `Predictor`. `gr.Image(type="pil")` supplies a PIL image to the nested `run(img)` callback. The Classify button is bound with `.click(run, inp, [out, txt])`. The callback calls `pred.predict(img)` and returns two outputs: the class-score dictionary for `gr.Label`, and label/warning text for `gr.Markdown`. Gradio transports those values back to the browser and updates the components.

`launch(server_name="127.0.0.1", server_port=7860)` starts a web server **on the laptop**; the browser connects to that local address. This is a UI around inference. It does not add a drone stream, geolocation, remote alert delivery or a physical action. The diagram is an architecture illustration, not a screenshot of a live deployment. The existing app's UI strings remain in the supplied language; the new study materials are English.

The current app's CLI selects `models/model_baseline.joblib` or `models/model_improved.pt`; it does **not** accept `--model-path`/`--config`. The reproduced `models_m1` baseline will not automatically be demonstrated by the existing app command.

Robustness tests apply fixed blur, brightness or JPEG changes and repeat inference. They are not a replacement for evaluation on independently collected events. Latency is mean single-image load/preprocess/predict time, not initial model-load time. The reference timing used 200 images on CPU; it is hardware-dependent, not a laptop guarantee.

# 11. Inside every pipeline step {#step-atlas}

Each diagram names the stage's actual helper functions, inputs, output files and reasons. Repeated helpers: `_p(cfg)` derives output paths; `_logger()` creates a log; `_load_split()` reads split rows and class order; `_paths()` combines image root and relative names; `_timing()` updates timing JSON. These are orchestration helpers, not classifiers.

## Download: get the source observations {#d14}

![step_download: checksum, download and extraction.](assets/14_step_download.svg)

## Check: verify integrity and form duplicate groups {#d15}

![step_check: manifest, exact/perceptual hashes, clusters and summaries.](assets/15_step_check.svg)

## Split: assign whole groups and check overlap {#d16}

![step_split: readable rows, grouped stratification, leakage checks and shared assignments.](assets/16_step_split.svg)

## Baseline: descriptors, candidate fitting and validation selection {#d17}

![step_baseline: each internal stage and why it exists.](assets/17_step_baseline.svg)

## Improved: tensors, fine-tuning and validation checkpoint selection {#d18}

![step_improved: DataLoaders, model construction, training and saved history.](assets/18_step_improved.svg)

## Evaluate: both chosen models on the held-out partition {#d19}

![step_evaluate: guard, saved-model inference, errors, metrics and timings.](assets/19_step_evaluate.svg)

The test-use guard belongs to the configured results directory, not to a global registry of dataset use. Repeating deterministic evaluation for verification does not mathematically change weights; the methodological problem is using test results to guide later choices. Preserve the final-test role and document exceptions.

## Robustness: fixed corruptions and performance changes {#d20}

![step_robustness: condition construction, image changes, inference and drops.](assets/20_step_robustness.svg)

## Gallery: show saved mistakes for human inspection {#d21}

![step_gallery: saved error rows become small labelled JPEGs.](assets/21_step_gallery.svg)

# 12. Diagram catalogue: jump from a concept to its flow {#diagram-catalogue}

| Concept / question | Diagram and guide location |
|---|---|
| How do the major modules fit? | [01 — overview](#d01) |
| Who calls what during baseline? | [02 — baseline call graph](#d02) |
| What Python/data objects exist? | [03 — data model](#d03) |
| How does an image become numbers? | [04 — two numerical routes](#d04) |
| What is transferred during fine-tuning? | [05 — transfer/training](#d05) |
| What does an app click call? | [06 — inference](#d06) |
| Which classes dominate? | [07 — data counts](#d07) |
| What does a confusion matrix cell mean? | [08 — validation matrix](#d08) |
| Why 1764 HOG / 1796 total? | [09 — descriptor construction](#d09) |
| What do real source images look like? | [10 — labelled error examples](#d10) |
| What does every line of main orchestrate? | [11 — main run modes](#d11) |
| Why does the execution order matter? | [12 — full-run dependencies](#d12) |
| Which config values go where; why seed? | [13 — settings and randomness](#d13) |
| What is inside download/check/split? | [14 — download](#d14), [15 — check](#d15), [16 — split](#d16) |
| What is inside model training? | [17 — baseline](#d17), [18 — improved](#d18) |
| What happens after choosing the models? | [19 — evaluate](#d19), [20 — robustness](#d20), [21 — gallery](#d21) |
| Is SVM a library model; what are its scores? | [22 — SVC/scaler/scores](#d22) |
| What is retained after five candidates? | [23 — selection objects](#d23) |
| What does validation macro-F1 mean? | [24 — worked metric](#d24) |
| What is the geometric idea behind an SVM? | [25 — conceptual boundary](#d25) |
| What do hue, saturation and value look like? | [Visual — controlled HSV swatches](#v-hsv) |
| Where do actual pixel values go? | [Visual — measured pixel-to-bin mapping](#v-pixel) |
| What proportions does the full image contain? | [Visual — measured HSV histograms](#v-hist) |
| Why do grayscale, gradients and normalisation? | [Visual — HOG operations](#v-hog) |
| How does this specific image get its label? | [Visual — actual local SVM prediction](#v-classification) |
| What are actual CNN feature maps? | [Visual — supplied CNN activations](#v-cnn) |
| How does the browser receive a classifier output? | [Visual — Gradio callback route](#v-gradio) |
| What is the intended drone-to-review use case? | [Story 01 — high-level application](#story01), [Story 11 — scene-to-human review](#story11) |
| How does main.py trigger the pipeline stages? | [Story 10 — dispatch and all command responsibilities](#story10) |
| What is actually implemented locally? | [Story 02 — local prototype](#story02) |
| What is the approach, before details? | [Story 03 — preparation, model routes and use](#story03) |
| Where does AIDER come from? | [Story 04 — data provenance](#story04) |
| What is held-out test? | [Story 05 — subset roles](#story05) |
| What do the two models learn? | [Story 06 — model responsibilities](#story06) |
| How was the local baseline trained? | [Story 07 — fit and select](#story07) |
| What is the CNN training recipe? | [Story 08 — transfer learning](#story08) |
| What is the class balance? | [Story 09 — dataset proportions](#story09) |

Diagrams are supplied as English SVG/PNG assets; actual-image diagnostic figures are PNG. The [optional visual companion](VISUAL_EXPLAINER_EN.pdf) collects the new illustrations, PEAS and a worked macro-F1 explanation. `06_DIAGRAMS_OBSIDIAN.md` provides editable Mermaid versions of the main concepts and stage internals. `01_FILE_MAP_EN.md` maps modules and function line numbers; `FILE_INVENTORY.csv` gives one-line purposes for every original file.

# 13. What to explain in ten minutes {#presentation-focus}

| Include in M1 | Keep for questions/deeper study |
|---|---|
| Task, five classes, operator and limitations | PEAS details; classification versus segmentation. |
| Class imbalance and duplicate-aware split | pHash, union-find, grouped greedy assignment. |
| HSV/HOG → scaler → selected classifier | HOG formula; C; pairwise SVC scoring. |
| Validation selection and one concrete error | Precision/recall/F1 arithmetic and object shapes. |
| Next model and realistic plan | Tensor training loop, transfer/head details, calibration. |

The M1 guide requires a ten-minute talk on problem, data, first model and plan; the detailed live application belongs to later milestones. The local run now verifies execution in this environment; the team should review and rerun it itself. Follow `03_RUN_AND_OBSERVE_EN.md`, inspect outputs, then update figures and provenance together.

Self-check: explain why baseline cannot prepare its own missing split; distinguish settings from weights; trace `fit` versus `predict`; define macro-F1; explain why ImageNet is a dataset and MobileNet is an architecture; distinguish `backward` from `step`.

# 14. Sources and verification boundaries {#sources}

Project-specific explanations/diagrams are derived from local source and saved CSV/JSON artifacts. The supplied course guide was checked visually for M1 scope/marks and attribution requirements. CosmosAI informed the visual study structure; private material was not copied. The local baseline reproduction is documented separately; this conceptual guide does not imply a new real AIDER CNN run or test-set evaluation.

Visual references: [CNN Explainer](https://poloclub.github.io/cnn-explainer/) (TinyVGG; different architecture) and [TensorFlow Playground](https://playground.tensorflow.org/) (toy neural network, not this SVM). No teaching code was copied. HSV byte encoding follows [Pillow modes](https://pillow.readthedocs.io/en/stable/handbook/concepts.html#modes).

Primary documentation: [SVC](https://scikit-learn.org/stable/modules/generated/sklearn.svm.SVC.html), [multiclass SVM behaviour](https://scikit-learn.org/stable/modules/svm.html), [F1](https://scikit-learn.org/stable/modules/generated/sklearn.metrics.f1_score.html), [StandardScaler](https://scikit-learn.org/stable/modules/generated/sklearn.preprocessing.StandardScaler.html), [HOG](https://scikit-image.org/docs/stable/auto_examples/features_detection/plot_hog.html), [MobileNetV3-Small](https://docs.pytorch.org/vision/stable/models/generated/torchvision.models.mobilenet_v3_small.html), [transfer learning](https://docs.pytorch.org/tutorials/beginner/transfer_learning_tutorial.html), [AIDER](https://zenodo.org/records/3888300).

The [glossary](07_GLOSSARY_EN.md#glossary) follows, so its definitions are clickable inside this same PDF.
