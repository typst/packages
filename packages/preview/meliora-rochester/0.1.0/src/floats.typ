// Figures, tables and captions (`report.cls` floats placed with `[h]`).

#import "metrics.typ": *
#import "state.typ": chapter-number
#import "page-shrink.typ": body-stream, end-marker, nested

/// `\intextsep`: space above and below a float placed in the text. TeX puts
/// it below the depth of the line before the float, and after the float
/// subtracts that depth again from the next line's spacing. Typst does not see
/// the depth, so a typical descender depth is assumed above the float only.
#let intext-sep = 14 * tpt
#let typical-depth = 2.5979 * tpt
/// `\abovecaptionskip`.
#let above-caption = 10 * tpt
/// Height of Times' ascenders (b, d, f, h, k, l) at 12pt.
#let ascender-height = 8.18385 * tpt

/// Figure and table numbers by chapter: 1.1, 1.2, ... and A.1 in appendices.
#let float-numbering(n) = chapter-number() + "." + str(n)

/// A caption as `\@makecaption` sets it: centered if it fits on one line,
/// otherwise a justified paragraph.
#let show-caption(it) = context {
  let line = if it.numbering == none {
    it.body
  } else {
    [#it.supplement #it.counter.display(it.numbering)#it.separator#it.body]
  }
  set par(first-line-indent: 0pt)
  if measure(line).width <= text-width { align(center, line) } else { align(left, line) }
}

/// `\textfloatsep`: space between a float at the top or bottom of a page and
/// the text.
#let text-float-sep = 20 * tpt

/// Math axis height of Computer Modern at 12pt: a `tabular` is centered on it.
#let math-axis = 3 * tpt

/// Caption block of a table. A `tabular` is centered on the math axis, so
/// its depth below the baseline is half its height minus the axis height.
/// TeX puts the caption's baseline one `\baselineskip` below the table's
/// baseline, unless that would bring the caption's tallest letter closer
/// than 0pt to the table; then `\lineskip` (1pt) separates the two.
#let table-caption(it, table-height) = {
  let depth = table-height / 2 - math-axis
  let top = if line-top - depth - ascender-height >= 0pt { line-top - depth } else { ascender-height + 1 * tpt }
  block(width: 100%, above: above-caption, below: 0pt, {
    set text(top-edge: top)
    set par(leading: line-top - top)
    it.caption
  })
}

/// A figure's content and caption, ending at the caption's last baseline.
#let figure-body(it) = nested({
  set par(first-line-indent: 0pt)
  let body = block(width: 100%, above: 0pt, below: 0pt, align(center, it.body))
  body
  if it.caption != none and it.body.func() == table {
    context table-caption(it, measure(body).height)
  } else if it.caption != none {
    block(width: 100%, above: above-caption, below: 0pt, it.caption)
  }
})

/// A figure floated to the top or bottom of the page, as LaTeX's `[t]` and
/// `[b]`. A top float starts at the top of LaTeX's text area (Typst's content
/// area starts `top-overhang` higher); the text follows `\textfloatsep`
/// below it, its first baseline `\topskip` further. The float box includes
/// the caption's depth, assumed typical.
#let floated-figure(it) = place(
  it.placement,
  float: true,
  scope: it.scope,
  clearance: if it.placement == top {
    text-float-sep + top-skip - line-top
  } else { text-float-sep - typical-depth },
  block(width: 100%, inset: (top: if it.placement == top { top-overhang } else { 0pt }, bottom: typical-depth), {
    figure-body(it)
  }),
)

/// Show rule for figures: centered content, caption below, `\intextsep`
/// around in the text (LaTeX's `[h]`), or floated (`placement: top` or
/// `bottom`, LaTeX's `[t]` and `[b]`). LaTeX's further float rules (no top
/// floats on a chapter's first page, the fractions of a page floats may
/// take, pages of floats only) are not emulated.
#let show-figure(it) = {
  if it.placement != none { return floated-figure(it) }
  block(
    width: 100%,
    above: intext-sep + typical-depth,
    below: intext-sep,
    breakable: false,
    figure-body(it),
  )
  end-marker(body-stream)
}

/// Strut of a `tabular` row at one and a half spacing: 0.7 and 0.3 of the
/// body `\baselineskip`.
#let row-height = 0.7 * line-top
#let row-depth = 0.3 * line-top

/// `\arrayrulewidth`.
#let rule-width = 0.4 * tpt

/// Label of a table whose rules already take space.
#let spaced-label = <meliora-rochester-spaced-table>

/// The cells of a table in order, with header and footer cells inlined.
#let table-items(children) = children
  .map(child => if child.func() in (table.header, table.footer) { child.children } else { (child,) })
  .flatten()

/// Whether a cell is placed explicitly or spans rows, which the row count
/// below does not model.
#let placed-cell(child) = (
  child.func() == table.cell
    and (child.at("x", default: auto) != auto or child.at("y", default: auto) != auto or child.at("rowspan", default: 1) > 1)
)

/// The row boundaries (0 = top) at which a table draws horizontal rules, and
/// its number of rows; `none` for layouts the count does not model.
#let hline-rows(it) = {
  let items = table-items(it.children)
  if items.any(placed-cell) { return none }
  // Typst fills an unset `columns` with an empty array: one column.
  let columns = it.at("columns", default: auto)
  let columns = if type(columns) == int { columns } else if type(columns) == array { columns.len() } else { 1 }
  let columns = calc.max(columns, 1)
  let (filled, rows) = (0, ())
  for child in items {
    if child.func() == table.hline {
      let y = child.at("y", default: auto)
      rows.push(if y == auto { calc.ceil(filled / columns) } else { y })
    } else if child.func() != table.vline {
      filled += if child.func() == table.cell { child.at("colspan", default: 1) } else { 1 }
    }
  }
  (rows: rows, count: calc.ceil(filled / columns))
}

/// Make each `table.hline` take its thickness of vertical space, as `\hline`
/// does in `tabular`: inner rules get a row gutter, outer rules padding.
/// Tables with their own row gutter, or with cells placed explicitly or
/// spanning rows, are left as they are.
#let space-rules(it) = {
  let own-gutter = it.at("row-gutter", default: ()) not in ((), auto)
  if it.at("label", default: none) == spaced-label or own-gutter { return it }
  let layout = hline-rows(it)
  if layout == none or layout.rows.len() == 0 { return it }
  let (rows, count) = layout
  let gutter = range(1, calc.max(count, 1)).map(y => if y in rows { rule-width } else { 0pt })
  let fields = it.fields()
  let children = fields.remove("children")
  pad(
    top: if 0 in rows { rule-width } else { 0pt },
    bottom: if count in rows { rule-width } else { 0pt },
    [#table(..fields, row-gutter: gutter, ..children)#spaced-label],
  )
}

/// Table settings matching `tabular`: no rules unless drawn with
/// `table.hline`, `\tabcolsep` (6pt) on both sides of a cell, and rows one
/// strut tall.
#let tables(body) = {
  set table(stroke: none, inset: (x: 6 * tpt, y: 0pt))
  set table.hline(stroke: rule-width)
  show table: set text(top-edge: row-height, bottom-edge: -row-depth)
  show table: set par(leading: 0pt, first-line-indent: 0pt, justify: false)
  show table: space-rules
  body
}
