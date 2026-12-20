// Lines are pairs (p, v):  x = p + t v
// Planes are pairs (n, d): n . x = d

#import "vectors.typ": *

#let check-direction(v, what) = assert(
  norm(v) != 0,
  message: what + " must not be the zero vector",
)

/// Plane (n, d) through the point p with the normal vector n.
#let plane-from-point(p, n) = {
  check-direction(n, "normal vector")
  (n, dot-product(n, p))
}

/// Plane (n, d) through the three points a, b and c.
#let plane-from-points(a, b, c) = {
  let u = vec-sub(b, a)
  let v = vec-sub(c, a)
  assert(not is-parallel(u, v), message: "the three points are collinear")
  plane-from-point(a, cross-product(u, v))
}

/// Relative position of two lines. The result is a dictionary whose `type` is
/// "point" (with `point`, `s`, `t`), "identical", "parallel" or "skew".
#let intersect-lines(g, h) = {
  let (p, u) = g
  let (q, v) = h
  check-direction(u, "direction vector")
  check-direction(v, "direction vector")
  let diff = vec-sub(q, p)
  let scale = calc.max(1, norm(p), norm(q))

  if is-parallel(u, v) {
    let distance = norm(cross-product(diff, normalize(u)))
    return (type: if distance <= eps * scale { "identical" } else { "parallel" })
  }

  let n = cross-product(u, v)
  if calc.abs(dot-product(diff, normalize(n))) > eps * scale {
    return (type: "skew")
  }
  let nn = dot-product(n, n)
  let s = dot-product(cross-product(diff, v), n) / nn
  let t = dot-product(cross-product(diff, u), n) / nn
  (type: "point", point: vec-add(p, vec-scale(u, s)), s: s, t: t)
}

/// Relative position of a line and a plane. The `type` of the result is
/// "point" (with `point` and `t`), "contained" or "parallel".
#let intersect-line-plane(g, e) = {
  let (p, v) = g
  let (n, d) = e
  check-direction(v, "direction vector")
  check-direction(n, "normal vector")
  let rest = d - dot-product(n, p)
  let vn = dot-product(v, n)
  if calc.abs(vn) <= eps * norm(v) * norm(n) {
    let tolerance = eps * norm(n) * calc.max(1, norm(p))
    return (
      type: if calc.abs(rest) <= tolerance { "contained" } else { "parallel" },
    )
  }
  let t = rest / vn
  (type: "point", point: vec-add(p, vec-scale(v, t)), t: t)
}

/// Relative position of two planes. The `type` of the result is
/// "line" (with `line: (p, v)`), "identical" or "parallel".
#let intersect-planes(e, f) = {
  let (n1, d1) = e
  let (n2, d2) = f
  check-direction(n1, "normal vector")
  check-direction(n2, "normal vector")
  if is-parallel(n1, n2) {
    // Compare the points of both planes that are closest to the origin.
    let a = vec-scale(n1, d1 / dot-product(n1, n1))
    let b = vec-scale(n2, d2 / dot-product(n2, n2))
    let same = norm(vec-sub(a, b)) <= eps * calc.max(1, norm(a), norm(b))
    return (type: if same { "identical" } else { "parallel" })
  }
  let v = cross-product(n1, n2)
  // Set the coordinate to zero in which v is largest, solve for the others.
  let a = v.map(calc.abs)
  let k = a.position(x => x == calc.max(..a))
  let i = calc.rem(k + 1, 3)
  let j = calc.rem(k + 2, 3)
  let det = v.at(k)
  let p = (0, 0, 0)
  p.at(i) = (d1 * n2.at(j) - d2 * n1.at(j)) / det
  p.at(j) = (n1.at(i) * d2 - n2.at(i) * d1) / det
  (type: "line", line: (p, v))
}
