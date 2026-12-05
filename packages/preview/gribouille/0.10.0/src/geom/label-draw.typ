// Shared draw-time helpers for text/label/typst geoms: data-unit nudge
// projection, per-row placements, AABB build, connector routing, and arrow
// rendering. Kept here so the three geoms do not redeclare the same bits.

#import "../deps.typ": cetz
#import "../position/dodge.typ": dodge-geometry, project-dodged
#import "../utils/aes-resolve.typ": aes-col
#import "../utils/arrow.typ": draw-arrow-heads
#import "../utils/flip.typ": user-point
#import "../utils/radial.typ": axis-numeric
#import "../coord/project.typ": project-point
#import "../utils/repel.typ": repel
#import "../utils/segment-route.typ": aabb-from-centre, route-segment
#import "../utils/types.typ": parse-number

// Names of the geoms that share this draw pipeline. Treated as the single
// source of truth by the renderer's pre-canvas size pass.
#let LABEL-GEOMS = ("text", "label", "typst")

// Renderer-owned key; geoms never reach into the layer dict directly.
#let label-sizes-of(layer) = layer.at("_label-sizes", default: ())

// Convert a row's nudge to canvas-cm deltas. `x-val` and `y-val` are the row's
// raw cells on the canvas axes; `user-nx` and `user-ny` move along the user's
// x and y. A `length` nudge is already canvas units; a number is data units on
// a continuous scale and level units on a discrete one, matching
// `position-nudge`. Each axis falls back to `0` when its point fails to project.
#let nudge-cm(ctx, x-val, y-val, user-nx, user-ny) = {
  let (nx, ny) = user-point(ctx, user-nx, user-ny)
  let dx = 0.0
  let dy = 0.0
  // A `length` nudge is in canvas units: convert directly and skip
  // projection, so it also applies on categorical or unparseable axes.
  if type(nx) == length {
    dx = nx / 1cm
    nx = 0
  }
  if type(ny) == length {
    dy = ny / 1cm
    ny = 0
  }
  if nx == 0 and ny == 0 { return (dx, dy) }
  // The base point projects from the raw cells so a categorical anchor
  // resolves; only the nudged axis needs a numeric position, and the other
  // axis keeps its raw value in the shifted point.
  let base = project-point(ctx, x-val, y-val)
  if base == none { return (dx, dy) }
  let (bx, by) = base
  if nx != 0 {
    let xn = axis-numeric(ctx, "x", x-val)
    if xn != none {
      let shifted = project-point(ctx, xn + nx, y-val)
      if shifted != none { dx += shifted.at(0) - bx }
    }
  }
  if ny != 0 {
    let yn = axis-numeric(ctx, "y", y-val)
    if yn != none {
      let shifted = project-point(ctx, x-val, yn + ny)
      if shifted != none { dy += shifted.at(1) - by }
    }
  }
  (dx, dy)
}

// Resolve a row's raw nudge value for one axis. A column-name spec reads the
// cell (a `length` cell stays canvas units, else parse a data number); a
// scalar spec is used as-is (`length` = canvas units, number = data units).
#let _nudge-raw(spec, row) = {
  if spec == none { return 0 }
  let col = aes-col(spec)
  let raw = if col != none { row.at(col, default: none) } else { spec }
  if type(raw) == length { return raw }
  let v = parse-number(raw)
  if v == none { 0 } else { v }
}

// Resolve a nudge spec for one axis, pinned constant param before mapping,
// mirroring the param-first precedence of the scale-channel resolvers. A
// `none` result means the axis carries no nudge.
#let _nudge-spec(layer, mapping, axis) = {
  let pinned = layer.params.at(axis, default: none)
  if pinned != none { return pinned }
  mapping.at(axis, default: none)
}

// The `(x, y)` pair of nudge specs, `none` when the layer carries no nudge.
#let _nudge-specs(layer, mapping) = {
  let x = _nudge-spec(layer, mapping, "nudge-x")
  let y = _nudge-spec(layer, mapping, "nudge-y")
  if x == none and y == none { none } else { (x: x, y: y) }
}

// Compute per-row anchor + label-centre pairs (canvas-cm) for one layer.
// `placements.at(idx)` is `none` when the row fails to project so callers
// can skip without re-checking inputs.
#let compute-placements(ctx, layer, mapping, data, dodge) = {
  let specs = _nudge-specs(layer, mapping)
  data
    .enumerate()
    .map(((idx, row)) => {
      let xv = row.at(mapping.x, default: none)
      let yv = row.at(mapping.y, default: none)
      let projected = project-dodged(ctx, dodge, row, xv, yv)
      if projected == none { return none }
      let (cx, cy) = projected
      let (dx, dy) = if specs == none { (0.0, 0.0) } else {
        let nx = _nudge-raw(specs.x, row)
        let ny = _nudge-raw(specs.y, row)
        nudge-cm(ctx, xv, yv, nx, ny)
      }
      (
        anchor: (cx, cy),
        centre: (cx + dx, cy + dy),
        idx: idx,
      )
    })
}

