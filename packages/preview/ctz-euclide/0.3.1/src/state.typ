#import "@preview/cetz:0.5.2" as cetz

/// Internal key for storing points in shared-state
#let _points-key = "ctz-points"
/// Internal key for storing named lines in shared-state
#let _lines-key = "ctz-lines"
/// Internal key for storing named circles in shared-state
#let _circles-key = "ctz-circles"
/// Internal key for storing named polygons in shared-state
#let _polygons-key = "ctz-polygons"
/// Internal key for storing named conics in shared-state
#let _conics-key = "ctz-conics"

/// Get all stored points from context
#let _get-points(ctx) = {
  ctx.shared-state.at(_points-key, default: (:))
}

/// Store points in context
#let _set-points(ctx, points) = {
  ctx.shared-state.insert(_points-key, points)
  ctx
}

/// Get all stored lines from context
#let _get-lines(ctx) = {
  ctx.shared-state.at(_lines-key, default: (:))
}

/// Store lines in context
#let _set-lines(ctx, lines) = {
  ctx.shared-state.insert(_lines-key, lines)
  ctx
}

/// Get all stored circles from context
#let _get-circles(ctx) = {
  ctx.shared-state.at(_circles-key, default: (:))
}

/// Store circles in context
#let _set-circles(ctx, circles) = {
  ctx.shared-state.insert(_circles-key, circles)
  ctx
}

/// Get all stored polygons from context
#let _get-polygons(ctx) = {
  ctx.shared-state.at(_polygons-key, default: (:))
}

/// Store polygons in context
#let _set-polygons(ctx, polygons) = {
  ctx.shared-state.insert(_polygons-key, polygons)
  ctx
}

/// Get all stored conics from context
#let _get-conics(ctx) = {
  ctx.shared-state.at(_conics-key, default: (:))
}

/// Store conics in context
#let _set-conics(ctx, conics) = {
  ctx.shared-state.insert(_conics-key, conics)
  ctx
}

/// Get the object type for a given name
/// Returns "point", "line", "circle", "polygon", or none
#let _get-object-type(ctx, name) = {
  let found-types = ()

  if name in _get-points(ctx) {
    found-types.push("point")
  }
  if name in _get-lines(ctx) {
    found-types.push("line")
  }
  if name in _get-circles(ctx) {
    found-types.push("circle")
  }
  if name in _get-polygons(ctx) {
    found-types.push("polygon")
  }
  if name in _get-conics(ctx) {
    found-types.push("conic")
  }

  if found-types.len() == 0 {
    return none
  } else if found-types.len() > 1 {
    panic("Ambiguous object '" + name + "' exists as both " + found-types.at(0) + " and " + found-types.at(1) + ". Use unique names.")
  } else {
    return found-types.at(0)
  }
}

/// Custom coordinate resolver - accepts both "A" and "ctz:A" syntax
#let _ctz-coordinate-resolver(ctx, c) = {
  if type(c) == str {
    let points = _get-points(ctx)
    // Try with "ctz:" prefix first
    if c.starts-with("ctz:") {
      let name = c.slice(4)
      if name in points {
        return points.at(name)
      }
    }
    // Try direct name lookup (e.g., "A" instead of "ctz:A")
    if c in points {
      return points.at(c)
    }
  }
  c
}

/// Initialize ctz-euclide in a cetz canvas
/// Must be called at the start of canvas body
#let _init() = {
  cetz.draw.set-ctx(ctx => {
    // Initialize shared state for point storage
    if _points-key not in ctx.shared-state {
      ctx.shared-state.insert(_points-key, (:))
    }
    if _lines-key not in ctx.shared-state {
      ctx.shared-state.insert(_lines-key, (:))
    }
    if _circles-key not in ctx.shared-state {
      ctx.shared-state.insert(_circles-key, (:))
    }
    if _polygons-key not in ctx.shared-state {
      ctx.shared-state.insert(_polygons-key, (:))
    }
    if _conics-key not in ctx.shared-state {
      ctx.shared-state.insert(_conics-key, (:))
    }
    // Register coordinate resolver if not already done
    if type(ctx.resolve-coordinate) != array {
      ctx.resolve-coordinate = ()
    }
    if _ctz-coordinate-resolver not in ctx.resolve-coordinate {
      ctx.resolve-coordinate.push(_ctz-coordinate-resolver)
    }
    ctx
  })
}

/// Resolve a point reference to coordinates (internal helper)
#let _resolve-point(ctx, p) = {
  if type(p) == str {
    // Check if it's a ctz point name
    let points = _get-points(ctx)
    if p in points {
      return points.at(p)
    }
    // Try to strip "ctz:" prefix
    if p.starts-with("ctz:") {
      let name = p.slice(4)
      if name in points {
        return points.at(name)
      }
    }
    // Fall back to cetz coordinate resolution
    let (_, _pt) = cetz.coordinate.resolve(ctx, p)
    return _pt
  } else if type(p) == array {
    if p.len() >= 2 and p.len() <= 3 and p.all(x => type(x) in (int, float)) {
      return if p.len() == 2 { (p.at(0), p.at(1), 0) } else { p }
    }
    let (_, _pt) = cetz.coordinate.resolve(ctx, p)
    return _pt
  } else if type(p) == dictionary {
    let (_, _pt) = cetz.coordinate.resolve(ctx, p)
    return _pt
  }
  panic("Cannot resolve point: " + repr(p))
}

/// Resolve a vector (array of numbers or pair of points)
#let _resolve-vector(ctx, vector) = {
  if type(vector) == array and vector.len() == 2 and vector.all(v => type(v) in (int, float, length)) {
    let resolve-num(v) = if type(v) == length { v / 1cm } else { v }
    return (resolve-num(vector.at(0)), resolve-num(vector.at(1)), 0)
  }
  if type(vector) == array and vector.len() == 2 {
    let v1 = _resolve-point(ctx, vector.at(0))
    let v2 = _resolve-point(ctx, vector.at(1))
    return (v2.at(0) - v1.at(0), v2.at(1) - v1.at(1), 0)
  }
  panic("Cannot resolve vector: " + repr(vector))
}

/// Helper to convert point name to ctz: coordinate (or pass through raw coordinates)
#let _pt(name) = {
  if type(name) == str {
    "ctz:" + name
  } else {
    // Raw coordinate tuple - pass through
    name
  }
}
