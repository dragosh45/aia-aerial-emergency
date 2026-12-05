"""Build Final_Report_DRAFT.pdf via Pandoc -> Typst with exact course formatting:
A4, Times New Roman 12 pt, 1.15 line spacing, justified text, numbered pages,
and verify that the body (excluding appendices) satisfies the 15-25 page requirement.

Run from project root: python3 documents/report/build_report_typst.py
"""
from __future__ import annotations

import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REPORT_DIR = ROOT / "documents" / "report"
MD = REPORT_DIR / "Final_Report_DRAFT.md"
BUILD = REPORT_DIR / "_typst_build"
BUILD.mkdir(exist_ok=True)

STYLE_TYP = r"""
#set page(
  paper: "a4",
  margin: (top: 2.5cm, bottom: 2.3cm, left: 2.5cm, right: 2.2cm),
  numbering: "1 / 1",
  number-align: center,
)
#set text(font: "Times New Roman", size: 12pt, lang: "en", fill: black)
#set par(leading: 0.55em, spacing: 0.78em, justify: true)
#set heading(numbering: none)

#show heading.where(level: 1): it => {
  set align(center)
  set text(size: 20pt, weight: "bold")
  v(0.8cm)
  it
  v(0.35cm)
}
#show heading.where(level: 2): it => {
  v(10pt)
  set text(size: 14pt, weight: "bold")
  block(sticky: true, it)
  v(3pt)
}
#show heading.where(level: 3): it => {
  v(7pt)
  set text(size: 12.5pt, weight: "bold")
  block(sticky: true, it)
  v(2pt)
}
#show raw: set text(font: "Courier New", size: 9.5pt)
#show raw.where(block: true): it => block(
  width: 100%,
  fill: rgb("f5f6f8"),
  stroke: 0.5pt + rgb("d0d7de"),
  radius: 3pt,
  inset: 7pt,
  breakable: false,
  it,
)
#show quote: it => block(
  width: 100%,
  fill: rgb("fff4f4"),
  stroke: (left: 2.5pt + rgb("b00020"), rest: 0.5pt + rgb("e6b8b8")),
  inset: 8pt,
  radius: 2pt,
  text(size: 10.5pt, it.body),
)
#show table: set par(justify: false)
#show table: set text(size: 9.5pt)
#show table: it => {
  show raw: set text(size: 8.5pt)
  it
}
#set table(
  inset: 4.5pt,
  stroke: 0.5pt + rgb("555555"),
  fill: (_, row) => if row == 0 { rgb("eaeef3") } else { white },
)
#show figure: it => {
  v(6pt)
  block(breakable: false, width: 100%, it)
  v(6pt)
}
#show figure.caption: it => {
  set text(size: 10.5pt, style: "italic")
  it
}
"""


TITLE_PAGE_TYP = r"""
#page(numbering: none)[
  #v(1.2cm)
  #align(center)[
    #text(size: 13pt, weight: "bold")[UNIVERSITY OF CRAIOVA] \
    #v(2pt)
    #text(size: 12pt)[Faculty of Automation, Computers and Electronics] \
    #v(2pt)
    #text(size: 11.5pt, style: "italic")[MSc Programme: Applied Artificial Intelligence in Mechatronics and Robotics (AAIMR), Year I] \
    #v(2pt)
    #text(size: 11.5pt)[Course: Artificial Intelligence Applications (AIA)]
    #v(1.4cm)
    #line(length: 82%, stroke: 1.2pt + rgb("102c46"))
    #v(0.7cm)
    #text(size: 21pt, weight: "bold", fill: rgb("102c46"))[
      AI-Based Classification of Emergency Situations from Aerial Images
    ]
    #v(0.45cm)
    #text(size: 12.5pt, style: "italic", fill: rgb("334155"))[
      Technical Project Report — Leak-Free AIDER Benchmark, Transfer Learning, Explainability, Robustness, and Robotic Safety Integration
    ]
    #v(0.7cm)
    #line(length: 82%, stroke: 1.2pt + rgb("102c46"))
  ]
  #v(1.5cm)
  #align(center)[
    #block(
      width: 86%,
      fill: rgb("f8fafc"),
      stroke: 0.6pt + rgb("cbd5e1"),
      radius: 4pt,
      inset: 14pt,
    )[
      #align(left)[
        #set par(justify: false, leading: 0.65em)
        #grid(
          columns: (auto, 1fr),
          row-gutter: 8pt,
          column-gutter: 14pt,
          [*Team:*], [Răzvan Goga, Dragoș Preda],
          [*Coordinator:*], [Prof. Cristina Floriana Pană, PhD Eng.],
          [*Project Folder:*], [`Project_T14_GogaPreda`],
          [*Academic Year:*], [2026–2027 (Winter Semester)],
          [*Document Status:*], [*Final Technical Report (5 December 2026)*],
        )
      ]
    ]
  ]
  #v(1fr)
  #block(
    width: 100%,
    fill: rgb("f8fafc"),
    stroke: (left: 2.5pt + rgb("102c46"), rest: 0.5pt + rgb("cbd5e1")),
    inset: 9pt,
    radius: 2pt,
  )[
    #set par(justify: true, leading: 0.5em)
    #text(size: 10pt)[
      *Reproducibility & Provenance Notice (`Proiect.pdf` p. 14 & `Fișa disciplinei` §9.6):*
      All metrics, tables, and figures in this report come directly from measured local reproducible artifacts in `results_team*/` and `models_team*/` (4–5 Dec 2026, Apple Silicon MPS/CPU), including the 25-image external W11 Wikimedia Commons evaluation and the recorded demonstration (`documents/Demo.mp4`). The initial AI starter run (`results/`, 4 Nov 2026) is kept strictly isolated, and all generative AI assistance is transparently disclosed in Section 10 (Table 13).
    ]
  ]
  #v(0.5cm)
]
#counter(page).update(1)
"""