// Compute placements via the repulsion algorithm. `sizes` is the per-row
// label-size array stashed by the renderer; `repel-params` is the geom's
// repel-related layer params already extracted as a record. The nudge sets
// each label's start: repel then only moves it off overlaps, and the
// connector still runs back to the data anchor.
#let compute-repel-placements(
  ctx,
  layer,
  mapping,
  data,
  sizes,
  repel-params,
  dodge,
) = {
  let placements = compute-placements(ctx, layer, mapping, data, dodge)
  let live = placements.filter(p => p != none)
  // Only a clipped panel cuts a label, so only a clipped panel bounds it.
  let clipped = ctx.coord.clip and layer.at("clip", default: true)
  let bounds = if clipped { ctx.at("panel-aabb", default: none) }
  let offsets = repel(
    live.map(p => p.anchor),
    live.map(p => p.centre),
    live.map(p => sizes.at(p.idx, default: (w: 0.0, h: 0.0))),
    bounds,
    params: repel-params,
  )
  for (p, (dx, dy)) in live.zip(offsets) {
    let (ax, ay) = p.anchor
    placements.at(p.idx).centre = (ax + dx, ay + dy)
  }
  placements
}

// Inflate each measured label size into a canvas-cm AABB at the placement's
// label centre. Returns `none` entries where the placement itself was `none`.
#let compute-aabbs(placements, sizes, pad) = placements.map(p => {
  if p == none { return none }
  let s = sizes.at(p.idx, default: (w: 0.0, h: 0.0))
  aabb-from-centre(p.centre, s.w, s.h, pad: pad)
})

// Pull the repel tuning knobs off the layer params dict into the flat
// record `src/utils/repel.typ` expects.
#let repel-params-of(params) = (
  box-padding: params.box-padding,
  point-padding: params.point-padding,
  max-iter: params.max-iter,
  force-pull: params.force-pull,
  force-push: params.force-push,
  force-segment: params.force-segment,
  seed: params.seed,
)

// Pull the connector-related layer params into a flat record. Resolves
// `auto` colour against the theme `ink` so callers do not branch.
#let segment-config(params, theme-colour) = {
  let colour = if params.segment-colour == auto { theme-colour } else {
    params.segment-colour
  }
  (
    colour: colour,
    stroke: params.segment-stroke,
    min-length: params.min-segment-length,
    arrow: params.arrow,
  )
}

// Resolve every layer param that drives text/label/typst draw geometry
// into a single record so the geoms do not each repeat the same setup.
#let prepare-draw(layer, ctx, mapping, data, theme-colour) = {
  let segment-on = layer.params.segment
  let repel-on = layer.params.repel
  let needs-placement = (
    segment-on or repel-on or _nudge-specs(layer, mapping) != none
  )
  let sizes = label-sizes-of(layer)
  // Resolved once for the whole draw: on a continuous category axis the slot
  // costs a pass over every row, and the placement pass and `row-centre` both
  // want the same answer.
  let dodge = dodge-geometry(ctx, layer)
  let placements = if repel-on {
    compute-repel-placements(
      ctx,
      layer,
      mapping,
      data,
      sizes,
      repel-params-of(layer.params),
      dodge,
    )
  } else if needs-placement {
    compute-placements(ctx, layer, mapping, data, dodge)
  } else { () }
  let aabbs = if segment-on {
    compute-aabbs(placements, sizes, layer.params.box-padding)
  } else { () }
  let seg-cfg = if segment-on {
    segment-config(layer.params, theme-colour)
  }
  (
    segment-on: segment-on,
    repel-on: repel-on,
    needs-placement: needs-placement,
    placements: placements,
    aabbs: aabbs,
    seg-cfg: seg-cfg,
    // The record carries the dodge slot rather than the layer it came off:
    // `row-centre` takes this record once a row, and a layer reaches every row
    // of the plot through it.
    dodge: dodge,
  )
}

// Resolve one row's final label-centre `(cx, cy)` using the placements
// produced by `prepare-draw` when available, falling back to a direct
// `project-dodged` when neither nudge nor segment is in play.
#let row-centre(state, ctx, mapping, idx, row) = {
  if state.needs-placement {
    let p = state.placements.at(idx)
    if p == none { return none }
    return p.centre
  }
  project-dodged(
    ctx,
    state.dodge,
    row,
    row.at(mapping.x, default: none),
    row.at(mapping.y, default: none),
  )
}

// Render a routed connector for one row when its label has been moved off
// the anchor by at least `cfg.min-length`. `cfg` carries the resolved
// `(colour, stroke, min-length, arrow)` tuple already merged with theme
// defaults so this loop body stays straight-line.
#let draw-segment(idx, placement, aabbs, cfg) = {
  let own = aabbs.at(idx)
  if own == none { return }
  let (ax, ay) = placement.anchor
  let (lx, ly) = placement.centre
  let dxc = lx - ax
  let dyc = ly - ay
  let dist = calc.sqrt(dxc * dxc + dyc * dyc)
  if dist < cfg.min-length { return }
  let route = route-segment(
    placement.anchor,
    placement.centre,
    own,
    aabbs,
    idx,
  )
  if route == none { return }
  cetz.draw.line(
    ..route,
    stroke: (paint: cfg.colour, thickness: cfg.stroke),
  )
  // The route runs anchor-first, so it is reversed to read as label -> data
  // point: the default `ends: "last"` then lands the head on the anchor,
  // where a connector points.
  draw-arrow-heads(route.rev(), cfg.arrow, cfg.colour, cfg.stroke)
}
