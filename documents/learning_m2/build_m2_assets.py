"""Generate palette-matched charts and real Grad-CAM figures from results_team/ for FINAL_PRESENTATION_EN.typ."""
from __future__ import annotations

import json
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from functions.predict import Predictor  # noqa: E402

OUT = Path(__file__).resolve().parent / "assets"
OUT.mkdir(parents=True, exist_ok=True)

NAVY = "#102c46"
BLUE = "#1576b8"
TEAL = "#008779"
ORANGE = "#d57a18"
MUTED = "#53677a"
LIGHT = "#e6eef4"

plt.rcParams.update({
    "font.family": "sans-serif",
    "font.sans-serif": ["Arial", "DejaVu Sans"],
    "text.color": NAVY,
    "axes.labelcolor": NAVY,
    "xtick.color": NAVY,
    "ytick.color": NAVY,
    "axes.edgecolor": "#cbd6e0",
})


def make_variant_chart():
    v_base = json.loads((ROOT / "results_team/metrics/baseline_val.json").read_text())["selected"]["val_macro_f1"]
    v_m224 = json.loads((ROOT / "results_team/metrics/improved_val.json").read_text())["best_epoch"]["val_macro_f1"]
    v_eff = json.loads((ROOT / "results_team_effnet/metrics/improved_val.json").read_text())["best_epoch"]["val_macro_f1"]
    v_m160 = json.loads((ROOT / "results_team_160/metrics/improved_val.json").read_text())["best_epoch"]["val_macro_f1"]
    v_s7 = json.loads((ROOT / "results_team_seed7/metrics/improved_val.json").read_text())["best_epoch"]["val_macro_f1"]

    labels = [
        "Baseline: HSV+HOG+SVM (seed 42 · 31.0 MB)",
        "MobileNetV3-Small 160px (seed 42 · 6.2 MB)",
        "EfficientNet-B0 224px (seed 42 · 16.3 MB)",
        "MobileNetV3-Small 224px (seed 42 · 6.2 MB) [SELECTED]",
        "MobileNetV3-Small 224px (seed 7 · hold-out)",
    ]
    vals = [v_base, v_m160, v_eff, v_m224, v_s7]
    colors = [MUTED, BLUE, ORANGE, TEAL, "#2aa198"]

    fig, ax = plt.subplots(figsize=(9.2, 3.8), dpi=180)
    y = np.arange(len(labels))
    bars = ax.barh(y, vals, color=colors, height=0.58, edgecolor="none")
    ax.set_yticks(y, labels, fontsize=10.5)
    ax.set_xlim(0, 1.08)
    ax.set_xlabel("Validation Macro-F1 (higher is better)", fontsize=10.5, fontweight="bold")
    ax.grid(axis="x", linestyle="--", alpha=0.45, color="#b8c7d4")
    ax.set_axisbelow(True)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    for bar, v in zip(bars, vals):
        ax.text(v + 0.012, bar.get_y() + bar.get_height() / 2, f"{v:.4f}",
                va="center", ha="left", fontsize=10.5, fontweight="bold", color=NAVY)
    fig.tight_layout()
    fig.savefig(OUT / "variant_comparison.png", dpi=180)
    plt.close(fig)


