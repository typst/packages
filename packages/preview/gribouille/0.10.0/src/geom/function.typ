///! Polyline of a callable evaluated across the trained x-domain.
///!
///! Samples `n` points uniformly across the x-range and draws a line through
///! `(x, fun(x))`. The layer ignores any inherited data and mapping; it
///! generates its own samples from `fun`.

#import "../deps.typ": cetz
#import "../layer.typ": make-layer, split-aes-params
#import "../utils/errors.typ": assert-alpha, assert-linetype, fail
#import "../utils/aes-resolve.typ": resolve-channel
#import "../coord/project.typ": project-path
#import "../utils/colour-resolve.typ": apply-alpha
#import "../theme/theme.typ": resolve-geom-colour, resolve-geom-defaults

#let spec = (
  reads: ("alpha", "linewidth"),
  extents: none,
)

/// Polyline of `fun(x)` sampled uniformly across the x-range.
///
/// The trained x-domain is used by default; pass `x-limits` to override it. `n` samples are taken across that range. Sampled points where `fun` returns `none` are dropped silently.
///
/// - fun: Callable taking a numeric x and returning a numeric y, or `none` to skip.
/// - n: Number of samples taken uniformly across the x-range.
/// - x-limits: Optional `(lo, hi)` overriding the trained x-domain.
/// - stroke: Line thickness (a Typst length).
/// - colour: Fixed line colour. `auto` falls back to the theme `ink`.
/// - alpha: Line opacity in `[0, 1]`.
/// - linetype: Dash keyword. Defaults to `"solid"`.
/// - key: Legend glyph override built with a `draw-key-*` helper. `auto` picks the default for the geom.
/// - inherit-aes: Whether to merge the plot-level mapping into this layer's mapping. Defaults to `false`.
///
/// Returns: Layer dictionary consumed by `plot`.
///
/// See also: `geom-blank`, `geom-line`, `geom-abline`.
///
/// Sine curve sampled across the trained x-domain.
///
/// ```typst
/// #let frame = ((x: -calc.pi, y: -1), (x: calc.pi, y: 1))
/// #plot(
///   data: frame,
///   mapping: aes(x: "x", y: "y"),
///   layers: (
///     geom-blank(),
///     geom-function(fun: x => calc.sin(x)),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Pass `x-limits` to override the domain when the training data does not match the function's natural range.
///
/// ```typst
/// #let frame = ((x: 0, y: 0), (x: 1, y: 1))
/// #plot(
///   data: frame,
///   mapping: aes(x: "x", y: "y"),
///   layers: (
///     geom-blank(),
///     geom-function(
///       fun: x => calc.sin(x) * 0.5 + 0.5,
///       x-limits: (0, 4 * calc.pi),
///       n: 201,
///     ),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let geom-function(
  fun: none,
  n: 101,
  x-limits: none,
  stroke: auto,
  colour: auto,
  alpha: auto,
  linetype: "solid",
  key: auto,
  inherit-aes: false,
  ..args,
) = {
  let scope = args.named().at("_scope", default: "geom-function")
  assert-alpha(scope, alpha)
  assert-linetype(scope, linetype)
  if n < 2 {
    fail(scope, "n must be at least 2; got " + repr(n))
  }
  make-layer(
    "function",
    scope: scope,
    data: (),
    params: (
      fun: fun,
      n: n,
      x-limits: x-limits,
      stroke: stroke,
      colour: colour,
      alpha: alpha,
      linetype: linetype,
    )
      + split-aes-params(scope, args, spec.reads),
    key: key,
    inherit-aes: inherit-aes,
  )
}

#let draw(layer, ctx) = {
  let fun = layer.params.fun
  if fun == none { return }
  let x-trained = ctx.trained.at("x", default: none)
  let y-trained = ctx.trained.at("y", default: none)
  if x-trained == none or y-trained == none { return }
  if x-trained.type != "continuous" or y-trained.type != "continuous" { return }

  let domain = if layer.params.x-limits != none {
    layer.params.x-limits
  } else { x-trained.domain }
  let (lo, hi) = (float(domain.at(0)), float(domain.at(1)))
  if hi <= lo { return }
  let n = calc.max(2, int(layer.params.n))
  let step = (hi - lo) / (n - 1)

  let pairs = ()
  for i in range(0, n) {
    let x = lo + i * step
    let y = fun(x)
    if y == none { continue }
    pairs.push((x, float(y)))
  }
  let pts = project-path(ctx, pairs)
  if pts.len() < 2 { return }

  let colour = if layer.params.colour != auto {
    layer.params.colour
  } else {
    resolve-geom-colour(resolve-geom-defaults(ctx.theme))
  }
  let mapping = (ctx.resolve-mapping)(layer)
  let alpha = resolve-channel("alpha", layer.params, mapping, ctx, (:), 1)
  let final-colour = apply-alpha(colour, alpha)

  let thickness = resolve-channel(
    "linewidth",
    layer.params,
    mapping,
    ctx,
    (:),
    0.8pt,
  )
  cetz.draw.line(
    ..pts,
    stroke: (
      paint: final-colour,
      thickness: thickness,
      dash: layer.params.linetype,
    ),
  )
}
