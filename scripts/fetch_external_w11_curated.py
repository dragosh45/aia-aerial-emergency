"""Politely fetch aerial photos for collapsed_building, flooded_areas, and traffic_incident from Wikimedia Commons
with 1.5s rate limiting and visual audit sheet generation."""
from __future__ import annotations

import csv
import json
import math
import re
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "local_data" / "external_w11_curated"
OUT_DIR.mkdir(parents=True, exist_ok=True)
HEADERS = {"User-Agent": "AIA-Academic-Research-Project/1.0 (https://ace.ucv.ro; educational research)"}
ALLOWED_LIC = ("cc by", "cc-by", "cc0", "public domain", "pd-", "pd ", "usgs", "nasa", "fema", "usaf", "noaa", "usgov")


def api_get(params: dict) -> dict:
    url = "https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(params)
    for attempt in range(3):
        try:
            req = urllib.request.Request(url, headers=HEADERS)
            with urllib.request.urlopen(req, timeout=25) as resp:
                return json.loads(resp.read().decode("utf-8"))
        except urllib.error.HTTPError as exc:
            if exc.code == 429 and attempt < 2:
                time.sleep(4 * (attempt + 1))
                continue
            raise
    return {}


def strip_html(s: str) -> str:
    return re.sub(r"<[^>]+>", "", s or "").strip()


def extract_pages(data: dict, limit: int, seen: set[str]) -> list[dict]:
    items = []
    pages = data.get("query", {}).get("pages", {})
    for page in sorted(pages.values(), key=lambda p: p.get("index", 999)):
        if len(items) >= limit:
            break
        title = page.get("title", "")
        if title in seen or not title.lower().endswith((".jpg", ".jpeg", ".png")):
            continue
        ii = (page.get("imageinfo") or [None])[0]
        if not ii or ii.get("mime") not in ("image/jpeg", "image/png"):
            continue
        w, h = ii.get("width", 0), ii.get("height", 0)
        if w < 350 or h < 240 or (w / max(h, 1)) > 2.3:
            continue
        meta = ii.get("extmetadata", {})
        lic = strip_html(meta.get("LicenseShortName", {}).get("value", ""))
        if not any(tok in lic.lower() for tok in ALLOWED_LIC):
            continue
        seen.add(title)
        items.append({
            "title": title,
            "thumb_url": ii.get("thumburl") or ii.get("url"),
            "source_url": ii.get("descriptionurl") or f"https://commons.wikimedia.org/wiki/{urllib.parse.quote(title.replace(' ', '_'))}",
            "license": lic,
        })
    return items


def fetch_specs() -> dict[str, list[dict]]:
    results = {}
    # 1. collapsed_building: FEMA tornado/earthquake aerial damage + Haiti/Japan aerial
    seen: set[str] = set()
    cb = []
    for q in ["FEMA aerial tornado damage houses", "aerial view collapsed buildings earthquake"]:
        if len(cb) >= 6:
            break
        d = api_get({"action": "query", "format": "json", "generator": "search", "gsrnamespace": "6",
                     "gsrsearch": f"{q} filetype:bitmap", "gsrlimit": "15", "prop": "imageinfo",
                     "iiprop": "url|size|mime|extmetadata", "iiurlwidth": "800"})
        cb.extend(extract_pages(d, 6 - len(cb), seen))
        time.sleep(1.5)
    results["collapsed_building"] = cb

    # 2. flooded_areas: curated Category:Aerial photographs of floods
    seen_f: set[str] = set()
    d = api_get({"action": "query", "format": "json", "generator": "categorymembers",
                 "gcmtitle": "Category:Aerial photographs of floods", "gcmtype": "file", "gcmlimit": "15",
                 "prop": "imageinfo", "iiprop": "url|size|mime|extmetadata", "iiurlwidth": "800"})
    results["flooded_areas"] = extract_pages(d, 6, seen_f)
    time.sleep(1.5)

    # 3. traffic_incident: highway accident/collision from overpass/aerial
    seen_t: set[str] = set()
    ti = []
    for q in ["highway accident emergency vehicles aerial", "motorway crash fire engine police", "interstate pileup crash"]:
        if len(ti) >= 7:
            break
        d = api_get({"action": "query", "format": "json", "generator": "search", "gsrnamespace": "6",
                     "gsrsearch": f"{q} filetype:bitmap", "gsrlimit": "15", "prop": "imageinfo",
                     "iiprop": "url|size|mime|extmetadata", "iiurlwidth": "800"})
        ti.extend(extract_pages(d, 7 - len(ti), seen_t))
        time.sleep(1.5)
    results["traffic_incident"] = ti
    return results


def main():
    specs = fetch_specs()
    rows = []
    for cls, items in specs.items():
        print(f"{cls}: {len(items)} candidates")
        for i, c in enumerate(items, 1):
            fname = f"{cls}_{i:02d}.jpg"
            fpath = OUT_DIR / fname
            try:
                req = urllib.request.Request(c["thumb_url"], headers=HEADERS)
                raw = urllib.request.urlopen(req, timeout=25).read()
                fpath.write_bytes(raw)
                im = Image.open(fpath).convert("RGB")
                im.save(fpath, format="JPEG", quality=92)
                rows.append({"filename": fname, "true_label": cls, "source_url": c["source_url"],
                             "license": c["license"], "wikimedia_title": c["title"]})
                time.sleep(0.8)
            except Exception as exc:
                print(f"  skip {c['title']}: {exc}")
                fpath.unlink(missing_ok=True)

    meta_path = OUT_DIR / "candidates_metadata.csv"
    with meta_path.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=["filename", "true_label", "source_url", "license", "wikimedia_title"])
        w.writeheader()
        w.writerows(rows)

    cols = 4
    n_rows = max(1, math.ceil(len(rows) / cols))
    fig, axes = plt.subplots(n_rows, cols, figsize=(14, n_rows * 2.8), dpi=110)
    axes = axes.flatten() if hasattr(axes, "flatten") else [axes]
    for ax in axes:
        ax.axis("off")
    for idx, r in enumerate(rows):
        axes[idx].imshow(Image.open(OUT_DIR / r["filename"]))
        axes[idx].set_title(f"{r['filename']}\n{r['license'][:22]}", fontsize=8.5)
    fig.tight_layout()
    fig.savefig(OUT_DIR / "_curated_sheet.png")
    print(f"Done: {len(rows)} curated candidates + _curated_sheet.png")


if __name__ == "__main__":
    main()
