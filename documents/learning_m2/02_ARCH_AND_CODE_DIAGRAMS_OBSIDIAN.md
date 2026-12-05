# Architecture & Code-Flow Diagrams — Gate M2 & Final Defence (`Obsidian + Mermaid`)

> **How to use in Obsidian Excalidraw (Stage 7 SOP):**
> Copy any `mermaid` block below → open an `.excalidraw.md` canvas in Obsidian → press `Cmd + P` → run **`Excalidraw: Insert Mermaid diagram`** (Pele v3 auto-layout) → optionally attach clickable Obsidian wikilinks (listed beneath each diagram) so every box jumps straight to the corresponding Python function.

---

## 1. System Context & Safety-Supervisor Architecture (`Fișa disciplinei` §9.6)

This diagram answers the mandatory exam criterion in **Fișa disciplinei §9.6**: *where an AI component fits in a robotic/drone system and why a safety supervisor and certified control level are required*.

```mermaid
flowchart LR
    subgraph Drone["Physical Platform (Future Integration — Out of Semester Hardware Scope)"]
        CAM["RGB Aerial Camera<br/>(Frames + Timestamp + GPS)"]
        FC["Certified Flight Controller<br/>(PX4 / Autopilot — Deterministic Control Loop)"]
        SAFE["Safety Supervisor Layer<br/>(Geofence, Battery, Comms Failsafe, Override)"]
        FC <--> SAFE
    end

    subgraph AI["AI Perception Module (Our Semester Contribution — Non-Safety-Critical)"]
        PRE["Deterministic Preprocessing<br/>(eval_transform: Resize 224x224 + ImageNet Norm)"]
        CNN["Fine-Tuned CNN Classifier<br/>(MobileNetV3-Small / EfficientNet-B0)"]
        XAI["Grad-CAM Explainability<br/>(features[-1] Forward/Backward Hooks)"]
        PRE --> CNN --> XAI
    end

    subgraph Human["Operator Triage & Decision Layer (Human-in-the-Loop)"]
        UI["Gradio Prototype UI (app/app.py)<br/>Top-5 Softmax Scores + Grad-CAM + Latency"]
        WARN["Explicit Safety Warning<br/>(Scores are uncalibrated; NOT operational)"]
        OP["Human Emergency Operator<br/>(Verifies Visual Evidence & Decides Action)"]
        UI --> WARN --> OP
    end

    CAM -->|"RGB Frame"| PRE
    XAI -->|"Predicted Class + Scores + Heatmap"| UI
    OP -.->|"Manual Mission Command (Never Direct AI Actuation)"| SAFE
```

**Clickable Obsidian links:** `[[app/app.py#build_demo]]`, `[[functions/predict.py#Predictor]]`, `[[functions/predict.py#explain_gradcam]]`, `[[functions/transforms.py#eval_transform]]`.

**Why the AI never drives flight actuators directly:**
1. Softmax scores are **uncalibrated** (even high-confidence predictions ≥ 0.90 can be wrong).
2. Domain shift (night, fog, blur, heavy compression, unseen camera altitude) degrades classification performance without triggering a deterministic fault.
3. Flight safety requires deterministic, certifiable control laws (PX4 / safety supervisor); the AI is strictly an **advisory perception triage component** feeding a human operator.

---

## 2. End-to-End Reproducible Pipeline & Test-Set Protection (`main.py` → `functions/pipeline.py`)

