#import "../imports.typ": *


= Changelog

#{
  import "@preview/cmarker:0.1.10"

  set list(body-indent: 0.3em, indent: 1em, spacing: 1em, marker: (
    text(sym.hexa.filled, 0.5em, blue, baseline: -0.35em),
    text(sym.arrow.r.stroked, blue),
  ),)
  show heading.where(level: 2): set block( above: 2em)

  show heading.where(level: 2): set heading(numbering: none, outlined: false)
  show heading.where(level: 2): it => {
    show regex(`\d\.\d\.\d`.text): set text(blue)
    show regex(`\\`.text): set text(gray, weight: "regular")

    it
  }

  cmarker.render(read("../../CHANGELOG.md"))
}
