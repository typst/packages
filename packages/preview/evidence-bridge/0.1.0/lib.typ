#let resume(name, target, contact: "", body) = {
  set document(title: name + " — " + target, author: name)
  set page(paper: "us-letter", margin: (x: 0.72in, y: 0.58in))
  set text(font: "Libertinus Serif", size: 11.5pt, lang: "en")
  set par(leading: 0.67em)
  set list(indent: 0.14in, body-indent: 0.11in, spacing: 0.42em)
  show heading.where(level: 1): it => {
    block(above: 15pt, below: 9pt, sticky: true)[
      #stack(
        spacing: 4pt,
        text(size: 12pt, weight: "bold", fill: rgb("#183e48"), it.body),
        line(length: 100%, stroke: 0.5pt + rgb("#a0b7ba")),
      )
    ]
  }
  block(above: 0pt, below: 5pt)[#text(size: 27pt, weight: "bold", name)]
  block(above: 0pt, below: 4pt)[#text(size: 13pt, fill: rgb("#183e48"), target)]
  if contact != "" { block(above: 0pt, below: 6pt)[#contact] }
  body
}

#let bridge(skill, evidence) = block(above: 4pt, below: 4pt)[
  #strong(skill): #evidence
]

#let position(role, organization, dates) = block(above: 7pt, below: 2pt, sticky: true)[
  #strong(role) · #organization #linebreak() #text(size: 10pt, dates)
]