def make_training_curve():
    h = pd.read_csv(ROOT / "results_team/metrics/improved_history.csv")
    best_row = h.loc[h["val_macro_f1"].idxmax()]

    fig, ax1 = plt.subplots(figsize=(7.6, 3.7), dpi=180)
    ax1.plot(h["epoch"], h["train_loss"], "o-", color=BLUE, linewidth=2.2, markersize=5.5, label="Train loss (weighted CE)")
    ax1.set_xlabel("Epoch", fontsize=10.5, fontweight="bold")
    ax1.set_ylabel("Weighted Cross-Entropy Loss", fontsize=10.5, color=BLUE, fontweight="bold")
    ax1.tick_params(axis="y", labelcolor=BLUE)
    ax1.set_xticks(h["epoch"])
    ax1.grid(axis="x", linestyle="--", alpha=0.35)
    ax1.spines["top"].set_visible(False)

    ax2 = ax1.twinx()
    ax2.plot(h["epoch"], h["val_macro_f1"], "s-", color=TEAL, linewidth=2.4, markersize=6, label="Validation macro-F1")
    ax2.axvline(best_row["epoch"], color=ORANGE, linestyle="--", linewidth=1.6, alpha=0.85)
    ax2.scatter([best_row["epoch"]], [best_row["val_macro_f1"]], color=ORANGE, s=75, zorder=5)
    ax2.annotate(
        f"Best: Ep {int(best_row['epoch'])} ({best_row['val_macro_f1']:.4f})",
        xy=(best_row["epoch"], best_row["val_macro_f1"]),
        xytext=(best_row["epoch"] - 4.3, best_row["val_macro_f1"] - 0.048),
        fontsize=9.8, fontweight="bold", color=ORANGE,
        arrowprops=dict(arrowstyle="->", color=ORANGE, lw=1.4),
    )
    ax2.set_ylabel("Validation Macro-F1", fontsize=10.5, color=TEAL, fontweight="bold")
    ax2.tick_params(axis="y", labelcolor=TEAL)
    ax2.set_ylim(0.75, 0.99)
    ax2.spines["top"].set_visible(False)

    lines1, labels1 = ax1.get_legend_handles_labels()
    lines2, labels2 = ax2.get_legend_handles_labels()
    ax1.legend(lines1 + lines2, labels1 + labels2, loc="center right", frameon=True, facecolor="white", fontsize=9.5)
    fig.tight_layout()
    fig.savefig(OUT / "training_curve_clean.png", dpi=180)
    plt.close(fig)


def make_per_class_f1():
    df = pd.read_csv(ROOT / "results_team/metrics/per_class_test.csv")
    order = ["collapsed_building", "fire", "flooded_areas", "traffic_incident", "normal"]
    pretty = ["Collapsed\nbuilding", "Fire", "Flooded\narea", "Traffic\nincident", "Normal\nscene"]
    b = df[df.model == "baseline"].set_index("class").loc[order, "f1"].values
    i = df[df.model == "improved"].set_index("class").loc[order, "f1"].values

    x = np.arange(len(order))
    w = 0.36
    fig, ax = plt.subplots(figsize=(8.8, 3.8), dpi=180)
    b1 = ax.bar(x - w / 2, b, w, label="Baseline (HSV+HOG+SVM)", color=BLUE, alpha=0.85)
    b2 = ax.bar(x + w / 2, i, w, label="Improved (MobileNetV3-Small)", color=TEAL)
    ax.set_xticks(x, pretty, fontsize=10.5)
    ax.set_ylim(0, 1.18)
    ax.set_ylabel("Held-Out Test F1 Score", fontsize=10.5, fontweight="bold")
    ax.grid(axis="y", linestyle="--", alpha=0.45, color="#b8c7d4")
    ax.set_axisbelow(True)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    for bars in (b1, b2):
        for bar in bars:
            v = bar.get_height()
            ax.text(bar.get_x() + bar.get_width() / 2, v + 0.018, f"{v:.3f}",
                    ha="center", va="bottom", fontsize=9.2, fontweight="bold", color=NAVY)
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, 1.06), ncol=2, frameon=True, facecolor="white", fontsize=10)
    fig.tight_layout()
    fig.savefig(OUT / "per_class_f1_comparison.png", dpi=180)
    plt.close(fig)


def make_robustness_chart():
    df = pd.read_csv(ROOT / "results_team/metrics/robustness_test.csv")
    cond_keys = [
        ("clean", None, "Clean"),
        ("jpeg", 30.0, "JPEG\nq=30"),
        ("brightness", 0.5, "Dark\n×0.5"),
        ("gaussian_blur", 1.5, "Blur\nr=1.5"),
        ("brightness", 1.5, "Bright\n×1.5"),
        ("jpeg", 10.0, "JPEG\nq=10"),
        ("gaussian_blur", 3.0, "Blur\nr=3.0"),
    ]
    def lookup(model, cond, param):
        sub = df[(df.model == model) & (df.condition == cond)]
        if param is not None:
            sub = sub[sub.param == param]
        return float(sub["macro_f1"].iloc[0])

    labels = [c[2] for c in cond_keys]
    b = [lookup("baseline", c[0], c[1]) for c in cond_keys]
    i = [lookup("improved", c[0], c[1]) for c in cond_keys]

    x = np.arange(len(labels))
    w = 0.36
    fig, ax = plt.subplots(figsize=(9.2, 3.6), dpi=180)
    b1 = ax.bar(x - w / 2, b, w, label="Baseline (HSV+HOG+SVM)", color=BLUE, alpha=0.82)
    b2 = ax.bar(x + w / 2, i, w, label="Improved (MobileNetV3-Small)", color=TEAL)
    ax.set_xticks(x, labels, fontsize=10)
    ax.set_ylim(0, 1.09)
    ax.set_ylabel("Held-Out Test Macro-F1", fontsize=10.5, fontweight="bold")
    ax.grid(axis="y", linestyle="--", alpha=0.45, color="#b8c7d4")
    ax.set_axisbelow(True)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    for bars in (b1, b2):
        for bar in bars:
            v = bar.get_height()
            ax.text(bar.get_x() + bar.get_width() / 2, v + 0.015, f"{v:.2f}",
                    ha="center", va="bottom", fontsize=8.8, fontweight="bold", color=NAVY)
    ax.legend(loc="lower right", frameon=True, facecolor="white", fontsize=9.8)
    fig.tight_layout()
    fig.savefig(OUT / "robustness_comparison.png", dpi=180)
    plt.close(fig)


