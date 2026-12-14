/// Utilities to~render zines.

#import "layout.typ"

/// Decode `stroke` argument to~individual strokes.
#let decode-stroke-argument(value) = {
  if type(value) != dictionary { return decode-stroke-argument((rest: value)) }

  let get-value(name) = value.at(name, default: value.at("rest", default: none))
  return (
    trim: get-value("trim"),
    fold: get-value("fold"),
    centerline: get-value("centerline"),
    cut: get-value("cut"),
  )
}

/// Render panel hint.
#let panel-hint(panel) = align(
  center + horizon,
  text(
    size: 3em,
    if panel == 0 { "FRONT" } else if panel == 7 { "BACK" } else { str(panel) },
  ),
)

/// Render zine layout strokes.
#let layout-strokes(stroke, direction: ltr, back-facing: false) = {
  let strokes = decode-stroke-argument(stroke)

  let strokes = (
    (axis: "long", pos: 0, stroke: strokes.trim),
    (axis: "long", pos: 1, start: 0, end: 1, stroke: strokes.centerline),
    (axis: "long", pos: 1, start: 1, end: 3, stroke: strokes.cut),
    (axis: "long", pos: 1, start: 3, stroke: strokes.centerline),
    (axis: "long", pos: 2, stroke: strokes.trim),

    (axis: "short", pos: 0, stroke: strokes.trim),
    (axis: "short", pos: 1, stroke: strokes.fold),
    (axis: "short", pos: 2, stroke: strokes.fold),
    (axis: "short", pos: 3, stroke: strokes.fold),
    (axis: "short", pos: 4, stroke: strokes.trim),
  )

  let result = grid(
    columns: (1fr,) * layout.columns-for-direction(direction),
    rows: (1fr,) * layout.rows-for-direction(direction),

    ..strokes.map(it => {
      let fn = layout.directional(
        direction,
        horizontal: if it.axis == "long" { grid.hline } else { grid.vline },
        vertical: if it.axis == "long" { grid.vline } else { grid.hline },
      )

      let val = (:..it)
      let _ = val.remove("axis")
      let _ = val.remove("pos")
      val.insert(if fn == grid.hline { "y" } else { "x" }, it.pos)
      let args = arguments(..val)

      fn(..args)
    }),
  )

  if back-facing { page(result) } else { place(result) }
}

/// Place spans from~linear‑space.
#let place-spans(spans, direction, flip, panel-size) = {
  let run(..content, start: 0, angle: 0deg) = {
    let width = layout.directional(
      direction,
      horizontal: panel-size.width * 4,
      vertical: panel-size.width,
    )
    let height = layout.directional(
      direction,
      horizontal: panel-size.height,
      vertical: panel-size.height * 4,
    )
    rotate(
      angle,
      box(
        width: width,
        height: height,
        clip: true,

        content
          .pos()
          .map(it => {
            let fragment-size = measure(it.fragment)
            place(
              direction.start(),
              ..layout.directional(
                direction,
                horizontal: (dx: (it.start - start) * panel-size.width * direction.sign()),
                vertical: (dy: (it.start - start) * panel-size.height * direction.sign()),
              ),
              box(
                width: fragment-size.width,
                height: fragment-size.height,
                it.fragment,
              ),
            )
          })
          .join(),
      ),
    )
  }

  let (run1, run2) = layout.spans-to-runs(spans)

  // Place the runs.
  place(
    stack(
      dir: layout.directional(
        direction,
        horizontal: if flip { ttb } else { btt },
        vertical: if flip { rtl } else { ltr },
      ),
      run(..run1),
      run(..run2, angle: 180deg, start: 4),
    ),
  )
}
