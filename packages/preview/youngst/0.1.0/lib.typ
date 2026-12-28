// youngst — Young tableaux from list markup.
//   #youngtableaux[
//   - 1, 2, 3
//   - 4, 5
//   - 6
//   ]
// Entries are comma separated. An empty entry is an empty box,
// `.` is an invisible cell (for skew shapes), and
// `#yc(body, fill: .., stroke: ..)` styles a single cell.

#import "internal.typ"

/// A styled cell. `stroke: none` removes its border.
#let yc(body, fill: none, stroke: auto) = metadata(
  (kind: internal.cell-kind, body: body, fill: fill, stroke: stroke),
)

/// Draw a Young tableau. Each list item (`-` or `+`) is a row.
#let youngtableaux(
  cellsize: 1.1em,
  fontsize: 0.7em,
  stroke: 0.5pt + black,
  fill: none,
  body,
) = {
  let rows = internal.rows-of(body)
  assert(rows.len() > 0, message: "youngst: write each row as a list item `- a, b, c`")
  let ncols = calc.max(..rows.map(r => r.len()))
  let cells = for row in rows {
    for c in range(ncols) {
      let e = row.at(c, default: (kind: internal.hole-kind))
      if e.kind == internal.hole-kind {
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
