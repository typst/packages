#import "metrics.typ": texpt, typography

// Count original notes on the physical page, excluding repeated references.
#let footnote-number(n) = context {
  let notes = query(footnote).filter(note => type(note.body) != label)
  let current = notes
    .filter(note => counter(footnote).at(note.location()).first() == n)
    .first()
  let page-notes = notes.filter(note => (
    note.location().page() == current.location().page()
  ))
  let index = (
    page-notes.position(note => note.location() == current.location()) + 1
  )
  if index <= 20 { str.from-unicode(0x2460 + index - 1) } else {
    "(" + str(index) + ")"
  }
}

#let footnotes(config, body) = {
  set footnote(numbering: footnote-number)
  // Reserve space below the separator and preserve its left inset.
  set footnote.entry(
    gap: 2.7 * texpt,
    clearance: 2.6 * texpt,
    separator: block(width: 100%, height: 6 * texpt, above: 0pt, below: 0pt)[
      #place(top + left, dx: 27 * texpt, line(length: 50.5mm, stroke: 0.2mm))
    ],
  )
  show footnote.entry: entry => context {
    let note = entry.note
    let marker = footnote-number(counter(footnote).at(note.location()).first())
    let metrics = typography(config)
    set text(size: 9 * metrics.unit, top-edge: 0.8em, bottom-edge: -0.2em)
    set par(
      leading: if config.doctype == "bachelor" { 2.7 * texpt } else { 1.8pt },
      spacing: 0pt,
      first-line-indent: 0pt,
    )
    block(
      width: 100%,
      breakable: true,
      grid(
        columns: (
          if config.doctype == "bachelor" { 13.5 * texpt } else { 9pt },
          1fr,
        ),
        column-gutter: 4.5 * metrics.unit,
        align(right, link(note.location(), marker)), note.body,
      ),
    )
  }
  body
}
