///! Custom theme builder.
///!
///! `theme` accepts per-element overrides via named arguments. Keys can be
///! either low-level fields (same names as the internal `default-theme`) or
///! structured element records from \@element-text, \@element-line,
///! \@element-tick, \@element-rect, and \@element-blank.
///!
///! Base element keys (`text`, `line`, `rect`) set inherited parent fields:
///! specific child keys (e.g., `axis-text`) take priority at render time.

#import "elements.typ": element-geom
#import "../utils/colour.typ": colour-mix
#import "../utils/errors.typ": assert-colour, fail, fail-type
#import "../utils/palette.typ": default-discrete
#import "../utils/margin.typ": (
  resolve-margin-side-cm, resolve-margin-side-rel-cm,
)

#let _surface-parent = {
  let out = (
    "axis-text": "text",
    "axis-title": "text",
    "legend-text": "text",
    "legend-title": "text",
    "legend-subtitle": "legend-title",
    "strip-text": "text",
    "plot-title": "text",
    "plot-subtitle": "text",
    "plot-caption": "text",
    "plot-tag": "text",
    "panel-grid": "line",
    "axis-line": "line",
    "axis-ticks": "line",
    "legend-ticks": "line",
    "legend-line": "line",
    "panel-background": "rect",
    "plot-background": "rect",
    "strip-background": "rect",
    "legend-background": "rect",
    "legend-bar": "rect",
  )
  // Each axis family gains per-axis (-x, -y) and per-side (-x-bottom, -x-top,
  // -y-left, -y-right) variants that cascade up to their family.
  for fam in ("axis-text", "axis-title", "axis-line", "axis-ticks") {
    out.insert(fam + "-x", fam)
    out.insert(fam + "-y", fam)
    out.insert(fam + "-x-bottom", fam + "-x")
    out.insert(fam + "-x-top", fam + "-x")
    out.insert(fam + "-y-left", fam + "-y")
    out.insert(fam + "-y-right", fam + "-y")
  }
  // Panel grid splits into major/minor weights, each with a per-axis (-x, -y)
  // variant. Gridlines span the panel, so there are no per-side variants.
  out.insert("panel-grid-major", "panel-grid")
  out.insert("panel-grid-minor", "panel-grid")
  for weight in ("panel-grid-major", "panel-grid-minor") {
    out.insert(weight + "-x", weight)
    out.insert(weight + "-y", weight)
  }
  // Minor tick marks (log sub-decade ticks) inherit the major `axis-ticks`
  // record and gain a per-axis variant, mirroring `panel-grid-minor`. They are
  // drawn on the primary edge only, so there are no per-side variants.
  out.insert("axis-ticks-minor", "axis-ticks")
  out.insert("axis-ticks-minor-x", "axis-ticks-minor")
  out.insert("axis-ticks-minor-y", "axis-ticks-minor")
  // Mid ticks parent to `axis-ticks`, not to the minors: a relative length
  // compounds down the chain, so parenting them to the minors would resolve
  // shorter than the tier they are meant to outrank.
  out.insert("axis-ticks-mid", "axis-ticks")
  out.insert("axis-ticks-mid-x", "axis-ticks-mid")
  out.insert("axis-ticks-mid-y", "axis-ticks-mid")
  out
}

// Resolve a child relative field (`size`, `stroke`, `length`) against the
// nearest resolved ancestor `base`. An absolute length wins outright; a ratio
// scales the ancestor (length -> absolute, ratio -> compounded ratio); with no
// ancestor value the ratio is kept and deferred to the surface resolver
// (`_text-style`, `_line-stroke`, `_rect-style`, `_tick-length`).
#let _merge-size(base, top) = {
  if type(top) != ratio { return top }
  if base == none { return top }
  base * (top / 100%)
}

// Fields whose ratios scale the inherited ancestor value instead of replacing
// it. Every other field replaces outright when the child sets it.
#let _relative-fields = ("size", "stroke", "length")

