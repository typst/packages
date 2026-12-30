#let cover-page(config, body, bookmark: none) = {
  pagebreak(weak: true)
  set page(
    paper: "a4",
    margin: 30mm,
    numbering: none,
    header: none,
    footer: none,
  )
  set text(size: 12pt, top-edge: 0.8em, bottom-edge: -0.2em)
  set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 0pt)
  if bookmark != none {
    // Keep PDF navigation separate from the printed cover and contents.
    show heading: none
    heading(
      level: 1,
      numbering: none,
      outlined: false,
      bookmarked: true,
      bookmark,
    )
  }
  body
  pagebreak(weak: true)
  if config.twoside {
    page(header: none, footer: none, numbering: none)[#box()]
  }
}
