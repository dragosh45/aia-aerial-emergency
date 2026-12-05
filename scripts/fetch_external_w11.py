"""Search and download legally licensed (CC / Public Domain) aerial photographs from Wikimedia Commons
for the W11 'new conditions' external generalization test (outside AIDER).

Saves images into local_data/external_w11/ (gitignored) and writes metadata.csv + contact sheet for visual audit.
"""
from __future__ import annotations

import csv
import json
import re
import time
import urllib.parse
import urllib.request
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "local_data" / "external_w11"
OUT_DIR.mkdir(parents=True, exist_ok=True)

HEADERS = {"User-Agent": "AIA-Academic-Research-Project/1.0 (University of Craiova; educational non-commercial)"}

# Carefully targeted aerial/drone queries (preferring post-2020 events & USGov/CC aerial photos outside AIDER 2020)
QUERIES = {
    "collapsed_building": [
        "aerial view earthquake collapsed building rubble",
        "drone view earthquake building collapse debris 2023",
        "aerial view destroyed buildings earthquake",
    ],
    "fire": [
        "aerial view wildfire smoke flames forest",
        "aerial photograph forest fire smoke",
        "helicopter view wildfire burning",
    ],
    "flooded_areas": [
        "aerial view flooded houses water",
        "aerial photograph flood submerged town",
        "drone view flooding river houses",
    ],
    "traffic_incident": [
        "aerial view highway car accident traffic",
        "car crash highway aerial",
        "traffic jam road accident police",
        "highway collision emergency vehicles",
    ],
    "normal": [
        "aerial view town houses",
        "aerial view forest fields",
        "aerial view highway landscape",
        "drone photo city buildings",
    ],
}

ALLOWED_LICENSE_PATTERNS = (
    "cc by", "cc-by", "cc0", "public domain", "pd-", "pd ", "usgs", "nasa", "fema", "usaf", "noaa", "usgov"
)


def api_get(params: dict) -> dict:
    url = "https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=20) as resp:
        return json.loads(resp.read().decode("utf-8"))


def strip_html(s: str) -> str:
    return re.sub(r"<[^>]+>", "", s or "").strip()


def search_class(cls: str, queries: list[str], target_n: int = 8) -> list[dict]:
    found = []
    seen_titles = set()
    for q in queries:
        if len(found) >= target_n:
            break
        data = api_get({
            "action": "query",
            "format": "json",
            "generator": "search",
            "gsrnamespace": "6",  # File:
            "gsrsearch": f"{q} filetype:bitmap",
            "gsrlimit": "20",
            "prop": "imageinfo",
            "iiprop": "url|size|mime|extmetadata",
            "iiurlwidth": "800",
        })
        pages = data.get("query", {}).get("pages", {})
        for page in sorted(pages.values(), key=lambda p: p.get("index", 999)):
            if len(found) >= target_n:
                break
            title = page.get("title", "")
            if title in seen_titles or not title.lower().endswith((".jpg", ".jpeg", ".png")):
                continue
            ii = (page.get("imageinfo") or [None])[0]
            if not ii:
                continue
            mime = ii.get("mime", "")
            if mime not in ("image/jpeg", "image/png"):
                continue
            w, h = ii.get("width", 0), ii.get("height", 0)
            if w < 300 or h < 200 or (w / max(h, 1)) > 2.5 or (h / max(w, 1)) > 2.0:
                continue
            meta = ii.get("extmetadata", {})
            lic = strip_html(meta.get("LicenseShortName", {}).get("value", ""))
            lic_low = lic.lower()
            if not any(tok in lic_low for tok in ALLOWED_LICENSE_PATTERNS):
                continue
            thumb_url = ii.get("thumburl") or ii.get("url")
            desc_url = ii.get("descriptionurl") or f"https://commons.wikimedia.org/wiki/{urllib.parse.quote(title.replace(' ', '_'))}"
            seen_titles.add(title)
            found.append({
                "class": cls,
                "title": title,
                "thumb_url": thumb_url,
                "source_url": desc_url,
                "license": lic,
                "date": strip_html(meta.get("DateTimeOriginal", {}).get("value", ""))[:10],
            })
        time.sleep(0.3)
    return found


def download_candidates():
    all_rows = []
    for cls, qs in QUERIES.items():
        cands = search_class(cls, qs, target_n=7)
        print(f"{cls}: found {len(cands)} licensed candidates")
        idx = 0
        for c in cands:
            idx += 1
            fname = f"{cls}_{idx:02d}.jpg"
            fpath = OUT_DIR / fname
            try:
                req = urllib.request.Request(c["thumb_url"], headers=HEADERS)
                with urllib.request.urlopen(req, timeout=25) as resp:
                    raw = resp.read()
                fpath.write_bytes(raw)
                im = Image.open(fpath).convert("RGB")
                im.save(fpath, format="JPEG", quality=92)
                all_rows.append({
                    "filename": fname,
                    "true_label": cls,
                    "source_url": c["source_url"],
                    "license": c["license"],
                    "wikimedia_title": c["title"],
                    "orig_date": c["date"],
                })
                time.sleep(0.25)
            except Exception as exc:
                print(f"  skip {c['title']}: {exc}")
                fpath.unlink(missing_ok=True)

    meta_path = OUT_DIR / "candidates_metadata.csv"
    with meta_path.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=["filename", "true_label", "source_url", "license", "wikimedia_title", "orig_date"])
        w.writeheader()
        w.writerows(all_rows)
    print(f"Saved {len(all_rows)} candidate images to {OUT_DIR} and {meta_path}")


if __name__ == "__main__":
    download_candidates()
