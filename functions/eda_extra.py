"""W5 extra exploratory data analysis (EDA): 5-class sample grid and image-size histograms.

Reads results_team/data_checks/manifest.csv and local_data/AIDER (no training, no test leakage).
Run: python functions/eda_extra.py
"""
from __future__ import annotations

from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "documents" / "report" / "figures"
OUT.mkdir(parents=True, exist_ok=True)

NAVY = "#102c46"
BLUE = "#1576b8"
TEAL = "#008779"


def make_class_grid(manifest_csv: Path, data_root: Path, out_path: Path) -> Path:
    """Save a 1x5 strip of actual AIDER training images (one per class) with counts and attribution."""
    df = pd.read_csv(manifest_csv)
    split = pd.read_csv(ROOT / "results_team/splits/split.csv")
    tr = split[split.split == "train"]
    counts = df["label"].value_counts().to_dict()
    classes = [
        ("collapsed_building", "Collapsed building"),
        ("fire", "Fire"),
        ("flooded_areas", "Flooded areas"),
        ("normal", "Normal scene"),
        ("traffic_incident", "Traffic incident"),
    ]
    fig, axes = plt.subplots(1, 5, figsize=(11.0, 2.55), dpi=180)
    for ax, (cls, pretty) in zip(axes, classes):
        rp = tr[tr.label == cls].iloc[0]["rel_path"]
        im = Image.open(data_root / rp).convert("RGB")
        ax.imshow(im)
        ax.set_title(f"{pretty}\n(n = {counts.get(cls, 0):,})", fontsize=9.5, fontweight="bold", color=NAVY)
        ax.set_xlabel(f"{im.width}×{im.height} px", fontsize=8.2, color="#53677a")
        ax.set_xticks([])
        ax.set_yticks([])
        for sp in ax.spines.values():
            sp.set_edgecolor("#cbd6e0")
    fig.suptitle("Representative AIDER training images (source: Kyrkou, Zenodo doi:10.5281/zenodo.3888300)",
                 fontsize=9.5, color="#53677a", y=0.99)
    fig.tight_layout(rect=[0, 0, 1, 0.93])
    fig.savefig(out_path, dpi=180)
    plt.close(fig)
    return out_path


def make_size_histograms(manifest_csv: Path, out_path: Path) -> Path:
    """Plot width and height histograms of all readable AIDER images (capped at 99th pct for clarity)."""
    df = pd.read_csv(manifest_csv)
    ok = df[df["readable"]].copy()
    w_cap = int(ok["width"].quantile(0.99))
    h_cap = int(ok["height"].quantile(0.99))

    fig, axes = plt.subplots(1, 2, figsize=(9.2, 3.2), dpi=180)
    for ax, col, cap, color, title in [
        (axes[0], "width", w_cap, BLUE, f"Image Width Distribution (median = {int(ok['width'].median())} px)"),
        (axes[1], "height", h_cap, TEAL, f"Image Height Distribution (median = {int(ok['height'].median())} px)"),
    ]:
        vals = ok[col].clip(upper=cap)
        ax.hist(vals, bins=35, color=color, alpha=0.85, edgecolor="white", linewidth=0.5)
        ax.axvline(ok[col].median(), color="#d57a18", linestyle="--", linewidth=1.8,
                   label=f"Median: {int(ok[col].median())} px")
        ax.set_title(title, fontsize=10, fontweight="bold", color=NAVY)
        ax.set_xlabel(f"Pixels (clipped at 99th pct = {cap} px; max = {int(ok[col].max())} px)", fontsize=8.8)
        ax.set_ylabel("Number of images", fontsize=9.2)
        ax.grid(axis="y", linestyle="--", alpha=0.4)
        ax.spines["top"].set_visible(False)
        ax.spines["right"].set_visible(False)
        ax.legend(fontsize=8.8, frameon=True, facecolor="white")
    fig.tight_layout()
    fig.savefig(out_path, dpi=180)
    plt.close(fig)
    return out_path


if __name__ == "__main__":
    man = ROOT / "results_team/data_checks/manifest.csv"
    data_root = ROOT / "local_data/AIDER"
    p1 = make_class_grid(man, data_root, OUT / "class_examples_grid.png")
    p2 = make_size_histograms(man, OUT / "image_size_histograms.png")
    print("Wrote:", p1, "and", p2)
