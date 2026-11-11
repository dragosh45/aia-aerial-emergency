"""Shared pytest fixtures: a tiny SYNTHETIC dataset (not AIDER) and a config pointing to temporary folders."""
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from functions.synthetic import make_synthetic_dataset  # noqa: E402
from functions.utils import load_config  # noqa: E402


@pytest.fixture(scope="session")
def synth_root(tmp_path_factory):
    """SYNTHETIC dataset with 5 classes x 12 images + 1 exact dup + 1 near dup + 1 corrupted file."""
    return make_synthetic_dataset(tmp_path_factory.mktemp("synthetic_data"), per_class=12, size=64)


@pytest.fixture(scope="session")
def smoke_cfg(synth_root, tmp_path_factory):
    """Config for fast CPU smoke runs (1 epoch, no pretrained download, small images)."""
    out = tmp_path_factory.mktemp("outputs")
    cfg = load_config()
    cfg["data"]["data_root"] = str(synth_root)
    cfg["paths"] = {"results_dir": str(out / "results"), "models_dir": str(out / "models"),
                    "gallery_dir": str(out / "results" / "gallery")}
    cfg["baseline"].update({"image_size": 64, "n_jobs": 2,
                            "candidates": [{"model": "logreg", "C": 1.0}, {"model": "svm_rbf", "C": 1.0}]})
    cfg["improved"].update({"pretrained": False, "image_size": 64, "batch_size": 8, "epochs": 1, "patience": 1,
                            "num_workers": 0, "torch_threads": 2, "device": "cpu"})
    cfg["evaluation"].update({"timing_images": 5, "batch_size": 16})
    cfg["robustness"] = {"gaussian_blur_radius": [1.5], "brightness_factor": [0.5], "jpeg_quality": [10]}
    return cfg