#let _merge-element(base, top) = {
  let out = base
  for (k, v) in top.pairs() {
    if k == "kind" { continue }
    if v == none { continue }
    if _relative-fields.contains(k) {
      out.insert(k, _merge-size(base.at(k, default: none), v))
      continue
    }
    out.insert(k, v)
  }
  if top.at("kind", default: none) != none {
    out.insert("kind", top.kind)
  }
  out
}

/// Resolve a surface's element record by walking its inheritance chain root-to-leaf and merging in order.
///
/// The cascade follows `_surface-parent` to the root, then merges each populated record back down so the most specific surface wins. Returns a dict shaped like the underlying element constructor, with `kind` set to the most specific element kind in the cascade. Fields not set anywhere remain `none`; the renderer is responsible for hardcoded fallbacks (e.g., colour → `theme.ink`).
///
/// - theme: Merged theme dictionary.
/// - surface: Surface key, e.g., `"axis-text-x-bottom"`, `"panel-grid"`.
///
/// Returns: Element record with cascaded fields.
#let resolve-element(theme, surface) = {
  let chain = ()
  let cur = surface
  while cur != none {
    chain.push(cur)
    cur = _surface-parent.at(cur, default: none)
  }
  let merged = (:)
  for key in chain.rev() {
    let rec = theme.at(key, default: none)
    if rec != none { merged = _merge-element(merged, rec) }
  }
  merged
}

/// Report whether the theme sets a record on `surface` itself or on any surface between it and `until`, exclusive.
///
/// Tells a deliberate override apart from a value the surface only inherits from a shared ancestor, so a renderer can treat the two differently.
///
/// - theme: Merged theme dictionary.
/// - surface: Leaf surface key, e.g., `"panel-grid-major-y"`.
/// - until: Ancestor key the walk stops before, e.g., `"panel-grid"`.
///
/// Returns: Boolean.
#let surface-set-below(theme, surface, until) = {
  let cur = surface
  while cur != none and cur != until {
    if theme.at(cur, default: none) != none { return true }
    cur = _surface-parent.at(cur, default: none)
  }
  false
}

// Empty layer-default record reused whenever the theme has no `geom` slot
// or carries a non-element-geom record (theme drift, partial user theme).
// Hoisted to module scope so per-render lookups don't re-allocate it.
#let _EMPTY-GEOM-DEFAULTS = element-geom()

// Tint amount for the bar/area/rect/tile-family body fill: a muted grey mix
// of the resolved `ink` and `paper` roles (`0.35` matches `grey35`).
// \@internal
#let fill-tint-amount = 0.35

// \@internal
#let default-stroke-thickness = 0.5pt

// Terminal fallback for a tick surface whose cascade sets no `length`, e.g. an
// `element-line` passed to `axis-ticks`.
// \@internal
#let default-tick-length = 0.1cm

// Single source of truth for default inheritance. Per field, the element-geom
// slot wins first (applied in resolve-geom-defaults); if unset, each source is
// tried in order and the first non-`none` result is used.
// Fields absent here carry NO inheritance by design: fill/colour are global
// overrides (`none` = no default); linewidth inherits only its slot, the
// terminal fallback being supplied per-consumer by resolve-geom-linewidth.
// \@internal
#let _geom-default-cascade = (
  ink: (theme => theme.at("ink", default: none), theme => black),
  paper: (theme => theme.at("paper", default: none), theme => white),
  accent: (theme => theme.at("accent", default: none), theme => rgb("#3366FF")),
  font: (theme => resolve-element(theme, "text").at("font", default: none),),
)

