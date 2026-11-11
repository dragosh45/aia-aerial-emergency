"""Single-image inference used by the demo app (improved CNN by default, baseline optional)."""
from __future__ import annotations

from pathlib import Path

import numpy as np
import torch
from PIL import Image

from .baseline import load_baseline
from .cnn import load_cnn
from .features import extract_features
from .transforms import eval_transform

WARNING_TEXT = ("ATENTIE: scorul afisat este iesirea modelului (softmax), NU o certitudine sau o probabilitate "
                "calibrata. Prototip academic - NU se foloseste pentru decizii operationale de urgenta.")


class Predictor:
    """Load a saved model once and return class probabilities for PIL images."""

    def __init__(self, model_path: str | Path, kind: str = "improved"):
        self.kind = kind
        if kind == "improved":
            # LEARNING: rebuild architecture + load saved AIDER weights; no training here.
            self.model, meta = load_cnn(model_path, "cpu")
            self.classes = meta["classes"]
            self.tf = eval_transform(meta["image_size"])
        elif kind == "baseline":
            b = load_baseline(model_path)
            self.pipe, self.classes, self.params = b["pipeline"], b["classes"], b["feature_params"]
        else:
            raise ValueError(kind)

    @torch.no_grad()
    def predict_proba(self, img: Image.Image) -> np.ndarray:
        """Probability vector (order = self.classes)."""
        img = img.convert("RGB")
        if self.kind == "improved":
            return torch.softmax(self.model(self.tf(img).unsqueeze(0)), 1)[0].numpy()
        return self.pipe.predict_proba(extract_features(img, **self.params)[None])[0]

    def predict(self, img: Image.Image) -> dict:
        """Return {'label', 'score', 'probabilities': {class: p}, 'warning'}."""
        p = self.predict_proba(img)
        # Choose the largest score, then translate its index back to a class name.
        k = int(np.argmax(p))
        return {"label": self.classes[k], "score": float(p[k]),
                "probabilities": {c: float(v) for c, v in zip(self.classes, p)}, "warning": WARNING_TEXT}
