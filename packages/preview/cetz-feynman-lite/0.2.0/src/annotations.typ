#import "paths.typ": frame, offset-point, add, sub, mul, distance
// at/span use normalized arc length of the complete centerline.
// side is always relative to from -> to, independent of momentum direction.
#let momentum-data(route) = {
  if route.momentum == none { return none }
  let m = route.momentum
  let offset = m.offset * if m.side == "left" {1} else {-1}
  let points = range(33).map(i => offset-point(route.table, m.at - m.span/2 + m.span*i/32, offset))
  if m.direction == "backward" { points = points.rev() }
  let d = sub(points.last(), points.at(-2))
  let length = distance(points.last(), points.at(-2))
  assert(length > 0.000001, message: "degenerate momentum arrow")
  (points: points, tip: points.last(), direction: mul(d, 1/length), label: m.label,
    label-position: if m.label-offset != auto {
      offset-point(route.table, m.at, offset + if offset > 0 {m.label-offset} else {-m.label-offset})
    })
}
#let arrow-data(route, at: 0.5) = {
  let f = frame(route.table, route.start + at*(route.end - route.start))
  (tip: f.point, direction: mul(f.tangent, if route.arrow == "backward" {-1} else {1}))
}

// The renderer and the clearance calculation use the same arrowhead geometry.
#let head-points(tip, direction) = {
  let normal = (-direction.at(1), direction.at(0))
  let back = add(tip, mul(direction, -0.13))
  (add(back, mul(normal, 0.06)), tip, add(back, mul(normal, -0.06)))
}

// Measuring requires a Typst context and the physical length of a canvas
// unit. Keep diagram-data and the fixed-offset path independent of both.
#let auto-label-position(route, m, unit) = {
  let size = measure(text(top-edge: "bounds", bottom-edge: "bounds", m.label))
  let normal = frame(route.table, route.momentum.at).normal
  if route.momentum.side == "right" { normal = mul(normal, -1) }
  let center = m.points.at(calc.floor(m.points.len()/2))
  let half = (calc.abs(normal.first())*size.width + calc.abs(normal.last())*size.height)/(2*unit)
  let points = m.points + head-points(m.tip, m.direction)
  let extent = calc.max(..points.map(p => {
    let delta = sub(p, center)
    delta.first()*normal.first() + delta.last()*normal.last()
  }))
  // Reserve half of the 0.7pt stroke and 0.9pt of whitespace.
  add(center, mul(normal, calc.max(0.20, extent + half + 1.25pt/unit)))
}
