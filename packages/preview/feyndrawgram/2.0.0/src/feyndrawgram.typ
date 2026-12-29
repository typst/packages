// =============================================================================
// feyndrawgram.typ — Render FeynDrawGram diagrams in Typst (CeTZ)
// -----------------------------------------------------------------------------
// The input is the JSON exported by the web app ("Save" or "Typst Export"):
//   { "format": "feyndrawgram", "version": 2.0, "objects": [ ... ] }
// where each object is a node / edge / text / path record (tag "type").
//
// This is the version 2 renderer. It mirrors the web app's drawing pipeline, and
// a change on either side must be made on the other:
//   * webapp/engine/src/geometry.rs  → base curves, line-type modulation,
//     arc-length-uniform sampling, endpoint correction;
//   * webapp/ts/ui/render/           → how samples and objects become shapes.
//
// Version 1 files are drawn by the old renderer, feyndrawgram-v1.typ.
//
// Copyright (C) 2026 Martino Barbieri, Luigi de Gennaro
// Authors: Martino Barbieri, Luigi de Gennaro
// SPDX-License-Identifier: GPL-3.0-or-later
// =============================================================================

#import "@preview/cetz:0.5.3"
#import "feyndrawgram-v1.typ": feyndrawgram as feyndrawgram-v1

// -----------------------------------------------------------------------------
// Constants (mirror geometry.rs)
// -----------------------------------------------------------------------------

#let eps = 0.000000001
// Minimum polyline vertices per edge; modulated edges scale up from here.
#let samples-min = 10
// Vertices per oscillation period for wavy / springy edges.
#let samples-per-wavelength = 10.0
// Buckets in the cubic-Bezier arc-length look-up table.
#let bezier-lut-entries = 32

// Gauss-Legendre 5-point quadrature nodes / weights on [0, 1] (Bezier length).
#let gl5-nodes = (
  0.046910077030668004, 0.23076534494715845, 0.5,
  0.7692346550528416, 0.953089922969332,
)
#let gl5-weights = (
  0.11846344252809454, 0.23931433524968324, 0.28444444444444444,
  0.23931433524968324, 0.11846344252809454,
)

// =============================================================================
// Basic helpers
// =============================================================================

// Euclidean distance between two {x, y} points.
#let _dist(a, b) = calc.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y))

// SVG (y-down) scene point → CeTZ (y-up) length coordinate. Scene units are
// points, so `unit` is normally 1pt; the whole diagram is drawn in true size.
#let _xy(p, unit) = (p.x * unit, -p.y * unit)

// A glyph-local coordinate (already inside a node/marker's flipped frame).
// Glyph silhouettes are y-symmetric, so we draw them with un-flipped numbers.
#let _loc(x, y, unit) = (x * unit, y * unit)

// {r, g, b, a} record → Typst color (a is 0..1; r,g,b are 0..255).
#let _color(c) = rgb(c.r, c.g, c.b, int(calc.round(c.at("a", default: 1.0) * 255)))

// The stroke's paint color, or none when the stroke draws no outline. Used for
// the solid centre dot of an odot glyph (drawn in the stroke color).
#let _stroke-color(stroke) = {
  if stroke.kind == "line" { _color(stroke.color) } else { none }
}

// A Stroke record → a Typst stroke (or none). Dash patterns mirror the SVG
// renderer's `stroke-dasharray` choices; line caps map 1:1 onto Typst's.
#let _stroke(stroke, unit) = {
  if stroke.kind == "none" { none } else {
    let base = (
      paint: _color(stroke.color),
      thickness: stroke.width * unit,
      cap: stroke.at("cap", default: "round"),
    )
    let st = stroke.style
    let sk = st.kind
    if sk == "dashed" {
      base + (dash: (st.length * unit, st.length * unit))
    } else if sk == "dotted" {
      base + (dash: (1 * unit, st.length * unit))
    } else if sk == "dashDot" {
      let l = st.length
      base + (dash: (l * unit, l / 2 * unit, 1 * unit, l / 2 * unit))
    } else {
      base
    }
  }
}

// =============================================================================
// Pattern fills (mirror ui/render/style.ts `patternTile`)
// =============================================================================
// The web app fills with an SVG <pattern>: a lattice anchored at the LOCAL
// ORIGIN of the filled shape (its center for nodes and markers, the scene
// origin for paths) and rotated by the pattern `angle` in world space. Typst's
// `tiling()` differs in two ways: its cells are axis-aligned rectangles, and
// they are anchored at the top-left corner of the filled path. A rotated
// lattice generally has no axis-aligned rectangular period, so repeating a
// small cell cannot reproduce it.
//
// We therefore never repeat: the tile is as large as the filled path's bounding
// box, and the part of the lattice that falls inside it is drawn once. This is
// exact at every angle and puts the lattice at the same place as the web app.
//
// Each motif is a set of ROW FAMILIES: equidistant parallel lines, solid for
// hatching, and dashes of almost zero length for dots (round caps) and squares
// (square caps). The cost thus grows with the number of rows, not of motifs.

// The row families of a Pattern, in scene units. Each family is a record:
//   across       false: rows run along the lattice x axis; true: along y
//   first, step  position of row 0's axis and row-to-row distance
//   width, cap   line thickness and cap
//   dash         none for a solid row, else (center, period) of the motifs
//                along the row
#let _pattern-rows(p) = {
  // Same clamping as the SVG renderer.
  let size = calc.max(0.5, p.size)
  let spacing = calc.max(0, p.spacing)
  let period = size + spacing
  if p.kind == "lines" or p.kind == "crosshatch" {
    let band = (
      across: false, first: size / 2, step: period,
      width: size, cap: "square", dash: none,
    )
    if p.kind == "lines" { (band,) } else { (band, band + (across: true)) }
  } else if p.kind == "dots" {
    ((
      across: false, first: period / 2, step: period,
      width: size, cap: "round", dash: (center: period / 2, period: period),
    ),)
  } else {
    // checkerboard: squares centered in the diagonal cells of a 2-cell tile.
    let cell = calc.max(size, spacing)
    let row(i) = (
      across: false, first: (i + 0.5) * cell, step: 2 * cell,
      width: size, cap: "square", dash: (center: (i + 0.5) * cell, period: 2 * cell),
    )
    (row(0), row(1))
  }
}

