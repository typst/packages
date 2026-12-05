///! Parametric ellipse geom: one ellipse per data row.

#import "../position/apply.typ": assert-position
#import "../utils/errors.typ": assert-alpha
#import "../deps.typ": cetz
#import "../layer.typ": make-layer, split-aes-params
#import "../utils/aes-resolve.typ": resolve-channel
#import "../utils/types.typ": parse-number
#import "../utils/aes-pair.typ": resolve-pair-defaults
#import "../utils/flip.typ": project-user-point, user-axes
#import "../utils/stroke.typ": resolve-stroke-spec
#import "../theme/theme.typ": (
  resolve-geom-colour, resolve-geom-defaults, resolve-geom-fill,
  resolve-geom-linewidth,
)

// Bounding box of the ellipses, taking the rotation into account. The box of
// an ellipse with semi-axes `(a, b)` and major-axis rotation `theta` is used,
// not `max(|a|, |b|)`, which inflates the box by an order of magnitude when
// the units differ between the axes (for example mm against g).
#let _extents(params, mapping, data, _) = {
  let none-ext = (x: none, y: none)
  let x0-col = mapping.at("x0", default: none)
  let y0-col = mapping.at("y0", default: none)
  if x0-col == none or y0-col == none { return none-ext }
  let a-col = mapping.at("a", default: none)
  let b-col = mapping.at("b", default: none)
  let angle-col = mapping.at("angle", default: none)
  let a-fb = params.at("a", default: 1)
  let b-fb = params.at("b", default: 1)
  let angle-fb = params.at("angle", default: 0)
  let read(row, col, fallback) = if col == none { fallback } else {
    let v = parse-number(row.at(col, default: none))
    if v == none { fallback } else { v }
  }
  let fold(acc, lo, hi) = if acc == none { (lo, hi) } else {
    (calc.min(acc.at(0), lo), calc.max(acc.at(1), hi))
  }
  let (x-ext, y-ext) = (none, none)
  for row in data {
    let x0 = parse-number(row.at(x0-col, default: none))
    let y0 = parse-number(row.at(y0-col, default: none))
    if x0 == none or y0 == none { continue }
    let a = read(row, a-col, a-fb)
    let b = read(row, b-col, b-fb)
    let theta = read(row, angle-col, angle-fb)
    let cos-t = calc.cos(theta)
    let sin-t = calc.sin(theta)
    let x-half = calc.sqrt(
      (a * cos-t) * (a * cos-t) + (b * sin-t) * (b * sin-t),
    )
    let y-half = calc.sqrt(
      (a * sin-t) * (a * sin-t) + (b * cos-t) * (b * cos-t),
    )
    x-ext = fold(x-ext, x0 - x-half, x0 + x-half)
    y-ext = fold(y-ext, y0 - y-half, y0 + y-half)
  }
  (x: x-ext, y: y-ext)
}

#let spec = (
  reads: ("x0", "y0", "a", "b", "angle", "colour", "fill", "alpha", "stroke"),
  extents: _extents,
  centre: (x: "x0", y: "y0"),
)