/// Resolve `theme.geom` to a fully-resolved layer-defaults dict.
///
/// Returns the shape produced by `element-geom`. Inheritance is declared once in `_geom-default-cascade`: for each listed field the `element-geom` slot wins first, then the theme-level scalar / document value, then a hard fallback. So `ink` / `paper` / `accent` are always concrete; `font` may be `none` (the geom then omits the `text(font: ...)` argument). The fall-through to an empty record keeps rendering robust when a partial user theme drops the `geom` key. `fill` / `colour` / `linewidth` are not in the cascade and stay as their slot value (or `none`); `resolve-geom-colour`, `resolve-geom-fill` and `resolve-geom-linewidth` consume the result.
///
/// - theme: Merged theme dictionary.
///
/// Returns: Element-geom record (always present; cascade fields resolved).
#let resolve-geom-defaults(theme) = {
  let g = theme.at("geom", default: none)
  if g == none or g.at("kind", default: none) != "element-geom" {
    g = _EMPTY-GEOM-DEFAULTS
  }
  for (field, sources) in _geom-default-cascade {
    if g.at(field, default: none) != none { continue }
    for src in sources {
      let v = src(theme)
      if v != none {
        g.insert(field, v)
        break
      }
    }
  }
  g
}

/// Fail unless `palette` is a non-empty array of colours.
///
/// - scope: Public function that took the palette, e.g., `"theme"`.
/// - palette: The value to check.
#let assert-palette(scope, palette) = {
  if type(palette) != array or palette.len() == 0 {
    fail-type(
      scope,
      "palette",
      palette,
      "a non-empty array of colours, or `auto` for the library default",
      hint: "Pass e.g. "
        + scope
        + "(palette: (rgb(\"#e94c3d\"), rgb(\"#1f7a8c\"))).",
    )
  }
}

/// Resolve the theme's default palette for discrete colour / fill scales.
///
/// `auto` (and a partial theme missing the key) yields the library default, Okabe-Ito. An array is used as-is and becomes the render context's fallback, which a scale's own `palette:` still overrides through `spec-palette`. A `none` theme means no theme at all, so it takes the library default too; the per-layer stat paths run themeless.
///
/// - theme: Merged theme dictionary, or `none`.
///
/// Returns: A non-empty array of colours.
#let resolve-theme-palette(theme) = {
  if theme == none { return default-discrete }
  let p = theme.at("palette", default: auto)
  if p == auto or p == none { return default-discrete }
  assert-palette("theme", p)
  p
}

/// Resolve a text geom's font from its per-layer value and the theme default.
///
/// The per-layer `font` wins unless it is `auto` or `none`, in which case the theme default applies (itself possibly `none`). A `none` result tells the consumer to omit the `text(font: ...)` argument so the document font is kept.
///
/// - layer-font: Per-layer `font` parameter (`auto` when unset).
/// - default-font: Theme default font from `resolve-geom-defaults` (`none` when unset).
///
/// Returns: A font family string, or `none` to keep the document font.
#let resolve-geom-font(layer-font, default-font) = {
  if layer-font not in (auto, none) { layer-font } else { default-font }
}

/// Resolve a geom's default stroke/text colour.
///
/// `element-geom.colour` always wins (the global colour override). Otherwise the geom's colour role selects the resolved field: `"ink"` for almost every geom, `"accent"` for `geom-smooth`. Pass `role: none` for filled geoms that draw no outline by default (bar/area/ribbon/rect/tile/hex) so the absence of an outline survives until the user maps `colour` or pins `element-geom.colour`.
///
/// - defaults: Element-geom record from `resolve-geom-defaults`.
/// - role: Colour role key: `"ink"`, `"accent"`, or `none`.
///
/// Returns: A colour or `none`.
#let resolve-geom-colour(defaults, role: "ink") = {
  let v = defaults.at("colour", default: none)
  if v != none { return v }
  if role == none { return none }
  if role == "ink" or role == "accent" { return defaults.at(role) }
  fail("resolve-geom-colour", "unknown role " + repr(role))
}

