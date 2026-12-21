///! Q-Q plot points against a reference distribution.
///!
///! Thin wrapper around \@geom-point that computes its data via \@stat-qq.

#import "../position/apply.typ": assert-position
#import "../utils/errors.typ": assert-alpha
#import "../layer.typ": make-layer, split-aes-params
#import "../utils/normal.typ": check-distribution
#import "point.typ": spec as point-spec

/// Q-Q point layer: sorted sample versus theoretical quantile.
///
/// The `sample` aesthetic selects the column to compare against the chosen reference distribution. When `sample` is absent the layer falls back to `y` so simple `aes(y: ...)` plots also work. Colour, fill, shape, and alpha can be set or mapped through `aes`.
///
/// - mapping: Layer-specific aesthetic mapping built with `aes`. Falls back to the plot mapping when `none`.
/// - data: Layer-specific dataset, or a function applied to the plot data returning the layer frame. Falls back to the plot data when `none`.
/// - size: Marker size (a Typst length).
/// - stroke: Marker outline thickness (a Typst length) or stroke dictionary; `none` disables the outline and the `colour` aesthetic.
/// - fill: Marker fill colour. `auto` resolves via the colour scale or a neutral default.
/// - colour: Fixed marker outline colour. `auto` resolves via the colour scale, falling back to the theme `ink`. Only takes effect when `stroke` is non-zero.
/// - alpha: Marker opacity in `[0, 1]`.
/// - shape: Marker shape keyword. `auto` honours the shape scale.
/// - distribution: Reference distribution name; one of `"normal"` (default), `"uniform"`, `"exponential"`.
/// - position: Position adjustment name. Usually `"identity"`.
/// - stat: Statistical transform name or stat object.
/// - key: Legend glyph override built with a `draw-key-*` helper. `auto` picks the default for the geom.
/// - inherit-aes: Whether to merge the plot-level mapping into this layer's mapping.
///
/// Returns: Layer dictionary consumed by `plot`.
///
/// See also: `geom-qq-line`, `stat-qq`, `geom-point`.
///
/// Simple Q-Q against a normal reference, mapping `y` only.
///
/// ```typst
/// #let d = (1, 2, 3, 4, 5).map(v => (v: v))
/// #plot(
///   data: d,
///   mapping: aes(y: "v"),
///   layers: (geom-qq(),),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Switch `distribution` to `"uniform"` to compare against a different reference.
///
/// ```typst
/// #let d = range(1, 21).map(i => (v: i))
/// #plot(
///   data: d,
///   mapping: aes(y: "v"),
///   layers: (geom-qq(distribution: "uniform"),),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let geom-qq(
  mapping: none,
  data: none,
  size: auto,
  colour: auto,
  fill: auto,
  stroke: auto,
  alpha: auto,
  shape: auto,
  distribution: "normal",
  stat: "qq",
  position: "identity",
  key: auto,
  inherit-aes: true,
  ..args,
) = {
  let scope = args.named().at("_scope", default: "geom-qq")
  assert-position(scope, position)
  assert-alpha(scope, alpha)
  make-layer(
    "point",
    scope: scope,
    mapping: mapping,
    data: data,
    params: (
      size: size,
      stroke: stroke,
      fill: fill,
      colour: colour,
      alpha: alpha,
      shape: shape,
      distribution: check-distribution(scope, distribution),
    )
      + split-aes-params(scope, args, point-spec.reads),
    stat: stat,
    position: position,
    key: key,
    inherit-aes: inherit-aes,
  )
}
