// Shared presentation typography. Figures use the same Arial family and roles.
#set document(title: "Aerial Emergency Classification — Milestone 1", author: "Răzvan Goga, Dragoș Preda", keywords: ("AIDER", "M1", "baseline", "local baseline results"))
#let navy = rgb("102c46")
#let blue = rgb("1576b8")
#let teal = rgb("008779")
#let orange = rgb("d57a18")
#let muted = rgb("53677a")
#let title-size = 30pt
#let section-size = 20pt
#let body-size = 18pt
#let caption-size = 16pt
#let figure-size = 28pt
#set page(width: 960pt, height: 540pt, margin: (top: 30pt, bottom: 34pt, x: 42pt), fill: white)
#set text(font: "Arial", size: body-size, fill: navy, lang: "en", hyphenate: false)
#set par(leading: 0.5em, spacing: 0.4em)
#set list(indent: 16pt, body-indent: 8pt, spacing: 12pt)
#show raw: set text(font: "Arial", size: body-size)
#let card(title, body, color: blue) = block(width: 100%, fill: color.lighten(94%), stroke: 0.7pt + color.lighten(55%), radius: 10pt, inset: 14pt)[
  #text(fill: color, weight: "bold", size: section-size)[#title]
  #v(8pt)
  #text(size: body-size, body)
]
#let bodycopy(body) = block(text(size: body-size, fill: navy, body))
#let caption(body) = block(text(size: caption-size, fill: navy, body))
#let small(body) = caption(body)
#let slide(n, title, source, body) = {
 set page(footer: context grid(columns: (1fr, auto), column-gutter: 16pt,
  text(size: 9pt, fill: muted)[#source], text(size: 9pt, fill: muted)[M1 / #n]))
 text(size: 11pt, weight: "bold", fill: teal, tracking: 1.2pt)[ARTIFICIAL INTELLIGENCE APPLICATIONS]
 v(12pt)
 text(size: title-size, weight: "bold")[#title]
 v(16pt)
 body
}