// The stroke of a row family. Typst leaves out of the PDF the stroke settings
// that equal the PDF defaults (1pt thick, butt cap, no dash). Inside a tiling,
// Poppler (the library behind most Linux viewers) does not go back to those
// defaults: the rows come out with a wrong thickness, or with the cap and dash
// of the shape's outline. So no setting here may equal its default.
#let _pattern-stroke(paint, thickness, cap, dash) = {
  assert(cap != "butt" and dash != none)
  let is-default = calc.abs(thickness / 1pt - 1) < 1e-4
  (
    paint: paint,
    thickness: if is-default { 1.0001pt } else { thickness },
    cap: cap,
    dash: dash,
  )
}

// One row family as a single stroked curve covering a width × height box.
// `origin` is the lattice origin in the box (y down). All in scene units.
#let _draw-pattern-rows(rows, origin, angle, width, height, paint, unit) = {
  let cs = calc.cos(angle * 1deg)
  let sn = calc.sin(angle * 1deg)
  // Unit vectors along a row (u) and from row to row (v).
  let (u, v) = ((cs, sn), (-sn, cs))
  if rows.across { (u, v) = (v, u) }
  // Range spanned by the box along an axis, measured from the lattice origin.
  let extent(axis) = {
    let ends = ((0, 0), (width, 0), (0, height), (width, height)).map(c => (
      (c.at(0) - origin.at(0)) * axis.at(0) + (c.at(1) - origin.at(1)) * axis.at(1)
    ))
    (calc.min(..ends), calc.max(..ends))
  }
  let (u-min, u-max) = extent(u)
  let (v-min, v-max) = extent(v)
  let dash = if rows.dash == none {
    // A solid row is one dash as long as the row.
    ((u-max - u-min) * unit, (u-max - u-min) * unit)
  } else {
    let (center, period) = rows.dash
    // Not exactly zero: some viewers misplace, misalign or drop empty dashes.
    let on = rows.width / 1000
    let start = center - on / 2
    // Start on a lattice point at least one full period before the box.
    u-min = start + (calc.floor((u-min - start) / period) - 1) * period
    u-max = u-max + period
    (on * unit, (period - on) * unit)
  }
  let at(a, b) = (
    (origin.at(0) + a * u.at(0) + b * v.at(0)) * unit,
    (origin.at(1) + a * u.at(1) + b * v.at(1)) * unit,
  )
  let i-min = calc.floor((v-min - rows.first) / rows.step)
  let i-max = calc.ceil((v-max - rows.first) / rows.step)
  let segments = ()
  for i in range(i-min, i-max + 1) {
    let offset = rows.first + i * rows.step
    segments.push(curve.move(at(u-min, offset)))
    segments.push(curve.line(at(u-max, offset)))
  }
  place(curve(
    stroke: _pattern-stroke(paint, rows.width * unit, rows.cap, dash),
    ..segments,
  ))
}

// A Pattern as a `tiling()` whose single tile covers a width × height box.
#let _pattern-tiling(p, origin, width, height, unit) = {
  let (w, h) = (width * unit, height * unit)
  // Rows overshoot the tile. Clip them explicitly: not every PDF viewer clips
  // to the pattern cell, and the overshoot would show up in the shape.
  tiling(size: (w, h), box(width: w, height: h, clip: true, fill: _color(p.background), {
    for rows in _pattern-rows(p) {
      _draw-pattern-rows(
        rows, origin, p.at("angle", default: 0), width, height, _color(p.color), unit,
      )
    }
  }))
}

// Draws one closed shape with a Filling. `draw` maps a Typst fill to the CeTZ
// element. A pattern needs the position of the finished path, which is known
// only once CeTZ has resolved it, so that case is a custom CeTZ element: it
// processes the shape, builds the tiling for its bounding box, and sets it as
// the fill.
#let _draw-filled(draw, filling, unit) = {
  if filling.kind == "color" {
    draw(_color(filling.color))
  } else if filling.kind == "pattern" {
    (ctx => {
      let shape = cetz.process.many(ctx, draw(none))
      if shape.bounds == none { return (ctx: ctx, drawables: ()) }
      let (low, high) = shape.bounds
      // CeTZ canvas units → scene units.
      let ratio = ctx.length / unit
      let (ox, oy, ..) = cetz.matrix.mul4x4-vec3(ctx.transform, (0, 0, 0))
      let fill = _pattern-tiling(
        filling.pattern,
        ((ox - low.at(0)) * ratio, (high.at(1) - oy) * ratio),
        // The margin keeps the tile's far edges, where it would repeat, outside
        // the shape.
        (high.at(0) - low.at(0)) * ratio + 1,
        (high.at(1) - low.at(1)) * ratio + 1,
        unit,
      )
      (ctx: ctx, drawables: shape.drawables.map(d => d + (fill: fill)))
    },)
  } else {
    draw(none)
  }
}

// Intersection of the line through p0 (dir t0) and the line through p1 (dir t1),
// but ONLY when it lies forward of p0 and backward of p1 (so it can serve as a
// quadratic control point between them). none otherwise. Port of
// ui/render/curve.ts `tangentIntersection`.
#let _intersect-tangents(p0, t0, p1, t1) = {
  let det = t1.x * t0.y - t0.x * t1.y
  if calc.abs(det) < 0.000000001 { none } else {
    let dx = p1.x - p0.x
    let dy = p1.y - p0.y
    let a = (t1.x * dy - dx * t1.y) / det
    let b = (t0.x * dy - t0.y * dx) / det
    if a <= 0 or b >= 0 { none } else {
      (x: p0.x + a * t0.x, y: p0.y + a * t0.y)
    }
  }
}

// =============================================================================
// Cubic Bezier helpers (mirror geometry.rs)
// =============================================================================