```mermaid
flowchart TD
    CFG["YAML Config<br/>(configs/config_team*.yaml · seed, paths, hyperparams)"] --> MAIN["main.py :: main()"]
    MAIN --> D["1. step_download()<br/>AIDER.zip + MD5 check"]
    D --> C["2. step_check()<br/>manifest.csv + SHA-256 + pHash<=4 UnionFind"]
    C --> S["3. step_split()<br/>grouped_stratified_split() -> split.csv (70/15/15)"]

    S -->|"Train (4506) + Val (965)"| B["4a. step_baseline()<br/>HSV(32) + HOG(1764) -> 5 sklearn candidates"]
    S -->|"Train (4506) + Val (965)"| I1["4b. step_improved() — Variant 1<br/>MobileNetV3-Small (224px, seed 42)"]
    S -->|"Train (4506) + Val (965)"| I2["4c. step_improved() — Variant 2<br/>EfficientNet-B0 (224px, seed 42)"]
    S -->|"Train (4506) + Val (965)"| I3["4d. step_improved() — Variant 3<br/>MobileNetV3-Small (160px, seed 42)"]
    S -.->|"Alt Split (seed 7)"| I4["4e. step_improved() — Variant 4<br/>MobileNetV3-Small (224px, seed 7)"]

    B --> SEL["Validation Model Selection Gate<br/>(Compare strictly on Val Macro-F1 — ZERO Test Leakage)"]
    I1 & I2 & I3 & I4 --> SEL

    SEL -->|"Freeze Best Baseline + Best CNN"| EVAL["5. step_evaluate() [GUARDED: RUN ONCE]<br/>Checks TEST_SET_USED.json -> 962 Held-Out Test Images"]
    EVAL --> ROB["6. step_robustness()<br/>Gaussian Blur, Brightness, JPEG Perturbations"]
    EVAL --> GAL["7. step_gallery()<br/>misclassified_test.csv -> Visual Error Thumbnails"]
    EVAL --> APP["8. app/app.py<br/>Local Offline Gradio Demo + Grad-CAM"]
```

**Clickable Obsidian links:** `[[main.py#main]]`, `[[functions/pipeline.py#step_check]]`, `[[functions/pipeline.py#step_split]]`, `[[functions/pipeline.py#step_baseline]]`, `[[functions/pipeline.py#step_improved]]`, `[[functions/pipeline.py#step_evaluate]]`, `[[functions/pipeline.py#step_robustness]]`, `[[functions/pipeline.py#step_gallery]]`.

---

## 3. Inside `functions/cnn.py`: Transfer Learning, Class-Weighted Loss & Early Stopping

```mermaid
flowchart TD
    IN["split.csv + local_data/AIDER<br/>Train: 4,506 imgs · Val: 965 imgs"] --> DS["datasets.py :: make_loader()<br/>RAM Cache + AerialDataset"]
    DS --> TF1["train_transform(size)<br/>RandomResizedCrop, H/V Flip, Rot 15 deg, ColorJitter, ImageNet Norm"]
    DS --> TF2["eval_transform(size)<br/>Deterministic Resize + ImageNet Norm"]

    ARCH["cnn.py :: build_model(arch, 5, pretrained=True)"] --> M1["mobilenet_v3_small:<br/>Replace classifier[3] -> Linear(1024, 5)"]
    ARCH --> M2["efficientnet_b0:<br/>Replace classifier[1] -> Linear(1280, 5)"]

    M1 & M2 --> OPT["Full Fine-Tuning Setup<br/>• class_weights(): w_c = N / (5 * N_c)<br/>• CrossEntropyLoss(weight=w)<br/>• AdamW(lr=5e-4, weight_decay=1e-4)<br/>• CosineAnnealingLR(T_max=15)"]

    TF1 --> LOOP["Epoch Loop (1 .. 15)<br/>Batch x [B,3,H,W] -> logits [B,5]<br/>zero_grad() -> loss.backward() -> opt.step()"]
    OPT --> LOOP

    LOOP --> VAL["End-of-Epoch Validation<br/>model.eval() + torch.no_grad()<br/>predict_loader(val_loader) -> Val Macro-F1"]
    TF2 --> VAL

    VAL --> CHK{"val_macro_f1 > best_f1?"}
    CHK -- "Yes" --> SAVE["best_state = deepcopy(state_dict)<br/>bad_epochs = 0"]
    CHK -- "No" --> BAD["bad_epochs += 1"]
    BAD --> STOP{"bad_epochs >= patience (4)?"}
    STOP -- "No" --> LOOP
    SAVE --> LOOP
    STOP -- "Yes (or Epoch 15)" --> RESTORE["Restore best_state -> save_cnn(.pt)<br/>Write improved_val.json + improved_history.csv + curve PNG"]
```

