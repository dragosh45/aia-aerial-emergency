"""Dataset manifest: one row per image (relative path, class, size in bytes, sha256, width, height, readability)."""
from __future__ import annotations

import hashlib
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import pandas as pd
from PIL import Image

DEFAULT_EXTS = (".jpg", ".jpeg", ".png", ".bmp")


def sha256_file(path: str | Path, chunk: int = 1 << 20) -> str:
    """Return the SHA-256 hex digest of a file."""
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(chunk), b""):
            h.update(block)
    return h.hexdigest()


def find_class_dirs(data_root: str | Path, exts=DEFAULT_EXTS) -> list[Path]:
    """Return the immediate sub-folders of data_root that contain at least one image (= classes)."""
    root = Path(data_root)
    if not root.is_dir():
        raise FileNotFoundError(f"data_root does not exist: {root}")
    exts = tuple(e.lower() for e in exts)
    dirs = [d for d in sorted(root.iterdir()) if d.is_dir() and not d.name.startswith((".", "__"))
            and any(p.suffix.lower() in exts for p in d.rglob("*"))]
    if not dirs:
        raise RuntimeError(f"No class folders with images found in {root}")
    return dirs


def check_image(path: str | Path) -> dict:
    """Try to fully decode an image; return readability flag, size and mode (corrupted-image check)."""
    try:
        with Image.open(path) as im:
            im.verify()
        with Image.open(path) as im:
            im.load()
            return {"readable": True, "width": im.width, "height": im.height, "mode": im.mode, "error": ""}
    except Exception as e:  # noqa: BLE001 - any decoding failure means corrupted
        return {"readable": False, "width": -1, "height": -1, "mode": "", "error": f"{type(e).__name__}: {e}"}


def _row(args):
    path, root, label = args
    info = check_image(path)
    return {
        "rel_path": str(Path(path).relative_to(root)).replace("\\", "/"),
        "label": label,
        "size_bytes": Path(path).stat().st_size,
        "sha256": sha256_file(path),
        **info,
    }


def build_manifest(data_root: str | Path, exts=DEFAULT_EXTS, n_threads: int = 16) -> pd.DataFrame:
    """Scan data_root/<class>/** and return the manifest DataFrame sorted by path."""
    root = Path(data_root)
    exts = tuple(e.lower() for e in exts)
    jobs = []
    for d in find_class_dirs(root, exts):
        for p in sorted(d.rglob("*")):
            if p.is_file() and p.suffix.lower() in exts:
                jobs.append((p, root, d.name))
    with ThreadPoolExecutor(max_workers=n_threads) as ex:
        rows = list(ex.map(_row, jobs))
    df = pd.DataFrame(rows).sort_values("rel_path").reset_index(drop=True)
    return df


def class_names(manifest: pd.DataFrame) -> list[str]:
    """Sorted list of class names (defines the label index order everywhere)."""
    return sorted(manifest["label"].unique().tolist())
