#import "@preview/cetz:0.5.3" as cetz

// ============================================================================
// MARKER DRAWING
// ============================================================================

#let draw-marker(pos, marker-type, size, fill-color, stroke-style) = {
  import cetz.draw: *

  let (cx, cy) = pos
  let s = size
  let half = s / 2

  if marker-type == "o" {
    circle((cx, cy), radius: half, stroke: stroke-style, fill: none)
  } else if marker-type == "*" {
    circle((cx, cy), radius: half, stroke: stroke-style, fill: fill-color)
  } else if marker-type == "square" {
    rect((cx - half, cy - half), (cx + half, cy + half), stroke: stroke-style, fill: none)
  } else if marker-type == "square*" {
    rect((cx - half, cy - half), (cx + half, cy + half), stroke: stroke-style, fill: fill-color)
  } else if marker-type == "triangle" {
    let h = s * 0.866
    line((cx, cy + h/2), (cx - half, cy - h/2), (cx + half, cy - h/2),
      close: true, stroke: stroke-style, fill: none)
  } else if marker-type == "triangle*" {
    let h = s * 0.866
    line((cx, cy + h/2), (cx - half, cy - h/2), (cx + half, cy - h/2),
      close: true, stroke: stroke-style, fill: fill-color)
  } else if marker-type == "diamond" {
    line((cx, cy + half), (cx - half, cy), (cx, cy - half), (cx + half, cy),
      close: true, stroke: stroke-style, fill: none)
  } else if marker-type == "diamond*" {
    line((cx, cy + half), (cx - half, cy), (cx, cy - half), (cx + half, cy),
      close: true, stroke: stroke-style, fill: fill-color)
  } else if marker-type == "star" or marker-type == "star*" {
    let outer = half
    let inner = half * 0.4
    let points = ()
    for i in range(10) {
      let angle = calc.pi / 2 + i * calc.pi / 5
      let r = if calc.rem(i, 2) == 0 { outer } else { inner }
      points.push((cx + r * calc.cos(angle), cy + r * calc.sin(angle)))
    }
    line(..points, close: true, stroke: stroke-style,
      fill: if marker-type == "star*" { fill-color } else { none })
  } else if marker-type == "+" {
    line((cx - half, cy), (cx + half, cy), stroke: stroke-style)
    line((cx, cy - half), (cx, cy + half), stroke: stroke-style)
  } else if marker-type == "x" {
    line((cx - half, cy - half), (cx + half, cy + half), stroke: stroke-style)
    line((cx - half, cy + half), (cx + half, cy - half), stroke: stroke-style)
  } else if marker-type == "|" {
    line((cx, cy - half), (cx, cy + half), stroke: stroke-style)
  } else if marker-type == "-" {
    line((cx - half, cy), (cx + half, cy), stroke: stroke-style)
  }
}

