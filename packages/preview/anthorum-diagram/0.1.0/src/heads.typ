#let head-mark(kind, x, y, angle, size: 10) = {
  if kind == "none" {
    []
  } else {
    let kind = if kind in ("arrow", "open", "inherit", "compose", "aggregate") { kind } else { "arrow" }
    let back = size
    let half = size * 0.45
    let ux = calc.cos(angle)
    let uy = calc.sin(angle)
    let px = -uy
    let py = ux
    let point(a, b) = ((-ux * a + px * b) * 1pt, (-uy * a + py * b) * 1pt)
    let tip = point(0, 0)
    let flank-left = point(back, half)
    let flank-right = point(back, -half)
    let stroke = (paint: rgb("#333333"), thickness: 1pt)

    place(top + left, dx: x * 1pt, dy: y * 1pt)[
      #if kind == "open" {
        place(top + left, line(start: tip, end: flank-left, stroke: stroke))
        place(top + left, line(start: tip, end: flank-right, stroke: stroke))
      } else if kind == "compose" or kind == "aggregate" {
        let mid = point(back * 1.65, 0)
        let far-left = point(back, half * 1.7)
        let far-right = point(back, -half * 1.7)
        place(top + left, polygon(..(tip, far-left, mid, far-right), fill: if kind == "compose" { rgb("#333333") } else { white }, stroke: stroke))
      } else {
        place(top + left, polygon(..(tip, flank-left, flank-right), fill: if kind == "inherit" { white } else { rgb("#333333") }, stroke: stroke))
      }
    ]
  }
}
