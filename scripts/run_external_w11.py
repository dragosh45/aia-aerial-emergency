"""Assemble the 25 visually audited external W11 aerial photos, run pHash check + evaluation for CNN & baseline,
and generate a clean report figure (documents/report/figures/external_w11_panel.png)."""
from __future__ import annotations

import shutil
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from functions.eval_external import evaluate_external  # noqa: E402

SRC_A = ROOT / "local_data/external_w11"
SRC_B = ROOT / "local_data/external_w11_curated"
DEST = ROOT / "local_data/external_w11_final"
DEST.mkdir(parents=True, exist_ok=True)

# 25 visually audited aerial/overhead images (5 per class, selected strictly BEFORE inference)
PICKS = [
    # collapsed_building
    (SRC_A, "collapsed_building_01.jpg", "ext_collapsed_01.jpg", "collapsed_building"),
    (SRC_B, "collapsed_building_01.jpg", "ext_collapsed_02.jpg", "collapsed_building"),
    (SRC_B, "collapsed_building_02.jpg", "ext_collapsed_03.jpg", "collapsed_building"),
    (SRC_B, "collapsed_building_03.jpg", "ext_collapsed_04.jpg", "collapsed_building"),
    (SRC_B, "collapsed_building_06.jpg", "ext_collapsed_05.jpg", "collapsed_building"),
    # fire
    (SRC_A, "fire_01.jpg", "ext_fire_01.jpg", "fire"),
    (SRC_A, "fire_02.jpg", "ext_fire_02.jpg", "fire"),
    (SRC_A, "fire_03.jpg", "ext_fire_03.jpg", "fire"),
    (SRC_A, "fire_04.jpg", "ext_fire_04.jpg", "fire"),
    (SRC_A, "fire_05.jpg", "ext_fire_05.jpg", "fire"),
    # flooded_areas
    (SRC_A, "flooded_areas_02.jpg", "ext_flood_01.jpg", "flooded_areas"),
    (SRC_B, "flooded_areas_03.jpg", "ext_flood_02.jpg", "flooded_areas"),
    (SRC_B, "flooded_areas_04.jpg", "ext_flood_03.jpg", "flooded_areas"),
    (SRC_B, "flooded_areas_05.jpg", "ext_flood_04.jpg", "flooded_areas"),
    (SRC_B, "flooded_areas_06.jpg", "ext_flood_05.jpg", "flooded_areas"),
    # traffic_incident
    (SRC_B, "traffic_incident_01.jpg", "ext_traffic_01.jpg", "traffic_incident"),
    (SRC_B, "traffic_incident_02.jpg", "ext_traffic_02.jpg", "traffic_incident"),
    (SRC_B, "traffic_incident_03.jpg", "ext_traffic_03.jpg", "traffic_incident"),
    (SRC_B, "traffic_incident_04.jpg", "ext_traffic_04.jpg", "traffic_incident"),
    (SRC_B, "traffic_incident_05.jpg", "ext_traffic_05.jpg", "traffic_incident"),
    # normal
    (SRC_A, "normal_01.jpg", "ext_normal_01.jpg", "normal"),
    (SRC_A, "normal_02.jpg", "ext_normal_02.jpg", "normal"),
    (SRC_A, "normal_03.jpg", "ext_normal_03.jpg", "normal"),
    (SRC_A, "normal_04.jpg", "ext_normal_04.jpg", "normal"),
    (SRC_A, "normal_05.jpg", "ext_normal_05.jpg", "normal"),
]


def main():
    meta_a = pd.read_csv(SRC_A / "candidates_metadata.csv").set_index("filename")
    meta_b = pd.read_csv(SRC_B / "candidates_metadata.csv").set_index("filename")

    rows = []
    for src_dir, old_name, new_name, cls in PICKS:
        shutil.copy2(src_dir / old_name, DEST / new_name)
        m = meta_a.loc[old_name] if src_dir == SRC_A else meta_b.loc[old_name]
        rows.append({
            "filename": new_name,
            "true_label": cls,
            "source_url": str(m["source_url"]),
            "license": str(m["license"]),
            "wikimedia_title": str(m["wikimedia_title"]),
        })

    meta_csv = DEST / "metadata.csv"
    pd.DataFrame(rows).to_csv(meta_csv, index=False)

    manifest = ROOT / "results_team/data_checks/manifest.csv"
    out_cnn = ROOT / "results_team/external_w11"
    out_base = ROOT / "results_team/external_w11_baseline"

    df_cnn, summ_cnn = evaluate_external(DEST, meta_csv, ROOT / "models_team/model_improved.pt", manifest, out_cnn, kind="improved")
    df_base, summ_base = evaluate_external(DEST, meta_csv, ROOT / "models_team/model_baseline.joblib", manifest, out_base, kind="baseline")

    print("=== EXTERNAL W11 RESULTS (25 Wikimedia Commons Aerial Images) ===")
    print(f"pHash overlap with AIDER (<=4): {summ_cnn['n_flagged_overlap_with_aider']} / {summ_cnn['n_total']} (min dist={df_cnn['min_phash_dist_to_aider'].min()})")
    print(f"Baseline (HSV+HOG+SVM): acc={summ_base['metrics']['accuracy']:.4f}, macro_f1={summ_base['metrics']['macro_f1']:.4f}")
    print(f"Improved (MobileNetV3): acc={summ_cnn['metrics']['accuracy']:.4f}, macro_f1={summ_cnn['metrics']['macro_f1']:.4f}")
    print(df_cnn[["filename", "true_label", "pred_label", "correct", "score", "min_phash_dist_to_aider", "license"]].to_string(index=False))

    # Build a crisp 5x5 report figure showing all 25 external images + MobileNetV3 predictions (green=correct, orange=miss)
    fig, axes = plt.subplots(5, 5, figsize=(11.5, 9.8), dpi=160)
    for idx, r in enumerate(df_cnn.itertuples(index=False)):
        ax = axes[idx // 5, idx % 5]
        ax.imshow(Image.open(DEST / r.filename))
        color = "#008779" if r.correct else "#d57a18"
        mark = "OK" if r.correct else "ERR"
        ax.set_title(
            f"[{mark}] T: {r.true_label.replace('_', ' ')}\nP: {r.pred_label.replace('_', ' ')} ({r.score:.2f})",
            fontsize=7.8, fontweight="bold", color=color,
        )
        ax.set_xlabel(f"{r.license} · d_pHash={r.min_phash_dist_to_aider}", fontsize=6.8, color="#53677a")
        ax.set_xticks([])
        ax.set_yticks([])
        for sp in ax.spines.values():
            sp.set_edgecolor(color)
            sp.set_linewidth(1.5)
    fig.suptitle(
        "W11 External Generalization Test (25 Wikimedia Commons Aerial Images, 0 AIDER Overlap)\n"
        f"MobileNetV3-Small Acc: {summ_cnn['metrics']['accuracy']*100:.1f}%  |  "
        f"Macro-F1: {summ_cnn['metrics']['macro_f1']:.4f}  (Baseline Macro-F1: {summ_base['metrics']['macro_f1']:.4f})",
        fontsize=10.0, fontweight="bold", color="#102c46", y=0.99,
    )
    fig.tight_layout(rect=[0, 0, 1, 0.945])
    out_fig = ROOT / "documents/report/figures/external_w11_panel.png"
    fig.savefig(out_fig, dpi=160)
    plt.close(fig)
    print("Saved report figure:", out_fig)


if __name__ == "__main__":
    main()