#let _bezier-point(p0, p1, p2, p3, t) = {
  let u = 1 - t
  let b0 = u * u * u
  let b1 = 3 * u * u * t
  let b2 = 3 * u * t * t
  let b3 = t * t * t
  (
    x: b0 * p0.x + b1 * p1.x + b2 * p2.x + b3 * p3.x,
    y: b0 * p0.y + b1 * p1.y + b2 * p2.y + b3 * p3.y,
  )
}

#let _bezier-derivative(p0, p1, p2, p3, t) = {
  let u = 1 - t
  let q0x = 3 * (p1.x - p0.x)
  let q0y = 3 * (p1.y - p0.y)
  let q1x = 3 * (p2.x - p1.x)
  let q1y = 3 * (p2.y - p1.y)
  let q2x = 3 * (p3.x - p2.x)
  let q2y = 3 * (p3.y - p2.y)
  (
    x: u * u * q0x + 2 * u * t * q1x + t * t * q2x,
    y: u * u * q0y + 2 * u * t * q1y + t * t * q2y,
  )
}

// Arc length of a cubic Bezier from t=a to t=b via Gauss-Legendre 5-point.
#let _bezier-arclength(p0, p1, p2, p3, a, b) = {
  let h = b - a
  if h <= 0 { 0.0 } else {
    let sum = 0.0
    for i in range(5) {
      let t = a + h * gl5-nodes.at(i)
      let dv = _bezier-derivative(p0, p1, p2, p3, t)
      sum = sum + gl5-weights.at(i) * calc.sqrt(dv.x * dv.x + dv.y * dv.y)
    }
    sum * h
  }
}

// Cumulative arc-length LUT → (length, lut[bezier-lut-entries]).
#let _bezier-build-lut(p0, p1, p2, p3) = {
  let n = bezier-lut-entries
  let lut = (0.0,)
  for i in range(1, n) {
    let t-prev = (i - 1) / (n - 1)
    let t-curr = i / (n - 1)
    lut.push(lut.at(i - 1) + _bezier-arclength(p0, p1, p2, p3, t-prev, t-curr))
  }
  (length: lut.at(n - 1), lut: lut)
}

// Inverts the LUT: the t at which arc-length equals s (linear within a bucket).
#let _bezier-t-at-length(s, length, lut) = {
  if length <= 0 { 0.0 } else {
    let n = bezier-lut-entries
    let s2 = calc.max(0.0, calc.min(length, s))
    let lo = 0
    let hi = n - 1
    while hi - lo > 1 {
      let mid = calc.floor((lo + hi) / 2)
      if lut.at(mid) < s2 { lo = mid } else { hi = mid }
    }
    let s-lo = lut.at(lo)
    let s-hi = lut.at(hi)
    let t-lo = lo / (n - 1)
    let t-hi = hi / (n - 1)
    let denom = s-hi - s-lo
    if denom <= 0 { t-lo } else {
      t-lo + (t-hi - t-lo) * (s2 - s-lo) / denom
    }
  }
}

// =============================================================================
// Base curves (mirror geometry.rs BaseCurve)
// =============================================================================

// Builds the base curve for an edge as a record tagged by `kind`:
//   degenerate { start, length:0 }
//   segment    { start, end, length }
//   arc        { center, radius, angle_start, angle_span, length }
//   bezier     { p0, p1, p2, p3, length, lut }
// `angle` (degrees) is the loop rotation, only used by the full-circle case.
#let _base-curve-new(start, end, curvature, angle) = {
  let chord = _dist(start, end)
  if chord <= eps {
    // Coincident endpoints: a full circle (loop) when there is a sagitta.
    if curvature.kind == "arc" and calc.abs(curvature.sagitta) > eps {
      let r = calc.abs(curvature.sagitta)
      let a = angle * calc.pi / 180
      let center = (x: start.x + r * calc.sin(a), y: start.y - r * calc.cos(a))
      let angle-start = calc.atan2(start.x - center.x, start.y - center.y).rad()
      let angle-span = 2 * calc.pi
      (
        kind: "arc", center: center, radius: r,
        angle_start: angle-start, angle_span: angle-span,
        length: r * angle-span,
      )
    } else {
      (kind: "degenerate", start: start, length: 0.0)
    }
  } else if curvature.kind == "arc" and curvature.sagitta == 0 {
    (kind: "segment", start: start, end: end, length: chord)
  } else if curvature.kind == "arc" {
    // Circular arc. Same math as ui/render/curve.ts `curveCommand`:
    //   r = (s² + (L/2)²) / (2|s|); center on the side opposite the bulge.
    let sagitta = curvature.sagitta
    let half = chord / 2
    let r = (sagitta * sagitta + half * half) / (2 * calc.abs(sagitta))
    let mx = (start.x + end.x) / 2
    let my = (start.y + end.y) / 2
    let dx = end.x - start.x
    let dy = end.y - start.y
    let px = -dy / chord
    let py = dx / chord
    let sgn = if sagitta > 0 { 1.0 } else { -1.0 }
    let d = r - calc.abs(sagitta)
    let cx = mx - sgn * px * d
    let cy = my - sgn * py * d
    // Angular span in CLOSED FORM, exactly as geometry.rs:
    //   span = -sign(s) * 4 * atan(|s| / (L/2)).
    // One continuous formula for minor arcs, the semicircle and major arcs;
    // the old atan2-difference was ill-conditioned at the semicircle (the
    // center's rounding error flipped the start angle across ±π and markers
    // rode the opposite half). Fixed 2026-12-15.
    let span = -sgn * 4 * calc.atan(calc.abs(sagitta) / half).rad()
    let a0 = calc.atan2(start.x - cx, start.y - cy).rad()
    (
      kind: "arc", center: (x: cx, y: cy), radius: r,
      angle_start: a0, angle_span: span, length: r * calc.abs(span),
    )
  } else {
    // Cubic Bezier: control points = endpoints pushed along their tangents.
    let a-start = curvature.startTangent.angle * calc.pi / 180
    let a-end = curvature.endTangent.angle * calc.pi / 180
    let p0 = start
    let p1 = (
      x: start.x + curvature.startTangent.length * calc.cos(a-start),
      y: start.y + curvature.startTangent.length * calc.sin(a-start),
    )
    let p2 = (
      x: end.x + curvature.endTangent.length * calc.cos(a-end),
      y: end.y + curvature.endTangent.length * calc.sin(a-end),
    )
    let p3 = end
    let built = _bezier-build-lut(p0, p1, p2, p3)
    (kind: "bezier", p0: p0, p1: p1, p2: p2, p3: p3, length: built.length, lut: built.lut)
  }
}

