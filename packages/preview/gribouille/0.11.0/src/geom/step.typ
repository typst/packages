///! Step function between consecutive observations.
///!
///! Like \@geom-line but each segment between two points is drawn as a
///! stair-step: a horizontal then vertical move (`direction: "hv"`,
///! default) or vertical then horizontal (`direction: "vh"`).

#import "../position/apply.typ": assert-position
#import "../layer.typ": make-layer, split-aes-params
#import "../utils/arrow.typ": assert-arrow
#import "../utils/errors.typ": assert-alpha, assert-linetype, fail-enum
#import "../utils/flip.typ": user-stair-direction
#import "grouped-path.typ": (
  draw-grouped-paths, rows-to-points, sort-rows-by-x, spec,
)

/// Step layer connecting observations as a stair-step path, one per group.
///
/// `direction` chooses between `"hv"` (horizontal first, then vertical) and `"vh"` (vertical first, then horizontal).
///
/// - mapping: Layer-specific aesthetic mapping built with `aes`. Falls back to the plot mapping when `none`.
/// - data: Layer-specific dataset, or a function applied to the plot data returning the layer frame. Falls back to the plot data when `none`.
/// - direction: Step direction: `"hv"` (default) or `"vh"`.
/// - stroke: Line thickness (a Typst length).
/// - colour: Fixed line colour. `auto` resolves via the colour scale or a neutral default.
/// - alpha: Line opacity in `[0, 1]`.
/// - linetype: Dash keyword (e.g., `"solid"`, `"dashed"`). `auto` honours the linetype scale.
/// - arrow: Arrowhead spec built with `arrow`, marking the direction of each group's staircase. The head sits at the end of the whole path, not at every tread. `none` draws no head.
/// - stat: Statistical transform name. Usually `"identity"`.
/// - position: Position adjustment name. Usually `"identity"`.
/// - key: Legend glyph override built with a `draw-key-*` helper. `auto` picks the default for the geom.
/// - inherit-aes: Whether to merge the plot-level mapping into this layer's mapping.
///
/// Returns: Layer dictionary consumed by `plot`.
///
/// See also: `geom-line`, `geom-path`.
///
/// Default `"hv"` step path moving right then up between points.
///
/// ```typst
/// #let d = range(0, 7).map(i => (x: i, y: calc.rem(i * 3, 5)))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-step(stroke: 1pt),),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// `"vh"` direction reverses the corner placement, useful when the change is best read as happening at the previous timestamp.
///
/// ```typst
/// #let d = range(0, 7).map(i => (x: i, y: calc.rem(i * 3, 5)))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-step(direction: "vh", stroke: 1pt),),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let geom-step(
  mapping: none,
  data: none,
  direction: "hv",
  stroke: auto,
  colour: auto,
  alpha: auto,
  linetype: auto,
  arrow: none,
  stat: "identity",
  position: "identity",
  key: auto,
  inherit-aes: true,
  ..args,
) = {
  let scope = args.named().at("_scope", default: "geom-step")
  assert-position(scope, position)
  assert-alpha(scope, alpha)
  assert-linetype(scope, linetype)
  assert-arrow(scope, arrow)
  if direction != "hv" and direction != "vh" {
    fail-enum(scope, "direction", direction, ("hv", "vh"))
  }
  make-layer(
    "step",
    scope: scope,
    mapping: mapping,
    data: data,
    params: (
      direction: direction,
      stroke: stroke,
      colour: colour,
      alpha: alpha,
      linetype: linetype,
      arrow: arrow,
    )
      + split-aes-params(scope, args, spec.reads),
    stat: stat,
    position: position,
    key: key,
    inherit-aes: inherit-aes,
  )
}

#let _build-pts(rows, params, mapping, ctx, dodge) = rows-to-points(
  sort-rows-by-x(rows, mapping, ctx),
  mapping,
  ctx,
  dodge,
  direction: user-stair-direction(params.direction, ctx),
)

#let draw(layer, ctx) = draw-grouped-paths(layer, ctx, _build-pts)
