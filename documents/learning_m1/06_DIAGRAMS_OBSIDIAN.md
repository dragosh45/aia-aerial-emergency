# Editable diagrams for Obsidian

These Mermaid diagrams render in Obsidian. SVG/PNG exports are in `assets/`. Graphs are schematic; function names are checked against local source. The English learning guide links all figures to related concepts.

## 1. Code: baseline calls

```mermaid
flowchart TD
  A["main.py: main(argv)"] --> B["load_config() → cfg: dict"]
  B --> C["STEPS['baseline'](cfg)"]
  C --> D["pipeline.step_baseline()"]
  D --> E["_load_split(): pd.read_csv(split.csv)"]
  E --> F["DataFrames train / val"]
  F --> G["features.extract_many(paths)"]
  G --> H["_one() → load_rgb() → extract_features()"]
  H --> I["Xtr / Xva: NumPy arrays"]
  F --> J["classes.index(label) → ytr / yva"]
  I --> K["baseline.select_and_train()"]
  J --> K
  K --> L["For each candidate: make_classifier().fit(Xtr,ytr)"]
  L --> M["pipe.predict(Xva) → f1_score(yva,pred)"]
  M --> N["Keep best validation macro-F1"]
  N --> O["save_baseline() → .joblib"]
  N --> P["compute_metrics() → baseline_val.json"]
```

## 2. Data: metadata and representations

```mermaid
flowchart LR
  A["AIDER/class/image.jpg"] --> B["PIL.Image RGB"]
  A --> C["manifest.csv: path, label, hash, size"]
  C --> D["Duplicate clusters"]
  D --> E["split.csv: train / val / test"]
  E --> F["classes: ordered list[str]"]
  F --> G["label ID: integer 0..4"]
  E --> H["data_root + rel_path"]
  H --> B
  B --> I["HSV + HOG: float32[1796]"]
  I --> J["X: ndarray[N,1796]"]
  J --> K["sklearn Pipeline"]
  B --> L["Resize + transforms"]
  L --> M["Tensor[3,224,224]"]
  M --> N["DataLoader batch[B,3,224,224]"]
  G --> O["Targets y[B]"]
  N --> P["CNN → logits[B,5]"]
  P --> Q["Cross-entropy during train"]
  O --> Q
```

## 3. Transfer learning and parameter updates

```mermaid
flowchart TD
  A["torchvision: MobileNetV3 + ImageNet weights"] --> B["Replace classifier[3]: Linear(1024,5)"]
  B --> C["Backbone starts pretrained; new head starts random"]
  C --> D["AdamW(model.parameters()): all layers trainable"]
  D --> E["Batch x + true labels y"]
  E --> F["zero_grad()"]
  F --> G["model(x) → logits"]
  G --> H["CrossEntropyLoss(logits,y)"]
  H --> I["loss.backward(): compute gradients"]
  I --> J["opt.step(): update weights"]
  J --> E
  J --> K["End of epoch: eval() + no_grad()"]
  K --> L["Validation macro-F1"]
  L --> M["Copy best state_dict; stop after patience"]
  M --> N["Restore best weights → save .pt"]
```

## 4. Persistent files versus memory

```mermaid
flowchart LR
  A["config.yaml on disk"] --> B["cfg: dict in RAM"]
  C["manifest.csv on disk"] --> D["DataFrame in RAM"]
  D --> E["split.csv on disk"]
  E --> F["train/val rows in RAM"]
  F --> G["feature arrays OR image tensor batches"]
  G --> H["learned model in RAM"]
  H --> I[".joblib OR .pt on disk"]
  I --> J["Predictor loads model into RAM"]
  J --> K["class + scores: output dict"]
```

## 5. Application inference

```mermaid
sequenceDiagram
  participant U as User
  participant A as Gradio app
  participant P as Predictor
  participant M as Saved model
  A->>P: Predictor(model_path, kind) at startup
  P->>M: load bundle / checkpoint once
  U->>A: Upload image + click
  A->>P: predict(PIL image)
  P->>P: preprocess with stored recipe
  P->>M: predict scores
  M-->>P: five class scores
  P->>P: argmax → class name
  P-->>A: label, score, probabilities, warning
  A-->>U: display prediction and scores
```

