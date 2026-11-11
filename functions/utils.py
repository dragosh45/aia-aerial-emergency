"""Common helpers: config loading, global seeding, logging, environment info, JSON IO."""
from __future__ import annotations

import copy
import json
import logging
import os
import platform
import random
import sys
from pathlib import Path

import numpy as np
import yaml

PROJECT_ROOT = Path(__file__).resolve().parents[1]


def load_config(path: str | Path | None = None) -> dict:
    """Load the YAML config and resolve relative paths against the project root."""
    # Only paths.* output values are resolved against PROJECT_ROOT below.
    # data.data_root/download_dir are used as written; make them valid on your machine.
    path = Path(path) if path else PROJECT_ROOT / "configs" / "config.yaml"
    with open(path, "r", encoding="utf-8") as f:
        cfg = yaml.safe_load(f)
    return resolve_paths(cfg)


def resolve_paths(cfg: dict) -> dict:
    """Return a copy of cfg where paths.* entries are absolute."""
    cfg = copy.deepcopy(cfg)
    for key, val in cfg.get("paths", {}).items():
        p = Path(val)
        cfg["paths"][key] = str(p if p.is_absolute() else PROJECT_ROOT / p)
    return cfg


def set_seed(seed: int) -> None:
    """Fix the seeds of python, numpy and torch (if installed) for reproducibility."""
    # Same seed -> repeatable pseudo-random sequence in each library (where supported).
    random.seed(seed)
    np.random.seed(seed)
    # This affects newly started Python interpreters; it cannot reset hash randomisation
    # in this already-running interpreter. Library RNG seeding below is still effective.
    os.environ["PYTHONHASHSEED"] = str(seed)
    try:
        import torch

        torch.manual_seed(seed)
        torch.cuda.manual_seed_all(seed)
    except ImportError:  # pragma: no cover
        pass


def get_logger(name: str, log_file: str | Path | None = None) -> logging.Logger:
    """Create a logger writing to stdout and optionally to a file."""
    logger = logging.getLogger(name)
    logger.setLevel(logging.INFO)
    fmt = logging.Formatter("%(asctime)s [%(levelname)s] %(name)s: %(message)s")
    if not any(isinstance(h, logging.StreamHandler) and not isinstance(h, logging.FileHandler)
               for h in logger.handlers):
        sh = logging.StreamHandler(sys.stdout)
        sh.setFormatter(fmt)
        logger.addHandler(sh)
    if log_file:
        Path(log_file).parent.mkdir(parents=True, exist_ok=True)
        if not any(isinstance(h, logging.FileHandler) and h.baseFilename == str(Path(log_file).resolve())
                   for h in logger.handlers):
            fh = logging.FileHandler(log_file, encoding="utf-8")
            fh.setFormatter(fmt)
            logger.addHandler(fh)
    return logger


def save_json(obj, path: str | Path) -> None:
    """Write obj as pretty JSON (creating parent folders)."""
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(obj, f, indent=2, ensure_ascii=False, default=str)


def load_json(path: str | Path):
    """Read a JSON file."""
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def environment_info() -> dict:
    """Collect versions of python, OS and key libraries plus CPU/GPU info."""
    info = {
        "python": sys.version.split()[0],
        "platform": platform.platform(),
        "cpu_count": os.cpu_count(),
    }
    cg = Path("/sys/fs/cgroup/cpu.max")  # container CPU quota (Linux cgroup v2), if any
    if cg.exists():
        quota, period = cg.read_text().split()[:2]
        info["cgroup_cpu_max"] = f"{quota} {period}"
        if quota != "max":
            info["effective_cpus_cgroup"] = int(quota) / int(period)
    for mod in ["numpy", "pandas", "sklearn", "skimage", "PIL", "imagehash", "torch", "torchvision",
                "matplotlib", "gradio"]:
        try:
            m = __import__(mod)
            info[mod] = getattr(m, "__version__", "unknown")
        except ImportError:
            info[mod] = "not installed"
    try:
        import torch

        info["cuda_available"] = torch.cuda.is_available()
        info["torch_num_threads"] = torch.get_num_threads()
    except ImportError:  # pragma: no cover
        pass
    return info
