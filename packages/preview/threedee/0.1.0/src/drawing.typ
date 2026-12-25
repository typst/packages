#import "@preview/cetz:0.5.2": coordinate, draw, matrix
#import "vectors.typ": *

#let edge = black.transparentize(70%)
#let gray-fill = gray.transparentize(50%)
#let red-fill = red.transparentize(70%)

// Same stroke, but dashed.
#let dashed(s) = {
  let s = std.stroke(s)
  let result = (dash: "dashed")
  if s.paint != auto { result.paint = s.paint }
  if s.thickness != auto { result.thickness = s.thickness }
  result
}

#let put-label(position, body, anchor: "south-west") = {
  if body != none {
    draw.content(position, body, anchor: anchor, padding: .1)
  }
}

#let face(..points, fill: none, stroke: none) = {
  draw.line(..points, close: true, fill: fill, stroke: stroke)
}

// 4.5 -> (0, 4.5), -2 -> (-2, 0), (-2, 4) -> (-2, 4)
#let axis-range(value) = {
  if type(value) == array {
    let (lo, hi) = value
    assert(lo <= 0 and hi >= 0, message: "axis ranges must contain 0")
    (lo, hi)
  } else {
    (calc.min(0, value), calc.max(0, value))
  }
}

/// Sets the projection and draws axes and coordinate grids. Call this first.
///
/// - size: length of the three axes; each entry is a number or a (min, max) pair
/// - angle: rotation around the third axis
/// - depth: how strongly the axis pointing to the viewer is foreshortened
/// - grid: true, false or an array with any of "xy", "yz" and "xz"
/// - labels: the three axis labels
/// - origin-label: label of the origin
#let coord-system(
  size: (4, 4, 4),
  angle: 0deg,
  depth: .25,
  grid: true,
  grid-stroke: gray + .5pt,
  stroke: black,
  labels: ($x_1$, $x_2$, $x_3$),
  origin-label: $O$,
) = {
  let c = calc.cos(angle)
  let s = calc.sin(angle)
  draw.set-transform((
    (-depth * c + s, depth * s + c, 0.0, 0.0),
    (-depth * c, depth * s, 1.0, 0.0),
    (0.0, 0.0, 0.0, 0.0),
    (0.0, 0.0, 0.0, 1.0),
  ))

  let ranges = size.map(axis-range)
  let grids = if grid == true { ("xy", "yz", "xz") } else if grid == false {
    ()
  } else { grid }

  // Point with the value a on axis i and b on axis j.
  let at(i, a, j: 0, b: 0) = {
    let p = (0, 0, 0)
    p.at(j) = b
    p.at(i) = a
    p
  }
  // Grid lines at all integers and at both ends of the range.
  let stops((lo, hi)) = {
    range(calc.ceil(lo), calc.floor(hi) + 1).map(float)
    (float(lo), float(hi))
  }

  for (name, i, j) in (("xy", 0, 1), ("yz", 1, 2), ("xz", 0, 2)) {
    if name not in grids { continue }
    let (ri, rj) = (ranges.at(i), ranges.at(j))
    if ri.at(0) == ri.at(1) or rj.at(0) == rj.at(1) { continue }
    for a in stops(ri).dedup() {
      draw.line(
        at(i, a, j: j, b: rj.at(0)),
        at(i, a, j: j, b: rj.at(1)),
        stroke: grid-stroke,
      )
    }
    for b in stops(rj).dedup() {
      draw.line(
        at(i, ri.at(0), j: j, b: b),
        at(i, ri.at(1), j: j, b: b),
        stroke: grid-stroke,
      )
    }
  }

  for i in range(3) {
    let (lo, hi) = ranges.at(i)
    if lo == hi { continue }
    for k in range(calc.ceil(lo), calc.floor(hi) + 1) {
      if k == 0 or k == hi { continue }
      let before = if k > 0 { k - 1 } else { k + 1 }
      draw.line(at(i, before), at(i, k), mark: (end: "|"), stroke: stroke)
    }
    if hi == 0 {
      // Only the negative half is visible, so there is no arrow tip.
      draw.line(at(i, lo), at(i, hi), stroke: stroke)
      draw.content(at(i, lo - .2), labels.at(i))
    } else {
      draw.line(at(i, lo), at(i, hi), mark: (end: ">"), stroke: stroke)
      draw.content(at(i, hi + .2), labels.at(i))
    }
  }
  put-label((0, 0, 0), origin-label)
}

/// Draws a point as a circle that stays round for every viewing angle.
#let point(
  p,
  radius: .05,
  fill: gray-fill,
  stroke: edge,
  label: none,
  label-anchor: "south-west",
) = {
  draw.get-ctx(ctx => {
    let (_, position) = coordinate.resolve(ctx, p)
    let screen = matrix.mul4x4-vec3(ctx.transform, position)
    draw.group({
      draw.set-transform(none)
      draw.circle(screen, radius: radius, fill: fill, stroke: stroke)
    })
  })
  put-label(p, label, anchor: label-anchor)
}

/// Draws an arrow from `from` to `to`.
#let vector(
  from: (0, 0, 0),
  to: (1, 1, 1),
  stroke: black,
  mark: (end: ">"),
  label: none,
  label-anchor: "south-west",
) = {
  draw.line(from, to, stroke: stroke, mark: mark)
  put-label(
    vec-scale(vec-add(from, to), .5),
    label,
    anchor: label-anchor,
  )
}

