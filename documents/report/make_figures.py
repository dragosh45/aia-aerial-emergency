"""Report illustrations and figures derived from results_team/ (no training, no test re-evaluation).

Run from the project root: python documents/report/make_figures.py
Outputs: documents/report/figures/{pipeline_diagram,system_safety_arch}.png + synced M2 charts.
"""
from __future__ import annotations

import shutil
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent / "figures"
OUT.mkdir(parents=True, exist_ok=True)

NAVY = "#102c46"
BLUE = "#1576b8"
TEAL = "#008779"
ORANGE = "#d57a18"
MUTED = "#53677a"


def pipeline_diagram():
    """Block diagram of the upgraded offline pipeline (with W9 variants) and Gradio + Grad-CAM demo."""
    fig, ax = plt.subplots(figsize=(11.2, 4.5), dpi=180)
    ax.set_xlim(0, 11.2)
    ax.set_ylim(0, 4.5)
    ax.axis("off")

    def box(x, y, w, h, txt, fc, ec=NAVY, lw=1.0, fontsize=8.4):
        ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.06", fc=fc, ec=ec, lw=lw))
        ax.text(x + w / 2, y + h / 2, txt, ha="center", va="center", fontsize=fontsize, color=NAVY)

    def arrow(x1, y1, x2, y2, color=NAVY):
        ax.annotate("", (x2, y2), (x1, y1), arrowprops=dict(arrowstyle="->", lw=1.3, color=color))

    ax.text(0.1, 4.22, "Offline Training & Evaluation Pipeline (main.py + configs/config_team*.yaml)",
            fontsize=10.2, weight="bold", color=NAVY)
    top = [
        ("1. download\nAIDER.zip + MD5", "#e3f1fb", BLUE),
        ("2. check\n6,433 RGB + SHA-256\n+ pHash<=4 clusters", "#e3f1fb", BLUE),
        ("3. split (seed 42)\ngrouped stratified\n4506 / 965 / 962", "#e3f1fb", BLUE),
        ("4a. baseline\nHSV+HOG+SVM\n(val F1 0.6175)", "#fdf0e2", ORANGE),
        ("4b. W9 CNN variants\nMobileNetV3 / EffNet\n(val F1 0.9453)", "#e1f4f2", TEAL),
        ("5. evaluate (once)\n+ robustness\n+ calibration + gallery", "#e1f4f2", TEAL),
    ]
    for i, (t, fc, ec) in enumerate(top):
        box(0.1 + i * 1.85, 3.05, 1.62, 0.92, t, fc, ec)
        if i:
            arrow(0.1 + i * 1.85 - 0.23, 3.51, 0.1 + i * 1.85, 3.51)

    ax.text(0.1, 1.98, "Offline Operator Triage Prototype (app/app.py — Gradio + Grad-CAM, CPU ~12 ms/img)",
            fontsize=10.2, weight="bold", color=TEAL)
    bot = [
        ("Operator uploads\naerial RGB image", "#f0f4f8", MUTED),
        ("eval_transform(224)\nResize + ImageNet\nnormalisation", "#e3f1fb", BLUE),
        ("MobileNetV3-Small\n(--model-path\n6.22 MB .pt)", "#e1f4f2", TEAL),
        ("Top-5 softmax\nscores + Grad-CAM\n(features[-1])", "#e1f4f2", TEAL),
        ("UI: class, heatmap,\nlatency & explicit\nsafety warning", "#fdf0e2", ORANGE),
        ("Human operator\nverifies visual\n& decides action", "#f0f4f8", NAVY),
    ]
    for i, (t, fc, ec) in enumerate(bot):
        box(0.1 + i * 1.85, 0.72, 1.62, 0.95, t, fc, ec)
        if i:
            arrow(0.1 + i * 1.85 - 0.23, 1.19, 0.1 + i * 1.85, 1.19)

    arrow(8.3, 3.03, 4.6, 1.72, color=TEAL)
    ax.text(6.65, 2.48, "frozen winning checkpoint\n(models_team/model_improved.pt)",
            fontsize=8.3, style="italic", color=TEAL, ha="center")
    fig.savefig(OUT / "pipeline_diagram.png", dpi=180, bbox_inches="tight")
    plt.close(fig)