## 6. Complete main control flow

```mermaid
flowchart TD
 A["__main__ -> main(argv=None)"] --> B["Define arguments using ap.add_argument"]
 B --> C["args = ap.parse_args(argv)"]
 C --> D["load_config(args.config): default YAML or selected file"]
 D --> E["resolve_paths -> cfg: nested dict"]
 E --> F["Optional --data-root override"]
 F --> G["set_seed(cfg.seed): Python, NumPy, torch"]
 G --> H{"args.step == all?"}
 H -->|No| I["steps = one requested stage"]
 H -->|Yes| J["steps = check, split, baseline, improved, evaluate, robustness"]
 I --> K["For each s in steps"]
 J --> K
 K --> L{"s == evaluate?"}
 L -->|Yes| M["STEPS[s](cfg, force=args.force)"]
 L -->|No| N["STEPS[s](cfg)"]
 M --> O["Write artifacts -> next stage or finish"]
 N --> O
```

## 7. Full-run dependencies

```mermaid
flowchart TD
 A["download -> extracted image folders"] --> B["check -> manifest and clusters"]
 B --> C["split -> shared train/val/test rows"]
 C --> D["baseline -> fitted sklearn Pipeline"]
 C --> E["improved -> fitted CNN checkpoint"]
 D --> F["evaluate -> same held-out test"]
 E --> F
 F --> G["error list -> gallery thumbnails"]
 D --> H["fixed corruption analysis -> robustness CSV"]
 E --> H
 C --> H
```

Baseline and improved are independent training branches that share the split. The all-mode scheduling order does not imply the CNN needs a fitted SVM.

## 14. Inside step_download()

Obtain the original images before any image-processing stage.

![Step diagram](assets/14_step_download.svg)

```mermaid
flowchart TD
 A["INPUT: cfg.data: url, md5, download_dir. data_root must point to the extracted class folders."]
 A --> N0["_logger(cfg, 'download'): get_logger() opens a step log. / WHY: keep the command evidence"]
 N0 --> N1["download_and_extract(...): mkdir destination; md5_file(existing archive). / WHY: reuse only a matching archive"]
 N1 --> N2["urlretrieve() + md5_file(): If needed, download with at most two attempts. / WHY: check bytes against expected MD5"]
 N2 --> N3["ZipFile.extractall(dest): Extract image class folders under download_dir. / WHY: check needs real image files"]
 N3 --> Z["OUTPUT: AIDER.zip + extracted class folders; download log. This does not change cfg.data.data_root."]
```

No manifest or model is created here. Next: check.

## 15. Inside step_check()

Describe file integrity and duplicate groups before splitting.

![Step diagram](assets/15_step_check.svg)

```mermaid
flowchart TD
 A["INPUT: Original class folders; cfg.data.image_extensions; cfg.duplicates pHash size and threshold."]
 A --> N0["set_seed(); environment_info(): Write software/hardware details; _p() selects outputs. / WHY: make the run traceable"]
 N0 --> N1["manifest.build_manifest(): find_class_dirs -> check_image + sha256_file per file. / WHY: record label, size, readability, exact hash"]
 N1 --> N2["find_duplicate_clusters(): compute_phashes -> near_duplicate_pairs -> UnionFind. / WHY: keep related images together later"]
 N2 --> N3["duplicate_summary(); save_json(): Merge cluster fields back into manifest; save tables. / WHY: give split stable metadata, not just counts"]
 N3 --> Z["OUTPUT: manifest.csv; duplicate_pairs.csv; corrupted_images.csv; data_summary.json; environment.json; timings."]
```

Next: split reads manifest.csv; corrupted rows are excluded from splitting.

## 16. Inside step_split()

Build one shared partition for model training, selection and final evaluation.

![Step diagram](assets/16_step_split.svg)

