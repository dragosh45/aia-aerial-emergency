"""Evaluation metrics and figures: accuracy, macro-F1, per-class P/R/F1, confusion matrix, class distribution."""
from __future__ import annotations

from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
import pandas as pd  # noqa: E402
from sklearn.metrics import accuracy_score, confusion_matrix, f1_score, precision_recall_fscore_support  # noqa: E402


def compute_metrics(y_true, y_pred, classes: list[str]) -> dict:
    """Accuracy, macro-F1 and per-class precision/recall/F1/support."""
    labels = list(range(len(classes)))
    p, r, f, s = precision_recall_fscore_support(y_true, y_pred, labels=labels, zero_division=0)
    return {
        "n": int(len(y_true)),
        "accuracy": float(accuracy_score(y_true, y_pred)),
        "macro_f1": float(f1_score(y_true, y_pred, labels=labels, average="macro", zero_division=0)),
        "per_class": {c: {"precision": float(p[i]), "recall": float(r[i]), "f1": float(f[i]), "support": int(s[i])}
                      for i, c in enumerate(classes)},
        "confusion_matrix": confusion_matrix(y_true, y_pred, labels=labels).tolist(),
    }


def per_class_table(metrics: dict, model_name: str) -> pd.DataFrame:
    """Flatten per-class metrics into a DataFrame."""
    rows = [{"model": model_name, "class": c, **v} for c, v in metrics["per_class"].items()]
    return pd.DataFrame(rows)


def plot_confusion(cm, classes, path, title: str) -> None:
    """Save confusion matrix (counts + row-normalised) as PNG."""
    cm = np.asarray(cm)
    norm = cm / np.maximum(cm.sum(1, keepdims=True), 1)
    fig, axes = plt.subplots(1, 2, figsize=(13, 5.5))
    for ax, mat, ttl, fmt in [(axes[0], cm, "counts", "d"), (axes[1], norm, "row-normalised (recall)", ".2f")]:
        im = ax.imshow(mat, cmap="Blues")
        ax.set_xticks(range(len(classes)), classes, rotation=35, ha="right")
        ax.set_yticks(range(len(classes)), classes)
        ax.set_xlabel("predicted")
        ax.set_ylabel("true")
        ax.set_title(f"{title} - {ttl}")
        thr = mat.max() / 2 if mat.max() else 0.5
        for i in range(mat.shape[0]):
            for j in range(mat.shape[1]):
                ax.text(j, i, format(mat[i, j], fmt), ha="center", va="center",
                        color="white" if mat[i, j] > thr else "black", fontsize=9)
        fig.colorbar(im, ax=ax, fraction=0.046)
    fig.tight_layout()
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(path, dpi=120)
    plt.close(fig)


def plot_class_distribution(split_df: pd.DataFrame, path) -> None:
    """Bar chart of image counts per class and split."""
    t = pd.crosstab(split_df["label"], split_df["split"]).reindex(columns=["train", "val", "test"], fill_value=0)
    ax = t.plot(kind="bar", figsize=(9, 5), rot=25)
    ax.set_ylabel("images")
    ax.set_title("Class distribution per split")
    for c in ax.containers:
        ax.bar_label(c, fontsize=8)
    plt.tight_layout()
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    plt.savefig(path, dpi=120)
    plt.close()


def plot_history(history: list[dict], path) -> None:
    """Training loss and validation macro-F1 per epoch."""
    h = pd.DataFrame(history)
    fig, ax1 = plt.subplots(figsize=(7, 4))
    ax1.plot(h["epoch"], h["train_loss"], "o-", label="train loss")
    ax1.set_xlabel("epoch")
    ax1.set_ylabel("train loss")
    ax2 = ax1.twinx()
    ax2.plot(h["epoch"], h["val_macro_f1"], "s-", color="tab:orange", label="val macro-F1")
    ax2.set_ylabel("val macro-F1")
    fig.legend(loc="lower center", ncol=2)
    fig.tight_layout()
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(path, dpi=120)
    plt.close(fig)
