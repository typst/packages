#let crow-mark(kind, x, y, angle, size: 10) = {
  if kind not in ("crow-one", "crow-many", "zero-one", "zero-many") {
    []
  } else {
    let zero = kind in ("zero-one", "zero-many")
    let many = kind in ("crow-many", "zero-many")
    let ux = calc.cos(angle)
    let uy = calc.sin(angle)
    let px = -uy
    let py = ux
    let point(a, b) = ((-ux * a + px * b) * 1pt, (-uy * a + py * b) * 1pt)
    let stroke = (paint: rgb("#333333"), thickness: 1pt)
    let bar-back = size * 0.35
    let bar-half = size * 0.45
    let foot-back = size * 0.8
    let foot-spread = size * 0.5
    let circle-radius = size * 0.22

    place(top + left, dx: x * 1pt, dy: y * 1pt)[
      #if zero {
        place(top + left, dx: (-ux * (size + circle-radius) - circle-radius) * 1pt, dy: (-uy * (size + circle-radius) - circle-radius) * 1pt)[
          #circle(radius: circle-radius * 1pt, fill: white, stroke: stroke)
        ]
      }
      #if many {
        let hub = point(foot-back, 0)
        let left-end = point(0, foot-spread)
        let mid-end = point(0, 0)
        let right-end = point(0, -foot-spread)
        place(top + left, line(start: hub, end: left-end, stroke: stroke))
        place(top + left, line(start: hub, end: mid-end, stroke: stroke))
        place(top + left, line(start: hub, end: right-end, stroke: stroke))
      } else {
        place(top + left, line(start: point(bar-back, bar-half), end: point(bar-back, -bar-half), stroke: stroke))
      }
    ]
  }
}
