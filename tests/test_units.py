"""Unit tests: manifest, corrupted check, duplicates, grouped split (no leakage), transforms, model shape, metrics."""
import numpy as np
import pandas as pd
import torch
from PIL import Image

from functions.cnn import build_model, class_weights
from functions.duplicates import UnionFind, find_duplicate_clusters, near_duplicate_pairs
from functions.features import extract_features
from functions.manifest import build_manifest, check_image, sha256_file
from functions.metrics import compute_metrics
from functions.split import check_no_leakage, grouped_stratified_split
from functions.transforms import corruption_fn, eval_transform, train_transform


def test_manifest_columns_and_counts(synth_root):
    m = build_manifest(synth_root)
    assert {"rel_path", "label", "size_bytes", "sha256", "readable"} <= set(m.columns)
    assert m["label"].nunique() == 5
    assert len(m) == 5 * 12 + 3
    assert (m["size_bytes"] > 0).all()
    assert m["sha256"].str.len().eq(64).all()


def test_sha256_known_value(tmp_path):
    f = tmp_path / "a.bin"
    f.write_bytes(b"abc")
    assert sha256_file(f) == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"


def test_corrupted_detected(synth_root):
    assert check_image(synth_root / "synth_normal" / "img_corrupt.png")["readable"] is False
    assert check_image(synth_root / "synth_normal" / "img_000.png")["readable"] is True


def test_duplicates_exact_and_near(synth_root):
    m = build_manifest(synth_root)
    ok = m[m.readable].reset_index(drop=True)
    df, pairs = find_duplicate_clusters(ok, synth_root, 8, 4)
    cid = df.set_index("rel_path")["cluster_id"]
    assert cid["synth_fire/img_000.png"] == cid["synth_fire/img_dup_exact.png"]
    assert cid["synth_fire/img_001.png"] == cid["synth_fire/img_dup_near.png"]
    assert (pairs["kind"] == "exact").sum() >= 1 and (pairs["kind"] == "near").sum() >= 1


def test_near_duplicate_pairs_and_unionfind():
    pairs = near_duplicate_pairs(["0000000000000000", "0000000000000001", "ffffffffffffffff"], 2)
    assert pairs == [(0, 1, 1)]
    uf = UnionFind(4)
    uf.union(0, 1)
    uf.union(2, 3)
    assert uf.find(1) == uf.find(0) and uf.find(0) != uf.find(3)


def _toy_df(n_per=40, seed=0):
    rng = np.random.default_rng(seed)
    rows = []
    for c in ["a", "b", "c"]:
        for i in range(n_per):
            rows.append({"rel_path": f"{c}/{i}.jpg", "label": c, "sha256": f"{c}{i}",
                         "cluster_id": f"{c}{i // 4}" if rng.random() < 0.5 else f"{c}{i}"})
    return pd.DataFrame(rows)


def test_split_disjoint_stratified_no_cluster_leakage():
    df = grouped_stratified_split(_toy_df(), 0.7, 0.15, seed=1)
    assert set(df.split) == {"train", "val", "test"}
    assert check_no_leakage(df)["ok"]
    assert df.groupby("cluster_id")["split"].nunique().max() == 1
    for _, g in df.groupby("label"):
        assert 0.55 < (g.split == "train").mean() < 0.85


def test_split_reproducible():
    a = grouped_stratified_split(_toy_df(), seed=7)["split"].tolist()
    b = grouped_stratified_split(_toy_df(), seed=7)["split"].tolist()
    assert a == b


def test_transforms_shapes_and_corruptions():
    img = Image.fromarray(np.random.default_rng(0).integers(0, 255, (80, 100, 3), dtype=np.uint8))
    assert train_transform(64)(img).shape == (3, 64, 64)
    assert eval_transform(64)(img).shape == (3, 64, 64)
    assert torch.equal(eval_transform(32)(img), eval_transform(32)(img))  # deterministic
    for name, p in [("gaussian_blur", 2.0), ("brightness", 0.5), ("jpeg", 10)]:
        out = corruption_fn(name, p)(img)
        assert out.size == img.size
    assert corruption_fn("clean", None) is None


def test_features_fixed_length():
    a = extract_features(Image.new("RGB", (200, 150), (10, 200, 30)), size=64)
    b = extract_features(Image.new("RGB", (50, 300), (200, 10, 30)), size=64)
    assert a.shape == b.shape and a.ndim == 1 and np.isfinite(a).all()


def test_model_forward_shape():
    m = build_model("mobilenet_v3_small", 5, pretrained=False).eval()
    with torch.no_grad():
        assert m(torch.zeros(2, 3, 64, 64)).shape == (2, 5)


def test_gradcam_overlay_shape(tmp_path):
    from functions.cnn import save_cnn
    from functions.predict import Predictor

    ckpt = tmp_path / "m.pt"
    m = build_model("mobilenet_v3_small", 5, pretrained=False).eval()
    save_cnn(m, "mobilenet_v3_small", ["a", "b", "c", "d", "e"], 64, ckpt)
    pred = Predictor(ckpt, "improved")
    img = Image.new("RGB", (90, 70), (120, 40, 20))
    cam = pred.explain_gradcam(img)
    assert cam is not None and cam.size == img.size and cam.mode == "RGB"


def test_class_weights_balanced():
    w = class_weights([0, 0, 0, 1], 2)
    assert torch.allclose(w, torch.tensor([4 / 6, 2.0]))


def test_metrics_values():
    m = compute_metrics([0, 0, 1, 1], [0, 1, 1, 1], ["x", "y"])
    assert m["accuracy"] == 0.75
    assert m["confusion_matrix"] == [[1, 1], [0, 2]]
    assert abs(m["per_class"]["y"]["precision"] - 2 / 3) < 1e-9
    assert abs(m["macro_f1"] - np.mean([2 / 3, 0.8])) < 1e-9


def test_calibration_ece():
    from functions.calibration import compute_ece

    probs = np.array([[0.95, 0.05], [0.95, 0.05], [0.10, 0.90], [0.05, 0.95]])
    y = np.array([0, 1, 1, 1])  # 3/4 correct, 1 high-conf error (>=0.90)
    res = compute_ece(probs, y, n_bins=10)
    assert res["n"] == 4 and res["n_errors"] == 1 and res["n_errors_conf_ge_0_90"] == 1
    assert 0.0 <= res["ece"] <= 1.0


def test_external_overlap_phash():
    import imagehash
    from functions.eval_external import check_aider_overlap

    im1 = Image.fromarray(np.random.default_rng(123).integers(0, 255, (64, 64, 3), dtype=np.uint8))
    h1 = imagehash.phash(im1, hash_size=8)
    overlap, dist = check_aider_overlap(im1, [h1], max_hamming=4)
    assert overlap is True and dist == 0
