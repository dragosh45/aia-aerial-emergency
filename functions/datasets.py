"""PyTorch Dataset / DataLoader built from the split CSV (paths relative to data_root)."""
from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import pandas as pd
import torch
from PIL import Image
from torch.utils.data import DataLoader, Dataset
from torchvision import transforms as T

from .transforms import eval_transform, train_transform


def load_rgb(path: str | Path) -> Image.Image:
    """Open an image as RGB PIL image."""
    with Image.open(path) as im:
        return im.convert("RGB")


class AerialDataset(Dataset):
    """Images + integer labels; optional PIL-level corruption applied (at original resolution) before transforms.

    If cache_size is set, every image is decoded once, corrupted (optional) and resized to cache_size x cache_size
    with the same Resize op as eval_transform, then kept in RAM. This avoids re-decoding large JPEGs every epoch
    and allows num_workers=0 (useful when /dev/shm is small, e.g. in containers).
    """

    def __init__(self, df: pd.DataFrame, data_root: str | Path, classes: list[str], transform, corruption=None,
                 cache_size: int | None = None, n_threads: int = 16):
        self.paths = [str(Path(data_root) / p) for p in df["rel_path"]]
        # LEARNING: the folder label becomes an integer, not a pixel or feature.
        self.labels = [classes.index(c) for c in df["label"]]
        self.transform = transform
        self.corruption = corruption
        self.cache = None
        if cache_size:
            resize = T.Resize((cache_size, cache_size))
            with ThreadPoolExecutor(max_workers=n_threads) as ex:
                # Cache resized PIL images, not final augmented tensors; augmentation stays random.
                self.cache = list(ex.map(lambda p: resize(self._load(p)), self.paths))

    def _load(self, path):
        img = load_rgb(path)
        return self.corruption(img) if self.corruption is not None else img

    def __len__(self):
        return len(self.paths)

    def __getitem__(self, i):
        img = self.cache[i] if self.cache is not None else self._load(self.paths[i])
        # One item: (float tensor [3,H,W], integer class ID); DataLoader stacks batches.
        return self.transform(img), self.labels[i]


def _worker_init(_):
    torch.set_num_threads(1)


def make_loader(df, data_root, classes, size, train: bool, batch_size: int, num_workers: int,
                seed: int = 42, corruption=None, cache: bool = True) -> DataLoader:
    """DataLoader: augmentation + shuffling only when train=True; optional RAM cache of resized images."""
    ds = AerialDataset(df, data_root, classes, train_transform(size) if train else eval_transform(size), corruption,
                       cache_size=size if cache else None)
    g = torch.Generator()
    g.manual_seed(seed)
    return DataLoader(ds, batch_size=batch_size, shuffle=train, num_workers=num_workers, generator=g,
                      worker_init_fn=_worker_init if num_workers else None,
                      persistent_workers=bool(num_workers) and train, drop_last=False)
