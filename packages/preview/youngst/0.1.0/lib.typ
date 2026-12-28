// youngst — Young tableaux from list markup.
//   #youngtableaux[
//   - 1, 2, 3
//   - 4, 5
//   - 6
//   ]
// Entries are comma separated. An empty entry is an empty box,
// `.` is an invisible cell (for skew shapes), and
// `#yc(body, fill: .., stroke: ..)` styles a single cell.

#let _seq = [*a* b].func()
#let _space = [ ].func()
#let _CELL = "youngtableaux-cell"
#let _HOLE = "youngtableaux-hole"

/// A styled cell. `stroke: none` removes its border.
#let yc(body, fill: none, stroke: auto) = metadata(
  (kind: _CELL, body: body, fill: fill, stroke: stroke),
)

#let _children(body) = if body.func() == _seq { body.children } else { (body,) }

#let _is-cell(it) = it.func() == metadata and type(it.value) == dictionary and it.value.at("kind", default: none) == _CELL

// Split a content row on commas inside text nodes.
#let _split-row(body) = {
  let entries = ()
  let cur = ()
  for child in _children(body) {
    if child.func() == text and "," in child.text {
      let parts = child.text.split(",")
      for (i, part) in parts.enumerate() {
        if i > 0 { entries.push(cur); cur = () }
        if part.trim() != "" { cur.push(text(part.trim())) }
      }
    } else if child.func() != _space and child != parbreak() and child != linebreak() {
      cur.push(child)
    }
  }
  entries.push(cur)
  entries.map(parts => {
    if parts.len() == 1 and _is-cell(parts.first()) { return parts.first().value }
    if parts.len() == 1 and parts.first().func() == text and parts.first().text == "." {
      return (kind: _HOLE)
    }
    (kind: _CELL, body: parts.join(), fill: none, stroke: auto)
  })
}

#let _items(body) = _children(body).map(it => if it.func() in (list, enum) { it.children } else { (it,) }).flatten()

#let _rows(body) = _items(body).filter(it => it.func() in (list.item, enum.item)).map(it => _split-row(it.body))

/// Draw a Young tableau. Each list item (`-` or `+`) is a row.
#let youngtableaux(
  cellsize: 1.1em,
  fontsize: 0.7em,
  stroke: 0.5pt + black,
  fill: none,
  body,
) = {
  let rows = _rows(body)
  assert(rows.len() > 0, message: "youngst: write each row as a list item `- a, b, c`")
  let ncols = calc.max(..rows.map(r => r.len()))
  let cells = for row in rows {
    for c in range(ncols) {
      let e = row.at(c, default: (kind: _HOLE))
      if e.kind == _HOLE {
        (table.cell(stroke: none)[],)
      } else {
        let b = if e.body == none { [] } else { [#e.body] }
        (table.cell(
          stroke: if e.stroke == auto { stroke } else { e.stroke },
          fill: if e.fill == none { fill } else { e.fill },
          text(size: fontsize, b),
        ),)
      }
    }
  }
  box(baseline: 50% - 0.5em, table(
    columns: (cellsize,) * ncols,
    rows: (cellsize,) * rows.len(),
    inset: 0pt,
    align: center + horizon,
    ..cells,
  ))
}
