// Speaker copy shares the deck's font; code names stay readable within prose.
// Applied after guide_style.typ by the speaker PDF build.
#show raw: it => text(font: "Arial", size: 10.5pt, it.text)
#show heading: set text(hyphenate: false)
#set par(leading: 0.45em, spacing: 0.5em)
#show par: set par(justify: false)
#set list(indent: 11pt, body-indent: 5pt, spacing: 3pt)
#show list: it => block(breakable: false)[#it]
#show table: it => block(breakable: false)[#it]
#show table.cell: set align(left)
// Quoted speech is visually distinct from reminders and preparation answers.
#show quote.where(block: true): it => block(width: 100%, inset: 10pt, radius: 4pt, fill: rgb("eef6fa"), breakable: false)[#it.body]
// Keep each section label with its first paragraph, quote or bullet.
#show strong: it => {
  if it.body in ([Remember], [Possible questions / concepts], [Say · 0:25], [Say · 0:30], [Say · 0:35], [Say · 0:40]) {
    block(sticky: true, above: 5pt, below: 4pt)[#it]
  } else { it }
}
