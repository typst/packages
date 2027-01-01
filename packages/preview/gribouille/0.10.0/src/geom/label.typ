///! Boxed text labels at `(x, y)` positions.
///!
///! Like \@geom-text but wraps the label in a rectangle with configurable
///! fill, stroke, inset, and corner radius.

#import "../position/apply.typ": assert-position
#import "../utils/errors.typ": assert-alpha, assert-anchor, assert-paint
#import "../deps.typ": cetz
#import "../layer.typ": make-layer, split-aes-params
#import "../utils/arrow.typ": assert-arrow
#import "../utils/aes-pair.typ": resolve-pair-defaults
#import "../utils/aes-resolve.typ": resolve-channel
#import "label-draw.typ": draw-segment, prepare-draw, row-centre
#import "../utils/stroke.typ": build-stroke
#import "../utils/typst-markup.typ": eval-as-markup
#import "../theme/theme.typ": (
  resolve-geom-colour, resolve-geom-defaults, resolve-geom-fill,
  resolve-geom-font,
)

#let spec = (
  reads: (
    "x",
    "y",
    "label",
    "colour",
    "fill",
    "alpha",
    "size",
    "nudge-x",
    "nudge-y",
  ),
  extents: none,
)

/// Boxed text label layer reading strings from the `label` aesthetic.
///
/// One boxed text block is drawn per row at the mapped `(x, y)`. The box takes its own fill, stroke, inset, and corner radius. Offsets are read from the `nudge-x` and `nudge-y` aesthetics: a number shifts in data units, a Typst length shifts in canvas units. Under `coord-flip`, `nudge-x` still moves along the user's x axis and `nudge-y` along the user's y axis, for both kinds of offset. Setting `segment: true` draws a connector back to the anchor that avoids the other label boxes of the same layer.
///
/// - mapping: Layer-specific aesthetic mapping built with `aes`. Must map `x`, `y`, and `label`. May map `nudge-x` and `nudge-y` for per-row offsets, in data units on a continuous scale and in level units on a discrete one.
/// - data: Layer-specific dataset, or a function applied to the plot data returning the layer frame. Falls back to the plot data when `none`.
/// - size: Text size (a Typst length).
/// - colour: Paint applied to both the box outline and the label text. `auto` resolves via the colour scale, falling back to the theme `ink` only when neither `colour` nor `fill` is set.
/// - font: Label font family. `auto` uses the theme `text` font, then the document font.
/// - fill: Box fill colour. `auto` resolves via the fill scale, falling back to the theme `paper` only when neither `colour` nor `fill` is set.
/// - stroke: Box outline thickness (a Typst length) or stroke dictionary; `none` disables the outline.
/// - alpha: Box and text opacity in `[0, 1]`. `auto` honours any mapped alpha aesthetic.
/// - inset: Padding between text and box border (a Typst length).
/// - radius: Corner radius of the box (a Typst length).
/// - anchor: CeTZ anchor (e.g., `"center"`, `"west"`) controlling placement.
/// - angle: Rotation applied to each label box (a Typst angle, e.g., `45deg`). Positive angles rotate anticlockwise about the anchor.
/// - segment: Draw a connector from each box back to its anchor point. When `true`, the connector is routed to avoid the AABBs of other boxes of the same layer; dropped when no L-bend clears the obstacles.
/// - segment-colour: Connector paint. `auto` inherits the theme `ink`.
/// - segment-stroke: Connector thickness (a Typst length).
/// - min-segment-length: Connectors shorter than this distance (canvas units, 1 = 1cm) are suppressed.
/// - arrow: Arrowhead spec built with `arrow`, drawn on the connector. `ends: "last"` (the default) marks the anchor end, `ends: "first"` the label end. `none` draws a plain connector.
/// - box-padding: Extra cm padding added around each measured box when routing connectors.
/// - repel: Repel boxes off each other (and off their anchor points) via an iterative force-based layout, ggrepel-style. Each box starts at its nudged position, so `nudge-x` and `nudge-y` still apply. Pair with `segment: true` to keep the visual link to each anchor. A repelled label stays inside the panel when the panel clips its geoms. The bound uses the measured label box plus `box-padding`, centred on its position, so a larger `box-padding` also moves labels in from the edge, and a label with another `anchor` or an `angle` can still reach past it. A label wider or taller than the panel sits on the middle of the panel on that axis.
/// - point-padding: Minimum clearance (cm) between a box and any anchor point when `repel` is on.
/// - max-iter: Maximum number of repulsion iterations.
/// - force-pull: Strength of the spring pull that keeps each box near its nudged position, or near its anchor without a nudge.
/// - force-push: Strength of the repulsion between overlapping boxes.
/// - force-segment: Strength of the penalty that pushes a box off another label's connector path.
/// - seed: Random seed for the small initial jitter applied to coincident anchors.
/// - stat: Statistical transform name. Usually `"identity"`.
/// - position: Position adjustment name. Usually `"identity"`; pass `"nudge"` to shift labels off their points, or `position-stack(vjust: 0.5)` to centre them in stacked segments.
/// - key: Legend glyph override built with a `draw-key-*` helper. `auto` picks the default for the geom.
/// - inherit-aes: Whether to merge the plot-level mapping into this layer's mapping.
///
/// Returns: Layer dictionary consumed by `plot`.
///
/// See also: `geom-text`, `aes`.
///
/// Default boxed labels nudged above their points.
///
/// ```typst
/// #let d = (
///   (x: 1, y: 2, name: "a"),
///   (x: 2, y: 4, name: "b"),
///   (x: 3, y: 3, name: "c"),
/// )
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y", label: "name"),
///   layers: (
///     geom-point(size: 2pt),
///     geom-label(mapping: aes(nudge-y: 0.25cm)),
///   ),
///   scales: scales(y: scale-continuous(expand: 15%)),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Customise `fill`, `stroke`, and `radius` to match a coloured callout style.
///
/// ```typst
/// #let d = (
///   (x: 1, y: 2, name: "alpha"),
///   (x: 2, y: 4, name: "beta"),
///   (x: 3, y: 3, name: "gamma"),
/// )
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y", label: "name"),
///   layers: (
///     geom-label(
///       mapping: aes(nudge-y: 0.3cm),
///       fill: rgb("#fff7e6"),
///       colour: rgb("#cc7a00"),
///       stroke: 0.6pt,
///       radius: 3pt,
///       inset: 4pt,
///     ),
///   ),
///   scales: scales(y: scale-continuous(expand: 15%)),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let geom-label(
  mapping: none,
  data: none,
  size: 8pt,
  colour: auto,
  font: auto,
  fill: auto,
  stroke: 0.4pt,
  alpha: auto,
  inset: 2pt,
  radius: 1pt,
  anchor: "center",
  angle: 0deg,
  segment: false,
  segment-colour: auto,
  segment-stroke: 0.4pt,
  min-segment-length: 0.05,
  arrow: none,
  box-padding: 0.05,
  repel: false,
  point-padding: 0.05,
  max-iter: 100,
  force-pull: 0.1,
  force-push: 0.2,
  force-segment: 0.3,
  seed: 0,
  stat: "identity",
  position: "identity",
  key: auto,
  inherit-aes: true,
  ..args,
) = {
  let scope = args.named().at("_scope", default: "geom-label")
  assert-position(scope, position)
  assert-alpha(scope, alpha)
  if segment-colour != auto {
    assert-paint(scope, "segment-colour", segment-colour)
  }
  assert-anchor(scope, anchor)
  assert-arrow(scope, arrow)
  make-layer(
    "label",
    scope: scope,
    mapping: mapping,
    data: data,
    params: (
      size: size,
      colour: colour,
      font: font,
      fill: fill,
      stroke: stroke,
      alpha: alpha,
      inset: inset,
      radius: radius,
      anchor: anchor,
      angle: angle,
      segment: segment,
      segment-colour: segment-colour,
      segment-stroke: segment-stroke,
      min-segment-length: min-segment-length,
      arrow: arrow,
      box-padding: box-padding,
      repel: repel,
      point-padding: point-padding,
      max-iter: max-iter,
      force-pull: force-pull,
      force-push: force-push,
      force-segment: force-segment,
      seed: seed,
    )
      + split-aes-params(scope, args, spec.reads),
    stat: stat,
    position: position,
    key: key,
    inherit-aes: inherit-aes,
  )
}

