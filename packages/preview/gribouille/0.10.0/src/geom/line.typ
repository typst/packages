///! Polyline connecting observations in x order.
///!
///! Rows are sorted by x within each group, then joined with a stroked line.
///! Groups default to the combination of discrete aesthetics (colour, fill,
///! linetype) when `group` is not set explicitly.

#import "../position/apply.typ": assert-position
#import "../utils/errors.typ": assert-alpha, assert-linetype
#import "../layer.typ": make-layer, split-aes-params
#import "../utils/arrow.typ": assert-arrow
#import "grouped-path.typ": (
  draw-grouped-paths, rows-to-points, sort-rows-by-x, spec,
)

/// Line layer connecting observations in x order, one path per group.
///
/// Grouping is implicit: rows sharing the same discrete colour, fill, or `group` mapping form one path. Set `group` in `aes` to override when you need separate lines without mapping colour.
///
/// - mapping: Layer-specific aesthetic mapping built with `aes`. Falls back to the plot mapping when `none`.
/// - data: Layer-specific dataset, or a function applied to the plot data returning the layer frame. Falls back to the plot data when `none`.
/// - stroke: Line thickness (a Typst length).
/// - colour: Fixed line colour. `auto` resolves via the colour scale or a neutral default.
/// - alpha: Line opacity in `[0, 1]`.
/// - linetype: Dash keyword (e.g., `"solid"`, `"dashed"`). `auto` honours the linetype scale.
/// - arrow: Arrowhead spec built with `arrow`, marking the direction of each group's line. The head sits at the end of the whole line, not at every join. `none` draws no head.
/// - key: Legend glyph override built with a `draw-key-*` helper. `auto` picks the default for the geom.
/// - stat: Statistical transform name. Usually `"identity"`.
/// - position: Position adjustment name. Usually `"identity"`.
/// - inherit-aes: Whether to merge the plot-level mapping into this layer's mapping.
///
/// Returns: Layer dictionary consumed by `plot`.
///
/// See also: `geom-point`, `geom-smooth`, `scale-discrete`, `aes`.
///
/// One line per group, derived implicitly from the `colour` mapping.
///
/// ```typst
/// #let d = (
///   (x: 1, y: 2, grp: "a"),
///   (x: 2, y: 4, grp: "a"),
///   (x: 3, y: 3, grp: "a"),
///   (x: 1, y: 1, grp: "b"),
///   (x: 2, y: 2, grp: "b"),
///   (x: 3, y: 4, grp: "b"),
/// )
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y", colour: "grp"),
///   layers: (geom-line(stroke: 1pt),),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Map `linetype` to the same column to give each group a distinct dash pattern in addition to colour.
///
/// ```typst
/// #let d = (
///   (x: 1, y: 2, grp: "a"),
///   (x: 2, y: 4, grp: "a"),
///   (x: 3, y: 3, grp: "a"),
///   (x: 1, y: 1, grp: "b"),
///   (x: 2, y: 2, grp: "b"),
///   (x: 3, y: 4, grp: "b"),
/// )
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y", colour: "grp", linetype: "grp"),
///   layers: (geom-line(stroke: 1pt),),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let geom-line(
  mapping: none,
  data: none,
  stroke: auto,
  colour: auto,
  alpha: auto,
  linetype: auto,
  arrow: none,
  key: auto,
  stat: "identity",
  position: "identity",
  inherit-aes: true,
  ..args,
) = {
  let scope = args.named().at("_scope", default: "geom-line")
  assert-position(scope, position)
  assert-alpha(scope, alpha)
  assert-linetype(scope, linetype)
  assert-arrow(scope, arrow)
  make-layer(
    "line",
    scope: scope,
    mapping: mapping,
    data: data,
    params: (
      stroke: stroke,
      colour: colour,
      alpha: alpha,
      linetype: linetype,
      arrow: arrow,
    )
      + split-aes-params(scope, args, spec.reads),
    key: key,
    stat: stat,
    position: position,
    inherit-aes: inherit-aes,
  )
}

#let _build-pts(rows, params, mapping, ctx, dodge) = (
  rows-to-points(sort-rows-by-x(rows, mapping, ctx), mapping, ctx, dodge)
)

#let draw(layer, ctx) = draw-grouped-paths(layer, ctx, _build-pts)
