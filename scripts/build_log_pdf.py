"""Compile LOG.md into a clean A4 landscape PDF (documents/LOG.pdf) in Times New Roman via Pandoc + Typst."""
from __future__ import annotations

import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOG_MD = ROOT / "LOG.md"
OUT_PDF = ROOT / "documents" / "LOG.pdf"
TMP_DIR = ROOT / "documents" / "_log_build"
TMP_DIR.mkdir(exist_ok=True)

STYLE = r"""
#set page(
  paper: "a4",
  flipped: true,
  margin: (top: 1.6cm, bottom: 1.6cm, left: 1.6cm, right: 1.6cm),
  numbering: "1 / 1",
  number-align: center,
)
#set text(font: "Times New Roman", size: 10.5pt, lang: "ro", fill: black)
#set par(leading: 0.55em, spacing: 0.6em, justify: false)
#show heading.where(level: 1): it => {
  set text(size: 16pt, weight: "bold")
  it
  v(4pt)
}
#show quote: it => block(
  width: 100%,
  fill: rgb("fff4f4"),
  stroke: (left: 2.5pt + rgb("b00020"), rest: 0.5pt + rgb("e6b8b8")),
  inset: 7pt,
  radius: 2pt,
  text(size: 9.5pt, it.body),
)
#show raw: set text(font: "Courier New", size: 8.5pt)
#show figure: set block(breakable: true)
#show table: set text(size: 8.8pt)
#set table(
  inset: 4pt,
  stroke: 0.5pt + rgb("555555"),
  fill: (_, row) => if row == 0 { rgb("eaeef3") } else { white },
)
"""

style_path = TMP_DIR / "style.typ"
typ_path = TMP_DIR / "LOG.typ"
style_path.write_text(STYLE, encoding="utf-8")

# Strip relative markdown links to local .md files so PDF prints clean readable text
md_clean = re.sub(r'\[([^\]]+)\]\([^)]+\.md\)', r'\1', LOG_MD.read_text(encoding="utf-8"))
tmp_md = TMP_DIR / "LOG_clean.md"
tmp_md.write_text(md_clean, encoding="utf-8")

subprocess.run(
    ["pandoc", str(tmp_md), "-f", "markdown", "-t", "typst", "--standalone",
     "--include-in-header", str(style_path), "-o", str(typ_path)],
    check=True,
    cwd=ROOT,
)

txt = typ_path.read_text(encoding="utf-8")
# Give wider share to "Ce am făcut", compact "Săptămână"
txt = re.sub(
    r'columns:\s*\([^)]*%[^)]*\)',
    "columns: (14%, 44%, 21%, 21%)",
    txt,
)
typ_path.write_text(txt, encoding="utf-8")

subprocess.run(["typst", "compile", "--root", str(ROOT), str(typ_path), str(OUT_PDF)], check=True)
subprocess.run(["typst", "compile", "--root", str(ROOT), "--format", "png", "--ppi", "85", str(typ_path), str(TMP_DIR / "p-{0p}.png")], check=True)
pages = sorted(TMP_DIR.glob("p-*.png"))
print(f"Compiled {OUT_PDF} ({len(pages)} pages)")