def make_gradcam_panels():
    pred = Predictor(ROOT / "models_team/model_improved.pt", "improved")
    split = pd.read_csv(ROOT / "results_team/splits/split.csv")
    te = split[split.split == "test"].reset_index(drop=True)
    mis = pd.read_csv(ROOT / "results_team/metrics/misclassified_test.csv")
    wrong_paths = set(mis[mis.model == "improved"]["rel_path"])
    data_root = ROOT / "local_data/AIDER"

    # 1. Correct emergency predictions with Grad-CAM (one per emergency class)
    classes = ["collapsed_building", "fire", "flooded_areas", "traffic_incident"]
    titles = ["Collapsed building", "Fire", "Flooded area", "Traffic incident"]
    fig, axes = plt.subplots(2, 4, figsize=(10.5, 4.9), dpi=180)
    for col, (cls, ttl) in enumerate(zip(classes, titles)):
        cand = te[(te.label == cls) & (~te.rel_path.isin(wrong_paths))].iloc[0]
        im = Image.open(data_root / cand.rel_path).convert("RGB")
        r = pred.predict(im)
        cam = pred.explain_gradcam(im)
        axes[0, col].imshow(im)
        axes[0, col].set_title(f"{ttl}\n(held-out test)", fontsize=10, fontweight="bold", color=NAVY)
        axes[0, col].axis("off")
        axes[1, col].imshow(cam)
        axes[1, col].set_title(f"Pred: {r['label'].replace('_', ' ')}\nscore = {r['score']:.3f}", fontsize=9.5, color=TEAL, fontweight="bold")
        axes[1, col].axis("off")
    fig.tight_layout(pad=0.8)
    fig.savefig(OUT / "gradcam_correct_panel.png", dpi=180)
    plt.close(fig)

    # 2. High-confidence failure cases with Grad-CAM (shows why scores are uncalibrated)
    err_picks = [
        ("fire/fire_image0159.jpg", "FN (most critical)"),
        ("normal/normal_image2384.jpg", "FP (normal → traffic)"),
        ("traffic_incident/traffic_incident_image0246.jpg", "Emergency confusion"),
    ]
    fig, axes = plt.subplots(2, 3, figsize=(8.8, 4.7), dpi=180)
    imp_mis = mis[mis.model == "improved"].set_index("rel_path")
    for col, (rp, tag) in enumerate(err_picks):
        row = imp_mis.loc[rp]
        im = Image.open(data_root / rp).convert("RGB")
        cam = pred.explain_gradcam(im)
        axes[0, col].imshow(im)
        axes[0, col].set_title(f"{tag}\nTrue: {row['true'].replace('_', ' ')}", fontsize=9.8, fontweight="bold", color=ORANGE)
        axes[0, col].axis("off")
        axes[1, col].imshow(cam)
        axes[1, col].set_title(f"Pred: {row['pred'].replace('_', ' ')} ({row['score_pred']:.4f})", fontsize=9.5, fontweight="bold", color=NAVY)
        axes[1, col].axis("off")
    fig.tight_layout(pad=0.8)
    fig.savefig(OUT / "gradcam_errors_panel.png", dpi=180)
    plt.close(fig)


if __name__ == "__main__":
    make_variant_chart()
    make_training_curve()
    make_per_class_f1()
    make_robustness_chart()
    make_gradcam_panels()
    print("Generated all M2/Final slide visual assets in", OUT)
