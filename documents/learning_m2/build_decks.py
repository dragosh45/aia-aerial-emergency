"""Assemble the combined M1 (verbatim Slides 1-20) + M2 Continuation (Slides 21-31) Typst file.

Does NOT modify documents/learning_m1/M1_PRESENTATION_EN.typ!
Run: python3 documents/learning_m2/build_decks.py
"""
from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
M1_TYP = ROOT / "documents/learning_m1/M1_PRESENTATION_EN.typ"
OUT_COMBINED = ROOT / "documents/learning_m2/FULL_M1_PLUS_M2_EN.typ"


def build_combined():
    m1 = M1_TYP.read_text(encoding="utf-8")
    # Split off the old M1 Slide 21 ("Semester plan") so our 11 continuation slides flow seamlessly right after M1 Slide 20!
    marker = "#slide(21,"
    idx = m1.index(marker)
    m1_head_to_20 = m1[:idx].rstrip()
    if m1_head_to_20.endswith("#pagebreak()"):
        m1_head_to_20 = m1_head_to_20[:-len("#pagebreak()")].rstrip()

    # Rewrite relative asset paths inside M1 so it compiles cleanly from documents/learning_m2/
    for folder in ("slide_assets/", "peas_assets/", "run_assets/", "visual_assets/", "model_slide_assets/"):
        m1_head_to_20 = m1_head_to_20.replace(f'"{folder}', f'"../learning_m1/{folder}')

    # Update document title metadata only (slides 1-20 body remains 100% verbatim!)
    m1_head_to_20 = m1_head_to_20.replace(
        'title: "Aerial Emergency Classification — Milestone 1"',
        'title: "Aerial Emergency Classification — Complete M1 + M2 / Final Presentation"',
    )

    # Append helper definitions for the continuation slides + call m2_continuation_slides starting at Slide 21
    appendix = """
// ---- Seamless M2 / Final Continuation (Slides 21-31) ----
#import "M2_CONTINUATION_SLIDES.typ": m2_continuation_slides

#let kpi_m2(value, label, sub, color: teal) = block(
  width: 100%, fill: color.lighten(94%), stroke: 0.8pt + color.lighten(50%), radius: 10pt, inset: 11pt,
)[
  #text(fill: color, weight: "bold", size: 24pt)[#value]
  #v(3pt)
  #text(fill: navy, weight: "bold", size: 14pt)[#label]
  #v(2pt)
  #text(fill: muted, size: 12.5pt)[#sub]
]

#let card_m2(title, body, color: blue) = block(
  width: 100%, fill: color.lighten(94%), stroke: 0.7pt + color.lighten(55%), radius: 10pt, inset: 12pt,
)[
  #text(fill: color, weight: "bold", size: 18pt)[#title]
  #v(6pt)
  #text(size: 16.5pt, body)
]

#let bodycopy_m2(body) = block(text(size: 16.5pt, fill: navy, body))
#let caption_m2(body) = block(text(size: 14.5pt, fill: navy, body))

#let slide_m2(n, title, source, body, tag: "Final", total: "31") = {
  set page(footer: context grid(
    columns: (1fr, auto), column-gutter: 16pt,
    text(size: 9pt, fill: muted)[#source],
    text(size: 9pt, fill: muted)[#tag / #n of #total],
  ))
  set text(font: "Arial", size: 16.5pt, fill: navy, lang: "en", hyphenate: false)
  set par(leading: 0.48em, spacing: 0.38em)
  text(size: 10.5pt, weight: "bold", fill: teal, tracking: 1.2pt)[ARTIFICIAL INTELLIGENCE APPLICATIONS · M2 & FINAL CONTINUATION]
  v(8pt)
  text(size: 28pt, weight: "bold")[#title]
  v(12pt)
  body
}

#show raw: set text(font: "Arial", size: 14.5pt)
#m2_continuation_slides(slide_m2, card_m2, kpi_m2, bodycopy_m2, caption_m2, slide_offset: 20, total_label: "31", prefix: "Full")
"""
    OUT_COMBINED.write_text(m1_head_to_20 + "\n" + appendix, encoding="utf-8")
    print("Wrote combined deck source:", OUT_COMBINED)


if __name__ == "__main__":
    build_combined()
