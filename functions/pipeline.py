"""Pipeline steps called by main.py: check -> split -> baseline -> improved -> evaluate (test, once) -> robustness."""
from __future__ import annotations

import time
from datetime import datetime, timezone
from pathlib import Path

import numpy as np
import pandas as pd
import torch
from PIL import Image

from . import baseline as bl
from . import cnn
from .datasets import load_rgb, make_loader
from .download import download_and_extract
from .duplicates import duplicate_summary, find_duplicate_clusters
from .features import extract_features, extract_many, feature_params
from .manifest import build_manifest, class_names
from .metrics import compute_metrics, per_class_table, plot_class_distribution, plot_confusion, plot_history
from .split import check_no_leakage, grouped_stratified_split, split_table
from .transforms import corruption_fn, eval_transform
from .utils import environment_info, get_logger, load_json, save_json, set_seed


# ----------------------------------------------------------------- paths
def _p(cfg) -> dict:
    """All output locations derived from the config."""
    r, m = Path(cfg["paths"]["results_dir"]), Path(cfg["paths"]["models_dir"])
    return {
        "results": r, "models": m, "logs": r / "logs", "checks": r / "data_checks", "splits": r / "splits",
        "figures": r / "figures", "metrics": r / "metrics", "gallery": Path(cfg["paths"]["gallery_dir"]),
        "manifest": r / "data_checks" / "manifest.csv", "split_csv": r / "splits" / "split.csv",
        "baseline_model": m / "model_baseline.joblib", "improved_model": m / "model_improved.pt",
    }


def _logger(cfg, name):
    return get_logger(name, _p(cfg)["logs"] / f"{name}.log")


def _load_split(cfg):
    df = pd.read_csv(_p(cfg)["split_csv"])
    classes = sorted(df["label"].unique().tolist())
    return df, classes


def _paths(cfg, df):
    root = Path(cfg["data"]["data_root"])
    return [str(root / p) for p in df["rel_path"]]


def _timing(cfg, name, seconds):
    f = _p(cfg)["results"] / "timings.json"
    t = load_json(f) if f.exists() else {}
    t[name] = round(seconds, 2)
    save_json(t, f)


# ----------------------------------------------------------------- steps
# STEP PURPOSE: Input: cfg.data URL/MD5. Output: extracted image files; needed before check.
def step_download(cfg):
    """Download + MD5 + extract AIDER (max 2 attempts)."""
    log = _logger(cfg, "download")
    d = cfg["data"]
    download_and_extract(d["url"], d["download_dir"], d["md5"], logger=log)


# STEP PURPOSE: Input: original images. Output: manifest + duplicate clusters; split needs these.
def step_check(cfg):
    """Manifest, corrupted images, exact + near duplicates (BEFORE splitting)."""
    set_seed(cfg["seed"])
    log, P, t0 = _logger(cfg, "check"), _p(cfg), time.perf_counter()
    P["checks"].mkdir(parents=True, exist_ok=True)
    save_json(environment_info(), P["results"] / "environment.json")
    root = cfg["data"]["data_root"]
    man = build_manifest(root, cfg["data"]["image_extensions"])
    log.info(f"manifest: {len(man)} files in {man['label'].nunique()} class folders")
    corrupt = man[~man["readable"]]
    corrupt.to_csv(P["checks"] / "corrupted_images.csv", index=False)
    log.info(f"corrupted/unreadable: {len(corrupt)}")
    ok = man[man["readable"]].reset_index(drop=True)
    dcfg = cfg["duplicates"]
    ok, pairs = find_duplicate_clusters(ok, root, dcfg["phash_hash_size"], dcfg["near_dup_max_hamming"])
    pairs.to_csv(P["checks"] / "duplicate_pairs.csv", index=False)
    full = man.merge(ok[["rel_path", "phash", "cluster_id", "cluster_size"]], on="rel_path", how="left")
    full.to_csv(P["manifest"], index=False)
    summ = {
        "data_root": str(root),
        "class_folders": {c: int(n) for c, n in man["label"].value_counts().sort_index().items()},
        "n_files": int(len(man)), "n_corrupted": int(len(corrupt)),
        "image_size_stats": {"width": ok["width"].describe().round(1).to_dict(),
                             "height": ok["height"].describe().round(1).to_dict()},
        "modes": ok["mode"].value_counts().to_dict(),
        "duplicates": duplicate_summary(ok, pairs),
        "near_dup_max_hamming": dcfg["near_dup_max_hamming"],
    }
    save_json(summ, P["checks"] / "data_summary.json")
    log.info(f"duplicates: {summ['duplicates']}")
    _timing(cfg, "check", time.perf_counter() - t0)
    return summ