```mermaid
flowchart TD
 A["INPUT: manifest.csv with readable flags, labels, SHA-256 and duplicate cluster IDs; cfg.split and seed."]
 A --> N0["pd.read_csv(manifest); filter readable: Load metadata, not image pixels. / WHY: exclude unreadable files"]
 N0 --> N1["grouped_stratified_split(): Majority label per cluster -> seeded shuffle -> assign. / WHY: approximate class balance; no split clusters"]
 N1 --> N2["split_table(); check_no_leakage(): Count per class; compare path/hash/cluster sets. / WHY: detect direct overlap between subsets"]
 N2 --> N3["save_json(); plot_class_distribution(): Write report and chart; raise if overlap is detected. / WHY: inspect and reuse the partition"]
 N3 --> Z["OUTPUT: split.csv (relative paths + labels + hashes + clusters + subset); split_table.csv; split_report.json; chart."]
```

Next: baseline and improved both read the same split.csv; they are sibling training branches.

## 17. Inside step_baseline()

Learn a classical reference model and choose settings on validation only.

![Step diagram](assets/17_step_baseline.svg)

```mermaid
flowchart TD
 A["INPUT: split.csv + train/validation image files; cfg.baseline candidate list and feature settings."]
 A --> N0["_load_split(); feature_params(); _paths(): Select train/val rows and rebuild full image paths. / WHY: keep labels and images aligned"]
 N0 --> N1["features.extract_many() -> _one(): load_rgb -> extract_features -> NumPy Xtr / Xva. / WHY: convert pixels to fixed-length descriptors"]
 N1 --> N2["baseline.select_and_train(): make_classifier -> fit train -> predict val -> F1. / WHY: compare five fresh fitted pipelines fairly"]
 N2 --> N3["save_baseline(); compute_metrics(): Save winning fitted object and detailed val metrics. / WHY: reuse the model and explain its errors"]
 N3 --> Z["OUTPUT: model_baseline.joblib; baseline_val.json (selected, candidates, val_metrics, feature_dim, time)."]
```

Does not call check/split automatically. Does not use test rows or fit a CNN.

## 18. Inside step_improved()

Fine-tune a pretrained CNN; select its weights by validation performance.

![Step diagram](assets/18_step_improved.svg)

```mermaid
flowchart TD
 A["INPUT: split.csv + train/validation image files; cfg.improved; ImageNet weights on first pretrained construction."]
 A --> N0["set_seed(); get_device(); _load_split(): Set torch threads; choose CPU/CUDA; read classes. / WHY: establish repeatable setup"]
 N0 --> N1["datasets.make_loader(train / val): AerialDataset -> transforms -> DataLoader batches. / WHY: feed tensors and labels to the CNN"]
 N1 --> N2["cnn.build_model(); cnn.train_model(): New 5-class head; AdamW -> CE -> backward -> step. / WHY: adapt ImageNet weights to AIDER"]
 N2 --> N3["save_cnn(); plot_history(): Restore best val state; save state_dict and history. / WHY: keep best validation epoch, not merely last"]
 N3 --> Z["OUTPUT: model_improved.pt; improved_val.json; improved_history.csv; training-curve PNG; timings."]
```

Needs split, not model_baseline.joblib. Both models are needed before evaluate.

## 19. Inside step_evaluate()

Compare the already chosen models on the same held-out test partition.

![Step diagram](assets/19_step_evaluate.svg)

```mermaid
flowchart TD
 A["INPUT: Both saved model files + split.csv + test images; guard file checked before inference."]
 A --> N0["Check TEST_SET_USED.json; _load_split(): Unless force, stop if previously evaluated. Select test rows. / WHY: protect final evaluation from accidental reuse"]
 N0 --> N1["_baseline_test_probs(); _cnn_test_probs(): Load models; preprocess test images; predict scores. / WHY: make predictions without fitting"]
 N1 --> N2["compute_metrics(); plot_confusion(): argmax -> true vs predicted; record wrong paths. / WHY: report scores and inspect class confusions"]
 N2 --> N3["_time_inference(); save_json(): Time load/preprocess/predict per image; write guard. / WHY: compare latency and record test use"]
 N3 --> Z["OUTPUT: Both test JSONs; comparison/per-class/error CSVs; confusion PNGs; inference_time.json; guard; timings."]
```