// Samples a base curve at arc-length `s`, returning point + orthonormal frame
// { point, tangent, normal } (normal = tangent rotated +90°). Mirrors
// geometry.rs BaseCurve::sample_at_length.
#let _base-sample-at-length(base, s) = {
  let kind = base.kind
  if kind == "degenerate" {
    (point: base.start, tangent: (x: 1.0, y: 0.0), normal: (x: 0.0, y: 1.0))
  } else if kind == "segment" {
    let len = base.length
    let s2 = calc.max(0.0, calc.min(len, s))
    let t = if len > 0 { s2 / len } else { 0 }
    let tx = (base.end.x - base.start.x) / len
    let ty = (base.end.y - base.start.y) / len
    (
      point: (x: base.start.x + (base.end.x - base.start.x) * t,
              y: base.start.y + (base.end.y - base.start.y) * t),
      tangent: (x: tx, y: ty), normal: (x: -ty, y: tx),
    )
  } else if kind == "arc" {
    let len = base.length
    let s2 = calc.max(0.0, calc.min(len, s))
    let t = if len > 0 { s2 / len } else { 0 }
    let a = base.angle_start + base.angle_span * t
    let cx = base.center.x + base.radius * calc.cos(a)
    let cy = base.center.y + base.radius * calc.sin(a)
    // Tangent direction follows the sign of the angular span.
    let sgn = if base.angle_span >= 0 { 1.0 } else { -1.0 }
    let tx = -calc.sin(a) * sgn
    let ty = calc.cos(a) * sgn
    (point: (x: cx, y: cy), tangent: (x: tx, y: ty), normal: (x: -ty, y: tx))
  } else {
    // bezier
    let len = base.length
    let s2 = calc.max(0.0, calc.min(len, s))
    let t = _bezier-t-at-length(s2, len, base.lut)
    let pt = _bezier-point(base.p0, base.p1, base.p2, base.p3, t)
    let dv = _bezier-derivative(base.p0, base.p1, base.p2, base.p3, t)
    let dlen = calc.sqrt(dv.x * dv.x + dv.y * dv.y)
    let tx = if dlen > eps { dv.x / dlen } else { 1.0 }
    let ty = if dlen > eps { dv.y / dlen } else { 0.0 }
    (point: pt, tangent: (x: tx, y: ty), normal: (x: -ty, y: tx))
  }
}

// =============================================================================
// Line-type modulation (mirror geometry.rs)
// =============================================================================

// Snaps the user wavelength so the endpoint phases close. none → caller falls
// back to the bare base curve. Port of geometry.rs snap_wavelength.
#let _snap-wavelength(lambda-user, total-len, phi-start-deg, phi-end-deg) = {
  if lambda-user <= 0 { none } else {
    let phase-turn = (phi-end-deg - phi-start-deg) / 360
    let k = calc.round(total-len / lambda-user - phase-turn)
    let denom = k + phase-turn
    if denom <= 0 { none } else {
      let lambda = total-len / denom
      if lambda <= 0 { none } else { lambda }
    }
  }
}

// Decides whether/how a line type modulates the base curve. Returns none (no
// modulation) or a record { kind, ..., phase_start_rad, wavelength }.
#let _build-modulation(line-type, total-len) = {
  let k = line-type.kind
  if k == "wavy" {
    let snapped = _snap-wavelength(
      line-type.wavelength, total-len, line-type.phaseStart, line-type.phaseEnd,
    )
    if snapped == none { none } else {
      (
        kind: "wavy", amplitude: line-type.amplitude,
        phase_start_rad: line-type.phaseStart * calc.pi / 180, wavelength: snapped,
      )
    }
  } else if k == "springy" {
    let snapped = _snap-wavelength(
      line-type.wavelength, total-len, line-type.phaseStart, line-type.phaseEnd,
    )
    if snapped == none { none } else {
      (
        kind: "springy", amplitude_x: line-type.amplitudeX,
        amplitude_y: line-type.amplitudeY,
        phase_start_rad: line-type.phaseStart * calc.pi / 180, wavelength: snapped,
      )
    }
  } else {
    none
  }
}

// Sample count: ~10 vertices per wavelength, at least samples-min.
#let _sample-count(modulation, total-len) = {
  if modulation == none {
    calc.max(samples-min, 2)
  } else {
    let lambda = modulation.wavelength
    if lambda > 0 {
      let computed = calc.ceil(samples-per-wavelength * total-len / lambda)
      calc.max(calc.max(computed, samples-min), 2)
    } else {
      calc.max(samples-min, 2)
    }
  }
}

// Decorative displacement vector at arc-length s for a base-curve frame.
#let _displacement(m, sample, s) = {
  let arg = m.phase_start_rad + 2 * calc.pi * s / m.wavelength
  if m.kind == "wavy" {
    let d = m.amplitude * calc.sin(arg)
    (x: d * sample.normal.x, y: d * sample.normal.y)
  } else {
    // springy: independent tangent (cos) + normal (sin) components.
    let cs = calc.cos(arg)
    let sn = calc.sin(arg)
    (
      x: m.amplitude_x * cs * sample.tangent.x + m.amplitude_y * sn * sample.normal.x,
      y: m.amplitude_x * cs * sample.tangent.y + m.amplitude_y * sn * sample.normal.y,
    )
  }
}

// =============================================================================
// Edge sampler (mirror geometry.rs EdgeSampler)
// =============================================================================

