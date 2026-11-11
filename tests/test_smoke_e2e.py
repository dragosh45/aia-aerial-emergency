"""End-to-end smoke test on a tiny SYNTHETIC dataset: check -> split -> baseline -> improved (1 epoch) -> evaluate
-> robustness -> demo predict. Validates the plumbing only; the numbers are meaningless."""
from pathlib import Path

import pandas as pd
import pytest
from PIL import Image

from functions import pipeline
from functions.predict import WARNING_TEXT, Predictor


def test_full_pipeline_synthetic(smoke_cfg, synth_root):
    summ = pipeline.step_check(smoke_cfg)
    assert summ["n_corrupted"] == 1
    assert summ["duplicates"]["n_exact_duplicate_pairs"] >= 1
    pipeline.step_split(smoke_cfg)
    split = pd.read_csv(Path(smoke_cfg["paths"]["results_dir"]) / "splits" / "split.csv")
    assert "synth_normal/img_corrupt.png" not in set(split.rel_path)
    assert split.groupby("cluster_id")["split"].nunique().max() == 1

    pipeline.step_baseline(smoke_cfg)
    pipeline.step_improved(smoke_cfg)
    summary = pipeline.step_evaluate(smoke_cfg)
    for k in ["baseline", "improved"]:
        assert 0.0 <= summary[k]["accuracy"] <= 1.0
    with pytest.raises(RuntimeError):  # test set protected against a second evaluation
        pipeline.step_evaluate(smoke_cfg)
    rob = pipeline.step_robustness(smoke_cfg)
    assert set(rob.condition) == {"clean", "gaussian_blur", "brightness", "jpeg"}
    gal = pipeline.step_gallery(smoke_cfg, max_per_model=3)
    assert gal.exists()

    models = Path(smoke_cfg["paths"]["models_dir"])
    img = Image.open(synth_root / "synth_fire" / "img_002.png")
    for kind, f in [("improved", "model_improved.pt"), ("baseline", "model_baseline.joblib")]:
        r = Predictor(models / f, kind).predict(img)
        assert r["label"] in r["probabilities"]
        assert abs(sum(r["probabilities"].values()) - 1) < 1e-4
        assert r["warning"] == WARNING_TEXT