/// Resolve a geom's default body fill.
///
/// `element-geom.fill` always wins (the global fill override). Otherwise the geom's fill role selects from the resolved record:
///
/// - `"tint"`: `colour-mix(ink, paper, fill-tint-amount)` for the bar / area / rect / tile family;
/// - `"paper"`: the paper role (`geom-boxplot`, `geom-crossbar`, `geom-point`, `geom-label`);
/// - `"ink"`: the ink role (`geom-dotplot`);
/// - `none`: no default fill (`geom-density`), so the absence of a fill survives until the user maps `fill` or pins `element-geom.fill`.
///
/// - defaults: Element-geom record from `resolve-geom-defaults`.
/// - role: Fill role key: `"tint"`, `"paper"`, `"ink"`, or `none`.
///
/// Returns: A colour or `none`.
#let resolve-geom-fill(defaults, role: "tint") = {
  let v = defaults.at("fill", default: none)
  if v != none { return v }
  if role == none { return none }
  if role == "tint" {
    return colour-mix(defaults.ink, defaults.paper, fill-tint-amount)
  }
  if role == "paper" or role == "ink" { return defaults.at(role) }
  fail("resolve-geom-fill", "unknown role " + repr(role))
}

/// Resolve the geom `linewidth` default: `element-geom.linewidth` if set, else the caller-supplied `fallback` (`default-stroke-thickness` by default).
///
/// - defaults: Element-geom record from `resolve-geom-defaults`.
/// - fallback: Length returned when the slot is unset.
///
/// Returns: A length.
#let resolve-geom-linewidth(defaults, fallback: default-stroke-thickness) = {
  let v = defaults.at("linewidth", default: none)
  if v != none { v } else { fallback }
}

// Sentinel shared by text and rect element normalisation; every side `auto`
// so the consumption site supplies its own fallback.
#let _empty-margin = (
  kind: "margin",
  top: auto,
  right: auto,
  bottom: auto,
  left: auto,
)

#let _zero-margin-cm = (top: 0.0, right: 0.0, bottom: 0.0, left: 0.0)

// Resolve a normalised margin record to per-side cm floats. Top / bottom
// reference `ref-h`; left / right reference `ref-w`; both are cm floats
// used as the `100%` denominator for `ratio` / `relative` sides. Absolute
// and em values ignore the references and resolve against `size-pt`.
#let _margin-to-cm(margin, ref-w, ref-h, size-pt) = (
  top: resolve-margin-side-rel-cm(margin.top, ref-h, size-pt: size-pt),
  right: resolve-margin-side-rel-cm(margin.right, ref-w, size-pt: size-pt),
  bottom: resolve-margin-side-rel-cm(margin.bottom, ref-h, size-pt: size-pt),
  left: resolve-margin-side-rel-cm(margin.left, ref-w, size-pt: size-pt),
)

// Look up the theme's base text size in pt; falls back to 9 when the
// `text` surface is absent (partial user theme) or carries a ratio size
// (the base text is expected absolute; a ratio there has no anchor here).
#let _theme-size-pt(theme) = {
  let text-el = theme.at("text", default: none)
  if type(text-el) == dictionary {
    let size = text-el.at("size", default: none)
    if type(size) == length { return size / 1pt }
  }
  9
}

// Normalise a `margin` field to the four-side dict shape the renderer
// expects. Accepts `none`, a `margin(...)` record, or any other value
// (treated as `none`). Missing sides default to `auto`.
#let _normalise-margin(value) = {
  if (
    value == none
      or type(value) != dictionary
      or value.at("kind", default: none) != "margin"
  ) {
    return _empty-margin
  }
  (
    kind: "margin",
    top: value.at("top", default: auto),
    right: value.at("right", default: auto),
    bottom: value.at("bottom", default: auto),
    left: value.at("left", default: auto),
  )
}

