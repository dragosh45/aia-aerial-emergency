"""W11 external 'new conditions' evaluator: pHash leakage check against AIDER + inference report.

Usage:
  1. Place 20-50 legally licensed aerial images (e.g. Wikimedia Commons) in a local folder (gitignored),
     e.g. local_data/external_w11/.
  2. Copy data/external_template.csv -> local_data/external_w11/metadata.csv and fill filename, true_label,
     source_url, and license for every image.
  3. Run:
       python functions/eval_external.py --images-dir local_data/external_w11 \
           --metadata local_data/external_w11/metadata.csv \
           --model-path models_team/model_improved.pt \
           --manifest results_team/data_checks/manifest.csv \
           --out-dir results_team/external_w11
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import imagehash
import pandas as pd
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from functions.metrics import compute_metrics  # noqa: E402
from functions.predict import Predictor  # noqa: E402
from functions.utils import save_json  # noqa: E402


def check_aider_overlap(img: Image.Image, aider_hashes: list[imagehash.ImageHash], max_hamming: int = 4) -> tuple[bool, int]:
    """Return (is_overlap, min_hamming_distance) against all AIDER manifest pHashes."""
    h = imagehash.phash(img.convert("RGB"), hash_size=8)
    if not aider_hashes:
        return False, 64
    dists = [int(h - ah) for ah in aider_hashes]
    min_d = min(dists)
    return (min_d <= max_hamming), min_d


def evaluate_external(
    images_dir: Path,
    metadata_csv: Path,
    model_path: Path,
    manifest_csv: Path,
    out_dir: Path,
    kind: str = "improved",
    max_hamming: int = 4,
) -> tuple[pd.DataFrame, dict]:
    """Evaluate external images, flag any pHash overlap with AIDER, and save CSV + JSON summary."""
    meta = pd.read_csv(metadata_csv)
    req = {"filename", "true_label", "source_url", "license"}
    missing = req - set(meta.columns)
    if missing:
        raise ValueError(f"Metadata CSV missing required columns: {sorted(missing)}")

    man = pd.read_csv(manifest_csv)
    aider_hashes = [imagehash.hex_to_hash(str(h)) for h in man["phash"].dropna().tolist()]
    pred = Predictor(model_path, kind)

    rows = []
    for r in meta.itertuples(index=False):
        p = images_dir / str(r.filename)
        if not p.exists():
            raise FileNotFoundError(f"External image not found: {p}")
        im = Image.open(p).convert("RGB")
        overlap, min_d = check_aider_overlap(im, aider_hashes, max_hamming=max_hamming)
        res = pred.predict(im)
        rows.append({
            "filename": r.filename,
            "true_label": r.true_label,
            "pred_label": res["label"],
            "correct": bool(res["label"] == r.true_label),
            "score": round(res["score"], 4),
            "min_phash_dist_to_aider": int(min_d),
            "aider_overlap_flag": bool(overlap),
            "source_url": r.source_url,
            "license": r.license,
        })

    df = pd.DataFrame(rows)
    clean = df[~df["aider_overlap_flag"]]
    summary = {
        "n_total": int(len(df)),
        "n_flagged_overlap_with_aider": int(df["aider_overlap_flag"].sum()),
        "n_evaluated_clean": int(len(clean)),
        "model_path": str(model_path),
        "kind": kind,
    }
    if len(clean) > 0:
        y_true = [pred.classes.index(c) for c in clean["true_label"]]
        y_pred = [pred.classes.index(c) for c in clean["pred_label"]]
        summary["metrics"] = compute_metrics(y_true, y_pred, pred.classes)

    out_dir.mkdir(parents=True, exist_ok=True)
    df.to_csv(out_dir / "external_predictions.csv", index=False)
    save_json(summary, out_dir / "external_summary.json")
    return df, summary


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--images-dir", type=Path, required=True)
    ap.add_argument("--metadata", type=Path, required=True)
    ap.add_argument("--model-path", type=Path, default=ROOT / "models_team/model_improved.pt")
    ap.add_argument("--kind", choices=["improved", "baseline"], default="improved")
    ap.add_argument("--manifest", type=Path, default=ROOT / "results_team/data_checks/manifest.csv")
    ap.add_argument("--out-dir", type=Path, default=ROOT / "results_team/external_w11")
    ap.add_argument("--max-hamming", type=int, default=4)
    a = ap.parse_args()
    df, summ = evaluate_external(a.images_dir, a.metadata, a.model_path, a.manifest, a.out_dir, a.kind, a.max_hamming)
    print(f"Evaluated {summ['n_total']} external images (overlap flagged: {summ['n_flagged_overlap_with_aider']}).")
    if "metrics" in summ:
        print(f"Clean accuracy={summ['metrics']['accuracy']:.4f}, macro-F1={summ['metrics']['macro_f1']:.4f}")
