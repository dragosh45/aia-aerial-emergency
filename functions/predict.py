"""Single-image inference used by the demo app (improved CNN by default, baseline optional)."""
from __future__ import annotations

import time
from pathlib import Path

import matplotlib
import numpy as np
import torch
import torch.nn.functional as F
from PIL import Image

from .baseline import load_baseline
from .cnn import load_cnn
from .features import extract_features
from .transforms import eval_transform

WARNING_TEXT = ("ATENTIE: scorul afisat este iesirea modelului (softmax), NU o certitudine sau o probabilitate "
                "calibrata. Prototip academic - NU se foloseste pentru decizii operationale de urgenta.")


class Predictor:
    """Load a saved model once and return class probabilities (plus optional Grad-CAM) for PIL images."""

    def __init__(self, model_path: str | Path, kind: str = "improved"):
        self.model_path = Path(model_path)
        self.kind = kind
        if kind == "improved":
            # LEARNING: rebuild architecture + load saved AIDER weights; no training here.
            self.model, meta = load_cnn(self.model_path, "cpu")
            self.arch = meta.get("arch", "unknown")
            self.classes = meta["classes"]
            self.image_size = int(meta["image_size"])
            self.tf = eval_transform(self.image_size)
        elif kind == "baseline":
            b = load_baseline(self.model_path)
            self.pipe, self.classes, self.params = b["pipeline"], b["classes"], b["feature_params"]
            self.arch = "hsv_hog_svm"
            self.image_size = int(self.params.get("size", 128))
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
        """Return {'label', 'score', 'probabilities': {class: p}, 'warning', 'latency_ms'}."""
        t0 = time.perf_counter()
        p = self.predict_proba(img)
        latency_ms = (time.perf_counter() - t0) * 1000.0
        # Choose the largest score, then translate its index back to a class name.
        k = int(np.argmax(p))
        return {"label": self.classes[k], "score": float(p[k]),
                "probabilities": {c: float(v) for c, v in zip(self.classes, p)},
                "warning": WARNING_TEXT, "latency_ms": round(latency_ms, 2)}

    def explain_gradcam(self, img: Image.Image, target_idx: int | None = None, alpha: float = 0.45,
                        layer_idx: int = -1) -> Image.Image | None:
        """Compute a Grad-CAM overlay on a convolutional feature block (CNN models only).

        layer_idx=-1 (default) = last block (features[12] for MobileNetV3-Small: 7x7x576, most semantic).
        Earlier blocks (e.g. 8 -> 14x14x48, 3 -> 28x28x24) give finer but less class-specific maps.
        """
        if self.kind != "improved" or not hasattr(self.model, "features"):
            return None
        rgb = img.convert("RGB")
        x = self.tf(rgb).unsqueeze(0)
        activations: list[torch.Tensor] = []
        gradients: list[torch.Tensor] = []
        n_blocks = len(self.model.features)
        safe_idx = layer_idx if layer_idx < 0 else min(layer_idx, n_blocks - 1)
        target_layer = self.model.features[safe_idx]

        def fwd_hook(_module, _inp, out):
            activations.append(out)

        def bwd_hook(_module, _grad_in, grad_out):
            gradients.append(grad_out[0])

        h_fwd = target_layer.register_forward_hook(fwd_hook)
        h_bwd = target_layer.register_full_backward_hook(bwd_hook)
        try:
            self.model.zero_grad(set_to_none=True)
            logits = self.model(x)
            cls_idx = int(logits.argmax(1).item()) if target_idx is None else int(target_idx)
            logits[0, cls_idx].backward()
            act = activations[0].detach()[0]       # [C, H, W]
            grad = gradients[0].detach()[0]        # [C, H, W]
            weights = grad.mean(dim=(1, 2), keepdim=True)
            cam = F.relu((weights * act).sum(dim=0))
            if float(cam.max()) > 0:
                cam = cam / cam.max()
            cam_resized = F.interpolate(
                cam.unsqueeze(0).unsqueeze(0),
                size=(rgb.height, rgb.width),
                mode="bilinear",
                align_corners=False,
            )[0, 0].cpu().numpy()
        finally:
            h_fwd.remove()
            h_bwd.remove()
            self.model.zero_grad(set_to_none=True)

        cmap = matplotlib.colormaps["inferno"]
        heat = (cmap(cam_resized)[:, :, :3] * 255.0).astype(np.uint8)
        base = np.asarray(rgb, dtype=np.float32)
        blend = np.clip((1.0 - alpha) * base + alpha * heat.astype(np.float32), 0, 255).astype(np.uint8)
        return Image.fromarray(blend)