def system_safety_arch():
    """Three-layer robotic safety architecture diagram (Fișa disciplinei §9.6 & EU AI Act)."""
    fig, ax = plt.subplots(figsize=(11.6, 4.6), dpi=180)
    ax.set_xlim(0, 11.6)
    ax.set_ylim(0, 4.6)
    ax.axis("off")

    def group(x, y, w, h, title, fc, ec, ls="-"):
        ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.08", fc=fc, ec=ec, lw=1.4, ls=ls))
        ax.text(x + w / 2, y + h - 0.18, title, ha="center", va="top", fontsize=9.6, weight="bold", color=ec)

    def node(x, y, w, h, txt, fc="white", ec=NAVY):
        ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.05", fc=fc, ec=ec, lw=1.0))
        ax.text(x + w / 2, y + h / 2, txt, ha="center", va="center", fontsize=8.3, color=NAVY)

    def arrow(x1, y1, x2, y2, label="", color=NAVY, ls="-", dy=0.10):
        ax.annotate("", (x2, y2), (x1, y1), arrowprops=dict(arrowstyle="->", lw=1.4, color=color, linestyle=ls))
        if label:
            ax.text((x1 + x2) / 2, (y1 + y2) / 2 + dy, label, ha="center", va="bottom",
                    fontsize=7.8, color=color, style="italic",
                    bbox=dict(boxstyle="round,pad=0.15", fc="white", ec="none", alpha=0.85))

    # Left: Certified Flight & Safety Layer
    group(0.15, 0.95, 3.10, 3.45, "1. Certified Drone Control (Future)", "#f5f9fd", BLUE, ls="--")
    node(0.35, 3.12, 2.70, 0.80, "RGB Aerial Camera\nFrames + Timestamp + GPS", "#e3f1fb", BLUE)
    node(0.35, 2.08, 2.70, 0.82, "Safety Supervisor\nGeofence · Battery · Link Failsafe\nInstant Manual Pilot Override", "#fdf0e2", ORANGE)
    node(0.35, 1.10, 2.70, 0.74, "Certified Flight Controller (PX4)\nDeterministic Attitude & Trajectory", "white", BLUE)
    arrow(1.70, 2.08, 1.70, 1.84, color=ORANGE)

    # Middle: Our Semester AI Contribution
    group(4.25, 1.15, 3.10, 3.25, "2. AI Perception Module (Ours)", "#eef8f7", TEAL, ls="-")
    node(4.45, 3.15, 2.70, 0.76, "Deterministic Preprocessing\neval_transform(224x224 + ImageNet)", "white", TEAL)
    node(4.45, 2.22, 2.70, 0.72, "Fine-Tuned MobileNetV3-Small\n1.52M params · 6.22 MB · ~12 ms CPU", "#e1f4f2", TEAL)
    node(4.45, 1.32, 2.70, 0.68, "Grad-CAM Explainability\nfeatures[-1] Gradient Overlay", "white", TEAL)
    arrow(5.80, 3.15, 5.80, 2.94, color=TEAL)
    arrow(5.80, 2.22, 5.80, 2.00, color=TEAL)

    # Right: Human-in-the-Loop Operator
    group(8.35, 1.15, 3.10, 3.25, "3. Human-in-the-Loop Oversight", "#fff8f1", ORANGE, ls="-")
    node(8.55, 2.92, 2.70, 0.96, "Gradio Prototype UI (app/app.py)\nTop-5 Softmax Scores + Grad-CAM\nPermanent Uncalibrated Warning", "white", ORANGE)
    node(8.55, 1.42, 2.70, 1.00, "Human Emergency Operator\nVerifies Raw Image + Heatmap\nDispatches / Commands Mission", "#fdf0e2", ORANGE)
    arrow(9.90, 2.92, 9.90, 2.42, color=ORANGE)

    # Clean horizontal links through wide gutters
    arrow(3.08, 3.52, 4.42, 3.52, label="RGB frame", color=BLUE, dy=0.10)
    arrow(7.18, 2.58, 8.52, 3.35, label="class + scores\n+ Grad-CAM", color=TEAL, dy=0.12)

    # Clean orthogonal return path BELOW middle box: Operator -> Safety Supervisor
    ax.plot([9.90, 9.90, 1.70], [1.40, 0.72, 0.72], linestyle="--", color=ORANGE, lw=1.4)
    ax.annotate("", (1.70, 1.08), (1.70, 0.72), arrowprops=dict(arrowstyle="->", lw=1.4, color=ORANGE, linestyle="--"))
    ax.text(5.80, 0.76, "Manual mission command from human operator (never direct AI actuation)",
            ha="center", va="bottom", fontsize=8.0, color=ORANGE, style="italic",
            bbox=dict(boxstyle="round,pad=0.12", fc="white", ec="none"))

    # Bottom explicit safety invariant banner
    ax.text(5.80, 0.25, "SAFETY INVARIANT: AI never drives flight actuators directly — only a human operator commands the Safety Supervisor.",
            ha="center", va="center", fontsize=8.8, weight="bold", color="#b00020",
            bbox=dict(boxstyle="round,pad=0.35", fc="#fff2f2", ec="#b00020", lw=0.9))

    fig.savefig(OUT / "system_safety_arch.png", dpi=180, bbox_inches="tight")
    plt.close(fig)


def sync_m2_charts():
    src = ROOT / "documents/learning_m2/assets"
    mapping = {
        "variant_comparison.png": "variant_comparison.png",
        "training_curve_clean.png": "training_curve_clean.png",
        "per_class_f1_comparison.png": "per_class_f1.png",
        "robustness_comparison.png": "robustness.png",
        "gradcam_correct_panel.png": "gradcam_correct_panel.png",
        "gradcam_errors_panel.png": "gradcam_errors_panel.png",
    }
    for s_name, d_name in mapping.items():
        if (src / s_name).exists():
            shutil.copy2(src / s_name, OUT / d_name)


if __name__ == "__main__":
    pipeline_diagram()
    system_safety_arch()
    sync_m2_charts()
    print("Report illustrations and figures written to", OUT)