// Sets up sampling for an edge's decorated geometry, or none when the base
// curve is degenerate (zero length). disp0 / disp1 are the decorative
// displacements at the two endpoints, used for the linear endpoint correction.
#let _edge-sampler-new(start, end, curvature, angle, line-type) = {
  let base = _base-curve-new(start, end, curvature, angle)
  let total-len = base.length
  if total-len <= eps { none } else {
    let modulation = _build-modulation(line-type, total-len)
    let n = _sample-count(modulation, total-len)
    let disp0 = if modulation == none { (x: 0.0, y: 0.0) } else {
      _displacement(modulation, _base-sample-at-length(base, 0.0), 0.0)
    }
    let disp1 = if modulation == none { (x: 0.0, y: 0.0) } else {
      _displacement(modulation, _base-sample-at-length(base, total-len), total-len)
    }
    (base: base, total_len: total-len, modulation: modulation, n: n, disp0: disp0, disp1: disp1)
  }
}

#let _sampler-s-at(sampler, i) = sampler.total_len * i / (sampler.n - 1)

// Linear endpoint-correction term at arc-length s.
#let _sampler-correction(sampler, s) = {
  let u = s / sampler.total_len
  (
    x: sampler.disp0.x * (1 - u) + sampler.disp1.x * u,
    y: sampler.disp0.y * (1 - u) + sampler.disp1.y * u,
  )
}

// Decorated curve point at s, endpoint-corrected, shifted by `offset` along the
// base normal (for double-line strands).
#let _sampler-decorated(sampler, s, offset) = {
  let s2 = calc.max(0.0, calc.min(sampler.total_len, s))
  let sample = _base-sample-at-length(sampler.base, s2)
  let disp = if sampler.modulation == none { (x: 0.0, y: 0.0) } else {
    _displacement(sampler.modulation, sample, s2)
  }
  let corr = _sampler-correction(sampler, s2)
  (
    x: sample.point.x + disp.x - corr.x + offset * sample.normal.x,
    y: sample.point.y + disp.y - corr.y + offset * sample.normal.y,
  )
}

// Corrected baseline point (no decoration) at s, shifted by `offset`.
#let _sampler-baseline(sampler, s, offset) = {
  let s2 = calc.max(0.0, calc.min(sampler.total_len, s))
  let sample = _base-sample-at-length(sampler.base, s2)
  let corr = _sampler-correction(sampler, s2)
  (
    x: sample.point.x - corr.x + offset * sample.normal.x,
    y: sample.point.y - corr.y + offset * sample.normal.y,
  )
}

// Decorated-curve samples: list of { point, tangent } (unit tangent by central
// difference). Falls back to a 2-point straight line when degenerate.
#let _sample-edge-path(start, end, curvature, angle, line-type, offset) = {
  let sampler = _edge-sampler-new(start, end, curvature, angle, line-type)
  if sampler == none {
    (
      (point: start, tangent: (x: 1.0, y: 0.0)),
      (point: end, tangent: (x: 1.0, y: 0.0)),
    )
  } else {
    let h = calc.max(sampler.total_len * 0.0001, eps)
    let out = ()
    for i in range(sampler.n) {
      let s = _sampler-s-at(sampler, i)
      let point = _sampler-decorated(sampler, s, offset)
      let sa = calc.max(s - h, 0.0)
      let sb = calc.min(s + h, sampler.total_len)
      let pa = _sampler-decorated(sampler, sa, offset)
      let pb = _sampler-decorated(sampler, sb, offset)
      let tx = pb.x - pa.x
      let ty = pb.y - pa.y
      let tlen = calc.sqrt(tx * tx + ty * ty)
      let tangent = if tlen > eps { (x: tx / tlen, y: ty / tlen) } else { (x: 1.0, y: 0.0) }
      out.push((point: point, tangent: tangent))
    }
    out
  }
}

// Corrected baseline as a polyline of points. Used for on-curve marker placement.
#let _sample-edge-baseline(start, end, curvature, angle, line-type, offset) = {
  let sampler = _edge-sampler-new(start, end, curvature, angle, line-type)
  if sampler == none {
    (start, end)
  } else {
    let out = ()
    for i in range(sampler.n) {
      out.push(_sampler-baseline(sampler, _sampler-s-at(sampler, i), offset))
    }
    out
  }
}

// =============================================================================
// Marker placement along the baseline (mirror ui/render/marker.ts)
// =============================================================================

