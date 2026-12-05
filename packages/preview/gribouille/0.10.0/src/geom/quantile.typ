///! Quantile regression lines.
///!
///! Wraps \@stat-quantile with line rendering: one polyline per fitted
///! quantile τ. Use the `colour` aesthetic on the layer to differentiate
///! lines; otherwise all lines share the layer's `colour` parameter.

#import "../position/apply.typ": assert-position
#import "../utils/errors.typ": assert-alpha, assert-linetype
#import "../layer.typ": make-layer, split-aes-params
#import "line.typ": spec as line-spec
#import "../stat/quantile.typ": stat-quantile, validate-quantile-params

/// Quantile-regression layer: a fitted line per requested τ.
///
/// Default `quantiles` are `(0.25, 0.5, 0.75)`. The lines are drawn through `geom-line` on top of the stat's grouped output. Set `colour` per layer to colour all lines uniformly; for per-quantile colour, map an aesthetic to the `_quantile` column emitted by the stat.
///
/// - mapping: Layer-specific aesthetic mapping built with `aes`. Falls back to the plot mapping when `none`.
/// - data: Layer-specific dataset, or a function applied to the plot data returning the layer frame. Falls back to the plot data when `none`.
/// - quantiles: Array of τ values in `(0, 1)` to fit.
/// - n-samples: Number of evenly-spaced x positions sampled per fitted line.
/// - stroke: Line thickness (a Typst length).
/// - colour: Fixed line colour. `auto` resolves via the colour scale or a neutral default.
/// - alpha: Line opacity in `[0, 1]`.
/// - linetype: Dash keyword. `auto` honours the linetype scale.
/// - linewidth: Multiplier on line thickness, mapped via the linewidth scale.
/// - position: Position adjustment name. Usually `"identity"`.
/// - stat: Statistical transform. `auto` builds the geom's default stat from the parameters above; pass a stat name or stat object to override.
/// - key: Legend glyph override built with a `draw-key-*` helper. `auto` picks the default for the geom.
/// - inherit-aes: Whether to merge the plot-level mapping into this layer's mapping.
///
/// Returns: Layer dictionary consumed by `plot`.
///
/// See also: `stat-quantile`, `geom-smooth`.
///
/// Median plus quartile bands over a noisy linear trend.
///
/// ```typst
/// #let d = range(0, 50).map(i => (
///   x: i,
///   y: i * 0.5 + calc.sin(i * 0.4) * 4,
/// ))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y"),
///   layers: (
///     geom-point(size: 2pt, alpha: 0.4),
///     geom-quantile(),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let geom-quantile(
  mapping: none,
  data: none,
  quantiles: (0.25, 0.5, 0.75),
  n-samples: 64,
  stroke: auto,
  colour: auto,
  alpha: auto,
  linetype: auto,
  linewidth: auto,
  stat: auto,
  position: "identity",
  key: auto,
  inherit-aes: true,
  ..args,
) = {
  let scope = args.named().at("_scope", default: "geom-quantile")
  assert-position(scope, position)
  assert-alpha(scope, alpha)
  assert-linetype(scope, linetype)
  make-layer(
    "line",
    scope: scope,
    mapping: mapping,
    data: data,
    params: (
      stroke: stroke,
      stroke-fallback: 0.6pt,
      colour: colour,
      alpha: alpha,
      linetype: linetype,
      linewidth: linewidth,
    )
      + split-aes-params(scope, args, line-spec.reads),
    stat: if stat == auto {
      validate-quantile-params(scope, quantiles, n-samples)
      stat-quantile(quantiles: quantiles, n-samples: n-samples)
    } else { stat },
    position: position,
    key: key,
    inherit-aes: inherit-aes,
  )
}
