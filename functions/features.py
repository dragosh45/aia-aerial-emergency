"""Handcrafted features for the baseline: HSV colour histograms + HOG (grayscale) on a resized image."""
from __future__ import annotations

import numpy as np
from joblib import Parallel, delayed
from PIL import Image
from skimage.feature import hog

from .datasets import load_rgb


def extract_features(img: Image.Image, size: int = 128, hsv_bins=(16, 8, 8), orientations: int = 9,
                     pixels_per_cell: int = 16, cells_per_block: int = 2) -> np.ndarray:
    """Feature vector = [normalised H, S, V histograms | HOG descriptor]."""
    img = img.convert("RGB").resize((size, size), Image.BILINEAR)
    # LEARNING: HSV separates hue, saturation and brightness; these are pixel values.
    hsv = np.asarray(img.convert("HSV"))
    hists = []
    for ch, bins in enumerate(hsv_bins):
        h, _ = np.histogram(hsv[..., ch], bins=bins, range=(0, 256))
        # Each histogram sums to 1: proportions of pixels, not raw pixel counts.
        hists.append(h / h.sum())
    gray = np.asarray(img.convert("L"), dtype=np.float32) / 255.0
    # At 128 px: 8x8 cells, 7x7 overlapping blocks, 2x2 cells/block, 9 bins.
    # HOG length = 7*7*2*2*9 = 1764; HSV adds 16+8+8 = 32 values.
    hog_vec = hog(gray, orientations=orientations, pixels_per_cell=(pixels_per_cell, pixels_per_cell),
                  cells_per_block=(cells_per_block, cells_per_block), block_norm="L2-Hys", feature_vector=True)
    # One image -> one 1796-number descriptor; no learned CNN weights here.
    return np.concatenate(hists + [hog_vec]).astype(np.float32)


def _one(path, params, corruption):
    img = load_rgb(path)
    if corruption is not None:
        img = corruption(img)
    return extract_features(img, **params)


def feature_params(cfg_baseline: dict) -> dict:
    """Map the config 'baseline' section to extract_features keyword arguments."""
    return {
        "size": cfg_baseline["image_size"],
        "hsv_bins": tuple(cfg_baseline["hsv_bins"]),
        "orientations": cfg_baseline["hog_orientations"],
        "pixels_per_cell": cfg_baseline["hog_pixels_per_cell"],
        "cells_per_block": cfg_baseline["hog_cells_per_block"],
    }


def extract_many(paths: list[str], params: dict, n_jobs: int = 8, corruption=None) -> np.ndarray:
    """Extract features for many images in parallel processes."""
    feats = Parallel(n_jobs=n_jobs, batch_size=16)(delayed(_one)(p, params, corruption) for p in paths)
    return np.stack(feats)
