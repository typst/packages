// blue-notes — plain lecture notes in blue ink on white paper.
// One size, one colour, one font: nothing to fiddle with, just write.

#let blue-ink = rgb("#1a3d8f")

#let blue-notes(
  subject: none,
  title: none,
  ink: blue-ink,
  font: "Libertinus Serif",
  lang: "en",
  body,
) = {
  set document(title: if title != none { title } else { subject })
  set page(paper: "a4", margin: (x: 2.5cm, y: 2.5cm), fill: white, numbering: "1")
  set text(font: font, size: 11pt, fill: ink, lang: lang)
  set par(justify: true, leading: 0.75em, spacing: 1.2em)
  set heading(numbering: "1.1.")
  show heading: it => {
    set text(size: 11pt, weight: "bold")
    block(above: 1.8em, below: 0.9em, it)
  }
  set list(marker: [–])
  set enum(numbering: "1.")

  if subject != none or title != none {
    block(below: 1.8em, strong(
      (subject, title).filter(x => x != none).join[ · ]
    ))
  }

  body
}
