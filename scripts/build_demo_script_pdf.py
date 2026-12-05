"""Build documents/DEMO_SCRIPT_OBS_RO.pdf (teleprompter-friendly) from documents/DEMO_SCRIPT_OBS_RO.md.

Run from project root: python3 scripts/build_demo_script_pdf.py
"""
from __future__ import annotations

import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MD = ROOT / "documents" / "DEMO_SCRIPT_OBS_RO.md"
OUT = ROOT / "documents" / "DEMO_SCRIPT_OBS_RO.pdf"
BUILD = ROOT / "documents" / "report" / "_typst_build"
BUILD.mkdir(parents=True, exist_ok=True)

STYLE = r"""
#set page(paper: "a4", margin: (top: 1.8cm, bottom: 1.8cm, left: 2.0cm, right: 2.0cm),
          numbering: "1 / 1", number-align: center)
#set text(font: "Arial", size: 13pt, lang: "ro", fill: rgb("102c46"))
#set par(leading: 0.62em, spacing: 0.9em, justify: false)
#show heading.where(level: 1): it => {
  set text(size: 20pt, weight: "bold", fill: rgb("102c46"))
  it
  v(4pt)
}
#show heading.where(level: 2): it => {
  v(6pt)
  block(width: 100%, fill: rgb("e8f1f8"), inset: 8pt, radius: 4pt, sticky: true,
        text(size: 15.5pt, weight: "bold", fill: rgb("0b5c8a"), it.body))
  v(2pt)
}
#show heading.where(level: 3): it => {
  set text(size: 14pt, weight: "bold")
  block(sticky: true, it)
}
#show quote: it => block(
  width: 100%, fill: rgb("fbfbf4"),
  stroke: (left: 3pt + rgb("d57a18")), inset: (left: 11pt, rest: 9pt), radius: 2pt,
  text(size: 13.5pt, fill: black, it.body),
)
#show raw: set text(font: "Courier New", size: 12pt, fill: rgb("8a1c1c"))
#show table: set text(size: 11.5pt)
#set table(inset: 6pt, stroke: 0.5pt + rgb("888888"),
           fill: (_, row) => if row == 0 { rgb("eaeef3") } else { white })
#show line: set line(stroke: 0.6pt + rgb("bbbbbb"))
"""

# Emoji are not available in Arial -> replace with plain text markers
EMOJI = {"🚁 ": "", "🌍 ": "", "🧪 ": "", "🛡️ ": "", "⚖️ ": "", "👉 ": ""}


def main() -> None:
    text = MD.read_text(encoding="utf-8")
    for k, v in EMOJI.items():
        text = text.replace(k, v)
    # Highlight action / speech labels
    text = text.replace("**[ACȚIUNE]**", "**▶ [ACȚIUNE PE ECRAN]**")
    text = text.replace("**[SPUNEȚI]**", "**[CE SPUNEȚI]**")
    # Pandoc needs a blank line before a blockquote / ordered list that follows a normal paragraph line
    lines = text.splitlines()
    fixed: list[str] = []
    for ln in lines:
        # "> – item" lines inside quotes -> real bullet list items (with an empty quote line before the list)
        if ln.startswith("> – "):
            ln = "> - " + ln[4:]
            if fixed and fixed[-1].startswith(">") and not fixed[-1].startswith("> - ") and fixed[-1] != ">":
                fixed.append(">")
        starts_block = ln.startswith("> ") or ln == ">" or re.match(r"^\d+\. ", ln)
        prev = fixed[-1] if fixed else ""
        prev_is_block = prev.startswith(">") or re.match(r"^\d+\. ", prev) or prev.strip() == ""
        if starts_block and not prev_is_block:
            fixed.append("")
        fixed.append(ln)
    text = "\n".join(fixed) + "\n"
    tmp_md = BUILD / "demo_script.md"
    tmp_md.write_text(text, encoding="utf-8")
    style = BUILD / "demo_script_style.typ"
    style.write_text(STYLE, encoding="utf-8")
    typ = BUILD / "demo_script.typ"
    subprocess.run(["pandoc", str(tmp_md), "-f", "markdown", "-t", "typst", "--standalone",
                    "--include-in-header", str(style), "-o", str(typ)], check=True)
    t = typ.read_text(encoding="utf-8")
    t = re.sub(r'columns:\s*\(([^)]*%[^)]*)\)',
               lambda m: f"columns: ({', '.join(['auto'] * m.group(1).count('%'))})", t)
    typ.write_text(t, encoding="utf-8")
    subprocess.run(["typst", "compile", "--root", str(ROOT), str(typ), str(OUT)], check=True)
    print("Wrote", OUT)


if __name__ == "__main__":
    main()
