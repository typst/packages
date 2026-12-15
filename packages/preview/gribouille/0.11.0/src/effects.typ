///! Layer effects: a drop shadow under any layer, and a halo under lines and text.
///!
///! \@with-shadow and \@with-halo tag a layer record. The panel draw reads the
///! `shadow` tag through `shadow-pass`, and the line and text geoms read the
///! `halo` tag through `layer-halo`.

#import "deps.typ": cetz
#import "utils/errors.typ": (
  assert-alpha, assert-nonnegative-length, assert-paint, fail, fail-type,
)
#import "theme/theme.typ": resolve-geom-defaults
#import "utils/late-binding.typ": after-scale-source, is-after-scale
#import "utils/aes-pair.typ": aes-set

#let HALO-GEOMS = ("line", "path", "step", "segment", "text")

// Paints that a geom draws besides `colour` and `fill`, turned to the shadow
// paint when the layer sets them.
#let _SECONDARY-PAINTS = ("outlier-colour", "segment-colour")

#let _tag(scope, layers, key, value, check: none) = {
  let tag(layer) = {
    if type(layer) != dictionary or layer.at("kind", default: none) != "layer" {
      fail-type(scope, "layers", layer, "a layer or an array of layers")
    }
    if check != none { check(layer) }
    layer.insert(key, value)
    layer
  }
  if type(layers) == array { layers.map(tag) } else { tag(layers) }
}

#let _assert-offset(scope, name, value) = {
  if type(value) != length or value.em != 0 {
    fail-type(scope, name, value, "an absolute length such as `1pt`")
  }
}

/// Draw a drop shadow under a layer.
///
/// The shadow is a copy of the layer, offset by `dx` and `dy` and drawn just before it in one paint, so each layer's shadow falls on the layers drawn before it. The copy keeps the shapes of the layer: a hollow mark casts a hollow shadow. The shadow is vector output, with no blur. Each mark of the copy carries `alpha` on its own, so where marks overlap, or where a mark has both a fill and an outline, the shadow is darker. Where only one of `colour` and `fill` is set or mapped, the shadow paints only that one. The content of a label from `geom-typst` keeps the paint it sets itself. The legend keys do not show the shadow.
///
/// *Experimental.*
///
/// - layers: A layer, or an array of layers. An array comes back as an array: spread it into `layers:` with `..`.
/// - dx: Horizontal offset (an absolute length). Positive moves the shadow right.
/// - dy: Vertical offset (an absolute length). Positive moves the shadow down, as with Typst's `move`.
/// - colour: Shadow paint. `auto` uses the theme `ink`.
/// - alpha: Shadow opacity in `[0, 1]`. `auto` keeps the opacity of the layer; `none` draws the shadow opaque.
///
/// Returns: The layer, or the array of layers, tagged with the shadow.
///
/// See also: `with-halo`.
///
/// Bars with a soft shadow.
///
/// ```typst
/// #plot(
///   data: ((x: "a", y: 3), (x: "b", y: 5), (x: "c", y: 4)),
///   mapping: aes(x: "x", y: "y"),
///   layers: (with-shadow(geom-col(width: 0.6), dx: 2pt, dy: 2pt),),
///   width: 10cm,
///   height: 5cm,
/// )
/// ```
#let with-shadow(
  layers,
  dx: 0.6pt,
  dy: 0.6pt,
  colour: auto,
  alpha: 0.35,
) = {
  let scope = "with-shadow"
  _assert-offset(scope, "dx", dx)
  _assert-offset(scope, "dy", dy)
  if colour != auto { assert-paint(scope, "colour", colour) }
  assert-alpha(scope, alpha)
  _tag(
    scope,
    layers,
    "shadow",
    (dx: dx, dy: dy, colour: colour, alpha: alpha),
  )
}

