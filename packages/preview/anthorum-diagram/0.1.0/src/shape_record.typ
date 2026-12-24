// Header band + one 20pt row per entry; generators size records as h = 28 + 20 * rows.
#let record-shape(n) = {
  let line-color = rgb("#888888")
  let rows = n.at("rows", default: ())
  let sections = n.at("sections", default: ())
  box(
    width: n.w * 1pt,
    height: n.h * 1pt,
    stroke: (paint: line-color, thickness: 0.8pt),
    clip: true,
    stack(
      block(
        width: 100%,
        height: 24pt,
        fill: if n.at("color", default: none) == none { luma(235) } else { rgb(n.color).lighten(70%) },
        align(center + horizon, text(weight: "bold", n.at("title", default: ""))),
      ),
      v(2pt),
      ..rows.enumerate().map(((i, row)) => block(
        width: 100%,
        height: 20pt,
        inset: (x: 6pt),
        stroke: if i in sections { (top: (paint: line-color, thickness: 0.4pt)) } else { none },
        align(left + horizon, text(size: 0.9em, row)),
      )),
    ),
  )
}