# STEP PURPOSE: Input: manifest. Output: fixed split.csv; both models must use the same assignments.
def step_split(cfg):
    """Stratified grouped 70/15/15 split (duplicate clusters kept together), saved to CSV."""
    log, P = _logger(cfg, "split"), _p(cfg)
    man = pd.read_csv(P["manifest"])
    ok = man[man["readable"]].copy()
    s = cfg["split"]
    df = grouped_stratified_split(ok, s["train"], s["val"], seed=cfg["seed"])
    P["splits"].mkdir(parents=True, exist_ok=True)
    df[["rel_path", "label", "sha256", "cluster_id", "cluster_size", "split"]].to_csv(P["split_csv"], index=False)
    tab = split_table(df)
    tab.to_csv(P["splits"] / "split_table.csv")
    leak = check_no_leakage(df)
    save_json({"seed": cfg["seed"], "fractions": s, "leakage_check": leak,
               "note": "No event/flight/location metadata available in AIDER: images of the same event may still "
                       "fall in different splits. Only exact/near-duplicate clusters are kept together."},
              P["splits"] / "split_report.json")
    plot_class_distribution(df, P["figures"] / "class_distribution.png")
    log.info(f"split table:\n{tab}\nleakage check ok={leak['ok']}")
    if not leak["ok"]:
        raise RuntimeError("Leakage detected between splits")
    return tab


# STEP PURPOSE: Input: split.csv + images. Train only on train; choose candidates on val; no test use.
def step_baseline(cfg):
    """Handcrafted features + sklearn classifier; candidate chosen on validation macro-F1 only."""
    set_seed(cfg["seed"])
    log, P, t0 = _logger(cfg, "baseline"), _p(cfg), time.perf_counter()
    df, classes = _load_split(cfg)
    b = cfg["baseline"]
    params = feature_params(b)
    # LEARNING: filter CSV rows; images remain on disk and are opened by extract_many.
    tr, va = df[df.split == "train"], df[df.split == "val"]
    # Xtr: [4506, 1796] float features; Xva: [965, 1796] for this saved split.
    Xtr = extract_many(_paths(cfg, tr), params, b["n_jobs"])
    Xva = extract_many(_paths(cfg, va), params, b["n_jobs"])
    # Labels are integer IDs in alphabetical class order (normal is 3).
    ytr = np.array([classes.index(c) for c in tr.label])
    yva = np.array([classes.index(c) for c in va.label])
    log.info(f"features: train {Xtr.shape}, val {Xva.shape} ({time.perf_counter() - t0:.1f} s)")
    # Train on Xtr/ytr; choose C/model using Xva/yva, without test rows.
    pipe, best, table = bl.select_and_train(Xtr, ytr, Xva, yva, b["candidates"], cfg["seed"], log)
    P["models"].mkdir(parents=True, exist_ok=True)
    bl.save_baseline(pipe, classes, params, P["baseline_model"])
    val_m = compute_metrics(yva, pipe.predict(Xva), classes)
    elapsed = time.perf_counter() - t0
    save_json({"selected": best, "candidates": table, "val_metrics": val_m, "feature_dim": int(Xtr.shape[1]),
               "train_seconds_total": round(elapsed, 1)}, P["metrics"] / "baseline_val.json")
    log.info(f"selected {best}; val acc={val_m['accuracy']:.4f} macroF1={val_m['macro_f1']:.4f}")
    _timing(cfg, "baseline_train", elapsed)
    return val_m


