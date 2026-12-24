#import "../config.typ": defaults
#import "../state.typ": signature-depth
#import "../utils.typ": styled

#let styled-table = <jilid-styled-table>

#let header-cell(it, fill, style) = {
  if it.func() in (table.hline, table.vline) { return it }
  let args = if it.func() == table.cell { it.fields() } else { (body: it) }
  let body = args.remove("body")
  let label = args.remove("label", default: none)
  if fill != none { args.insert("fill", fill) }
  let cell = table.cell(..args, if style == (:) { body } else {
    styled(style, body)
  })
  if label == none { cell } else { [#cell#label] }
}

#let style-table(it, fill, style, lines) = {
  let change-stroke = lines != "all" and it.stroke == stroke()
  if fill == none and style == (:) and not change-stroke { return it }
  let args = it.fields()
  let children = args.remove("children")
  let _ = args.remove("label", default: none)
  if change-stroke {
    args.stroke = if lines == "horizontal" { (x: none, y: stroke()) }
  }
  if fill == none and style == (:) {
    return [#table(..args, ..children)#styled-table]
  }
  if children.any(c => c.func() == table.header) {
    children = children.map(c => {
      if c.func() != table.header { return c }
      let opts = c.fields()
      let cells = opts.remove("children")
      let label = opts.remove("label", default: none)
      let head = table.header(..opts, ..cells.map(c => header-cell(
        c,
        fill,
        style,
      )))
      if label == none { head } else { [#head#label] }
    })
    return [#table(..args, ..children)#styled-table]
  }

  if fill != none {
    let prior = it.at("fill", default: table.fill)
    args.insert("fill", (x, y) => {
      if y == 0 { return fill }
      if type(prior) == function { return prior(x, y) }
      if type(prior) == array {
        if prior.len() > 0 { return prior.at(calc.rem(x, prior.len())) }
        return none
      }
      prior
    })
  }
  let out = if fill != none or change-stroke {
    [#table(..args, ..children)#styled-table]
  } else { it }
  show table.cell.where(y: 0): c => if style == (:) { c } else {
    styled(style, c)
  }
  out
}

/// Apply table styles and pagination settings to document content.
///
/// - opts: Merged options for table figures, cells, and headers.
/// - body: Content to format.
///
/// Return content with table styles. Tables in signatures keep standard cell styles.
#let table-rules(opts, body) = {
  let style = opts
  let _ = style.remove("label")
  let split = style.remove("breakable")
  let lines = style.remove("lines")
  let above = style.remove("above")
  let below = style.remove("below")
  let header = style.remove("header")
  let fill = header.remove("fill")
  if header.weight == defaults.table.header.weight {
    let _ = header.remove("weight")
  }
  let base = (size: defaults.table.size)

  let fig = figure.where(kind: table)
  show fig: set block(breakable: true) if split
  show fig: set block(above: above) if above != auto
  show fig: set block(below: below) if below != auto
  show table.cell: it => {
    set par(justify: false, leading: 0.5em, first-line-indent: 0pt)
    if style == base {
      set text(..base)
      it
    } else {
      context styled(if signature-depth.get() == 0 { style } else { base }, it)
    }
  }
  show: it => {
    if fill == none and header == (:) and lines == "all" { return it }
    show table: tbl => context {
      if (
        tbl.at("label", default: none) == styled-table
          or signature-depth.get() > 0
      ) {
        return tbl
      }
      style-table(tbl, fill, header, lines)
    }
    it
  }
  body
}
