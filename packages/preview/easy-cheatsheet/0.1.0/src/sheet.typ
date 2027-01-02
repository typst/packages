// Page setup, adapted from spicky 0.2.2 (Unlicense,
// https://github.com/bfeitknecht/spicky).

/// Set up a dense multi-column cheat sheet. Use it with a show rule:
/// `#show: cheatsheet.with(title: "...")`.
#let cheatsheet(
  // Shown in the header of every page and stored as document title.
  title: "",
  // Number of columns.
  columns: 4,
  // Body text size. The title and level 1 headings are 1.5pt larger.
  size: 6.5pt,
  // Font family, or an array of families in order of priority.
  font: "Libertinus Serif",
  lang: "en",
  paper: "a4",
  // Landscape orientation.
  flipped: true,
  margin: (top: 9mm, rest: 6mm),
  // Space between columns.
  gutter: 1.2%,
  heading-numbering: "1.1",
  doc,
) = {
  set document(title: title)
  set page(
    paper: paper,
    flipped: flipped,
    columns: columns,
    margin: margin,
    numbering: "1/1",
    number-align: right,
    footer-descent: 0cm,
    header-ascent: 1.2mm,
    header: align(center, text(size: size + 1.5pt, strong(title))),
  )
  set std.columns(gutter: gutter)
  set text(font: font, lang: lang, size: size)
  set par(leading: 0.6em, spacing: 0.75em, justify: true)
  show math.equation.where(block: true): set block(spacing: 0.75em)

  set heading(numbering: heading-numbering)
  show heading.where(level: 1): set text(size: size + 1.5pt)
  show heading.where(level: 1): set block(above: 1em, below: 0.6em)

  doc
}
