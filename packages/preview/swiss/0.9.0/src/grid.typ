// The 12-column grid.
//
// Placement is always expressed in grid columns, never in lengths:
//   #span-row((3, [Label]), (9, [Content]))
//   #span-row((x: 4, span: 9, body: [Indented]))
// Columns are counted from 1, like on a layout sheet.

#import "tokens.typ": theme

/// Stop unless `columns` text columns sit on whole grid columns:
/// a number that divides 12 (1, 2, 3, 4, 6 or 12).
#let check-columns(who, columns, total: 12) = {
  if type(columns) != int or columns < 1 or calc.rem(total, columns) != 0 {
    let fits = range(1, total + 1).filter(n => calc.rem(total, n) == 0).map(str)
    panic(who + ": columns must divide the " + str(total) + " grid columns (" + fits.slice(0, -1).join(", ")
      + " or " + fits.last() + "), got " + repr(columns))
  }
}

/// Column track list for a grid with `t.columns` equal columns.
#let tracks(t) = (1fr,) * t.columns

/// The width of the current page as it is set: page.width is the paper
/// before flipping, so on a landscape page it is the height. In context.
#let page-width() = if page.flipped { page.height } else { page.width }

/// The height of the current page as it is set (see page-width). In context.
#let page-height() = if page.flipped { page.width } else { page.height }

/// Width of `n` columns (including the gutters between them) for a given
/// total width. Use inside `layout(size => ...)` for exact boxes.
#let span-width(t, n, total) = {
  let col = (total - (t.columns - 1) * t.gutter) / t.columns
  col * n + t.gutter * (n - 1)
}

// Turn a cell spec into a grid.cell.
//   (n, body)                 -> next n columns
//   (x: 4, span: 9, body: ..) -> columns 4..12
#let _cell(spec) = {
  if type(spec) == dictionary {
    grid.cell(
      x: spec.at("x", default: 1) - 1,
      colspan: spec.at("span", default: 1),
      spec.at("body", default: none),
    )
  } else {
    let (n, body) = spec
    grid.cell(colspan: n, body)
  }
}

// The page-grid columns an area covers: (k: columns, col: column width)
// when the area starts and ends on page-grid columns but holds fewer than
// all of them (the text column of a report or thesis, on either side of a
// spread); none otherwise.
#let _page-columns(t, x0, w) = {
  let total = page-width() - t.margin.left - t.margin.right
  let col = (total - (t.columns - 1) * t.gutter) / t.columns
  let step = col + t.gutter
  let eps = 0.5pt
  // two-sided pages mirror the margins: the grid starts at either one
  for origin in (t.margin.left, t.margin.right) {
    let i = int(calc.round((x0 - origin) / step))
    let k = int(calc.round((w + t.gutter) / step))
    if i < 0 or k < 1 or k >= t.columns or i + k > t.columns { continue }
    if calc.abs(origin + i * step - x0) > eps { continue }
    if calc.abs(k * step - t.gutter - w) > eps { continue }
    return (k: k, col: col)
  }
  none
}

// Cells counted in twelfths, moved onto the k page columns of the area:
// every edge to the nearest column edge. none when a cell would vanish.
#let _snap-cells(t, specs, k) = {
  let out = ()
  let pos = 0
  let row = 0
  for spec in specs {
    let (start, n, body) = if type(spec) == dictionary {
      (spec.at("x", default: 1) - 1, spec.at("span", default: 1), spec.at("body", default: none))
    } else { (pos, spec.at(0), spec.at(1)) }
    if type(spec) != dictionary and start + n > t.columns { start = 0 }
    if start < pos { row += 1 }
    let a = int(calc.round(start * k / t.columns))
    let b = int(calc.round((start + n) * k / t.columns))
    if b <= a { return none }
    out.push(grid.cell(x: a, y: row, colspan: b - a, body))
    pos = start + n
  }
  out
}