**Clickable Obsidian links:** `[[functions/cnn.py#build_model]]`, `[[functions/cnn.py#class_weights]]`, `[[functions/cnn.py#train_model]]`, `[[functions/cnn.py#predict_loader]]`, `[[functions/cnn.py#save_cnn]]`, `[[functions/datasets.py#make_loader]]`, `[[functions/transforms.py#train_transform]]`.

---

## 4. Baseline vs. Improved CNN: Feature Extraction & Decision Boundary Comparison

```mermaid
flowchart LR
    IMG["Input Aerial RGB Image<br/>(Arbitrary W x H)"] --> B1 & C1

    subgraph Base["Classical Baseline (M1 — Fixed Hand-Crafted Features)"]
        B1["Resize 128x128 RGB"] --> B2["HSV Histogram (16+8+8 = 32-D)<br/>Global colour proportions (no spatial layout)"]
        B1 --> B3["Grayscale HOG (7x7x4x9 = 1,764-D)<br/>Fixed 16x16 cell edge orientations"]
        B2 & B3 --> B4["Concatenate [1,796-D] -> StandardScaler"]
        B4 --> B5["Balanced RBF-SVM (C=1.0)<br/>10 One-vs-One Margins -> SoftmaxSVC"]
    end

    subgraph Deep["Improved CNN (M2 — Learned Hierarchical Representations)"]
        C1["Resize 224x224 + ImageNet Norm"] --> C2["Early Conv Layers (112x112 x 16ch)<br/>Learned edges, flames, colour gradients"]
        C2 --> C3["Inverted Residual + SE Blocks<br/>Multi-scale textures (rubble, water, roads, smoke)"]
        C3 --> C4["Deep Feature Maps (7x7 x 576ch)<br/>Global Average Pooling -> 576-D embedding"]
        C4 --> C5["Linear Classification Head -> 5 Logits -> Softmax"]
    end

    B5 --> OUT["Same 5 AIDER Classes + Same 962 Held-Out Test Split<br/>Compare Macro-F1, Per-Class Recall, Latency & Size"]
    C5 --> OUT
```

**Clickable Obsidian links:** `[[functions/features.py#extract_features]]`, `[[functions/baseline.py#select_and_train]]`, `[[functions/cnn.py#build_model]]`.

---

## 5. Offline Gradio Demo & Grad-CAM Explainability Sequence (`app/app.py`)

```mermaid
sequenceDiagram
    participant Op as Human Operator (Browser)
    participant UI as Gradio App (app/app.py)
    participant Pred as Predictor (functions/predict.py)
    participant CNN as Saved Checkpoint (.pt on CPU)

    Note over UI,CNN: Startup (once, offline — no internet needed)
    UI->>Pred: resolve_model_path() -> Predictor(path, kind)
    Pred->>CNN: load_cnn(path, device="cpu") + model.eval()

    Note over Op,CNN: Per-Image Triage Request (~11 ms inference)
    Op->>UI: Upload aerial RGB image + click "Clasifica imaginea"
    UI->>Pred: predict(pil_img)
    Pred->>Pred: eval_transform(224) -> Tensor [1,3,224,224]
    Pred->>CNN: Forward pass (torch.no_grad) -> 5 logits -> softmax
    CNN-->>Pred: Class probabilities + argmax label + latency_ms
    opt Grad-CAM Enabled (CNN only)
        UI->>Pred: explain_gradcam(pil_img)
        Pred->>CNN: Hook features[-1] forward + backward on winning logit
        CNN-->>Pred: Gradients [C,7,7] & Activations [C,7,7]
        Pred->>Pred: Channel-weighted ReLU CAM -> bilinear resize -> inferno overlay
    end
    Pred-->>UI: Probabilities + Grad-CAM PIL image + safety warning
    UI-->>Op: Display class, top-5 bars, Grad-CAM heatmap & warning
    Note over Op: Human reviews heatmap + raw image and makes final decision
```

**Clickable Obsidian links:** `[[app/app.py#resolve_model_path]]`, `[[app/app.py#build_demo]]`, `[[functions/predict.py#predict]]`, `[[functions/predict.py#explain_gradcam]]`.