/// Ellipse layer: draws one closed ellipse per row from `(x0, y0, a, b, angle)`.
///
/// `x0`/`y0` give the centre in data units; `a`/`b` are the semi-major and semi-minor radii in data units; `angle` is the rotation in radians from the x axis. Each row is sampled into a 64-vertex polygon and rendered through the polygon draw path. Under `coord-flip`, the angle still runs from the user's x axis, so the ellipse mirrors across the diagonal.
///
/// - mapping: Layer-specific aesthetic mapping built with `aes`. Must map `x0`, `y0`. `a`, `b`, and `angle` may be mapped or left to the layer-level fallbacks.
/// - data: Layer-specific dataset, or a function applied to the plot data returning the layer frame. Falls back to the plot data when `none`.
/// - a: Layer-level semi-major radius in data units used when `aes(a: ...)` is not mapped.
/// - b: Layer-level semi-minor radius in data units used when `aes(b: ...)` is not mapped.
/// - angle: Layer-level rotation in radians used when `aes(angle: ...)` is not mapped.
/// - n: Number of polygon vertices sampled around the ellipse.
/// - colour: Fixed outline colour. `auto` resolves via the colour scale.
/// - fill: Fixed fill colour. `auto` resolves via the fill scale.
/// - stroke: Outline thickness (a Typst length) or stroke dictionary; `none` disables the outline.
/// - alpha: Fill opacity in `[0, 1]`.
/// - stat: Statistical transform name. Usually `"identity"`.
/// - position: Position adjustment name. Usually `"identity"`.
/// - key: Legend glyph override built with a `draw-key-*` helper. `auto` picks the default for the geom.
/// - inherit-aes: Whether to merge the plot-level mapping into this layer's mapping.
///
/// Returns: Layer dictionary consumed by `plot`.
///
/// See also: `geom-polygon`, `geom-segment`.
///
/// Two ellipses with different radii and rotation.
///
/// ```typst
/// #let d = (
///   (x0: 0, y0: 0, a: 2, b: 1, angle: 0),
///   (x0: 1, y0: 1, a: 1, b: 0.5, angle: calc.pi / 4),
/// )
/// #plot(
///   data: d,
///   mapping: aes(x0: "x0", y0: "y0", a: "a", b: "b", angle: "angle"),
///   layers: (geom-ellipse(alpha: 0.4),),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let geom-ellipse(
  mapping: none,
  data: none,
  a: 1,
  b: 1,
  angle: 0,
  n: 64,
  colour: auto,
  fill: auto,
  stroke: none,
  alpha: auto,
  stat: "identity",
  position: "identity",
  key: auto,
  inherit-aes: true,
  ..args,
) = {
  let scope = args.named().at("_scope", default: "geom-ellipse")
  assert-position(scope, position)
  assert-alpha(scope, alpha)
  make-layer(
    "ellipse",
    scope: scope,
    mapping: mapping,
    data: data,
    params: (
      a: a,
      b: b,
      angle: angle,
      n: n,
      colour: colour,
      fill: fill,
      stroke: stroke,
      alpha: alpha,
    )
      + split-aes-params(scope, args, spec.reads),
    stat: stat,
    position: position,
    key: key,
    inherit-aes: inherit-aes,
  )
}

#let _row-num(row, col, fallback) = {
  if col == none { return fallback }
  let v = parse-number(row.at(col, default: none))
  if v == none { fallback } else { v }
}

#let draw(layer, ctx) = {
  let mapping = (ctx.resolve-mapping)(layer)
  let data = (ctx.resolve-data)(layer)
  if mapping == none { return }
  let x0-col = mapping.at("x0", default: none)
  let y0-col = mapping.at("y0", default: none)
  if x0-col == none or y0-col == none { return }
  if user-axes(ctx) == none { return }

  let a-col = mapping.at("a", default: none)
  let b-col = mapping.at("b", default: none)
  let angle-col = mapping.at("angle", default: none)
  let a-fallback = layer.params.a
  let b-fallback = layer.params.b
  let angle-fallback = layer.params.angle
  let n = layer.params.n

  let g-defaults = resolve-geom-defaults(ctx.theme)
  let default-thickness = resolve-geom-linewidth(g-defaults)
  let (default-colour, default-fill) = resolve-pair-defaults(
    layer,
    mapping,
    resolve-geom-colour(g-defaults),
    resolve-geom-fill(g-defaults, role: "tint"),
  )

  for row in data {
    let x0 = _row-num(row, x0-col, none)
    let y0 = _row-num(row, y0-col, none)
    if x0 == none or y0 == none { continue }
    let a = _row-num(row, a-col, a-fallback)
    let b = _row-num(row, b-col, b-fallback)
    let theta = _row-num(row, angle-col, angle-fallback)
    let cos-t = calc.cos(theta)
    let sin-t = calc.sin(theta)

    let pts = ()
    for i in range(0, n) {
      let u = 2 * calc.pi * i / n
      let cu = calc.cos(u)
      let su = calc.sin(u)
      let dx = a * cu * cos-t - b * su * sin-t
      let dy = a * cu * sin-t + b * su * cos-t
      let p = project-user-point(ctx, x0 + dx, y0 + dy)
      if p == none { continue }
      pts.push(p)
    }
    if pts.len() < 3 { continue }

    let final-fill = resolve-channel(
      "fill",
      layer.params,
      mapping,
      ctx,
      row,
      default-fill,
      colour-fallback: false,
      default-alpha: 1,
    )
    let stroke-spec = resolve-stroke-spec(
      layer.params,
      mapping,
      ctx,
      row,
      default-colour,
      default-thickness: default-thickness,
    )

    cetz.draw.line(
      ..pts,
      close: true,
      fill: final-fill,
      stroke: stroke-spec,
    )
  }
}