def md_to_typ(md_text: str, out_typ: Path) -> None:
    tmp_md = out_typ.with_suffix(".md")
    # Replace markdown header before <!-- TITLE_BREAK --> with our formal Typst Title Page
    if "<!-- TITLE_BREAK -->" in md_text:
        _, rest = md_text.split("<!-- TITLE_BREAK -->", 1)
        processed = "\n```{=typst}\n" + TITLE_PAGE_TYP + "\n```\n" + rest
    else:
        processed = md_text
    # Convert our appendix marker to a raw Typst pagebreak
    processed = processed.replace("<!-- APPENDIX_BREAK -->", "\n```{=typst}\n#pagebreak()\n```\n")
    tmp_md.write_text(processed, encoding="utf-8")
    style_file = BUILD / "report_style.typ"
    style_file.write_text(STYLE_TYP, encoding="utf-8")
    subprocess.run(
        [
            "pandoc",
            str(tmp_md),
            "-f", "markdown",
            "-t", "typst",
            "--standalone",
            "--include-in-header", str(style_file),
            "-o", str(out_typ),
        ],
        check=True,
        cwd=REPORT_DIR,
    )
    # Fix image paths because out_typ lives in documents/report/_typst_build/
    import re
    txt = out_typ.read_text(encoding="utf-8")
    txt = txt.replace('image("figures/', 'image("../figures/')
    txt = txt.replace('image("../../results_team/', 'image("../../../results_team/')
    # Replace pandoc's rigid equal-percentage column widths with natural auto-sizing
    txt = re.sub(
        r'columns:\s*\(([^)]*%[^)]*)\)',
        lambda m: f"columns: ({', '.join(['auto'] * m.group(1).count('%'))})",
        txt,
    )
    # Remove duplicate "Figure N. " inside Pandoc-generated Typst figure captions (Typst adds "Figure N: ")
    txt = re.sub(r'(caption:\s*\[\s*)Figure\s+\d+\.\s*', r'\1', txt)
    # Keep entire (possibly multi-line) "**Table N.** ..." paragraph glued to the table right beneath it
    txt = re.sub(
        r'^(#strong\[Table \d+\.\].*?)(?=\n\n)',
        r'#block(sticky: true)[\1]',
        txt,
        flags=re.MULTILINE | re.DOTALL,
    )
    out_typ.write_text(txt, encoding="utf-8")
    tmp_md.unlink()


def compile_and_count(typ_file: Path, pdf_out: Path) -> int:
    subprocess.run(["typst", "compile", "--root", str(ROOT), str(typ_file), str(pdf_out)], check=True)
    # Count pages cleanly via typst query / png fallback or lightweight PDF /Type /Page count
    png_dir = BUILD / f"pages_{typ_file.stem}"
    if png_dir.exists():
        shutil.rmtree(png_dir)
    png_dir.mkdir(parents=True)
    subprocess.run(
        ["typst", "compile", "--root", str(ROOT), "--format", "png", "--ppi", "40", str(typ_file), str(png_dir / "p-{0p}.png")],
        check=True,
    )
    n_pages = len(list(png_dir.glob("p-*.png")))
    shutil.rmtree(png_dir)
    return n_pages


def main() -> None:
    text = MD.read_text(encoding="utf-8")
    full_typ = BUILD / "Final_Report_DRAFT.typ"
    body_typ = BUILD / "Final_Report_BODY.typ"

    md_to_typ(text, full_typ)
    n_all = compile_and_count(full_typ, ROOT / "documents" / "Final_Report.pdf")

    body_text = text.split("<!-- APPENDIX_BREAK -->")[0]
    md_to_typ(body_text, body_typ)
    n_body = compile_and_count(body_typ, BUILD / "_body.pdf")
    (BUILD / "_body.pdf").unlink(missing_ok=True)

    print(f"Compiled documents/Final_Report.pdf -> total pages: {n_all}; body pages (excl. appendices): {n_body}")


if __name__ == "__main__":
    main()