# STEP PURPOSE: Input: split.csv + images. Fine-tune CNN; keep best validation weights; no test use.
def step_improved(cfg):
    """Transfer learning (CPU or GPU), class-weighted CE, early stopping on val macro-F1."""
    set_seed(cfg["seed"])
    log, P, t0 = _logger(cfg, "improved"), _p(cfg), time.perf_counter()
    c = cfg["improved"]
    torch.set_num_threads(int(c["torch_threads"]))
    device = cnn.get_device(c["device"])
    df, classes = _load_split(cfg)
    root = cfg["data"]["data_root"]
    trl = make_loader(df[df.split == "train"], root, classes, c["image_size"], True, c["batch_size"],
                      c["num_workers"], cfg["seed"])
    val = make_loader(df[df.split == "val"], root, classes, c["image_size"], False, c["batch_size"],
                      c["num_workers"], cfg["seed"])
    # Load ImageNet weights, replace the 1000-class head with a new 5-class head.
    model = cnn.build_model(c["architecture"], len(classes), c["pretrained"])
    log.info(f"{c['architecture']} pretrained={c['pretrained']} device={device} threads={torch.get_num_threads()} "
             f"params={sum(p.numel() for p in model.parameters()):,}")
    model, hist = cnn.train_model(model, trl, val, len(classes), c["epochs"], c["patience"], c["lr"],
                                  c["weight_decay"], device, log)
    P["models"].mkdir(parents=True, exist_ok=True)
    # train_model has already restored the checkpoint with the best validation F1.
    cnn.save_cnn(model.cpu(), c["architecture"], classes, c["image_size"], P["improved_model"])
    best = max(hist, key=lambda h: h["val_macro_f1"])
    elapsed = time.perf_counter() - t0
    save_json({"config": c, "history": hist, "best_epoch": best, "device": str(device),
               "train_seconds_total": round(elapsed, 1)}, P["metrics"] / "improved_val.json")
    pd.DataFrame(hist).to_csv(P["metrics"] / "improved_history.csv", index=False)
    plot_history(hist, P["figures"] / "improved_training_curve.png")
    _timing(cfg, "improved_train", elapsed)
    return best


def _baseline_test_probs(cfg, df, corruption=None):
    b = bl.load_baseline(_p(cfg)["baseline_model"])
    X = extract_many(_paths(cfg, df), b["feature_params"], cfg["baseline"]["n_jobs"], corruption)
    return b["pipeline"].predict_proba(X), b["classes"]


def _cnn_test_probs(cfg, df, corruption=None):
    torch.set_num_threads(int(cfg["improved"]["torch_threads"]))
    device = cnn.get_device(cfg["improved"]["device"])
    model, meta = cnn.load_cnn(_p(cfg)["improved_model"], device)
    loader = make_loader(df, cfg["data"]["data_root"], meta["classes"], meta["image_size"], False,
                         cfg["evaluation"]["batch_size"], cfg["improved"]["num_workers"], cfg["seed"], corruption)
    probs, _ = cnn.predict_loader(model, loader, device)
    return probs, meta["classes"]


def _time_inference(cfg, paths):
    """Mean single-image latency (load + preprocess + predict, batch size 1) for both models."""
    out = {}
    b = bl.load_baseline(_p(cfg)["baseline_model"])
    t0 = time.perf_counter()
    for p in paths:
        b["pipeline"].predict_proba(extract_features(load_rgb(p), **b["feature_params"])[None])
    out["baseline_ms_per_image"] = 1000 * (time.perf_counter() - t0) / len(paths)
    torch.set_num_threads(int(cfg["improved"]["torch_threads"]))
    model, meta = cnn.load_cnn(_p(cfg)["improved_model"], "cpu")
    tf = eval_transform(meta["image_size"])
    with torch.no_grad():
        model(tf(load_rgb(paths[0])).unsqueeze(0))  # warm-up
        t0 = time.perf_counter()
        for p in paths:
            torch.softmax(model(tf(load_rgb(p)).unsqueeze(0)), 1)
    out["improved_ms_per_image_cpu"] = 1000 * (time.perf_counter() - t0) / len(paths)
    out["n_images_timed"] = len(paths)
    out["torch_threads"] = torch.get_num_threads()
    out["model_file_mb"] = {k: round(_p(cfg)[k].stat().st_size / 1e6, 2) for k in ["baseline_model", "improved_model"]}
    return out


