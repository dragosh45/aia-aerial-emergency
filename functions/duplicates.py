"""Exact duplicates (sha256) and near-duplicates (perceptual hash, Hamming distance) grouped into clusters with union-find."""
from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import imagehash
import numpy as np
import pandas as pd
from PIL import Image


class UnionFind:
    """Minimal union-find (disjoint set) structure."""

    def __init__(self, n: int):
        self.parent = list(range(n))

    def find(self, i: int) -> int:
        while self.parent[i] != i:
            self.parent[i] = self.parent[self.parent[i]]
            i = self.parent[i]
        return i

    def union(self, a: int, b: int) -> None:
        ra, rb = self.find(a), self.find(b)
        if ra != rb:
            self.parent[max(ra, rb)] = min(ra, rb)


def phash_of(path: str | Path, hash_size: int = 8) -> str:
    """Perceptual hash (pHash) of an image as hex string."""
    with Image.open(path) as im:
        return str(imagehash.phash(im.convert("RGB"), hash_size=hash_size))


def compute_phashes(paths: list[str], hash_size: int = 8, n_threads: int = 16) -> list[str]:
    """pHash for a list of image paths (parallel threads)."""
    with ThreadPoolExecutor(max_workers=n_threads) as ex:
        return list(ex.map(lambda p: phash_of(p, hash_size), paths))


def _hex_to_bits(hexes: list[str]) -> np.ndarray:
    """Convert hex hashes to a (n, nbits) uint8 bit matrix."""
    as_bytes = np.array([np.frombuffer(bytes.fromhex(h), dtype=np.uint8) for h in hexes])
    return np.unpackbits(as_bytes, axis=1)


def near_duplicate_pairs(hexes: list[str], max_hamming: int, block: int = 1024) -> list[tuple[int, int, int]]:
    """All pairs (i, j, distance) with i<j and Hamming distance <= max_hamming (blocked, vectorised)."""
    bits = _hex_to_bits(hexes).astype(np.int16)
    n = len(hexes)
    pairs = []
    for s in range(0, n, block):
        a = bits[s:s + block]
        # Hamming distance via dot products: d = |a| + |b| - 2 a.b
        d = a.sum(1)[:, None] + bits.sum(1)[None, :] - 2 * (a @ bits.T)
        ii, jj = np.nonzero(d <= max_hamming)
        for i, j in zip(ii + s, jj):
            if i < j:
                pairs.append((int(i), int(j), int(d[i - s, j])))
    return pairs


def find_duplicate_clusters(manifest: pd.DataFrame, data_root: str | Path, hash_size: int = 8,
                            max_hamming: int = 4) -> tuple[pd.DataFrame, pd.DataFrame]:
    """Add phash + cluster_id columns to the (readable-only) manifest and return (manifest, pairs table).

    Exact duplicates share the sha256; near-duplicates have pHash distance <= max_hamming.
    Both are merged in the same cluster so that a whole cluster always goes to one split.
    """
    df = manifest.reset_index(drop=True).copy()
    root = Path(data_root)
    df["phash"] = compute_phashes([str(root / p) for p in df["rel_path"]], hash_size)
    uf = UnionFind(len(df))
    rows = []
    for _, idx in df.groupby("sha256").indices.items():
        for k in idx[1:]:
            uf.union(int(idx[0]), int(k))
            rows.append((int(idx[0]), int(k), 0, "exact"))
    for i, j, d in near_duplicate_pairs(df["phash"].tolist(), max_hamming):
        if df.at[i, "sha256"] == df.at[j, "sha256"]:
            continue
        uf.union(i, j)
        rows.append((i, j, d, "near"))
    roots = [uf.find(i) for i in range(len(df))]
    remap = {r: k for k, r in enumerate(sorted(set(roots)))}
    df["cluster_id"] = [remap[r] for r in roots]
    df["cluster_size"] = df.groupby("cluster_id")["rel_path"].transform("size")
    pairs = pd.DataFrame(rows, columns=["i", "j", "hamming", "kind"])
    if len(pairs):
        pairs["path_i"] = df.loc[pairs["i"], "rel_path"].values
        pairs["path_j"] = df.loc[pairs["j"], "rel_path"].values
        pairs["label_i"] = df.loc[pairs["i"], "label"].values
        pairs["label_j"] = df.loc[pairs["j"], "label"].values
        pairs["cross_class"] = pairs["label_i"] != pairs["label_j"]
    return df, pairs


def duplicate_summary(df: pd.DataFrame, pairs: pd.DataFrame) -> dict:
    """Statistics about exact / near duplicates and clusters."""
    exact = pairs[pairs["kind"] == "exact"] if len(pairs) else pairs
    near = pairs[pairs["kind"] == "near"] if len(pairs) else pairs
    multi = df[df["cluster_size"] > 1]
    return {
        "n_images": int(len(df)),
        "n_exact_duplicate_pairs": int(len(exact)),
        "n_images_in_exact_groups": int(df.duplicated("sha256", keep=False).sum()),
        "n_redundant_exact_copies": int(df.duplicated("sha256", keep="first").sum()),
        "n_near_duplicate_pairs": int(len(near)),
        "n_clusters_total": int(df["cluster_id"].nunique()),
        "n_clusters_size_gt1": int(multi["cluster_id"].nunique()),
        "n_images_in_clusters_size_gt1": int(len(multi)),
        "max_cluster_size": int(df["cluster_size"].max()) if len(df) else 0,
        "n_cross_class_pairs": int(pairs["cross_class"].sum()) if len(pairs) else 0,
    }