/// Resolve a text surface into a flat dict ready for `text(...)` arguments.
///
/// - theme: Merged theme dictionary.
/// - surface: Text surface key, e.g., `"axis-text"`.
///
/// Returns: Dict with `size`, `fill`, `weight`, `font`, `typst`, `margin`, `align`.
#let _text-style(theme, surface) = {
  let el = resolve-element(theme, surface)
  let blank = el.at("kind", default: none) == "element-blank"
  let colour = el.at("colour", default: none)
  let weight = el.at("weight", default: none)
  (
    // `element-blank()` collapses the surface: a `0pt` size makes every
    // consumer that gates on `size > 0pt` skip both ink and reserved space.
    // A ratio that survived the cascade (no absolute ancestor) resolves
    // against the 9pt fallback so every consumer reads a concrete length.
    size: if blank { 0pt } else {
      let raw = el.at("size", default: 9pt)
      if type(raw) == ratio { 9pt * (raw / 100%) } else { raw }
    },
    fill: if colour != none { colour } else { theme.ink },
    weight: if weight != none { weight } else { "regular" },
    // `none` when unset; consumers omit the `text(font: ...)` argument so the
    // document font is kept. Cascades up the surface chain like every field.
    font: el.at("font", default: none),
    typst: el.at("kind", default: none) == "element-typst",
    margin: _normalise-margin(el.at("margin", default: none)),
    // `none` when unset; each draw site applies its per-surface default.
    align: el.at("align", default: none),
    // `none` when unset; text surfaces rotate their drawn content by this
    // angle, and axis-text feeds it as the tick-label angle default.
    angle: el.at("angle", default: none),
  )
}

/// Build the base `text(...)` argument dict for a resolved text style, threading the font only when one is set (Typst's `font` rejects `none`). Spread into `text(..., body)` and merge with per-site extras.
///
/// - style: Resolved text-style dict from `_text-style`.
///
/// Returns: Dict with `size`, `fill`, `weight`, and `font` when set.
#let _text-args(style) = {
  let args = (size: style.size, fill: style.fill, weight: style.weight)
  if style.font != none { args.insert("font", style.font) }
  args
}

/// Resolve a line surface into a stroke dict, or `none` for `element-blank`.
///
/// - theme: Merged theme dictionary.
/// - surface: Line surface key, e.g., `"panel-grid"`.
/// - fallback-colour: Colour used when neither surface nor parent set one.
///
/// Returns: Stroke dict `(paint, thickness)`, or `none` to skip drawing.
#let _line-stroke(theme, surface, fallback-colour: none) = {
  let el = resolve-element(theme, surface)
  if el.at("kind", default: none) == "element-blank" { return none }
  let colour = el.at("colour", default: none)
  let thickness = el.at("stroke", default: none)
  // A ratio that survived the cascade (no absolute ancestor stroke) resolves
  // against the default thickness so the consumer reads a concrete length.
  if type(thickness) == ratio {
    thickness = default-stroke-thickness * (thickness / 100%)
  }
  if thickness == 0pt { return none }
  let paint = if colour != none {
    colour
  } else if fallback-colour != none {
    fallback-colour
  } else { theme.ink }
  (
    paint: paint,
    thickness: if thickness != none { thickness } else {
      default-stroke-thickness
    },
  )
}

/// Resolve a tick surface into the mark length, or `0cm` for `element-blank`.
///
/// A blank surface draws no mark and reserves no depth, so hiding ticks is a single switch: `axis-ticks: element-blank()`. A ratio that survived the cascade (no absolute ancestor length) resolves against `default-tick-length`, which is also the fallback when no level sets `length` (an `element-line` passed to `axis-ticks`).
///
/// - theme: Merged theme dictionary.
/// - surface: Tick surface key, e.g., `"axis-ticks-x-bottom"`.
///
/// Returns: Tick mark length as an absolute Typst length.
#let _tick-length(theme, surface) = {
  let el = resolve-element(theme, surface)
  if el.at("kind", default: none) == "element-blank" { return 0cm }
  let len = el.at("length", default: none)
  if len == none { return default-tick-length }
  if type(len) == ratio { return default-tick-length * (len / 100%) }
  len
}

/// Longest tick a primary axis edge can draw, across every tier.
///
/// The axis band reserves depth from this rather than from the major ticks alone, so a theme that lengthens a sub-decade tier past the major one still has room for it. The cartesian counterpart of the radial `reach`.
///
/// - theme: Merged theme dictionary.
/// - side: Tick surface suffix of the primary edge, e.g., `"x-bottom"`.
/// - axis: `"x"` or `"y"`; the sub-decade tiers have no per-side variant.
///
/// Returns: Tick mark length as an absolute Typst length.
#let tick-reach(theme, side, axis) = calc.max(
  _tick-length(theme, "axis-ticks-" + side),
  _tick-length(theme, "axis-ticks-mid-" + axis),
  _tick-length(theme, "axis-ticks-minor-" + axis),
)

