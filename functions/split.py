"""Stratified, grouped train/val/test split: every duplicate cluster goes entirely into one split (no leakage)."""
from __future__ import annotations

import numpy as np
import pandas as pd


def grouped_stratified_split(df: pd.DataFrame, train: float = 0.70, val: float = 0.15, seed: int = 42,
                             group_col: str = "cluster_id", label_col: str = "label") -> pd.DataFrame:
    """Return a copy of df with a 'split' column in {train, val, test}.

    Each group (duplicate cluster) is assigned to the class of its majority label; within each class the
    groups are shuffled with the seed and assigned greedily until the cumulative image count reaches the
    train, then train+val fraction. Remaining groups go to test.
    """
    if not 0 < train < 1 or not 0 <= val < 1 or train + val >= 1:
        raise ValueError("Invalid split fractions")
    rng = np.random.default_rng(seed)
    out = df.copy()
    g = out.groupby(group_col)
    # LEARNING: assign by cluster majority label; do not relabel individual images.
    group_label = g[label_col].agg(lambda s: s.value_counts().sort_index().idxmax())
    group_size = g.size()
    assignment = {}
    for label in sorted(group_label.unique()):
        gids = group_label[group_label == label].index.to_numpy()
        # Shuffle whole clusters, not individual duplicate images.
        gids = gids[rng.permutation(len(gids))]
        total = group_size[gids].sum()
        cum = 0
        for gid in gids:
            frac_before = cum / total
            if frac_before < train:
                assignment[gid] = "train"
            elif frac_before < train + val:
                assignment[gid] = "val"
            else:
                assignment[gid] = "test"
            cum += group_size[gid]
    # Each cluster gets exactly one subset; target percentages are approximate.
    out["split"] = out[group_col].map(assignment)
    return out


def check_no_leakage(df: pd.DataFrame, group_col: str = "cluster_id") -> dict:
    """Verify splits are disjoint by path, sha256 and duplicate cluster; return a report dict."""
    rep = {}
    splits = ["train", "val", "test"]
    for col in ["rel_path", "sha256", group_col]:
        sets = {s: set(df.loc[df["split"] == s, col]) for s in splits}
        rep[f"overlap_{col}"] = {f"{a}-{b}": len(sets[a] & sets[b])
                                 for i, a in enumerate(splits) for b in splits[i + 1:]}
    rep["ok"] = all(v == 0 for d in rep.values() if isinstance(d, dict) for v in d.values())
    return rep


def split_table(df: pd.DataFrame, label_col: str = "label") -> pd.DataFrame:
    """Counts per class x split (with totals)."""
    t = pd.crosstab(df[label_col], df["split"], margins=True, margins_name="total")
    return t.reindex(columns=[c for c in ["train", "val", "test", "total"] if c in t.columns])
