#import "metrics.typ": typography

// Running heads follow the printed page number, including electronic editions.
#let running-header(config, front: false) = context {
  let unit = typography(config).unit
  set text(size: 10.5 * unit, top-edge: 0.8em, bottom-edge: -0.2em)
  set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt)
  let heads = query(heading.where(level: 1)).filter(h => (
    h.location().page() <= here().page()
  ))
  let current = if heads.len() == 0 { [] } else {
    let item = heads.last()
    if item.numbering != none {
      (
        numbering(item.numbering, ..counter(heading).at(item.location()))
          + h(0.5em)
          + item.body
      )
    } else if front and item.supplement in ([摘要], [目录]) {
      item.supplement
    } else { item.body }
  }
  align(
    center,
    if not front and calc.even(counter(page).get().first()) {
      if config.anonymous { config.labels.name + "学位论文" } else { config.labels.header }
    } else {
      current
    },
  )
  v(if config.doctype == "bachelor" { 1.874pt } else { 2.34pt })
  line(
    length: 100%,
    stroke: if config.doctype == "bachelor" { 0.4 * unit } else { 0.75pt },
  )
}

#let page-footer(config) = context {
  set text(
    size: 9 * typography(config).unit,
    top-edge: 0.8em,
    bottom-edge: -0.2em,
  )
  set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt)
  align(center, counter(page).display())
}