// Point at fraction t of a polyline's arc length, plus the tangent angle (deg)
// there. `sample-tangents` (or none) supplies analytic per-vertex tangents;
// otherwise tangents come from a finite difference of adjacent segments. Values
// of t outside [0,1] extrapolate along the first/last segment. Port of
// ui/render/marker.ts `sampleAt`.
#let _point-tangent-along(poly, t, sample-tangents) = {
  let n = poly.len()
  if n == 0 {
    (x: 0.0, y: 0.0, angleDeg: 0.0)
  } else if n == 1 {
    (x: poly.at(0).x, y: poly.at(0).y, angleDeg: 0.0)
  } else {
    let seg-len = ()
    let seg-dir = ()
    let total = 0.0
    for i in range(n - 1) {
      let dx = poly.at(i + 1).x - poly.at(i).x
      let dy = poly.at(i + 1).y - poly.at(i).y
      let L = calc.sqrt(dx * dx + dy * dy)
      seg-len.push(L)
      seg-dir.push(if L > 0 { (x: dx / L, y: dy / L) } else { none })
      total = total + L
    }
    if total == 0 {
      (x: poly.at(0).x, y: poly.at(0).y, angleDeg: 0.0)
    } else {
      // Unit tangent at a vertex: analytic when supplied, else the (normalized)
      // average of the adjacent segment directions.
      let vertex-tan = (v) => {
        let analytic = if sample-tangents != none and v < sample-tangents.len() {
          sample-tangents.at(v)
        } else { none }
        if analytic != none { analytic } else {
          let before = if v > 0 { seg-dir.at(v - 1) } else { none }
          let after = if v < seg-len.len() { seg-dir.at(v) } else { none }
          let sx = (if before != none { before.x } else { 0 }) + (if after != none { after.x } else { 0 })
          let sy = (if before != none { before.y } else { 0 }) + (if after != none { after.y } else { 0 })
          let m = calc.sqrt(sx * sx + sy * sy)
          if m > 0 { (x: sx / m, y: sy / m) }
          else if after != none { after }
          else if before != none { before }
          else { (x: 1.0, y: 0.0) }
        }
      }
      // Tangent angle (deg) inside segment `seg` at local fraction f.
      let tangent-deg = (seg, f) => {
        let a = vertex-tan(seg)
        let b = vertex-tan(seg + 1)
        let g = calc.max(0.0, calc.min(1.0, f))
        let tx0 = a.x + (b.x - a.x) * g
        let ty0 = a.y + (b.y - a.y) * g
        let m = calc.sqrt(tx0 * tx0 + ty0 * ty0)
        let tx = if m > 0 { tx0 / m } else { tx0 }
        let ty = if m > 0 { ty0 / m } else { ty0 }
        calc.atan2(tx, ty).deg()
      }
      let target = t * total
      if target <= 0 {
        let a = poly.at(0)
        let d = if seg-dir.at(0) != none { seg-dir.at(0) } else { (x: 1.0, y: 0.0) }
        (x: a.x + d.x * target, y: a.y + d.y * target, angleDeg: tangent-deg(0, 0))
      } else if target >= total {
        let b = poly.at(n - 1)
        let last = seg-len.len() - 1
        let d = if seg-dir.at(last) != none { seg-dir.at(last) } else { (x: 1.0, y: 0.0) }
        let over = target - total
        (x: b.x + d.x * over, y: b.y + d.y * over, angleDeg: tangent-deg(last, 1))
      } else {
        // Walk segments until we pass `target`.
        let acc = 0.0
        let result = none
        for i in range(seg-len.len()) {
          let L = seg-len.at(i)
          if result == none and acc + L >= target {
            let a = poly.at(i)
            let b = poly.at(i + 1)
            let f = if L == 0 { 0 } else { (target - acc) / L }
            result = (x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f, angleDeg: tangent-deg(i, f))
          }
          acc = acc + L
        }
        if result == none {
          let last = seg-len.len() - 1
          (x: poly.at(n - 1).x, y: poly.at(n - 1).y, angleDeg: tangent-deg(last, 1))
        } else {
          result
        }
      }
    }
  }
}

// A marker's shift in scene coordinates. With orient-to-tangent on, (shiftX,
// shiftY) rotates by the baseline tangent (x along tangent, y along normal);
// otherwise it is used as-is. Port of ui/render/marker.ts `placeMarker`.
#let _shift-vector(marker, tangent-deg) = {
  let dx = marker.at("shiftX", default: 0)
  let dy = marker.at("shiftY", default: 0)
  if marker.at("orientToTangent", default: true) == false {
    (x: dx, y: dy)
  } else {
    let a = tangent-deg * calc.pi / 180
    let cs = calc.cos(a)
    let sn = calc.sin(a)
    (x: dx * cs - dy * sn, y: dx * sn + dy * cs)
  }
}

// =============================================================================
// Drawing primitives
// =============================================================================

// Decorated samples → a chain of CeTZ segments: tangent-aware quadratic
// Beziers, with a straight fallback when the tangents don't meet. The caller
// joins them with merge-path.
#let _smooth-segments(samples, unit) = {
  for (a, b) in samples.windows(2) {
    let c = _intersect-tangents(a.point, a.tangent, b.point, b.tangent)
    if c == none {
      cetz.draw.line(_xy(a.point, unit), _xy(b.point, unit))
    } else {
      cetz.draw.bezier(_xy(a.point, unit), _xy(b.point, unit), _xy(c, unit))
    }
  }
}

// The exact curve of a centered, un-modulated (straight line-type) strand:
// straight segment, circular arc (a loop is a full turn from its base point, so
// dashes start there as in the web app) or cubic Bezier — the web app's A / C / L
// fast path. Used stroked by edges and, un-stroked, inside path outlines.
#let _draw-curvature(start, end, curvature, angle, unit, stroke: none) = {
  let base = _base-curve-new(start, end, curvature, angle)
  if base.kind == "segment" {
    cetz.draw.line(_xy(start, unit), _xy(end, unit), stroke: stroke)
  } else if base.kind == "arc" {
    // Negate angles for the SVG→CeTZ y-flip (same convention as the v1 pkg).
    cetz.draw.arc(
      _xy(start, unit),
      start: (-base.angle_start) * 1rad,
      stop: (-(base.angle_start + base.angle_span)) * 1rad,
      radius: base.radius * unit,
      stroke: stroke,
    )
  } else if base.kind == "bezier" {
    cetz.draw.bezier(
      _xy(start, unit), _xy(end, unit), _xy(base.p1, unit), _xy(base.p2, unit),
      stroke: stroke,
    )
  }
}