/// Resolve a rect surface into a fill colour, outline stroke, and per-side cm margins. `inset-cm` is consumed by cetz draw sites (positive values grow the painted rectangle outward from its natural bound as inner padding); `%` / `relative` sides reference the rect's own natural dimension (`inset-ref-w` / `inset-ref-h`), so a 5% inset on a 5cm-wide panel paints 0.25cm of breathing room and never overflows onto a neighbour. `outset-cm` is consumed by layout reservation upstream of the cetz canvas (positive values reserve outer whitespace eaten from the panel canvas); `%` / `relative` sides reference the plot canvas (`outset-ref-w` / `outset-ref-h`). Raw `inset` / `outset` `margin` records are also exposed for plot-background, which maps them onto Typst `block(inset:)` / `pad()`.
///
/// - theme: Merged theme dictionary.
/// - surface: Rect surface key, e.g., `"panel-background"`.
/// - fallback-fill: Fill used when neither surface nor parent sets one.
/// - fallback-colour: Outline paint used when only a thickness is set.
/// - inset-ref-w: Horizontal reference for `inset` `%` sides; should be the rect's own natural width in cm. Defaults to `0`.
/// - inset-ref-h: Vertical reference for `inset` `%` sides; should be the rect's own natural height in cm. Defaults to `0`.
/// - outset-ref-w: Horizontal reference for `outset` `%` sides; should be the plot canvas width in cm. Defaults to `0`.
/// - outset-ref-h: Vertical reference for `outset` `%` sides; should be the plot canvas height in cm. Defaults to `0`.
///
/// Returns: Dict `(fill, stroke, inset-cm, outset-cm, inset, outset)`.
#let _rect-style(
  theme,
  surface,
  fallback-fill: none,
  fallback-colour: none,
  inset-ref-w: 0,
  inset-ref-h: 0,
  outset-ref-w: 0,
  outset-ref-h: 0,
) = {
  let el = resolve-element(theme, surface)
  let inset = _normalise-margin(el.at("inset", default: none))
  let outset = _normalise-margin(el.at("outset", default: none))
  // Default cascade leaves both records empty; skip cm resolution and the
  // `theme.text.size` lookup in that hot path.
  let inset-cm = if inset == _empty-margin {
    _zero-margin-cm
  } else {
    _margin-to-cm(inset, inset-ref-w, inset-ref-h, _theme-size-pt(theme))
  }
  let outset-cm = if outset == _empty-margin {
    _zero-margin-cm
  } else {
    _margin-to-cm(outset, outset-ref-w, outset-ref-h, _theme-size-pt(theme))
  }
  if el.at("kind", default: none) == "element-blank" {
    return (
      fill: none,
      stroke: none,
      inset-cm: inset-cm,
      outset-cm: outset-cm,
      inset: inset,
      outset: outset,
    )
  }
  let fill = el.at("fill", default: none)
  let colour = el.at("colour", default: none)
  let thickness = el.at("stroke", default: none)
  // A ratio that survived the cascade (no absolute ancestor stroke) resolves
  // against the default thickness so the consumer reads a concrete length.
  if type(thickness) == ratio {
    thickness = default-stroke-thickness * (thickness / 100%)
  }
  let stroke = if thickness == 0pt or (colour == none and thickness == none) {
    none
  } else {
    let paint = if colour != none {
      colour
    } else if fallback-colour != none {
      fallback-colour
    } else { theme.ink }
    (
      paint: paint,
      thickness: if thickness != none { thickness } else {
        default-stroke-thickness
      },
    )
  }
  (
    fill: if fill != none { fill } else { fallback-fill },
    stroke: stroke,
    inset-cm: inset-cm,
    outset-cm: outset-cm,
    inset: inset,
    outset: outset,
  )
}

