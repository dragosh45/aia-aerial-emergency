"""W11 calibration analysis: Expected Calibration Error (ECE) and reliability diagram on validation/test.

Quantifies softmax overconfidence without changing model weights or re-tuning hyperparameters.
Run: python functions/calibration.py
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from functions import cnn  # noqa: E402
from functions.datasets import make_loader  # noqa: E402
from functions.utils import load_config  # noqa: E402


def compute_ece(probs: np.ndarray, y_true: np.ndarray, n_bins: int = 10) -> dict:
    """Compute top-label Expected Calibration Error (ECE) and per-bin accuracy/confidence."""
    conf = probs.max(axis=1)
    pred = probs.argmax(axis=1)
    correct = (pred == y_true).astype(np.float64)
    edges = np.linspace(0.0, 1.0, n_bins + 1)
    bins = []
    ece = 0.0
    n = len(y_true)
    for i in range(n_bins):
        lo, hi = edges[i], edges[i + 1]
        mask = (conf >= lo) & (conf <= hi if i == n_bins - 1 else conf < hi)
        cnt = int(mask.sum())
        if cnt > 0:
            acc_b = float(correct[mask].mean())
            conf_b = float(conf[mask].mean())
            ece += (cnt / n) * abs(acc_b - conf_b)
        else:
            acc_b, conf_b = None, None
        bins.append({"bin_lo": round(float(lo), 2), "bin_hi": round(float(hi), 2),
                     "count": cnt, "avg_acc": acc_b, "avg_conf": conf_b})
    wrong_mask = pred != y_true
    wrong_ge_90 = int((conf[wrong_mask] >= 0.90).sum())
    return {
        "n": int(n),
        "accuracy": float(correct.mean()),
        "avg_confidence": float(conf.mean()),
        "ece": float(ece),
        "n_errors": int(wrong_mask.sum()),
        "n_errors_conf_ge_0_90": wrong_ge_90,
        "bins": bins,
    }


def plot_reliability(val_cal: dict, test_cal: dict, out_path: Path) -> Path:
    """Plot side-by-side reliability diagrams (validation and held-out test) with ECE annotations."""
    fig, axes = plt.subplots(1, 2, figsize=(9.2, 3.8), dpi=180)
    for ax, cal, title, color in [
        (axes[0], val_cal, f"Validation Set (n={val_cal['n']}, ECE={val_cal['ece']:.4f})", "#1576b8"),
        (axes[1], test_cal, f"Held-Out Test Set (n={test_cal['n']}, ECE={test_cal['ece']:.4f})", "#008779"),
    ]:
        xs, ys, widths = [], [], []
        for b in cal["bins"]:
            mid = 0.5 * (b["bin_lo"] + b["bin_hi"])
            xs.append(mid)
            ys.append(b["avg_acc"] if b["avg_acc"] is not None else 0.0)
            widths.append(b["bin_hi"] - b["bin_lo"] - 0.015)
        ax.plot([0, 1], [0, 1], "--", color="#53677a", linewidth=1.4, label="Perfect calibration")
        ax.bar(xs, ys, width=widths, color=color, alpha=0.82, edgecolor="#102c46", linewidth=0.6, label="Empirical accuracy")
        for b, mid in zip(cal["bins"], xs):
            if b["count"] > 0:
                ax.text(mid, min((b["avg_acc"] or 0.0) + 0.03, 0.96), str(b["count"]),
                        ha="center", va="bottom", fontsize=7.5, color="#102c46")
        ax.set_xlim(0, 1)
        ax.set_ylim(0, 1.06)
        ax.set_xlabel("Predicted Softmax Confidence", fontsize=9.5, fontweight="bold")
        ax.set_ylabel("Empirical Accuracy", fontsize=9.5, fontweight="bold")
        ax.set_title(title, fontsize=10, fontweight="bold", color="#102c46")
        ax.grid(True, linestyle="--", alpha=0.35)
        ax.spines["top"].set_visible(False)
        ax.spines["right"].set_visible(False)
        ax.legend(loc="upper left", fontsize=8.5, frameon=True, facecolor="white")
    fig.tight_layout()
    out_path.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(out_path, dpi=180)
    plt.close(fig)
    return out_path


def run_calibration(config_path: str | Path = ROOT / "configs/config_team.yaml") -> dict:
    cfg = load_config(config_path)
    rdir = Path(cfg["paths"]["results_dir"])
    mdir = Path(cfg["paths"]["models_dir"])
    split = pd.read_csv(rdir / "splits/split.csv")
    classes = sorted(split["label"].unique().tolist())
    import torch

    device = torch.device("mps") if (hasattr(torch.backends, "mps") and torch.backends.mps.is_available()) else torch.device("cpu")
    if device.type == "cpu":
        torch.set_num_threads(1)
    model, meta = cnn.load_cnn(mdir / "model_improved.pt", device)

    out = {}
    for subset in ("val", "test"):
        sub = split[split.split == subset].reset_index(drop=True)
        loader = make_loader(sub, cfg["data"]["data_root"], classes, meta["image_size"], False, 64, 0, cfg["seed"])
        probs, y = cnn.predict_loader(model, loader, device)
        out[subset] = compute_ece(probs, y, n_bins=10)

    (rdir / "metrics/calibration_improved.json").write_text(json.dumps(out, indent=2), encoding="utf-8")
    plot_reliability(out["val"], out["test"], rdir / "figures/calibration_reliability.png")
    plot_reliability(out["val"], out["test"], ROOT / "documents/report/figures/calibration_reliability.png")
    return out


if __name__ == "__main__":
    res = run_calibration()
    print(f"Val ECE={res['val']['ece']:.4f} (errors>=0.90: {res['val']['n_errors_conf_ge_0_90']}/{res['val']['n_errors']}); "
          f"Test ECE={res['test']['ece']:.4f} (errors>=0.90: {res['test']['n_errors_conf_ge_0_90']}/{res['test']['n_errors']})")
