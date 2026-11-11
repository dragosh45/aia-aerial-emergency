"""Image transforms: augmentation for training only, deterministic resize/normalise for val/test, and test-time corruptions."""
from __future__ import annotations

import io

from PIL import Image, ImageEnhance, ImageFilter
from torchvision import transforms as T

IMAGENET_MEAN = [0.485, 0.456, 0.406]
IMAGENET_STD = [0.229, 0.224, 0.225]


def train_transform(size: int) -> T.Compose:
    """Augmentation (TRAIN ONLY): random crop/scale, flips, small rotation, mild colour jitter."""
    return T.Compose([
        T.RandomResizedCrop(size, scale=(0.7, 1.0), ratio=(0.85, 1.15)),
        T.RandomHorizontalFlip(),
        T.RandomVerticalFlip(),  # aerial views have no canonical "up"
        T.RandomRotation(15),
        T.ColorJitter(brightness=0.2, contrast=0.2, saturation=0.15, hue=0.02),
        # LEARNING: uint8 HxWx3 pixels -> float32 3xHxW values scaled to [0,1].
        T.ToTensor(),
        # Per channel: (value - ImageNet mean) / ImageNet std; values can be negative.
        T.Normalize(IMAGENET_MEAN, IMAGENET_STD),
    ])


def eval_transform(size: int) -> T.Compose:
    """Deterministic transform for validation / test / demo."""
    return T.Compose([T.Resize((size, size)), T.ToTensor(), T.Normalize(IMAGENET_MEAN, IMAGENET_STD)])


def gaussian_blur(img: Image.Image, radius: float) -> Image.Image:
    """Gaussian blur corruption."""
    return img.filter(ImageFilter.GaussianBlur(radius))


def brightness(img: Image.Image, factor: float) -> Image.Image:
    """Brightness change (factor <1 darker, >1 brighter)."""
    return ImageEnhance.Brightness(img).enhance(factor)


def jpeg_compress(img: Image.Image, quality: int) -> Image.Image:
    """Re-encode as JPEG with the given quality."""
    buf = io.BytesIO()
    img.convert("RGB").save(buf, format="JPEG", quality=int(quality))
    buf.seek(0)
    return Image.open(buf).convert("RGB")


def corruption_fn(name: str, param):
    """Return a PIL->PIL function for a named corruption (or None for 'clean')."""
    if name == "clean":
        return None
    fns = {"gaussian_blur": gaussian_blur, "brightness": brightness, "jpeg": jpeg_compress}
    if name not in fns:
        raise ValueError(f"Unknown corruption {name}")
    return lambda im: fns[name](im, param)
