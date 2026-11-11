"""Improved model: transfer learning with a lightweight ImageNet CNN, class-weighted loss, early stopping on val macro-F1."""
from __future__ import annotations

import copy
import time

import numpy as np
import torch
from sklearn.metrics import f1_score
from torch import nn
from torchvision import models


def build_model(arch: str, num_classes: int, pretrained: bool = True) -> nn.Module:
    """Create MobileNetV3-Small or EfficientNet-B0 and replace the last layer with num_classes outputs."""
    if arch == "mobilenet_v3_small":
        m = models.mobilenet_v3_small(weights=models.MobileNet_V3_Small_Weights.IMAGENET1K_V1 if pretrained else None)
        # LEARNING: keep pretrained visual layers; this NEW layer starts randomly.
        m.classifier[3] = nn.Linear(m.classifier[3].in_features, num_classes)
    elif arch == "efficientnet_b0":
        m = models.efficientnet_b0(weights=models.EfficientNet_B0_Weights.IMAGENET1K_V1 if pretrained else None)
        m.classifier[1] = nn.Linear(m.classifier[1].in_features, num_classes)
    else:
        raise ValueError(f"Unknown architecture {arch}")
    return m


def get_device(name: str = "auto") -> torch.device:
    """'auto' -> cuda if available else cpu."""
    if name == "auto":
        return torch.device("cuda" if torch.cuda.is_available() else "cpu")
    return torch.device(name)


def class_weights(labels: list[int], num_classes: int) -> torch.Tensor:
    """Inverse-frequency weights n / (k * n_c) (same formula as sklearn 'balanced')."""
    counts = np.bincount(np.asarray(labels), minlength=num_classes).astype(np.float64)
    counts[counts == 0] = 1
    return torch.tensor(len(labels) / (num_classes * counts), dtype=torch.float32)


@torch.no_grad()
def predict_loader(model: nn.Module, loader, device) -> tuple[np.ndarray, np.ndarray]:
    """Return (probabilities [n, k], true labels [n]) for a DataLoader."""
    model.eval()
    probs, ys = [], []
    for x, y in loader:
        probs.append(torch.softmax(model(x.to(device)), 1).cpu().numpy())
        ys.append(np.asarray(y))
    return np.concatenate(probs), np.concatenate(ys)


def train_model(model, train_loader, val_loader, num_classes, epochs, patience, lr, weight_decay, device,
                logger=None) -> tuple[nn.Module, list[dict]]:
    """Fine-tune the whole network with AdamW + cosine LR; keep the weights with best val macro-F1."""
    model.to(device)
    w = class_weights(train_loader.dataset.labels, num_classes).to(device)
    criterion = nn.CrossEntropyLoss(weight=w)
    # All parameters are passed to AdamW: full fine-tuning, no frozen backbone.
    opt = torch.optim.AdamW(model.parameters(), lr=lr, weight_decay=weight_decay)
    sched = torch.optim.lr_scheduler.CosineAnnealingLR(opt, T_max=max(epochs, 1))
    best_f1, best_state, bad, history = -1.0, None, 0, []
    for ep in range(1, epochs + 1):
        t0 = time.perf_counter()
        model.train()
        tot, n = 0.0, 0
        for x, y in train_loader:
            x, y = x.to(device), torch.as_tensor(y).to(device)
            # A batch contains images [B,3,H,W] and true class IDs [B].
            # Clear old gradients so batches do not accidentally accumulate them.
            opt.zero_grad()
            # Forward: image tensors -> five logits each. CE compares logits with y.
            loss = criterion(model(x), y)
            # Backprop computes how the loss changes with every trainable parameter.
            loss.backward()
            # AdamW uses those gradients to update the weights.
            opt.step()
            tot += loss.item() * len(y)
            n += len(y)
        sched.step()
        # Evaluation uses eval() + no_grad(): validation does not update weights.
        p, yv = predict_loader(model, val_loader, device)
        f1 = f1_score(yv, p.argmax(1), average="macro")
        acc = float((p.argmax(1) == yv).mean())
        rec = {"epoch": ep, "train_loss": tot / max(n, 1), "val_acc": acc, "val_macro_f1": float(f1),
               "seconds": round(time.perf_counter() - t0, 1)}
        history.append(rec)
        if logger:
            logger.info(f"epoch {ep}: loss={rec['train_loss']:.4f} val_acc={acc:.4f} val_macroF1={f1:.4f} "
                        f"({rec['seconds']} s)")
        if f1 > best_f1:
            best_f1, best_state, bad = f1, copy.deepcopy(model.state_dict()), 0
        else:
            bad += 1
            if bad >= patience:
                if logger:
                    logger.info(f"early stopping at epoch {ep} (best val macro-F1={best_f1:.4f})")
                break
    # Return best validation weights, even if later training epochs were worse.
    model.load_state_dict(best_state)
    return model, history


def save_cnn(model, arch, classes, image_size, path) -> None:
    """Save state_dict + metadata needed to rebuild the model."""
    torch.save({"state_dict": model.state_dict(), "arch": arch, "classes": classes, "image_size": image_size}, path)


def load_cnn(path, device="cpu") -> tuple[nn.Module, dict]:
    """Rebuild the network (no ImageNet download needed) and load saved weights."""
    ck = torch.load(path, map_location=device, weights_only=False)
    m = build_model(ck["arch"], len(ck["classes"]), pretrained=False)
    m.load_state_dict(ck["state_dict"])
    m.eval()
    return m.to(device), ck
