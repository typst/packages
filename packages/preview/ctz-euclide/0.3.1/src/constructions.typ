#import "util.typ" as _util
#import "transform.typ" as _transform
#import "circle.typ" as _circle
#import "state.typ": (
  _get-points, _set-points, _get-lines, _set-lines, _get-circles, _set-circles,
  _get-polygons, _set-polygons, _get-object-type, _resolve-point, _resolve-vector,
)

// =============================================================================
// POINT CONSTRUCTIONS
// =============================================================================

/// Define midpoint of segment AB
#let _midpoint(name, a, b) = {
  (ctx => {
    let pa = _resolve-point(ctx, a)
    let pb = _resolve-point(ctx, b)
    let mid = _util.midpoint(pa, pb)
    let points = _get-points(ctx)
    points.insert(name, mid)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define equilateral triangle third point
#let _equilateral(name, a, b) = {
  (ctx => {
    let pa = _resolve-point(ctx, a)
    let pb = _resolve-point(ctx, b)
    let pc = _util.equilateral-point(pa, pb)
    let points = _get-points(ctx)
    points.insert(name, pc)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define square third and fourth points
#let _square(name-c, name-d, a, b) = {
  (ctx => {
    let pa = _resolve-point(ctx, a)
    let pb = _resolve-point(ctx, b)
    let (pc, pd) = _util.square-points(pa, pb)
    let points = _get-points(ctx)
    points.insert(name-c, pc)
    points.insert(name-d, pd)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define golden ratio point
#let _golden(name, a, b, inside: true) = {
  (ctx => {
    let pa = _resolve-point(ctx, a)
    let pb = _resolve-point(ctx, b)
    let pc = _util.golden-ratio-point(pa, pb, inside: inside)
    let points = _get-points(ctx)
    points.insert(name, pc)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define Thales triangle (right triangle inscribed in circle)
/// Creates three points where the right angle is at name-c
#let _thales-triangle(name-a, name-b, name-c, center, radius, base-angle: 0, orientation: "left") = {
  (ctx => {
    // Resolve center
    let c = _resolve-point(ctx, center)
    let r = if type(radius) == length {
      radius / 1cm
    } else {
      radius
    }

    // Calculate angles for three vertices
    let angle-a = base-angle
    let angle-b = base-angle + 180
    let angle-c = if orientation == "left" {
      base-angle + 90
    } else {
      base-angle - 90
    }

    // Calculate point positions using point-on-circle from _transform.typ
    let pa = _transform.point-on-circle-raw(c, r, angle-a)
    let pb = _transform.point-on-circle-raw(c, r, angle-b)
    let pc = _transform.point-on-circle-raw(c, r, angle-c)

    // Store all three points
    let points = _get-points(ctx)
    points.insert(name-a, pa)
    points.insert(name-b, pb)
    points.insert(name-c, pc)
    ctx = _set-points(ctx, points)

    (ctx: ctx)
  },)
}

/// Define barycentric point
#let _barycentric(name, a, b, c, wa, wb, wc) = {
  (ctx => {
    let pa = _resolve-point(ctx, a)
    let pb = _resolve-point(ctx, b)
    let pc = _resolve-point(ctx, c)
    let result = _util.barycentric-point(pa, pb, pc, wa, wb, wc)
    let points = _get-points(ctx)
    points.insert(name, result)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define point on circle at angle
#let _point-on-circle(name, center, radius, angle-deg) = {
  (ctx => {
    let c = _resolve-point(ctx, center)
    let r = if type(radius) == length { radius / 1cm } else { radius }
    let result = _util.point-on-circle(c, r, angle-deg)
    let points = _get-points(ctx)
    points.insert(name, result)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define regular polygon vertices
#let _regular-polygon(..args) = {
  let pos = args.pos()
  if pos.len() < 3 {
    panic("Regular polygon needs names, center, and first vertex")
  }
  let name = none
  let names = none
  let center = none
  let first-vertex = none
  if type(pos.at(0)) == str {
    if pos.len() < 4 {
      panic("Regular polygon needs name, names, center, and first vertex")
    }
    name = pos.at(0)
    names = pos.at(1)
    center = pos.at(2)
    first-vertex = pos.at(3)
  } else {
    names = pos.at(0)
    center = pos.at(1)
    first-vertex = pos.at(2)
  }
  (ctx => {
    let c = _resolve-point(ctx, center)
    let fv = _resolve-point(ctx, first-vertex)
    let n = names.len()
    let vertices = _util.regular-polygon-vertices(c, fv, n)
    let points = _get-points(ctx)
    for (i, vname) in names.enumerate() {
      points.insert(vname, vertices.at(i))
    }
    ctx = _set-points(ctx, points)
    if name != none {
      let polygons = _get-polygons(ctx)
      polygons.insert(name, names)
      ctx = _set-polygons(ctx, polygons)
    }
    (ctx: ctx)
  },)
}

/// Define linear combination point: P = A + k*(B-A)
#let _linear(name, a, b, k) = {
  (ctx => {
    let pa = _resolve-point(ctx, a)
    let pb = _resolve-point(ctx, b)
    let result = _util.linear-point(pa, pb, k)
    let points = _get-points(ctx)
    points.insert(name, result)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define central symmetry point
#let _symmetry(name, source, center) = {
  (ctx => {
    let p = _resolve-point(ctx, source)
    let c = _resolve-point(ctx, center)
    let result = _util.central-symmetry(p, c)
    let points = _get-points(ctx)
    points.insert(name, result)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define inversion of point/object through a circle (polymorphic)
#let _inversion(name, source, center, radius) = {
  (ctx => {
    let c = _resolve-point(ctx, center)
    let r = if type(radius) == length { radius / 1cm } else { radius }

    // Detect source object type
    let obj-type = _get-object-type(ctx, source)

    if obj-type == none {
      // Treat as a point
      let p = _resolve-point(ctx, source)
      let result = _util.circle-inversion(p, c, r)
      let points = _get-points(ctx)
      points.insert(name, result)
      ctx = _set-points(ctx, points)
    } else if obj-type == "point" {
      let p = _resolve-point(ctx, source)
      let result = _util.circle-inversion(p, c, r)
      let points = _get-points(ctx)
      points.insert(name, result)
      ctx = _set-points(ctx, points)
    } else if obj-type == "line" {
      let lines = _get-lines(ctx)
      let (p1, p2) = lines.at(source)
      let foot = _util.project-point-on-line(c, p1, p2)
      let dist-to-line = _util.dist(c, foot)

      if _util.approx-zero(dist-to-line) {
        // Line through inversion center -> invariant
        lines.insert(name, (p1, p2))
        ctx = _set-lines(ctx, lines)
      } else {
        // Inversion of a line not through center is a circle through center
        let foot-inv = _util.circle-inversion(foot, c, r)
        let mid = _util.midpoint(c, foot-inv)
        let rad = _util.dist(c, foot-inv) / 2
        let circles = _get-circles(ctx)
        circles.insert(name, (center: mid, radius: rad))
        ctx = _set-circles(ctx, circles)
      }
    } else if obj-type == "circle" {
      let circles = _get-circles(ctx)
      let circ = circles.at(source)
      let d = _util.dist(c, circ.center)

      if _util.approx-eq(d, circ.radius, epsilon: _util.eps) {
        // Circle through inversion center -> line
        let dx = circ.center.at(0) - c.at(0)
        let dy = circ.center.at(1) - c.at(1)
        let far = (
          c.at(0) + 2 * dx,
          c.at(1) + 2 * dy,
          circ.center.at(2, default: 0),
        )
        let p0 = _util.circle-inversion(far, c, r)
        let p1 = (p0.at(0) - dy, p0.at(1) + dx, p0.at(2, default: 0))
        let p2 = (p0.at(0) + dy, p0.at(1) - dx, p0.at(2, default: 0))
        let lines = _get-lines(ctx)
        lines.insert(name, (p1, p2))
        ctx = _set-lines(ctx, lines)
      } else {
        // Circle not through center -> circle
        let denom = d * d - circ.radius * circ.radius
        let factor = (r * r) / denom
        let new-center = (
          c.at(0) + factor * (circ.center.at(0) - c.at(0)),
          c.at(1) + factor * (circ.center.at(1) - c.at(1)),
          circ.center.at(2, default: 0),
        )
        let new-radius = calc.abs(factor) * circ.radius
        circles.insert(name, (center: new-center, radius: new-radius))
        ctx = _set-circles(ctx, circles)
      }
    } else if obj-type == "polygon" {
      let polygons = _get-polygons(ctx)
      let vertex-names = polygons.at(source)
      let points = _get-points(ctx)

      for vname in vertex-names {
        if vname not in points {
          panic("Cannot invert polygon '" + source + "': vertex point '" + vname + "' not found. All vertex points must be explicitly defined.")
        }
        let pt = points.at(vname)
        let inv-pt = _util.circle-inversion(pt, c, r)
        points.insert(vname, inv-pt)
      }
      ctx = _set-points(ctx, points)
      polygons.insert(name, vertex-names)
      ctx = _set-polygons(ctx, polygons)
    }

    (ctx: ctx)
  },)
}

// =============================================================================
// TANGENT DEFINITIONS
// =============================================================================

/// Define tangent points from external point to circle
#let _tangent-from(name1, name2, external-point, center, radius) = {
  (ctx => {
    let p = _resolve-point(ctx, external-point)
    let c = _resolve-point(ctx, center)
    let r = if type(radius) == length { radius / 1cm } else { radius }
    let tangents = _circle.tangent-from-point-raw(p, c, r)
    let points = _get-points(ctx)
    if tangents.len() >= 1 { points.insert(name1, tangents.at(0)) }
    if tangents.len() >= 2 { points.insert(name2, tangents.at(1)) }
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define tangent line at point on circle
#let _tangent-at(name1, name2, point-on-circle, center) = {
  (ctx => {
    let p = _resolve-point(ctx, point-on-circle)
    let c = _resolve-point(ctx, center)
    let (t1, t2) = _circle.tangent-at-point-raw(p, c)
    let points = _get-points(ctx)
    points.insert(name1, t1)
    points.insert(name2, t2)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define radical axis of two circles
#let _radical-axis(name1, name2, center1, radius1, center2, radius2) = {
  (ctx => {
    let c1 = _resolve-point(ctx, center1)
    let c2 = _resolve-point(ctx, center2)
    let r1 = if type(radius1) == length { radius1 / 1cm } else { radius1 }
    let r2 = if type(radius2) == length { radius2 / 1cm } else { radius2 }
    let result = _circle.radical-axis-raw(c1, r1, c2, r2)
    if result != none {
      let (p1, p2) = result
      let points = _get-points(ctx)
      points.insert(name1, p1)
      points.insert(name2, p2)
      ctx = _set-points(ctx, points)
    }
    (ctx: ctx)
  },)
}

/// Define point/object by rotation around a center (polymorphic)
#let _rotation(name, source, center, angle-deg) = {
  (ctx => {
    let center-pt = _resolve-point(ctx, center)

    // Detect source object type
    let obj-type = _get-object-type(ctx, source)

    if obj-type == none {
      // Try to resolve as a point reference (not in storage)
      let src = _resolve-point(ctx, source)
      let result = _transform.rotation-raw(src, center-pt, angle-deg)
      let points = _get-points(ctx)
      points.insert(name, result)
      ctx = _set-points(ctx, points)
    } else if obj-type == "point" {
      // Rotate point
      let src = _resolve-point(ctx, source)
      let result = _transform.rotation-raw(src, center-pt, angle-deg)
      let points = _get-points(ctx)
      points.insert(name, result)
      ctx = _set-points(ctx, points)
    } else if obj-type == "line" {
      // Rotate line (rotate both endpoints)
      let lines = _get-lines(ctx)
      let (p1, p2) = lines.at(source)
      let new-p1 = _transform.rotation-raw(p1, center-pt, angle-deg)
      let new-p2 = _transform.rotation-raw(p2, center-pt, angle-deg)
      lines.insert(name, (new-p1, new-p2))
      ctx = _set-lines(ctx, lines)
    } else if obj-type == "circle" {
      // Rotate circle (rotate center, keep radius)
      let circles = _get-circles(ctx)
      let c = circles.at(source)
      let new-center = _transform.rotation-raw(c.center, center-pt, angle-deg)
      circles.insert(name, (center: new-center, radius: c.radius))
      ctx = _set-circles(ctx, circles)
    } else if obj-type == "polygon" {
      // Rotate polygon by rotating all vertex points
      let polygons = _get-polygons(ctx)
      let vertex-names = polygons.at(source)
      let points = _get-points(ctx)

      // Rotate each vertex point in place
      for vname in vertex-names {
        if vname not in points {
          panic("Cannot rotate polygon '" + source + "': vertex point '" + vname + "' not found. All vertex points must be explicitly defined.")
        }
        let pt = points.at(vname)
        let rotated-pt = _transform.rotation-raw(pt, center-pt, angle-deg)
        points.insert(vname, rotated-pt)
      }
      ctx = _set-points(ctx, points)

      // Store rotated polygon with same vertex names
      polygons.insert(name, vertex-names)
      ctx = _set-polygons(ctx, polygons)
    }

    (ctx: ctx)
  },)
}

/// Define point by reflection across a line
#let _reflect(name, source, line-a, line-b) = {
  (ctx => {
    let src = _resolve-point(ctx, source)
    let la = _resolve-point(ctx, line-a)
    let lb = _resolve-point(ctx, line-b)
    let result = _transform.reflection-raw(src, la, lb)

    let points = _get-points(ctx)
    points.insert(name, result)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define point by translation
#let _translate(name, source, vector) = {
  (ctx => {
    let src = _resolve-point(ctx, source)
    // Accepts a raw (dx, dy) vector or a pair of points ("A", "B") → B - A
    let vec = _resolve-vector(ctx, vector)
    let result = _transform.translation-raw(src, vec)

    let points = _get-points(ctx)
    points.insert(name, result)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define point by homothety (scaling from center)
#let _homothety(name, source, center, factor) = {
  (ctx => {
    let src = _resolve-point(ctx, source)
    let ctr = _resolve-point(ctx, center)
    let result = _transform.homothety-raw(src, ctr, factor)

    let points = _get-points(ctx)
    points.insert(name, result)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Define point by projection onto line
#let _project(name, source, line-a, line-b) = {
  (ctx => {
    let src = _resolve-point(ctx, source)
    let la = _resolve-point(ctx, line-a)
    let lb = _resolve-point(ctx, line-b)
    let result = _transform.projection-raw(src, la, lb)

    let points = _get-points(ctx)
    points.insert(name, result)
    ctx = _set-points(ctx, points)
    (ctx: ctx)
  },)
}

/// Duplicate any geometric object
#let _duplicate(target-name, source-name, points: auto) = {
  (ctx => {
    let obj-type = _get-object-type(ctx, source-name)

    if obj-type == none {
      panic("Object '" + source-name + "' not found. Cannot duplicate.")
    } else if obj-type == "point" {
      // Duplicate point
      let pt = _resolve-point(ctx, source-name)
      let point-dict = _get-points(ctx)
      point-dict.insert(target-name, pt)
      ctx = _set-points(ctx, point-dict)
    } else if obj-type == "line" {
      // Duplicate line
      let lines = _get-lines(ctx)
      let (p1, p2) = lines.at(source-name)
      lines.insert(target-name, (p1, p2))
      ctx = _set-lines(ctx, lines)
    } else if obj-type == "circle" {
      // Duplicate circle
      let circles = _get-circles(ctx)
      let c = circles.at(source-name)
      circles.insert(target-name, (center: c.center, radius: c.radius))
      ctx = _set-circles(ctx, circles)
    } else if obj-type == "polygon" {
      // Duplicate polygon - requires explicit point names
      let polygons = _get-polygons(ctx)
      let source-points = polygons.at(source-name)

      if points == auto {
        panic("For polygon duplication, must provide explicit point names: points: (\"A2\", \"B2\", ...)")
      }

      if points.len() != source-points.len() {
        panic("Point count mismatch: source polygon has " + str(source-points.len()) + " vertices, but " + str(points.len()) + " names provided.")
      }

      // Copy each vertex with new name
      let point-dict = _get-points(ctx)
      for (i, old-name) in source-points.enumerate() {
        let pt = _resolve-point(ctx, old-name)
        let new-name = points.at(i)
        point-dict.insert(new-name, pt)
      }
      ctx = _set-points(ctx, point-dict)

      // Store new polygon with new point names
      polygons.insert(target-name, points)
      ctx = _set-polygons(ctx, polygons)
    }

    (ctx: ctx)
  },)
}