// Draws the same marker at every position, as one CeTZ element.
//
// A marker drawn on its own is a full CeTZ element: coordinates and style are
// resolved, anchors are set up and a bounding box is computed (for a circle,
// through the plugin, once per quarter arc). A series of forty points paid
// that forty times. Here CeTZ builds the marker once, at the origin, and the
// result is copied to each position by a plain translation. Only the markers
// that reach furthest left, right, up and down take part in the bounding box,
// which is the same box as before.
//
// A round marker gets one more treatment. When the canvas renders a path it
// computes its bounding box again, through the plugin for every curved
// segment, so a circle would still cost four plugin calls per point. The
// circle is therefore turned into a ready-made Typst curve, built once with
// the very coordinates the canvas would have produced, and handed over as
// content: the canvas only has to place it.
#let draw-markers(positions, marker-type, size, fill-color, stroke-style) = {
  let marker = draw-marker((0, 0), marker-type, size, fill-color, stroke-style)
  if marker == none or positions.len() == 0 { return () }
  (ctx => {
    let length = ctx.length
    let template = cetz.process.many(ctx, marker).drawables.map(drawable => {
      let curved = drawable.type == "path" and drawable.segments.any(((_, _, segments)) => {
        segments.any(segment => segment.first() == "c")
      })
      if not curved { return drawable }
      let extent = cetz.path-util.bounds(drawable.segments)
      let (lx, hx) = (calc.min(..extent.map(pt => pt.at(0))), calc.max(..extent.map(pt => pt.at(0))))
      let (ly, hy) = (calc.min(..extent.map(pt => pt.at(1))), calc.max(..extent.map(pt => pt.at(1))))
      let lz = extent.first().at(2)
      // Same conversion as the canvas: y points down, origin at the top-left
      // corner of the path's own box
      let convert((x, y, ..)) = ((x - lx) * length, (hy - y) * length)
      let vertices = ()
      for (origin, closed, segments) in drawable.segments {
        vertices.push(curve.move(convert(origin)))
        for (kind, ..points) in segments {
          if kind == "l" {
            for pt in points { vertices.push(curve.line(convert(pt))) }
          } else {
            vertices.push(curve.cubic(..points.map(convert)))
          }
        }
        if closed { vertices.push(curve.close(mode: "straight")) }
      }
      let stroke = drawable.stroke
      if type(stroke) == dictionary and "thickness" in stroke and type(stroke.thickness) != std.length {
        stroke.thickness *= length
      }
      let ready = cetz.drawable.content(
        ((lx + hx) / 2, (ly + hy) / 2, lz), hx - lx, hy - ly, drawable.segments,
        curve(stroke: stroke, fill: drawable.fill,
          fill-rule: drawable.at("fill-rule", default: "non-zero"), ..vertices),
      )
      ready.tags = drawable.tags
      ready
    })
    let transform = cetz.matrix.mul4x4-vec3.with(ctx.transform)
    let (ox, oy, oz) = transform((0.0, 0.0, 0.0))
    let targets = positions.map(((x, y)) => transform((x, y, 0.0)))

    // The four extreme markers span the box of the whole series
    let (left, right, low, high) = (0, 0, 0, 0)
    for (i, (x, y, ..)) in targets.enumerate() {
      if x < targets.at(left).at(0) { left = i }
      if x > targets.at(right).at(0) { right = i }
      if y < targets.at(low).at(1) { low = i }
      if y > targets.at(high).at(1) { high = i }
    }
    let bounding = (left, right, low, high)
    let no-bounds = cetz.drawable.TAG.no-bounds

    let drawables = ()
    for (i, (x, y, z)) in targets.enumerate() {
      let (dx, dy, dz) = (x - ox, y - oy, z - oz)
      let in-bounds = i in bounding
      for drawable in template {
        if drawable.type == "content" {
          let (px, py, pz) = drawable.pos
          drawable.pos = (px + dx, py + dy, pz + dz)
        } else {
          drawable.segments = drawable.segments.map(((origin, closed, segments)) => (
            (origin.at(0) + dx, origin.at(1) + dy, origin.at(2) + dz),
            closed,
            segments.map(((kind, ..points)) => (
              kind,
              ..points.map(pt => (pt.at(0) + dx, pt.at(1) + dy, pt.at(2) + dz)),
            )),
          ))
        }
        if not in-bounds { drawable.tags.push(no-bounds) }
        drawables.push(drawable)
      }
    }
    (ctx: ctx, drawables: drawables)
  },)
}

// A polyline through points already in canvas coordinates: what CeTZ's `line`
// draws, without what a curve of a hundred samples has no use for. `line`
// resolves every point as a general coordinate (a dozen function calls each),
// then sets up anchors along the path. Here the path is assembled in one loop.
// A style that asks for marks goes to `line` itself.
#let polyline(points, close: false, ..style) = {
  (ctx => {
    let style = cetz.styles.resolve(ctx.style, merge: style.named(), root: "line")
    if cetz.mark.check-mark(style.mark) {
      return cetz.draw.line(..points, close: close, ..style).first()(ctx)
    }
    let origin = none
    let prev = none
    let segments = ()
    for pt in points {
      let pt = (float(pt.at(0)), float(pt.at(1)), float(pt.at(2, default: 0)))
      if origin == none {
        origin = pt
      } else if pt != prev {
        // (a point repeated in place is no segment, as in CeTZ)
        segments.push(("l", pt))
      }
      prev = pt
    }
    if close and prev != origin { segments.push(("l", origin)) }
    let drawable = (
      type: "path",
      segments: ((origin, close, segments),),
      fill: style.fill,
      fill-rule: style.fill-rule,
      stroke: style.stroke,
      tags: (),
    )
    (ctx: ctx, drawables: cetz.drawable.apply-transform(ctx.transform, drawable))
  },)
}

// `line` as the plot bodies use it: a straight run of plain numeric points
// (a tick, a grid line, a rectangle side) goes through `polyline`; anything
// CeTZ has to interpret (a named element, marks, anchors or relative
// coordinates) is left to CeTZ's own `line`.
#let _line(..args) = {
  let named = args.named()
  let points = args.pos()
  let plain = points.len() >= 2 and "name" not in named and "mark" not in named and points.all(pt => {
    type(pt) == array and pt.len() >= 2 and type(pt.at(0)) in (int, float) and type(pt.at(1)) in (int, float)
  })
  if plain { polyline(points, ..named) } else { cetz.draw.line(..args) }
}
