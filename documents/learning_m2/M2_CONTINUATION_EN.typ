// Standalone M2 / Final Continuation Deck (11 slides picking up directly after M1 Slide 20/21).
// Preserves the exact M1 visual system (Arial, navy/blue/teal/orange, 960x540pt 16:9).
#import "M2_CONTINUATION_SLIDES.typ": m2_continuation_slides

#set document(
  title: "Aerial Emergency Classification — M2 & Final Continuation",
  author: "Răzvan Goga, Dragoș Preda",
  keywords: ("AIDER", "M2", "Continuation", "MobileNetV3-Small", "EfficientNet-B0", "Grad-CAM")
)

#let navy = rgb("102c46")
#let blue = rgb("1576b8")
#let teal = rgb("008779")
#let orange = rgb("d57a18")
#let muted = rgb("53677a")
#let title-size = 28pt
#let section-size = 18pt
#let body-size = 16.5pt
#let caption-size = 14.5pt

#set page(width: 960pt, height: 540pt, margin: (top: 28pt, bottom: 32pt, x: 40pt), fill: white)
#set text(font: "Arial", size: body-size, fill: navy, lang: "en", hyphenate: false)
#set par(leading: 0.48em, spacing: 0.38em)
#set list(indent: 14pt, body-indent: 8pt, spacing: 8pt)
#show raw: set text(font: "Arial", size: caption-size)

#let card(title, body, color: blue) = block(
  width: 100%, fill: color.lighten(94%), stroke: 0.7pt + color.lighten(55%), radius: 10pt, inset: 12pt,
)[
  #text(fill: color, weight: "bold", size: section-size)[#title]
  #v(6pt)
  #text(size: body-size, body)
]

#let kpi(value, label, sub, color: teal) = block(
  width: 100%, fill: color.lighten(94%), stroke: 0.8pt + color.lighten(50%), radius: 10pt, inset: 11pt,
)[
  #text(fill: color, weight: "bold", size: 24pt)[#value]
  #v(3pt)
  #text(fill: navy, weight: "bold", size: 14pt)[#label]
  #v(2pt)
  #text(fill: muted, size: 12.5pt)[#sub]
]

#let bodycopy(body) = block(text(size: body-size, fill: navy, body))
#let caption(body) = block(text(size: caption-size, fill: navy, body))

#let slide(n, title, source, body, tag: "M2", total: "11") = {
  set page(footer: context grid(
    columns: (1fr, auto), column-gutter: 16pt,
    text(size: 9pt, fill: muted)[#source],
    text(size: 9pt, fill: muted)[#tag / #n of #total],
  ))
  text(size: 10.5pt, weight: "bold", fill: teal, tracking: 1.2pt)[ARTIFICIAL INTELLIGENCE APPLICATIONS · CONTINUATION FROM M1]
  v(8pt)
  text(size: title-size, weight: "bold")[#title]
  v(12pt)
  body
}

#m2_continuation_slides(slide, card, kpi, bodycopy, caption, slide_offset: 0, total_label: "11", prefix: "M2")
