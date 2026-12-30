///! Legend guide customisation.
///!
///! Build a guide spec the legend renderer respects when bound to an
///! aesthetic via \@guides. Customise level order with `reverse`, the
///! swatch grid with `nrow` / `ncolumn` / `byrow`, and placement with
///! `position` / `direction` / `order`.

#import "../utils/errors.typ": (
  assert-halign, assert-nonnegative-length, check, fail, fail-enum, fail-type,
  quote-each,
)
#import "../utils/types.typ": level-key

#let _VALID-SIDES = ("none", "top", "right", "bottom", "left")

#let _POSITION-HELP = (
  "position must be one of "
    + quote-each(_VALID-SIDES)
    + ", a Typst alignment, or a (dx:, dy:) / (x:, y:) dict"
)

// Build the canonical placement dict consumed by the legend renderer. Accepts
// a side string, a Typst `alignment` for inside-panel corner placement, or a
// dict `(dx:, dy:)` / `(x:, y:)` for arbitrary offsets. `direction` defaults
// to "horizontal" for top/bottom sides and "vertical" elsewhere; pass it
// explicitly to override. Shared with `guide-custom`.
#let _normalise-position(position, direction, order, byrow, scope) = {
  if order != none and type(order) != int {
    fail-type(scope, "order", order, "a whole number, or `none`")
  }
  let side = none
  let align = none
  let dx = 0pt
  let dy = 0pt

  if position == auto {
    side = auto
  } else if type(position) == str and _VALID-SIDES.contains(position) {
    side = position
  } else if type(position) == alignment {
    side = "inside"
    align = position
  } else if type(position) == dictionary {
    side = "inside"
    align = top + left
    if "dx" in position or "dy" in position {
      dx = position.at("dx", default: 0pt)
      dy = position.at("dy", default: 0pt)
    } else if "x" in position or "y" in position {
      dx = position.at("x", default: 0pt)
      dy = position.at("y", default: 0pt)
    } else {
      fail(scope, _POSITION-HELP + "; got " + repr(position))
    }
    for (name, offset) in (
      ("position offset dx", dx),
      ("position offset dy", dy),
    ) {
      if type(offset) == ratio { continue }
      if type(offset) != length or offset.em != 0 {
        fail-type(
          scope,
          name,
          offset,
          "an absolute length such as `1cm`, or a ratio",
          hint: "A length with an `em` part cannot place a legend.",
        )
      }
    }
  } else {
    fail(scope, _POSITION-HELP + "; got " + repr(position))
  }

  let resolved-direction = if direction == auto {
    if side == auto {
      auto
    } else if side == "top" or side == "bottom" {
      "horizontal"
    } else { "vertical" }
  } else if direction == "horizontal" or direction == "vertical" {
    direction
  } else {
    fail-enum(
      scope,
      "direction",
      direction,
      ("horizontal", "vertical"),
      hint: "Use `auto` to infer it from `position`.",
    )
  }

  (
    side: side,
    align: align,
    dx: dx,
    dy: dy,
    direction: resolved-direction,
    order: order,
    byrow: byrow,
  )
}

// Check `groups` and turn each level into the key a trained domain holds.
#let _normalise-groups(groups) = {
  if groups == none { return none }
  if type(groups) != dictionary {
    fail-type(
      "guide-legend",
      "groups",
      groups,
      "`none` or a dictionary of subtitle to an array of levels",
    )
  }
  let seen = ()
  let out = (:)
  for (subtitle, levels) in groups {
    let name = "groups." + subtitle
    if type(levels) != array {
      fail-type(
        "guide-legend",
        name,
        levels,
        "an array of levels",
        hint: "An array of one level needs a trailing comma: `(\"a\",)`.",
      )
    }
    let keys = ()
    for level in levels {
      if level != none and type(level) not in (str, int, float, decimal) {
        fail-type(
          "guide-legend",
          "a level of " + name,
          level,
          "a string, a number, or `none` for the missing level",
        )
      }
      let key = level-key(level)
      check(
        key not in seen,
        "guide-legend",
        "groups names the level " + repr(level) + " more than once",
        hint: "Put each level in one group.",
      )
      seen.push(key)
      keys.push(key)
    }
    out.insert(subtitle, keys)
  }
  out
}