# STEP PURPOSE: Input: both saved models + split.csv + test images. Compare after model selection.
def step_evaluate(cfg, force: bool = False):
    """FINAL test-set evaluation of both models (intended to be run ONCE), figures, misclassified list, timings."""
    log, P = _logger(cfg, "evaluate"), _p(cfg)
    # This guard belongs to this results directory; it is not a global test-data lock.
    flag = P["metrics"] / "TEST_SET_USED.json"
    if flag.exists() and not force:
        raise RuntimeError(f"Test set already evaluated ({load_json(flag)}). Use --force only if you understand "
                           "that repeated test evaluation invalidates the final result.")
    set_seed(cfg["seed"])
    t0 = time.perf_counter()
    df, classes = _load_split(cfg)
    te = df[df.split == "test"].reset_index(drop=True)
    y = np.array([classes.index(c) for c in te.label])
    summary, tables, mis = {}, [], []
    for name, fn in [("baseline", _baseline_test_probs), ("improved", _cnn_test_probs)]:
        probs, cls = fn(cfg, te)
        assert cls == classes, "class order mismatch"
        pred = probs.argmax(1)
        m = compute_metrics(y, pred, classes)
        summary[name] = m
        save_json(m, P["metrics"] / f"{name}_test.json")
        tables.append(per_class_table(m, name))
        plot_confusion(m["confusion_matrix"], classes, P["figures"] / f"confusion_{name}_test.png", f"{name} (test)")
        wrong = np.nonzero(pred != y)[0]
        mis.append(pd.DataFrame({"model": name, "rel_path": te.rel_path[wrong].values,
                                 "true": [classes[i] for i in y[wrong]], "pred": [classes[i] for i in pred[wrong]],
                                 "score_pred": probs[wrong, pred[wrong]].round(4)}))
        log.info(f"{name} TEST: acc={m['accuracy']:.4f} macroF1={m['macro_f1']:.4f}")
    pd.concat(tables).to_csv(P["metrics"] / "per_class_test.csv", index=False)
    pd.concat(mis).to_csv(P["metrics"] / "misclassified_test.csv", index=False)
    rng = np.random.default_rng(cfg["seed"])
    n = min(cfg["evaluation"]["timing_images"], len(te))
    timing = _time_inference(cfg, [_paths(cfg, te)[i] for i in rng.choice(len(te), n, replace=False)])
    save_json(timing, P["metrics"] / "inference_time.json")
    comp = pd.DataFrame([{"model": k, "accuracy": v["accuracy"], "macro_f1": v["macro_f1"], "n_test": v["n"],
                          "ms_per_image": timing[f"{k}_ms_per_image" if k == "baseline" else "improved_ms_per_image_cpu"]}
                         for k, v in summary.items()])
    comp.to_csv(P["metrics"] / "comparison_test.csv", index=False)
    save_json({"evaluated_at_utc": datetime.now(timezone.utc).isoformat(), "n_test": int(len(te))}, flag)
    _timing(cfg, "evaluate_test", time.perf_counter() - t0)
    log.info(f"comparison:\n{comp}")
    return summary


# STEP PURPOSE: Input: saved models + fixed test images. Perturb then predict; never retrain here.
def step_robustness(cfg):
    """Test-set robustness: blur, brightness, JPEG quality; metric drop vs clean for both models."""
    log, P, t0 = _logger(cfg, "robustness"), _p(cfg), time.perf_counter()
    df, classes = _load_split(cfg)
    te = df[df.split == "test"].reset_index(drop=True)
    y = np.array([classes.index(c) for c in te.label])
    r = cfg["robustness"]
    conds = [("clean", None)] + [("gaussian_blur", v) for v in r["gaussian_blur_radius"]] + \
            [("brightness", v) for v in r["brightness_factor"]] + [("jpeg", v) for v in r["jpeg_quality"]]
    rows = []
    for name, fn in [("baseline", _baseline_test_probs), ("improved", _cnn_test_probs)]:
        for cond, param in conds:
            probs, _ = fn(cfg, te, corruption_fn(cond, param))
            m = compute_metrics(y, probs.argmax(1), classes)
            rows.append({"model": name, "condition": cond, "param": param, "accuracy": m["accuracy"],
                         "macro_f1": m["macro_f1"]})
            log.info(f"{name} {cond}({param}): acc={m['accuracy']:.4f} macroF1={m['macro_f1']:.4f}")
    t = pd.DataFrame(rows)
    clean = t[t.condition == "clean"].set_index("model")
    t["acc_drop"] = t.apply(lambda x: clean.loc[x.model, "accuracy"] - x.accuracy, axis=1)
    t["macro_f1_drop"] = t.apply(lambda x: clean.loc[x.model, "macro_f1"] - x.macro_f1, axis=1)
    t.round(4).to_csv(P["metrics"] / "robustness_test.csv", index=False)
    _timing(cfg, "robustness", time.perf_counter() - t0)
    return t


# STEP PURPOSE: Input: misclassified_test.csv + original images. Save readable error thumbnails.
def step_gallery(cfg, max_per_model: int = 40, thumb: int = 128):
    """Write small thumbnails of misclassified test images to the git-ignored gallery folder (on demand)."""
    P = _p(cfg)
    mis = pd.read_csv(P["metrics"] / "misclassified_test.csv")
    root = Path(cfg["data"]["data_root"])
    for model, g in mis.groupby("model"):
        out = P["gallery"] / model
        out.mkdir(parents=True, exist_ok=True)
        for i, r in enumerate(g.head(max_per_model).itertuples()):
            im = load_rgb(root / r.rel_path)
            im.thumbnail((thumb, thumb), Image.BILINEAR)
            im.save(out / f"{i:03d}_true-{r.true}_pred-{r.pred}.jpg".replace("/", "-"), quality=80)
    return P["gallery"]