/// Draw a halo under the lines or the text of a layer.
///
/// The halo is a casing: each line, or each label, is drawn first in the halo paint and wider by `width` on each side, then drawn as usual on top. The casing sits right under its own mark, so where two lines of the layer cross, the line on top shows a gap on both sides. The casing is solid, also under a dashed line, so it fills the gaps between the dashes.
///
/// A halo applies to `geom-line`, `geom-path`, `geom-step`, `geom-segment` and `geom-text`, and to the geoms that draw through them: the lines of `geom-freqpoly`, `geom-contour`, `geom-density-2d`, `geom-quantile` and `geom-qq-line`. Arrowheads and text connectors draw without a casing. The legend keys do not show the halo.
///
/// *Experimental.*
///
/// - layers: A layer, or an array of layers. An array comes back as an array: spread it into `layers:` with `..`.
/// - colour: Halo paint. `auto` uses the theme `paper`, the background colour.
/// - width: Width of the halo on each side of the mark (an absolute length).
///
/// Returns: The layer, or the array of layers, tagged with the halo.
///
/// See also: `with-shadow`.
///
/// Labels kept readable over a dense layer.
///
/// ```typst
/// #plot(
///   data: range(0, 9).map(i => range(0, 5).map(j => (x: i, y: j))).flatten(),
///   mapping: aes(x: "x", y: "y"),
///   layers: (
///     geom-point(size: 4pt, colour: gray),
///     with-halo(geom-text(
///       data: ((x: 2, y: 3, lab: "north"), (x: 6, y: 1, lab: "south")),
///       mapping: aes(label: "lab"),
///       size: 14pt,
///     )),
///   ),
///   width: 10cm,
///   height: 5cm,
/// )
/// ```
#let with-halo(layers, colour: auto, width: 1pt) = {
  let scope = "with-halo"
  if colour != auto { assert-paint(scope, "colour", colour) }
  assert-nonnegative-length(scope, "width", width)
  let check(layer) = {
    if layer.name not in HALO-GEOMS {
      fail(
        scope,
        "only a layer that draws lines or text takes a halo; got a layer that draws "
          + repr(layer.name),
        hint: "Wrap a geom-line, geom-path, geom-step, geom-segment or geom-text layer.",
      )
    }
  }
  _tag(scope, layers, "halo", (colour: colour, width: width), check: check)
}

/// The copy of a layer that the panel draws as its shadow.
///
/// - layer: Layer record tagged by `with-shadow`.
/// - theme: Resolved theme, read for the `ink` fallback paint.
/// - mapping: The resolved mapping of the layer. When it or the parameters set only one of `colour` and `fill`, the copy paints only that one, the way a point with only a colour stays hollow.
///
/// Returns: The layer with its paints pinned to the shadow paint, the shadow opacity, and no shadow or halo tag.
#let shadow-layer(layer, theme, mapping: none) = {
  let shadow = layer.shadow
  let paint = if shadow.colour == auto {
    resolve-geom-defaults(theme).ink
  } else { shadow.colour }
  let colour-set = aes-set(layer, mapping, "colour")
  let fill-set = aes-set(layer, mapping, "fill")
  let params = layer.params
  for (key, drop) in (
    ("colour", fill-set and not colour-set),
    ("fill", colour-set and not fill-set),
  ) {
    let value = if drop or params.at(key, default: auto) == none { none } else {
      paint
    }
    params.insert(key, value)
  }
  for key in _SECONDARY-PAINTS {
    if params.at(key, default: none) != none { params.insert(key, paint) }
  }
  if shadow.alpha != auto { params.insert("alpha", shadow.alpha) }
  layer.params = params
  layer.remove("shadow")
  layer.remove("halo", default: none)
  layer
}

/// The layer and the draw context of the shadow pass of a layer.
///
/// - layer: Layer record tagged by `with-shadow`.
/// - ctx: The draw context of the panel.
///
/// Returns: Dict with the shadow `layer` and its `ctx`. The context resolves the mapping without any `after-scale` paint, which would recolour the pinned shadow paint; a staged paint keeps its source column, so the copy groups its rows the way the layer does.
#let shadow-pass(layer, ctx) = {
  let mapping = (ctx.resolve-mapping)(layer)
  let shadow = shadow-layer(layer, ctx.theme, mapping: mapping)
  if mapping != none {
    for key in ("colour", "fill") {
      let spec = mapping.at(key, default: none)
      if not is-after-scale(spec) { continue }
      let source = after-scale-source(spec)
      if source == none { mapping.remove(key) } else {
        mapping.insert(key, source)
      }
    }
  }
  ctx.resolve-mapping = _ => mapping
  (layer: shadow, ctx: ctx)
}

/// The resolved halo of a layer.
///
/// - layer: Layer record, tagged or not by `with-halo`.
/// - theme: Resolved theme, read for the `paper` fallback paint.
///
/// Returns: `none` for a layer without a halo, else a dict with the halo `paint` and `width`.
#let layer-halo(layer, theme) = {
  let halo = layer.at("halo", default: none)
  if halo == none { return none }
  let paint = if halo.colour == auto {
    resolve-geom-defaults(theme).paper
  } else { halo.colour }
  (paint: paint, width: halo.width)
}

/// Draw the casing of a line: the line in the halo paint, wider by the halo width on each side, with round caps and joins. Draws nothing without a halo.
///
/// - pts: Canvas points of the line.
/// - halo: The resolved halo, from `layer-halo`, or `none`.
/// - thickness: Thickness of the line the casing sits under.
#let draw-casing(pts, halo, thickness) = {
  if halo == none { return }
  cetz.draw.line(
    ..pts,
    stroke: (
      paint: halo.paint,
      thickness: thickness + 2 * halo.width,
      cap: "round",
      join: "round",
    ),
  )
}
