"""Download + MD5 check + extraction of the AIDER dataset (Zenodo 10.5281/zenodo.3888300, CC BY 4.0).

Usage (from the project root):  python data/download_aider.py [--config configs/config.yaml]
Images are written to data.download_dir from the config (outside the repository) and must NOT be committed.
Citation: C. Kyrkou and T. Theocharides, "EmergencyNet: Efficient Aerial Image Classification for Drone-Based
Emergency Monitoring Using Atrous Convolutional Feature Fusion," IEEE JSTARS, vol. 13, pp. 1687-1699, 2020.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from functions.download import download_and_extract  # noqa: E402
from functions.utils import load_config  # noqa: E402

if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--config", default=None)
    args = ap.parse_args()
    cfg = load_config(args.config)
    d = cfg["data"]
    download_and_extract(d["url"], d["download_dir"], d["md5"])
    print(f"Done. Set data.data_root in the config to the folder containing the class sub-folders "
          f"(currently: {d['data_root']}).")