// The VISIBLE part of a glyph (shape + stroke + fill), centered at the local
// origin. Shared by nodes and markers. Mirrors ui/render/glyph.ts `glyphVisual`. Shapes are y-symmetric, so local y is not flipped.
#let _draw-glyph(shape, stroke-spec, filling, unit) = {
  let stroke = _stroke(stroke-spec, unit)
  let k = shape.kind
  // Half extents (an ellipse stores them directly).
  let (hx, hy) = if k == "ellipse" { (shape.rx, shape.ry) } else {
    (shape.width / 2, shape.height / 2)
  }
  let segment(x1, y1, x2, y2) = cetz.draw.line(
    _loc(x1, y1, unit), _loc(x2, y2, unit), stroke: stroke,
  )

  // Outline + fill. Outlines start and run as SVG prescribes for <ellipse> and
  // <rect> (clockwise from the rightmost point / the top-left corner), so dashes
  // fall where they do in the web app.
  if k in ("ellipse", "otimes", "ocross", "odot") {
    _draw-filled(
      fill => cetz.draw.arc(
        _loc(hx, 0, unit), start: 0deg, stop: -360deg,
        radius: (hx * unit, hy * unit), mode: "CLOSE", stroke: stroke, fill: fill,
      ),
      filling, unit,
    )
  } else if k in ("box", "boxcross") {
    _draw-filled(
      fill => cetz.draw.line(
        _loc(-hx, hy, unit), _loc(hx, hy, unit), _loc(hx, -hy, unit), _loc(-hx, -hy, unit),
        close: true, stroke: stroke, fill: fill,
      ),
      filling, unit,
    )
  } else if k == "arrow" {
    // Triangle pointing along +x with a concave back (same outline as the SVG).
    _draw-filled(
      fill => cetz.draw.merge-path(
        {
          cetz.draw.line(_loc(-hx, -hy, unit), _loc(hx, 0, unit), _loc(-hx, hy, unit))
          cetz.draw.bezier(
            _loc(-hx, hy, unit), _loc(-hx, -hy, unit),
            _loc(-hx * 3 / 4, hy / 2, unit), _loc(-hx * 3 / 4, -hy / 2, unit),
          )
        },
        close: true, stroke: stroke, fill: fill,
      ),
      filling, unit,
    )
  }

  // Inner strokes, likewise left to right / top to bottom.
  if k in ("cross", "ocross") {
    segment(-hx, 0, hx, 0)
    segment(0, hy, 0, -hy)
  } else if k in ("otimes", "boxcross") {
    // The otimes diagonals stop at ~0.7 of the half extents, on the ellipse.
    let f = if k == "otimes" { 0.7 } else { 1 }
    segment(-hx * f, hy * f, hx * f, -hy * f)
    segment(-hx * f, -hy * f, hx * f, hy * f)
  } else if k == "odot" {
    // Center dot in the stroke color, independent of the fill (default 1 pt).
    let dot = _stroke-color(stroke-spec)
    if dot != none {
      cetz.draw.circle((0, 0), radius: shape.at("dotRadius", default: 1) * unit, stroke: none, fill: dot)
    }
  }
}

// =============================================================================
// Per-object renderers (mirror ui/render/objects.ts)
// =============================================================================

// A node: translate to its center, rotate by `direction`, draw the glyph. The
// rotation is negated for the SVG→CeTZ y-flip.
#let _render-node(obj, unit) = {
  cetz.draw.group({
    cetz.draw.translate(_xy(obj.center, unit))
    cetz.draw.rotate(-obj.at("direction", default: 0) * 1deg)
    _draw-glyph(obj.shape, obj.stroke, obj.filling, unit)
  })
}

// One inline marker pinned along the edge's corrected baseline.
#let _render-marker(edge, marker, unit) = {
  let start = edge.start
  let end = edge.end
  let curv = edge.curvature
  let angle = edge.at("angle", default: 0)
  let lt = edge.lineType
  let baseline = _sample-edge-baseline(start, end, curv, angle, lt, 0)
  // For an un-modulated line type the baseline carries analytic tangents; for
  // wavy/springy we leave them to the polyline finite difference.
  let tangents = if lt.kind == "straight" {
    _sample-edge-path(start, end, curv, angle, lt, 0).map(s => s.tangent)
  } else { none }
  let pta = _point-tangent-along(baseline, marker.at("position", default: 50) / 100, tangents)
  let orient = marker.at("orientToTangent", default: true)
  let ang = marker.at("angleOffset", default: 0) + (if orient { pta.angleDeg } else { 0 })
  let sh = _shift-vector(marker, pta.angleDeg)
  let pos = (x: pta.x + sh.x, y: pta.y + sh.y)
  cetz.draw.group({
    cetz.draw.translate(_xy(pos, unit))
    cetz.draw.rotate(-ang * 1deg)
    _draw-glyph(marker.shape, marker.stroke, marker.filling, unit)
  })
}

// An edge: one (single) or two (double) parallel strands plus its inline markers.
#let _render-edge(obj, unit) = {
  let start = obj.start
  let end = obj.end
  let curv = obj.curvature
  let angle = obj.at("angle", default: 0)
  let lt = obj.lineType
  let mult = obj.multiplicity
  let stroke = _stroke(obj.stroke, unit)
  let strands = if mult.kind == "double" {
    let half = mult.spacing / 2
    (-half, half)
  } else {
    (0,)
  }
  for off in strands {
    if lt.kind == "straight" and off == 0 {
      // Centered un-modulated strand → exact analytic curve.
      _draw-curvature(start, end, curv, angle, unit, stroke: stroke)
    } else {
      // Offset and/or wavy/springy strands → sampled + smoothed.
      cetz.draw.merge-path(
        _smooth-segments(_sample-edge-path(start, end, curv, angle, lt, off), unit),
        stroke: stroke,
      )
    }
  }
  for m in obj.at("markers", default: ()) {
    _render-marker(obj, m, unit)
  }
}

// Natural size (pt) of a MathJax label's SVG from its viewBox and the label's
// font size. MathJax authors the viewBox in 1000-unit ems, so its width/height
// in ems × fontSize give the size in points. We deliberately IGNORE the SVG's
// own width/height attributes: MathJax writes them unitless, and Typst reads a
// unitless SVG length as px (~0.75 pt) — ~25% too small. none if unreadable.
#let _svg-natural-size(svg, font-size) = {
  let m = svg.match(regex("viewBox=\"([-0-9.eE ]+)\""))
  if m == none { return none }
  let p = m.captures.at(0).split(" ").filter(s => s != "")
  if p.len() < 4 { return none }
  let s = font-size / 1000
  (w: float(p.at(2)) * s, h: float(p.at(3)) * s)
}

