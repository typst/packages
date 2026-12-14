#let figure_list(kind, title) = context {
  if query(figure.where(kind: kind)).len() > 0 {
    pagebreak(weak: true)
    heading(title, numbering: none)

    set outline.entry(fill: grid(
      columns: 2,
      gutter: 0pt,
      repeat[~.], h(11pt),
    ))

    outline(
      title: none,
      indent: auto,
      target: figure.where(kind: kind),
    )
  }
}
