// Default theme values consumed by the renderer.
// Each surface is stored as an element record (element-text / element-line /
// element-rect / element-blank). The renderer queries records via
// `resolve-element` in `theme.typ`; user themes override individual records or
// pass spot-overrides via the master `text` / `line` / `rect` keys.

#import "../utils/colour.typ": colour-mix
#import "elements.typ": (
  element-blank, element-geom, element-line, element-rect, element-text,
  element-tick,
)
#import "theme.typ": _surface-parent, default-stroke-thickness
#import "../utils/errors.typ": fail, fail-type

// Read document colours injected by the typst-render Quarto extension via
// --input flags. Falls back to black/white when rendering standalone.
#let _tr-ink = {
  let v = sys.inputs.at("typst-render-foreground", default: "")
  if v == "" { black } else { rgb(v) }
}
#let _tr-paper = {
  let v = sys.inputs.at("typst-render-background", default: "")
  if v == "" { white } else { rgb(v) }
}

#let default-theme = (
  kind: "theme",
  name: "minimal",

  // Base colours
  ink: _tr-ink,
  paper: _tr-paper,
  accent: rgb("#3366FF"),

  // Default palette for discrete colour / fill scales. `auto` uses the library
  // default (Okabe-Ito). An array of colours becomes the fallback every
  // discrete colour / fill scale draws from unless it declares its own
  // `palette:`. Continuous scales are unaffected; they keep viridis.
  palette: auto,

  // Inherited base records (cascade parents for descendant surfaces)
  text: element-text(size: 9pt, weight: "regular"),
  line: element-line(stroke: default-stroke-thickness),
  rect: element-rect(),

  // Per-surface text records. Sizes are ratios of the parent surface (base
  // `text`), so setting `theme(text: element-text(size: ...))` rescales every
  // surface proportionally. At the default 9pt base these resolve to the
  // historical absolute sizes (axis-text 8pt, plot-title 12pt, ...).
  axis-text: element-text(size: (8 / 9) * 100%),
  axis-title: element-text(size: 100%),
  legend-text: element-text(size: (8 / 9) * 100%),
  legend-title: element-text(size: (8 / 9) * 100%),
  legend-subtitle: element-text(size: 100%),
  strip-text: element-text(size: (8 / 9) * 100%),
  plot-title: element-text(size: (12 / 9) * 100%, weight: "bold"),
  plot-subtitle: element-text(size: 100%),
  plot-caption: element-text(size: (8 / 9) * 100%),
  plot-tag: element-text(size: (11 / 9) * 100%, weight: "bold"),

  // Per-surface line records. Strokes are ratios of the parent surface (base
  // `line`), so setting `theme(line: element-line(stroke: ...))` rescales every
  // surface proportionally. At the default 0.5pt base these resolve to the
  // historical absolute thicknesses (legend-ticks 0.3pt, ...).
  panel-grid: element-line(stroke: 100%),
  // Minor gridlines halve the resolved `panel-grid` weight.
  // A bare stroke record carries no `kind`, so it inherits the parent's kind and
  // colour: a blank `panel-grid` (e.g., theme-classic / theme-void) stays blank
  // for minors too, while a coloured grid yields a half-weight minor in the
  // same colour. The per-weight cascade lets users override major/minor or
  // per-axis independently.
  panel-grid-minor: (stroke: 50%),
  axis-line: element-line(stroke: 100%),
  axis-ticks: element-tick(stroke: 100%, length: 0.1cm),
  // Minor tick marks halve the resolved `axis-ticks` length. A bare record
  // carries no `kind`, so it inherits the parent's kind, colour, and stroke:
  // blanking `axis-ticks` blanks the minors too, while a per-axis or per-side
  // override rescales them proportionally.
  axis-ticks-minor: (length: 50%),
  // Mid tick marks sit between the two, marking the half step of a decade so a
  // log axis reads at a glance. They inherit `axis-ticks` the same way.
  axis-ticks-mid: (length: 75%),
  // Thinner than the base to keep colour-bar ticks subtle.
  legend-ticks: element-tick(stroke: (0.3 / 0.5) * 100%, length: 0.1cm),
  // Spine along a colour bar. Blank by default: a legend has never drawn one.
  legend-line: element-blank(),

  // Per-surface rect records
  panel-background: element-rect(),
  plot-background: element-rect(),
  strip-background: element-rect(),
  legend-background: element-rect(),
  // Hairline frame around the colour-bar gradient. Ratio of the default
  // thickness so a base `rect` stroke override rescales it too.
  legend-bar: element-rect(stroke: (0.2 / 0.5) * 100%),

  // Layer-default aesthetics shared across supporting geoms. All-`none`
  // entries leave the per-geom hardcoded fallback in place; users override
  // selectively via `theme(geom: element-geom(fill: ..., linewidth: ...))`.
  geom: element-geom(),

  // Spacing between facet panels. A length applies to both axes; a `(x:, y:)`
  // dictionary sets column and row gaps independently. A facet's own `gutter:`
  // argument overrides this.
  panel-spacing: 0.5cm,

  // Gap between the parts of a legend, for example the title and the keys or
  // the colour bar. The title and tick bands carry their own room, so the
  // default adds none.
  guide-spacing: 0cm,

  // Global legend placement; `auto` defers to the natural default (`"right"`).
  // Accepts the same values as `guide-legend(position:)` and is overridden by
  // any explicit `guides()` placement.
  legend-position: auto,

  // Base diameter of a swatch legend key glyph. Overridden per legend via
  // `guide-legend(key-size:)`; ignored by colourbar / size-ladder legends.
  legend-key: 0.24cm,
)