// A text label placed at the alignment anchor. Two modes (Text.mode, default
// sourceCode):
//   * sourceCode — content evaluated as Typst markup; styling lives in the
//     source, the document's text size/font is inherited, and the label does
//     NOT rescale with `unit` / `scale` (v1 rule: only its anchor point moves);
//   * mathJax — the web app's Typst export (a `.tfdg` file) attaches the
//     label's MathJax-rendered SVG as the Text `renderedSvg` field (fontSize
//     and color baked into it; absent from the plain project `.json`, present
//     when opened from a `.tfdg`). We import that SVG at its true size
//     (viewBox × fontSize) so it rescales
//     with the figure like every stroke and glyph — no re-typesetting of the
//     source, so arbitrary LaTeX is reproduced exactly as MathJax drew it.
//     (Fallback for a file saved before the SVG was embedded: evaluate the
//     source as markup, as sourceCode does, at the label's own size/color.)
#let _render-text(obj, unit) = {
  let ax = obj.at("alignX", default: "center")
  let ay = obj.at("alignY", default: "center")
  let v = if ay == "top" { "north" } else if ay == "bottom" { "south" } else { "" }
  let h = if ax == "left" { "west" } else if ax == "right" { "east" } else { "" }
  let anchor = if v == "" and h == "" { "center" }
    else if v == "" { h }
    else if h == "" { v }
    else { v + "-" + h }
  let mode = obj.at("mode", default: "sourceCode")
  let svg = obj.at("renderedSvg", default: none)
  let body = if mode == "mathJax" and svg != none {
    let sz = _svg-natural-size(svg, obj.at("fontSize", default: 12))
    if sz != none {
      image(bytes(svg), format: "svg", width: sz.w * unit, height: sz.h * unit)
    } else {
      image(bytes(svg), format: "svg")
    }
  } else if mode == "mathJax" {
    text(
      size: obj.at("fontSize", default: 12) * unit,
      fill: _color(obj.at("color", default: (r: 0, g: 0, b: 0))),
      eval(obj.content, mode: "markup"),
    )
  } else {
    eval(obj.content, mode: "markup")
  }
  cetz.draw.content(_xy(obj.position, unit), body, anchor: anchor)
}

// The same visual curve described from end to start. Port of
// ui/render/curve.ts `reverseCurvature`.
#let _reverse-curvature(c) = {
  if c.kind == "arc" { (kind: "arc", sagitta: -c.sagitta) } else {
    (kind: "bezier", startTangent: c.endTangent, endTangent: c.startTangent)
  }
}

// The drawn line of one member edge of a path, in travel order, as CeTZ
// segments. Port of ui/render/curve.ts `continueAlongEdgeD`.
#let _path-member-segments(edge, reversed, unit) = {
  let angle = edge.at("angle", default: 0)
  if edge.lineType.kind == "straight" {
    if reversed {
      _draw-curvature(edge.end, edge.start, _reverse-curvature(edge.curvature), angle, unit)
    } else {
      _draw-curvature(edge.start, edge.end, edge.curvature, angle, unit)
    }
  } else {
    let samples = _sample-edge-path(edge.start, edge.end, edge.curvature, angle, edge.lineType, 0)
    if reversed {
      samples = samples.rev().map(s => (point: s.point, tangent: (x: -s.tangent.x, y: -s.tangent.y)))
    }
    _smooth-segments(samples, unit)
  }
}

// A path object: a filled interior traced along its member edges' drawn lines.
// merge-path stitches gaps between non-touching edges and `close` returns to the
// start, exactly like the SVG renderer's implicit L / Z. References to edges
// that no longer exist are skipped.
#let _render-path(obj, edge-index, unit) = {
  let outline = for ref in obj.at("edges", default: ()) {
    let edge = edge-index.at(ref.id, default: none)
    if edge != none {
      _path-member-segments(edge, ref.at("reversed", default: false), unit)
    }
  }
  if outline != none {
    _draw-filled(
      fill => cetz.draw.merge-path(outline, close: true, fill: fill, stroke: none),
      obj.at("filling", default: (kind: "none")), unit,
    )
  }
}

// =============================================================================
// Version-2 entry point
// =============================================================================

#let _feyndrawgram-v2(data, unit) = {
  let objects = data.at("objects", default: ())
  // Index edges by id so path objects can resolve their EdgeRefs.
  let edge-index = (:)
  for obj in objects {
    if obj.at("type", default: none) == "edge" {
      edge-index.insert(obj.id, obj)
    }
  }
  cetz.canvas({
    // Draw in scene (Vec) order: first = back, last = front.
    for obj in objects {
      if obj.at("visible", default: true) != false {
        let t = obj.at("type", default: none)
        if t == "node" {
          _render-node(obj, unit)
        } else if t == "edge" {
          _render-edge(obj, unit)
        } else if t == "text" {
          _render-text(obj, unit)
        } else if t == "path" {
          _render-path(obj, edge-index, unit)
        }
      }
    }
  })
}

// =============================================================================
// Public API
// =============================================================================

// The v1 renderer's default `unit`: files without a version (or before 1.0) used
// a canvas of 40 units per 25 points. Repeated here because `scale` needs it.
#let _v1-default-unit(version) = if version < 1 { 25pt / 40 } else { 1pt }

/// Renders a FeynDrawGram diagram.
///
/// ```typ
/// #import "@preview/feyndrawgram:2.0.0": feyndrawgram
/// #feyndrawgram(json("diagram.tfdg"), scale: 0.7)
/// ```
///
/// - data (dictionary): The parsed diagram file. Files of version 1 go to the
///   v1 renderer; version 2 (and newer, best-effort) files are rendered
///   by the engine above.
/// - unit (auto, length): Output length of one scene unit. `auto` keeps the size
///   shown in the web app: 1pt, except for version 1 files, where the v1 renderer's
///   own default applies.
/// - scale (int, float): Ratio multiplying `unit`. Both rescale the whole diagram
///   — geometry, stroke widths, dashes, patterns and MathJax labels — except
///   source-code labels, which keep the document's text size.
/// -> content
#let feyndrawgram(data, unit: auto, scale: 1) = {
  assert(
    type(data) == dictionary,
    message: "feyndrawgram: expected a parsed JSON dictionary (e.g. json(\"diagram.tfdg\"))",
  )
  // Early v1 files carry no version.
  let version = float(data.at("version", default: 0))
  if version < 2 {
    if unit == auto { unit = _v1-default-unit(version) }
    feyndrawgram-v1(data, unit: unit * scale)
  } else {
    if unit == auto { unit = 1pt }
    _feyndrawgram-v2(data, unit * scale)
  }
}