/// Customise the legend (swatch) for an aesthetic.
///
/// The returned spec carries customisation only; it is bound to an aesthetic when passed through `guides` as `colour: guide-legend(...)` or similar, and applied by the legend renderer when drawing the swatch.
///
/// - title: Override the legend title; `none` keeps the default from labels or scale.
/// - nrow: Number of rows when laying out levels in a grid; `none` for default. Applies to discrete (swatch) and continuous `size` scale legends; a continuous colourbar is a single bar and ignores it.
/// - ncolumn: Number of columns when laying out levels in a grid; `none` for default. Applies to discrete (swatch) and continuous `size` scale legends; a continuous colourbar is a single bar and ignores it.
/// - reverse: Reverse the order of levels.
/// - position: Where the legend sits. One of `"top"`, `"right"`, `"bottom"`, `"left"`, `"none"`, a Typst alignment (e.g. `top + right`) for inside-panel placement, or a dict `(dx:, dy:)` / `(x:, y:)` for arbitrary offsets. `auto` (default) inherits the side from a `guides(default: ...)` entry or from `theme(legend-position:)` when either is set, otherwise falls back to `"right"`. Wide horizontal legends on `"top"` / `"bottom"` can overflow the panel edge.
/// - direction: Flow direction of swatch entries: `"horizontal"` or `"vertical"`. `auto` infers from `position` (horizontal for top/bottom, vertical otherwise).
/// - order: Integer priority among multiple guides; lower draws first. `none` defers to the default aesthetic order.
/// - byrow: Fill the swatch grid row-major when `true`; column-major (default) when `false`.
/// - align: Horizontal alignment of the legend as a Typst alignment (`left`, `center`, `right`), applied to both the entry labels and the legend title, or `none` to use the per-direction default (horizontal legends centre, vertical legends left). Overrides the `legend-text` theme alignment for labels and the `legend-title` theme alignment for the title. Pass the alignment value `left`, not the string `"left"`.
/// - key-size: Diameter of the swatch key glyph as a Typst length (e.g. `0.3cm`); `none` keeps the theme `legend-key` value. Applies to discrete (swatch) legends; a continuous colourbar or size-ladder legend ignores it because its glyph encodes the scale.
/// - groups: Dictionary of subtitle to an array of levels, such as `(Cars: ("compact", "midsize"), Trucks: ("pickup",))`, that splits the keys into blocks, each under its subtitle; `none` keeps one block. Blocks follow the order of the dictionary, and the keys of a block follow the order of the scale, which `reverse` turns inside each block. Levels in no group come first, without a subtitle, and a level that the scale does not have is ignored. `nrow`, `ncolumn` and `byrow` lay out each block on its own, and the blocks stack downward in both directions. Style the subtitles with the `legend-subtitle` theme element. Applies to discrete (swatch) legends; a continuous colourbar or size-ladder legend ignores it.
///
/// Returns: Guide dictionary tagged `kind: "guide"`, consumed by `guides`.
///
/// See also: `guides`, `plot`, `theme-sub-legend`.
///
/// Reverse the level order shown in the legend.
///
/// ```typst
/// #let d = (
///   (x: 1, y: 1, g: "a"),
///   (x: 2, y: 2, g: "b"),
///   (x: 3, y: 3, g: "c"),
/// )
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y", fill: "g"),
///   layers: (geom-point(size: 3pt),),
///   guides: guides(fill: guide-legend(reverse: true)),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Override the legend title and lay swatches out across two columns to compress the legend horizontally.
///
/// ```typst
/// #let d = ()
/// #for grp in ("a", "b", "c", "d") {
///   for i in range(0, 4) { d.push((x: i, y: i, g: grp)) }
/// }
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y", fill: "g"),
///   layers: (geom-point(size: 3pt),),
///   guides: guides(fill: guide-legend(title: "Group", ncolumn: 2)),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Penguin species legend rendered as a 3-column legend so it sits flat under a wide panel.
///
/// ```typst
/// #plot(
///   data: penguins,
///   mapping: aes(x: "flipper-len", y: "body-mass", fill: "species"),
///   layers: (geom-point(size: 2pt),),
///   guides: guides(fill: guide-legend(title: "Species", ncolumn: 3)),
///   labels: labels(x: "Flipper Length (mm)", y: "Body Mass (g)"),
///   width: 14cm,
///   height: 6cm,
/// )
/// ```
///
/// Right-align the entry labels so their right edges line up, regardless of label width.
///
/// ```typst
/// #let d = (
///   (x: 1, y: 1, g: "a"),
///   (x: 2, y: 2, g: "bbbb"),
///   (x: 3, y: 3, g: "cc"),
/// )
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y", fill: "g"),
///   layers: (geom-point(size: 3pt),),
///   guides: guides(fill: guide-legend(align: right)),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Centre a horizontal colourbar under its title: place the legend below the panel and set `align: center` so the bar and the title share one horizontal centre.
///
/// ```typst
/// #plot(
///   data: mpg,
///   mapping: aes(x: "displ", y: "hwy", fill: "cty"),
///   layers: (geom-point(size: 3pt),),
///   labels: labels(fill: "City fuel economy (mpg)"),
///   guides: guides(fill: guide-legend(position: "bottom", align: center)),
///   width: 12cm,
///   height: 7cm,
/// )
/// ```
///
/// Enlarge the swatch key glyphs with `key-size`; the row spacing and label offset grow with the glyph so nothing overlaps.
///
/// ```typst
/// #let d = (
///   (x: 1, y: 1, g: "a"),
///   (x: 2, y: 2, g: "b"),
///   (x: 3, y: 3, g: "c"),
/// )
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y", fill: "g"),
///   layers: (geom-point(size: 3pt),),
///   guides: guides(fill: guide-legend(key-size: 0.45cm)),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Split the keys into blocks with a subtitle each. A level that no group names, `"2seater"` here, comes first.
///
/// ```typst
/// #plot(
///   data: mpg,
///   mapping: aes(x: "displ", y: "hwy", colour: "class"),
///   layers: (geom-point(size: 2pt),),
///   guides: guides(
///     colour: guide-legend(
///       groups: (
///         Cars: ("subcompact", "compact", "midsize"),
///         Trucks: ("minivan", "suv", "pickup"),
///       ),
///     ),
///   ),
///   width: 12cm,
///   height: 8cm,
/// )
/// ```
#let guide-legend(
  title: none,
  nrow: none,
  ncolumn: none,
  reverse: false,
  position: auto,
  direction: auto,
  order: none,
  byrow: false,
  align: none,
  key-size: none,
  groups: none,
) = {
  assert-halign("guide-legend", align)
  if key-size != none {
    assert-nonnegative-length(
      "guide-legend",
      "key-size",
      key-size,
      also: "`none`",
    )
  }
  for (name, count) in (("nrow", nrow), ("ncolumn", ncolumn)) {
    if count != none and (type(count) != int or count < 1) {
      fail-type("guide-legend", name, count, "`none` or a positive integer")
    }
  }
  (
    kind: "guide",
    name: "legend",
    aesthetic: none,
    title: title,
    nrow: nrow,
    ncolumn: ncolumn,
    reverse: reverse,
    align: align,
    key-size: key-size,
    groups: _normalise-groups(groups),
    placement: _normalise-position(
      position,
      direction,
      order,
      byrow,
      "guide-legend",
    ),
  )
}