robustness can reuse the chosen models. gallery uses the error CSV created here.

## 20. Inside step_robustness()

Measure sensitivity to fixed image changes without training again.

![Step diagram](assets/20_step_robustness.svg)

```mermaid
flowchart TD
 A["INPUT: Saved models + split.csv + original test images; blur radii, brightness factors, JPEG quality settings."]
 A --> N0["_load_split(); build conditions: Clean plus blur, brightness and JPEG variants. / WHY: use the same test identities per condition"]
 N0 --> N1["transforms.corruption_fn(condition,param): Return a PIL -> PIL corruption function. / WHY: simulate image degradation before descriptors/tensors"]
 N1 --> N2["_baseline_test_probs(); _cnn_test_probs(): Apply corruption -> preprocess -> predict -> metrics. / WHY: measure robustness of the saved models"]
 N2 --> N3["Subtract clean metric; to_csv(): acc_drop and macro_f1_drop = clean minus perturbed. / WHY: quantify change against each model baseline"]
 N3 --> Z["OUTPUT: robustness_test.csv; log; timing. No new model checkpoint or training updates."]
```

Uses test images again for fixed analysis; do not select/tune models from these test results.

## 21. Inside step_gallery()

Turn saved errors into small images a human can inspect.

![Step diagram](assets/21_step_gallery.svg)

```mermaid
flowchart TD
 A["INPUT: misclassified_test.csv from evaluate + the original images under data_root; gallery output path."]
 A --> N0["pd.read_csv(error list); groupby model: Select up to 40 error rows per model. / WHY: organise the two models separately"]
 N0 --> N1["load_rgb(data_root / rel_path): Read the original image from disk. / WHY: CSV paths alone cannot display pixels"]
 N1 --> N2["Image.thumbnail((128,128)): Preserve aspect ratio within the thumbnail limit. / WHY: keep a lightweight visual gallery"]
 N2 --> N3["Image.save(JPEG quality=80): Filename records true class and predicted class. / WHY: let you inspect and discuss individual mistakes"]
 N3 --> Z["OUTPUT: Small JPEGs under results/gallery/<model>/; function returns the gallery path."]
```

Does not run a model, compute new metrics or download missing originals.

## 22. SVM library, learning and scores

```mermaid
flowchart LR
 A["Image -> HSV/HOG vector"] --> B["Fitted StandardScaler: use train mean/std"]
 B --> C["SoftmaxSVC inherits sklearn.svm.SVC"]
 C --> D["10 one-vs-one class comparisons"]
 D --> E["decision_function: 5 aggregated scores"]
 E --> F["predict: argmax -> class"]
 E --> G["predict_proba: softmax -> display values"]
```

## 23. Five candidates and the object kept as best

```mermaid
flowchart TD
 A["Read candidate settings from cfg.baseline.candidates"] --> B["New Pipeline -> fit(Xtr,ytr)"]
 B --> C["predict(Xva) -> per-class F1 -> macro-F1"]
 C --> D{"First or higher score?"}
 D -->|Yes| E["best = fitted pipeline + result row"]
 D -->|No| F["Keep previous best object"]
 E --> G["Record candidate row; continue to next candidate"]
 F --> G
 G --> B
 G --> H["After five: return and save winning fitted pipeline"]
```

## 24. Macro-F1

```mermaid
flowchart LR
 A["True validation IDs + predicted IDs"] --> B["Compute precision/recall/F1 for each class"]
 B --> C["Mean of 5 class F1 scores with equal weights"]
 C --> D["Validation macro-F1: candidate selection metric"]
```

## Complete asset index

See the diagram catalogue in [the English guide](02_UNDERSTAND_THE_PROJECT_EN.md#diagram-catalogue) and the standalone `DIAGRAM_ATLAS_EN.pdf`. All current figures have English labels.
