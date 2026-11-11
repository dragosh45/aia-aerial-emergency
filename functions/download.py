"""Download AIDER.zip from Zenodo, verify MD5 and extract it (outside the repository)."""
from __future__ import annotations

import hashlib
import urllib.request
import zipfile
from pathlib import Path


def md5_file(path: str | Path, chunk: int = 1 << 20) -> str:
    """MD5 hex digest of a file."""
    h = hashlib.md5()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(chunk), b""):
            h.update(block)
    return h.hexdigest()


def download_and_extract(url: str, dest_dir: str | Path, md5: str, max_attempts: int = 2, logger=None) -> Path:
    """Download (max_attempts tries) to dest_dir/AIDER.zip, check MD5, extract; return the extraction folder."""
    dest = Path(dest_dir)
    dest.mkdir(parents=True, exist_ok=True)
    zpath = dest / "AIDER.zip"
    log = logger.info if logger else print
    if zpath.exists() and md5_file(zpath) == md5:
        log(f"{zpath} already present, MD5 OK")
    else:
        for attempt in range(1, max_attempts + 1):
            log(f"download attempt {attempt}/{max_attempts}: {url}")
            try:
                urllib.request.urlretrieve(url, zpath)
            except Exception as e:  # noqa: BLE001
                log(f"download failed: {e}")
                continue
            got = md5_file(zpath)
            if got == md5:
                log("MD5 OK")
                break
            log(f"MD5 mismatch: expected {md5}, got {got}")
        else:
            raise RuntimeError("AIDER download failed after max attempts (see log)")
    with zipfile.ZipFile(zpath) as z:
        z.extractall(dest)
    log(f"extracted to {dest}")
    return dest