// Surface overrides for theme-minimal, the library default.
#let minimal-surfaces(ink, paper) = (
  panel-background: element-blank(),
  plot-background: element-rect(),
  panel-grid: element-line(
    colour: colour-mix(ink, paper, 0.7),
    stroke: (0.4 / 0.5) * 100%,
  ),
  axis-line: element-blank(),
  axis-ticks: element-blank(),
)

// Every key a user theme may set: the base fields and surface records in
// `default-theme` plus the per-axis/per-side and minor element variants in
// `_surface-parent` (e.g. `axis-text-x-bottom`, `axis-ticks-minor-x`). A key
// outside this set is never queried, so it would silently do nothing.
#let _KNOWN-THEME-KEYS = default-theme.keys() + _surface-parent.keys()

// Keys whose value is an element record: every surface with a parent, plus the
// three base records those surfaces inherit from.
#let _ELEMENT-KEYS = _surface-parent.keys() + ("text", "line", "rect")

#let merge-theme(user) = {
  if user != none and type(user) != dictionary {
    fail-type(
      "theme",
      "theme",
      user,
      "a theme dictionary from `theme()` or a `theme-*` preset, or `none`",
    )
  }
  let src = if user == none { minimal-surfaces(_tr-ink, _tr-paper) } else {
    user
  }
  let merged = default-theme
  for (k, v) in src.pairs() {
    if k not in _KNOWN-THEME-KEYS {
      fail(
        "theme",
        "unknown element " + repr(k),
        hint: "Key overrides by element, e.g. \"axis-text\", \"panel-grid\", "
          + "\"legend-background\"; see the theme reference for the full set.",
      )
    }
    if k in _ELEMENT-KEYS and type(v) != dictionary {
      fail-type(
        "theme",
        k,
        v,
        "an element record such as `element-line(...)` or `element-blank()`",
        hint: "Build it with `element-text`, `element-line`, `element-tick`, `element-rect` or `element-blank`.",
      )
    }
    if (
      k == "geom"
        and (type(v) != dictionary or v.at("kind", default: none) != "element-geom")
    ) {
      fail-type(
        "theme",
        k,
        v,
        "an `element-geom(...)` record",
        hint: "Build it with `element-geom(fill: ..., colour: ..., linewidth: ...)`.",
      )
    }
    merged.insert(k, v)
  }
  merged
}

// Resolve a theme colour key, falling back to black when unset.
#let resolve-colour(theme, key) = {
  let v = theme.at(key, default: none)
  if v == none { black } else { v }
}
