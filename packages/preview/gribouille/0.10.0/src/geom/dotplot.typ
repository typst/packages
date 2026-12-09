///! Stacked dot-density plot.
///!
///! Bins observations along x and stacks one dot per observation inside each
///! bin. Backed by \@stat-bindot. Dot diameter is `binwidth * dotsize` in
///! data units on the x-axis and one stack-row in y units.

#import "../position/apply.typ": assert-position
#import "../utils/errors.typ": assert-alpha
#import "../deps.typ": cetz
#import "../utils/bin.typ": check-bin-params
#import "../layer.typ": make-layer, split-aes-params
#import "../utils/aes-resolve.typ": resolve-channel
#import "../coord/project.typ": axis-mapper, project-point
#import "../stat/bindot.typ": stat-bindot
#import "../utils/colour-resolve.typ": apply-alpha
#import "../utils/aes-pair.typ": resolve-pair-defaults
#import "../utils/flip.typ": user-axes, user-axis-key, user-columns
#import "../utils/types.typ": parse-number
#import "../theme/theme.typ": (
  resolve-geom-colour, resolve-geom-defaults, resolve-geom-fill,
)

// The dots fill their bins; stat-bindot widens `x` to the bin edges.
#let spec = (
  reads: ("x", "y", "colour", "fill", "alpha"),
  extents: none,
)

/// Dotplot layer: one dot per observation, stacked within bins.
///
/// Bins observations along x (default 30 bins), then stacks them upward inside each bin. The dot diameter is `binwidth * dotsize` in data units on the x-axis; `stackratio` controls the vertical spacing between dots (1 means dots touch).
///
/// - mapping: Layer-specific aesthetic mapping built with `aes`. Must map `x`.
/// - data: Layer-specific dataset, or a function applied to the plot data returning the layer frame. Falls back to the plot data when `none`.
/// - bins: Target number of bins when `binwidth` is `none`.
/// - binwidth: Fixed bin width. Overrides `bins` when set.
/// - dotsize: Multiplier on the dot diameter (1 keeps dots equal to `binwidth`).
/// - stackratio: Vertical spacing between dots, in dot diameters. 1 means touching.
/// - fill: Dot fill colour. `auto` resolves via the fill scale.
/// - colour: Dot outline colour. `auto` resolves via the colour scale; only honoured when `stroke` is non-zero.
/// - stroke: Dot outline thickness; `none` means no outline.
/// - alpha: Dot opacity in `[0, 1]`.
/// - position: Position adjustment name. Usually `"identity"`.
/// - stat: Statistical transform. `auto` builds the geom's default stat from the parameters above; pass a stat name or stat object to override.
/// - key: Legend glyph override built with a `draw-key-*` helper. `auto` picks the default for the geom.
/// - inherit-aes: Whether to merge the plot-level mapping into this layer's mapping.
///
/// Returns: Layer dictionary consumed by `plot`.
///
/// See also: `stat-bindot`, `geom-histogram`.
///
/// Twelve-bin dotplot of a synthetic distribution.
///
/// ```typst
/// #let d = range(0, 60).map(i => (
///   x: calc.sin(i * 0.27) * 3 + i * 0.08,
/// ))
/// #plot(
///   data: d,
///   mapping: aes(x: "x"),
///   layers: (geom-dotplot(bins: 12),),
///   width: 12cm,
///   height: 9cm,
/// )
/// ```
#let geom-dotplot(
  mapping: none,
  data: none,
  bins: 30,
  binwidth: none,
  dotsize: 1.0,
  stackratio: 1.0,
  colour: auto,
  fill: auto,
  stroke: none,
  alpha: auto,
  stat: auto,
  position: "identity",
  key: auto,
  inherit-aes: true,
  ..args,
) = {
  let scope = args.named().at("_scope", default: "geom-dotplot")
  assert-position(scope, position)
  assert-alpha(scope, alpha)
  make-layer(
    "dotplot",
    scope: scope,
    mapping: mapping,
    data: data,
    params: (
      fill: fill,
      colour: colour,
      stroke: stroke,
      alpha: alpha,
      dotsize: dotsize,
    )
      + split-aes-params(scope, args, spec.reads),
    stat: if stat == auto {
      check-bin-params(scope, bins, binwidth)
      stat-bindot(bins: bins, binwidth: binwidth, stackratio: stackratio)
    } else { stat },
    position: position,
    key: key,
    inherit-aes: inherit-aes,
  )
}

#let draw(layer, ctx) = {
  let mapping = (ctx.resolve-mapping)(layer)
  let data = (ctx.resolve-data)(layer)
  if mapping == none or mapping.x == none or mapping.y == none { return }
  // The bin width runs along the user's x axis, which coord-flip draws
  // vertically.
  let axes = user-axes(ctx)
  if axes == none { return }
  let x-col = user-columns(mapping, ctx).x

  let g-defaults = resolve-geom-defaults(ctx.theme)
  let (default-colour, default-fill) = resolve-pair-defaults(
    layer,
    mapping,
    resolve-geom-colour(g-defaults),
    resolve-geom-fill(g-defaults, role: "ink"),
  )

  // Bin width is uniform across the partition, so the canvas-radius is a
  // plot-wide constant — compute once from the first row and reuse.
  let first = data.at(0, default: none)
  if first == none { return }
  let bin-width = first.at("width", default: none)
  if bin-width == none { return }
  let first-x = parse-number(first.at(x-col))
  if first-x == none { return }
  // The radius is a canvas length. Under theta "x" the x range is an angle,
  // so the dot is measured off the panel extent. Under theta "y" the x axis is
  // the radius, whose range is already a span in centimetres.
  let measure-range = if (
    ctx.at("radial", default: none) != none and ctx.radial.cat-is-theta
  ) { ctx.px-range } else { axes.x-range }
  let map-x = axis-mapper(
    ctx,
    user-axis-key("x", ctx),
    range: measure-range,
  )
  let cx-anchor = map-x(first-x)
  let cx-edge = map-x(first-x + bin-width / 2)
  if cx-anchor == none or cx-edge == none { return }
  // A reversed x axis maps the bin edge below its centre.
  let radius-cm = calc.abs(cx-edge - cx-anchor) * layer.params.dotsize
  if radius-cm <= 0 { return }
  let dot-radius = radius-cm * 1cm

  for row in data {
    let p = project-point(ctx, row.at(mapping.x), row.at(mapping.y))
    if p == none { continue }
    let (cx, cy) = p

    let body-fill = resolve-channel(
      "fill",
      layer.params,
      mapping,
      ctx,
      row,
      default-fill,
    )
    let alpha = resolve-channel("alpha", layer.params, mapping, ctx, row, 1)
    let outline = if layer.params.stroke == none { none } else {
      (
        paint: apply-alpha(default-colour, alpha),
        thickness: layer.params.stroke,
      )
    }

    cetz.draw.circle(
      (cx, cy),
      radius: dot-radius,
      fill: apply-alpha(body-fill, alpha),
      stroke: outline,
    )
  }
}
