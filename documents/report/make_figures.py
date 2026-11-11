"""Extra report figures derived ONLY from files in results/ (no training, no test re-evaluation).

Run from the project root:  python documents/report/make_figures.py
Outputs: documents/report/figures/{pipeline_diagram,per_class_f1,robustness}.png
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import pandas as pd  # noqa: E402
from matplotlib.patches import FancyBboxPatch  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent / "figures"
OUT.mkdir(exist_ok=True)


def pipeline_diagram():
    """Block diagram of the offline pipeline and of the demo application."""
    fig, ax = plt.subplots(figsize=(11, 4.2))
    ax.set_xlim(0, 11), ax.set_ylim(0, 4.2), ax.axis("off")

    def box(x, y, w, txt, c):
        ax.add_patch(FancyBboxPatch((x, y), w, 0.8, boxstyle="round,pad=0.05", fc=c, ec="black", lw=1))
        ax.text(x + w / 2, y + 0.4, txt, ha="center", va="center", fontsize=8.5)

    def arrow(x1, y1, x2, y2):
        ax.annotate("", (x2, y2), (x1, y1), arrowprops=dict(arrowstyle="->", lw=1.2))

    ax.text(0.1, 3.95, "Offline pipeline (main.py)", fontsize=10, weight="bold")
    top = [("download\nAIDER + MD5", "#dbe9f6"), ("check\nmanifest, corrupt,\nduplicates", "#dbe9f6"),
           ("split\ngrouped stratified\n70/15/15", "#dbe9f6"), ("baseline\nHSV+HOG+SVM", "#fde2c8"),
           ("improved\nMobileNetV3-Small", "#fde2c8"), ("evaluate (once)\n+ robustness", "#d8f0d2")]
    for i, (t, c) in enumerate(top):
        box(0.1 + i * 1.8, 2.85, 1.55, t, c)
        if i:
            arrow(0.1 + i * 1.8 - 0.25, 3.25, 0.1 + i * 1.8, 3.25)
    ax.text(0.1, 1.75, "Demo application (app/app.py, Gradio, local)", fontsize=10, weight="bold")
    bot = [("user uploads\naerial image", "#eeeeee"), ("resize 224x224\nImageNet normalise", "#dbe9f6"),
           ("trained model\n(model_improved.pt)", "#fde2c8"), ("softmax scores\n5 classes", "#fde2c8"),
           ("display class,\nscores + warning", "#d8f0d2"), ("operator\ndecides", "#eeeeee")]
    for i, (t, c) in enumerate(bot):
        box(0.1 + i * 1.8, 0.65, 1.55, t, c)
        if i:
            arrow(0.1 + i * 1.8 - 0.25, 1.05, 0.1 + i * 1.8, 1.05)
    arrow(8.0, 2.85, 3.9, 1.47)
    ax.text(6.2, 2.25, "saved weights", fontsize=8, style="italic")
    fig.savefig(OUT / "pipeline_diagram.png", dpi=170, bbox_inches="tight")
    plt.close(fig)


def per_class_f1():
    df = pd.read_csv(ROOT / "results/metrics/per_class_test.csv")
    piv = df.pivot(index="class", columns="model", values="f1")
    ax = piv.plot.bar(figsize=(7, 3.6), rot=15, color=["#e08a3c", "#3c78b4"])
    ax.set_ylabel("F1 score (test set)"), ax.set_xlabel("class"), ax.set_ylim(0, 1.05)
    ax.legend(title="model", loc="lower right", framealpha=0.95), ax.grid(axis="y", alpha=0.3)
    plt.tight_layout(), plt.savefig(OUT / "per_class_f1.png", dpi=170), plt.close()


def robustness():
    df = pd.read_csv(ROOT / "results/metrics/robustness_test.csv")
    df["cond"] = df.apply(lambda r: "clean" if r.condition == "clean" else f"{r.condition}\n{r.param:g}", axis=1)
    piv = df.pivot(index="cond", columns="model", values="macro_f1").reindex(df["cond"].unique())
    ax = piv.plot.bar(figsize=(7.5, 3.6), rot=0, color=["#e08a3c", "#3c78b4"])
    ax.set_ylabel("macro-F1 (test set)"), ax.set_xlabel("condition (parameter)"), ax.set_ylim(0, 1.05)
    ax.legend(title="model", loc="lower right", framealpha=0.95), ax.grid(axis="y", alpha=0.3)
    plt.xticks(fontsize=8), plt.tight_layout(), plt.savefig(OUT / "robustness.png", dpi=170), plt.close()


if __name__ == "__main__":
    pipeline_diagram()
    per_class_f1()
    robustness()
    print("figures written to", OUT)
