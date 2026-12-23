// Merge consecutive clipped segments into polylines.
//
// A curve is sampled into hundreds of tiny segments. Drawing them one `line()`
// at a time restarts the stroke at every sample, so a dash pattern never gets
// far enough to show a gap and the curve reads as a solid line — the narrower
// the plot, the more solid it looks (issue #11). Segments that share an
// endpoint belong to one stroke and are drawn as a single polyline.
#let merge-segment-runs(segments) = {
  let runs = ()
  let current = ()
  for (p1, p2) in segments {
    if current.len() == 0 {
      current = (p1, p2)
    } else {
      let last = current.last()
      if calc.abs(last.at(0) - p1.at(0)) < 1e-9 and calc.abs(last.at(1) - p1.at(1)) < 1e-9 {
        current.push(p2)
      } else {
        runs.push(current)
        current = (p1, p2)
      }
    }
  }
  if current.len() > 0 { runs.push(current) }
  runs
}

// Clip a line segment to a rectangle (all 4 edges) using Liang-Barsky
#let clip-segment(p1, p2, xmin, ymin, xmax, ymax) = {
  let (x1, y1) = p1
  let (x2, y2) = p2

  let dx = x2 - x1
  let dy = y2 - y1

  let t0 = 0.0
  let t1 = 1.0

  // Check each edge: left, right, bottom, top
  let edges = (
    (-dx, x1 - xmin),
    (dx, xmax - x1),
    (-dy, y1 - ymin),
    (dy, ymax - y1),
  )

  for (p, q) in edges {
    if p == 0 {
      if q < 0 { return none }
    } else {
      let t = q / p
      if p < 0 {
        t0 = calc.max(t0, t)
      } else {
        t1 = calc.min(t1, t)
      }
      if t0 > t1 { return none }
    }
  }

  let nx1 = x1 + t0 * dx
  let ny1 = y1 + t0 * dy
  let nx2 = x1 + t1 * dx
  let ny2 = y1 + t1 * dy

  ((nx1, ny1), (nx2, ny2))
}

// Clip a line segment to an ellipse (cx, cy, rx, ry) using parametric quadratic solve
#let clip-segment-ellipse(p1, p2, cx, cy, rx, ry) = {
  let (x1, y1) = p1
  let (x2, y2) = p2
  let dx = x2 - x1
  let dy = y2 - y1

  let is-inside(x, y) = {
    let ex = (x - cx) / rx
    let ey = (y - cy) / ry
    ex * ex + ey * ey <= 1.0001
  }

  let i1 = is-inside(x1, y1)
  let i2 = is-inside(x2, y2)
  if i1 and i2 { return (p1, p2) }

  let A = (dx / rx) * (dx / rx) + (dy / ry) * (dy / ry)
  if A < 1e-10 { return none }

  let ax = x1 - cx
  let ay = y1 - cy
  let B = 2.0 * (ax * dx / (rx * rx) + ay * dy / (ry * ry))
  let C = (ax / rx) * (ax / rx) + (ay / ry) * (ay / ry) - 1.0

  let disc = B * B - 4.0 * A * C
  if disc < 0 { return none }

  let sd = calc.sqrt(disc)
  let ta = (-B - sd) / (2.0 * A)
  let tb = (-B + sd) / (2.0 * A)
  let te = calc.min(ta, tb)
  let tx = calc.max(ta, tb)

  let t0 = if i1 { 0.0 } else { calc.max(0.0, te) }
  let t1 = if i2 { 1.0 } else { calc.min(1.0, tx) }

  if t0 >= t1 or t1 < 0.0 or t0 > 1.0 { return none }
  (
    (x1 + t0 * dx, y1 + t0 * dy),
    (x1 + t1 * dx, y1 + t1 * dy),
  )
}

// Riemann rectangle geometry: for each of the `n` subintervals of (d1, d2),
// the bounds, the evaluation point (none for lower/upper methods) and the
// rectangle height (none where fn is undefined). Shared by the main renderer
// and the zoom-inset re-render.
#let riemann-heights(fn, d1, d2, n, method, samples) = {
  let w = (d2 - d1) / n
  let out = ()
  for i in range(n) {
    let xl = d1 + i * w
    let xr = d1 + (i + 1) * w
    let (xeval, y) = if method == "lower" or method == "upper" {
      let sub-ys = ()
      for j in range(samples + 1) {
        let x = xl + j * (xr - xl) / samples
        let v = fn(x)
        if v != none and not float(v).is-nan() { sub-ys.push(float(v)) }
      }
      if sub-ys.len() == 0 { (none, none) }
      else if method == "lower" { (none, calc.min(..sub-ys)) }
      else { (none, calc.max(..sub-ys)) }
    } else {
      let xe = if method == "left" { xl }
               else if method == "right" { xr }
               else { (xl + xr) / 2.0 }
      let ev = fn(xe)
      if ev == none or float(ev).is-nan() { (xe, none) } else { (xe, float(ev)) }
    }
    out.push((xl: xl, xr: xr, xeval: xeval, y: y))
  }
  out
}

// Clip a Riemann rectangle (data coordinates, y-lo <= y-hi) to the plot
// window. Returns none when nothing is visible, otherwise the clipped bounds
// plus which of the four edges survived. An edge that was clipped away lies
// outside the window and must not be stroked — stroking it would draw a false
// boundary (e.g. a flat top at ymax pretending to be the rectangle's height).
#let riemann-clip-rect(xl, xr, y-lo, y-hi, xmin, xmax, ymin, ymax) = {
  let eps = 1e-9
  if xr <= xmin + eps or xl >= xmax - eps { return none }
  if y-hi <= ymin + eps or y-lo >= ymax - eps { return none }
  (
    xl: calc.max(xl, xmin), xr: calc.min(xr, xmax),
    y-lo: calc.max(y-lo, ymin), y-hi: calc.min(y-hi, ymax),
    left: xl >= xmin - eps,
    right: xr <= xmax + eps,
    bottom: y-lo >= ymin - eps,
    top: y-hi <= ymax + eps,
  )
}

// Map data coordinates to the main canvas or to an inset.
#let transform(xmin, ymin, x-scale, y-scale, left: 0, bottom: 0) = (
  (x, y) => (left + (x - xmin) * x-scale, bottom + (y - ymin) * y-scale)
)