/// Resolve a rect surface's `outset` to per-side cm floats only. Leaner than `_rect-style` for layout-reservation sites that only need the reserved outer-margin slot, not the fill/stroke or inset. `%` sides reference the plot canvas (`ref-w` / `ref-h`).
///
/// - theme: Merged theme dictionary.
/// - surface: Rect surface key.
/// - ref-w: Horizontal canvas reference (cm float) used as `100%` for ratio / relative sides.
/// - ref-h: Vertical canvas reference (cm float).
///
/// Returns: Dict `(top, right, bottom, left)` of cm floats, zero on every side when no outset is set.
#let _rect-outset-cm(theme, surface, ref-w: 0, ref-h: 0) = {
  let el = resolve-element(theme, surface)
  let outset = _normalise-margin(el.at("outset", default: none))
  if outset == _empty-margin { return _zero-margin-cm }
  _margin-to-cm(outset, ref-w, ref-h, _theme-size-pt(theme))
}

#let _apply-element(out, key, value) = {
  if value == none { return out }
  // Element records (text / line / rect / blank / typst) and bare scalars
  // both pass through verbatim. The renderer queries records via
  // `resolve-element`.
  out.insert(key, value)
  out
}

// Fail unless a theme-building function got only named arguments.
#let _assert-named(scope, fields) = {
  if fields.pos().len() != 0 {
    fail(
      scope,
      "expects named element overrides; got "
        + str(fields.pos().len())
        + " positional value(s)",
      hint: "Key each override by element, e.g. "
        + scope
        + "(axis-text: element-text(...)).",
    )
  }
}

#let _apply-overrides(out, fields) = {
  for (k, v) in fields.named().pairs() {
    out = _apply-element(out, k, v)
  }
  out
}

/// Build a theme preset from a name and a surfaces dict, then apply user overrides.
///
/// `surfaces` is a flat dict whose keys match the theme's structured fields (`panel-background`, `panel-grid`, `axis-line`, `axis-text`, ...). `none`-valued surfaces are dropped so presets can declare "no override here" inline without polluting the resulting theme dict.
///
/// - name: Preset display name (`"grey"`, `"bw"`, ...).
/// - ink: Foreground colour.
/// - paper: Background colour.
/// - accent: Accent colour.
/// - surfaces: Function from `ink` and `paper` to a dict of surface keys and element records. It runs after the colours pass their checks.
/// - fields: Rest-binding capture forwarded from the preset constructor.
///
/// Returns: A theme dict ready for the renderer.
#let _preset(name, ink, paper, accent, surfaces, fields) = {
  let scope = "theme-" + name
  _assert-named(scope, fields)
  assert-colour(scope, "ink", ink, none-ok: false)
  assert-colour(scope, "paper", paper, none-ok: false)
  assert-colour(scope, "accent", accent, none-ok: false)
  let base = (
    kind: "theme",
    name: name,
    ink: ink,
    paper: paper,
    accent: accent,
  )
  for (k, v) in surfaces(ink, paper).pairs() {
    if v == none { continue }
    base.insert(k, v)
  }
  _apply-overrides(base, fields)
}