/// Grid row with explicit tokens. See `span-row` for the themed version.
/// The cells are counted in twelfths. In an area that covers fewer page
/// columns (the text column of a report), they move onto those columns,
/// so every cell still starts and ends on the page grid.
#let span-row-with(t, ..cells, row-gutter: 0pt, breakable: true) = {
  let specs = cells.pos()
  let equal = grid(
    columns: tracks(t),
    column-gutter: t.gutter,
    row-gutter: row-gutter,
    ..specs.map(_cell),
  )
  block(breakable: breakable, width: 100%, layout(size => {
    let area = _page-columns(t, here().position().x, size.width)
    let snapped = if area != none { _snap-cells(t, specs, area.k) }
    if snapped == none { equal } else {
      grid(
        columns: (area.col,) * area.k,
        column-gutter: t.gutter,
        row-gutter: row-gutter,
        ..snapped,
      )
    }
  }))
}

/// One row of the 12-column grid using the active document tokens.
/// - row-gutter: 0pt (default). Space between rows when the cells wrap onto more rows, e.g. u(t, 1)
/// - breakable: true (default) | false. false keeps the row on one page
/// Example: #span-row((8, [Text in eight columns]), (4, [A note in four]))
#let span-row(..cells, row-gutter: 0pt, breakable: true) = context {
  span-row-with(theme.get(), ..cells, row-gutter: row-gutter, breakable: breakable)
}

/// Content restricted to columns `from`..`to` (inclusive).
/// - to: auto (default) | int. The last column (inclusive); auto: column 12
/// Example: #columns-from(4)[Content from column 4 on]
#let columns-from(from, to: auto, body) = context {
  let t = theme.get()
  let end = if to == auto { t.columns } else { to }
  span-row-with(t, (x: from, span: end - from + 1, body: body))
}

/// Debug overlay: draws the column grid and the baseline grid on every
/// page. Use as `#set page(background: grid-overlay())` after the template.
/// The columns and lines are drawn in the accent colour, faint.
/// - t: auto (default). The tokens to draw; auto: those of the document
/// - color: auto (default) | color. auto: the accent colour, faint
#let grid-overlay(t: auto, color: auto) = context {
  let t = if t == auto { theme.get() } else { t }
  let color = if color == auto { t.accent.transparentize(88%) } else { color }
  let m = t.margin
  // page.width/height are the unflipped paper size.
  let (pw, ph) = if page.flipped { (page.height, page.width) } else { (page.width, page.height) }
  let w = pw - m.left - m.right
  let col = (w - (t.columns - 1) * t.gutter) / t.columns
  // Two-sided pages mirror the margins: on a left-hand (even) page the
  // grid starts at the narrow margin.
  let mirrored = type(page.margin) == dictionary and page.margin.at("inside", default: auto) != auto
  let x0 = if mirrored and calc.even(here().page()) { m.right } else { m.left }
  for i in range(t.columns) {
    place(dx: x0 + i * (col + t.gutter), dy: 0pt,
      rect(width: col, height: ph, fill: color, stroke: none))
  }
  // The baseline grid: where body text sits, one line apart.
  let y = m.top + t.cap * t.size.body
  while y < ph {
    place(dx: 0pt, dy: y, line(length: pw, stroke: 0.2pt + color.opacify(60%)))
    y += t.unit
  }
}

/// The grid overlay when the document is built with
/// `--input swiss-grid=true` (the "Grid" switch of swiss ui), else none.
#let preview-grid(t) = {
  if sys.inputs.at("swiss-grid", default: "") == "true" { grid-overlay(t: t) }
}

// ---- Hanging column -------------------------------------------------------
// Templates with a "hang" (report) set body text in columns n+1..12 and
// push numbers, captions and running heads out into columns 1..n.

/// Width of columns 1..n plus the gutter after them, as a relative length
/// (percent of the page width), usable in `page.margin`.
#let hang-relative(t, n) = {
  let k = n / t.columns
  100% * k + (n * t.gutter - k * (t.margin.left + t.margin.right + (t.columns - 1) * t.gutter))
}

/// Same as `hang-relative`, resolved for a concrete page width.
#let hang-width(t, n, page-width) = {
  span-width(t, n, page-width - t.margin.left - t.margin.right) + t.gutter
}