#let draw(layer, ctx) = {
  let mapping = (ctx.resolve-mapping)(layer)
  let data = (ctx.resolve-data)(layer)
  if mapping == none or mapping.at("x", default: none) == none { return }
  if mapping.at("y", default: none) == none { return }
  let const-label = layer.params.at("label", default: none)
  let use-const = const-label != none
  let label-col = mapping.at("label", default: none)
  if not use-const and label-col == none { return }
  let x-trained = ctx.trained.at("x", default: none)
  let y-trained = ctx.trained.at("y", default: none)
  if x-trained == none or y-trained == none { return }

  let g-defaults = resolve-geom-defaults(ctx.theme)
  let theme-colour = resolve-geom-colour(g-defaults)
  // Per-call `font` wins; `auto`/`none` falls back to the theme default. A
  // `none` outcome keeps the document font by omitting the `text(font: ...)` arg.
  let font-pick = resolve-geom-font(layer.params.font, g-defaults.font)
  let font-args = if font-pick != none { (font: font-pick) } else { (:) }
  let (default-colour, default-fill) = resolve-pair-defaults(
    layer,
    mapping,
    theme-colour,
    resolve-geom-fill(g-defaults, role: "paper"),
  )
  let label-typst = layer
    .at("typst-marks", default: (:))
    .at("label", default: false)
  let state = prepare-draw(layer, ctx, mapping, data, theme-colour)

  for (idx, row) in data.enumerate() {
    let centre = row-centre(state, ctx, mapping, idx, row)
    if centre == none { continue }
    let label = if use-const { const-label } else {
      row.at(label-col, default: none)
    }
    if label == none { continue }
    if label-typst { label = eval-as-markup(label) }
    // Resolve text colour with `theme-colour` as the unconditional fallback so
    // the label stays visible even when the exclusive-default rule suppresses
    // the box outline; the outline follows `default-colour` and is dropped
    // when only `fill` is set.
    let text-paint = resolve-channel(
      "colour",
      layer.params,
      mapping,
      ctx,
      row,
      theme-colour,
    )
    let box-fill = resolve-channel(
      "fill",
      layer.params,
      mapping,
      ctx,
      row,
      default-fill,
    )
    let stroke-spec = if default-colour == none {
      none
    } else {
      build-stroke(layer.params.stroke, text-paint)
    }
    let text-size = resolve-channel(
      "size",
      layer.params,
      mapping,
      ctx,
      row,
      layer.params.size,
    )
    let body = box(
      fill: box-fill,
      stroke: stroke-spec,
      inset: layer.params.inset,
      radius: layer.params.radius,
      text(size: text-size, fill: text-paint, ..font-args)[#label],
    )
    if state.segment-on {
      draw-segment(idx, state.placements.at(idx), state.aabbs, state.seg-cfg)
    }
    cetz.draw.content(
      centre,
      body,
      anchor: layer.params.anchor,
      angle: layer.params.angle,
    )
  }
}
