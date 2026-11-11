"""SYNTHETIC smoke-test dataset generator (coloured patterns, NOT real aerial images) incl. injected duplicates."""
from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

SYNTH_CLASSES = ["synth_collapsed", "synth_fire", "synth_flood", "synth_normal", "synth_traffic"]
_COLORS = {"synth_collapsed": (120, 110, 100), "synth_fire": (220, 80, 20), "synth_flood": (60, 90, 170),
           "synth_normal": (70, 150, 70), "synth_traffic": (90, 90, 90)}


def _make(label: str, rng: np.random.Generator, size: int) -> Image.Image:
    base = np.array(_COLORS[label], dtype=np.float32)
    arr = np.clip(base + rng.normal(0, 25, (size, size, 3)), 0, 255).astype(np.uint8)
    img = Image.fromarray(arr)
    d = ImageDraw.Draw(img)
    for _ in range(int(rng.integers(3, 8))):
        x, y = rng.integers(0, size, 2)
        r = int(rng.integers(4, size // 4))
        col = tuple(int(v) for v in rng.integers(0, 255, 3))
        if label in ("synth_traffic", "synth_collapsed"):
            d.rectangle([x, y, x + r, y + r // 2], fill=col)
        else:
            d.ellipse([x, y, x + r, y + r], fill=col)
    return img


def make_synthetic_dataset(root: str | Path, per_class: int = 12, size: int = 64, seed: int = 0) -> Path:
    """Write root/<class>/img_XXX.png; adds 1 exact duplicate, 1 near-duplicate and 1 corrupted file."""
    root = Path(root)
    rng = np.random.default_rng(seed)
    for c in SYNTH_CLASSES:
        (root / c).mkdir(parents=True, exist_ok=True)
        for i in range(per_class):
            _make(c, rng, size).save(root / c / f"img_{i:03d}.png")
    fire = root / "synth_fire"
    (fire / "img_dup_exact.png").write_bytes((fire / "img_000.png").read_bytes())
    near = Image.open(fire / "img_001.png").convert("RGB")
    near.putpixel((0, 0), (0, 0, 0))
    near.save(fire / "img_dup_near.png")
    (root / "synth_normal" / "img_corrupt.png").write_bytes(b"\x89PNG\r\n\x1a\nthis is not a valid png")
    return root