/// Build a custom theme from per-element overrides.
///
/// Pass named arguments like `axis-title: element-text(size: 12pt)` or `panel-grid: element-blank()`. Each surface is stored as an element record; the renderer reads them via `resolve-element` with cascade `surface → parent → defaults`.
///
/// The table below is the full catalogue of accepted keys. Each row lists the key, its accepted type, the default applied when unset, and the parent it inherits from (root rows are at the top of an inheritance chain). Children with `inherits` for the default fall back through the parent chain until a default is found. Rows are grouped by family.
///
/// - fields: Named per-element overrides; see the description above for the full catalogue of structured and flat keys.
///   - text: Override for the `text` element.
///   - line: Override for the `line` element.
///   - rect: Override for the `rect` element.
///   - plot-title: Override for the `plot-title` element.
///   - plot-subtitle: Override for the `plot-subtitle` element.
///   - plot-caption: Override for the `plot-caption` element.
///   - plot-tag: Override for the `plot-tag` element.
///   - plot-background: Override for the `plot-background` element.
///   - axis-title: Override for the `axis-title` element.
///   - axis-text: Override for the `axis-text` element.
///   - axis-line: Override for the `axis-line` element.
///   - axis-ticks: Override for the `axis-ticks` element.
///   - panel-grid: Override for the `panel-grid` element.
///   - panel-background: Override for the `panel-background` element.
///   - legend-title: Override for the `legend-title` element.
///   - legend-subtitle: Override for the `legend-subtitle` element.
///   - legend-text: Override for the `legend-text` element.
///   - legend-ticks: Override for the `legend-ticks` element.
///   - legend-line: Override for the `legend-line` element.
///   - legend-background: Override for the `legend-background` element.
///   - legend-bar: Override for the `legend-bar` element.
///   - strip-text: Override for the `strip-text` element.
///   - strip-background: Override for the `strip-background` element.
///   - geom: Override for the `geom` element.
///
/// Returns: Theme dictionary consumed by `plot`.
///
/// See the package reference for the full theme key catalogue.
///
/// See also: `theme-grey`, `theme-minimal`, `theme-classic`, `theme-void`, `element-text`, `element-line`, `element-tick`, `element-rect`, `element-blank`, `margin`.
///
/// Custom panel and grid colours via structured element records.
///
/// ```typst
/// #let d = range(0, 10).map(i => (x: i, y: i * 0.5))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 2pt),),
///   theme: theme(
///     text: element-text(colour: rgb("#2c3e50")),
///     panel-background: element-rect(fill: rgb("#f7f0e7")),
///     panel-grid: element-line(colour: rgb("#d9cfbf")),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Hide elements entirely with `element-blank`, useful for very minimalist figures.
///
/// ```typst
/// #let d = range(0, 10).map(i => (x: i, y: i * 0.5))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 2pt),),
///   theme: theme(
///     panel-grid: element-blank(),
///     axis-line: element-blank(),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Longer tick marks, tick labels hidden on both axes, and a tinted panel background padded via `element-rect`'s `inset` (inner padding).
///
/// ```typst
/// #let d = range(0, 10).map(i => (x: i, y: i * 0.5))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 2pt),),
///   labels: labels(y: "Cumulative Response (Per Protocol)"),
///   theme: theme(
///     axis-ticks: element-tick(length: 0.25cm),
///     axis-text: element-blank(),
///     panel-background: element-rect(
///       fill: rgb("#f7f0e7"),
///       inset: margin(top: 0.4cm, right: 0.4cm, bottom: 0.4cm, left: 0.4cm),
///     ),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Move every legend at once with the `legend-position` scalar; it accepts the same values as `guide-legend(position:)` and any explicit `guides` placement overrides it per aesthetic.
///
/// ```typst
/// #let d = range(0, 10).map(i => (x: i, y: i * 0.5, g: if calc.even(i) { "a" } else { "b" }))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y", colour: "g"),
///   layers: (geom-point(size: 2pt),),
///   theme: theme(legend-position: "bottom"),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Set fonts per surface: a base `text` font every text surface inherits, a distinct font for the plot title, and an `element-geom` `font` role for the text-drawing geoms.
///
/// ```typst
/// #let d = range(0, 6).map(i => (x: i, y: i * 0.5))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 2pt), geom-text(mapping: aes(label: "x"))),
///   labels: labels(title: "Fonts", x: "X", y: "Y"),
///   theme: theme(
///     text: element-text(font: "New Computer Modern"),
///     plot-title: element-text(font: "DejaVu Sans Mono"),
///     geom: element-geom(font: "New Computer Modern"),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let theme(..fields) = {
  _assert-named("theme", fields)
  for role in ("ink", "paper", "accent") {
    assert-colour("theme", role, fields.named().at(role, default: none))
  }
  let out = (kind: "theme", name: "custom")
  _apply-overrides(out, fields)
}
