#let layout-node(rows) = context {
  // Drop unused columns, and mirror the space occupied by the annotations.
  let width(i) = calc.max(..rows.map(row => measure(row.at(i)).width))
  let (numbers, worlds, refs) = (width(0), width(2), width(3))
  let gap(size) = if size > 0pt { 0.52em.to-absolute() } else { 0pt }
  let side = calc.max(numbers + gap(numbers), worlds + gap(worlds) + refs + gap(refs))
  grid(
    columns: (side, auto, worlds, refs, side - worlds - gap(worlds) - refs - gap(refs)),
    column-gutter: (0pt, gap(worlds), gap(refs), 0pt),
    row-gutter: 0.75em,
    align: (right + horizon, center + horizon, center + horizon, left + horizon, left),
    ..rows.map(((num, formula, w, note)) => (
      if num != [] { pad(right: gap(numbers), num) } else { [] },
      formula, w, note, [],
    )).flatten(),
  )
}