/// Draws the line x = p + t v.
///
/// - extent: range of t; a number e means (-e, e)
/// - ends: length of the dashed ends
#let line-param(
  p: (0, 0, 0),
  v: (1, 0, 0),
  extent: 2,
  ends: 1,
  stroke: black.transparentize(10%),
  show-point: true,
  show-vector: true,
  vector-stroke: green.transparentize(50%),
  label: none,
  label-anchor: "north-west",
) = {
  let (lo, hi) = if type(extent) == array { extent } else { (-extent, extent) }
  let end = vec-scale(normalize(v), ends)
  let a = vec-add(p, vec-scale(v, lo))
  let b = vec-add(p, vec-scale(v, hi))
  draw.line(a, b, stroke: stroke)
  if ends != 0 {
    draw.line(b, vec-add(b, end), stroke: dashed(stroke))
    draw.line(a, vec-sub(a, end), stroke: dashed(stroke))
  }
  if show-point { point(p) }
  if show-vector { vector(from: p, to: vec-add(p, v), stroke: vector-stroke) }
  put-label(b, label, anchor: label-anchor)
}

/// Draws the plane x = p + r u + s v as a parallelogram.
///
/// - both-sides: false draws r and s from 0 to 1, true from -1 to 1
#let plane-param(
  p: (0, 0, 0),
  u: (1, 0, 0),
  v: (0, 1, 0),
  both-sides: false,
  show-vectors: true,
  vector-stroke: black.transparentize(80%),
  fill: red-fill,
  stroke: edge,
  label: none,
  label-anchor: "center",
) = {
  let lo = if both-sides { -1 } else { 0 }
  let corner(r, s) = vec-add(p, vec-add(vec-scale(u, r), vec-scale(v, s)))
  face(
    corner(lo, lo), corner(1, lo), corner(1, 1), corner(lo, 1),
    fill: fill,
    stroke: stroke,
  )
  if show-vectors {
    vector(from: p, to: vec-add(p, u), stroke: vector-stroke)
    vector(from: p, to: vec-add(p, v), stroke: vector-stroke)
  }
  put-label(corner(.75, .75), label, anchor: label-anchor)
}

/// Draws the plane through p with the normal vector n as a square.
///
/// Two sides of the square are horizontal, so parallel planes look alike.
///
/// - size: distance from p to the corners
/// - angle: rotation of the square around n
#let plane-normal(
  p: (0, 0, 0),
  n: (0, 0, 1),
  size: 1,
  angle: 0deg,
  show-normal: true,
  normal-stroke: auto,
  fill: red-fill,
  stroke: edge,
  label: none,
  label-anchor: "center",
) = {
  let up = (0, 0, 1)
  let side = if is-parallel(up, n) { (1, 0, 0) } else { cross-product(up, n) }
  // a and b point from the centre to two neighbouring corners.
  let a = vec-scale(normalize(rotate-around(side, n, angle + 45deg)), size)
  let b = vec-scale(normalize(cross-product(n, a)), size)
  face(
    vec-add(p, a), vec-add(p, b), vec-sub(p, a), vec-sub(p, b),
    fill: fill,
    stroke: stroke,
  )
  if show-normal {
    let normal-stroke = if normal-stroke == auto { fill } else { normal-stroke }
    vector(from: p, to: vec-add(p, normalize(n)), stroke: normal-stroke)
  }
  put-label(vec-sub(p, vec-scale(a, .6)), label, anchor: label-anchor)
}

/// Draws the triangle between the axis intercepts of a plane.
///
/// Each intercept is a number or a point on the respective axis.
#let plane-intercept(
  x: 1,
  y: 2,
  z: 3,
  fill: blue.transparentize(50%),
  stroke: edge,
  label: none,
  label-anchor: "center",
) = {
  let corners = (x, y, z).enumerate().map(((i, value)) => {
    if type(value) == array {
      assert(
        value.enumerate().all(((j, c)) => j == i or c == 0),
        message: "intercept " + repr(value) + " is not on axis " + str(i + 1),
      )
      value
    } else {
      let corner = (0, 0, 0)
      corner.at(i) = value
      corner
    }
  })
  face(..corners, fill: fill, stroke: stroke)
  let center = vec-scale(corners.fold((0, 0, 0), vec-add), 1 / 3)
  put-label(center, label, anchor: label-anchor)
}

/// Draws the tetrahedron with the corners a, b, c and d.
#let tetrahedron(
  a: (0, 0, 0),
  b: (2, 0, 0),
  c: (0, 2, 0),
  d: (0, 0, 3),
  fill: gray-fill,
  stroke: edge,
) = {
  for corners in ((a, b, c), (d, a, b), (d, b, c), (d, c, a)) {
    face(..corners, fill: fill, stroke: stroke)
  }
}

/// Draws the pyramid with the base a, b, c, d and the given tip.
#let pyramid(
  a: (0, 0, 0),
  b: (2, 0, 0),
  c: (2, 2, 0),
  d: (0, 2, 0),
  tip: (1, 1, 3),
  fill: gray-fill,
  stroke: edge,
) = {
  for corners in ((a, b, c, d), (a, b, tip), (b, c, tip), (c, d, tip), (d, a, tip)) {
    face(..corners, fill: fill, stroke: stroke)
  }
}

/// Draws the cuboid (or parallelepiped) spanned by u, v and w at a corner.
#let cuboid(
  corner: (0, 0, 0),
  u: (1, 0, 0),
  v: (0, 1, 0),
  w: (0, 0, 1),
  fill: red-fill,
  stroke: edge,
) = {
  for (o, a, b) in (
    (corner, u, v), (corner, u, w), (corner, v, w),
    (vec-add(corner, w), u, v),
    (vec-add(corner, u), v, w),
    (vec-add(corner, v), u, w),
  ) {
    let oa = vec-add(o, a)
    face(o, oa, vec-add(oa, b), vec-add(o, b), fill: fill, stroke: stroke)
  }
}
