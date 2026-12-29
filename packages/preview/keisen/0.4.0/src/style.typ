///! Style builder, style resolution, and merge order.
///!
///! Styles are resolved once into a dictionary keyed by cell address, then read
///! once per cell. Re-testing every directive against every cell would cost
///! directives times cells on a table where both grow.

#import "locations.typ": expand
#import "utils/errors.typ": ALIGNMENT-KIND, FILL-KIND, STROKE-KIND, check, check-inset, check-type, fail, fail-enum, fail-type

// The types that a cell takes for each property, in words, and how to write one.
// It stands outside `style`, whose parameters shadow the type `stroke`.
// `text` is spread into a call of `text`, so arguments and an array pass too.
// `_text-settings` turns both into a dictionary.
#let _property-types = (
  text: (
    types: (dictionary, arguments, array, none),
    expected: "a dictionary of text settings",
    hint: "Write text: (weight: \"bold\").",
  ),
  fill: (
    ..FILL-KIND,
    hint: "Write fill: aqua or fill: rgb(\"#08519c\").",
  ),
  stroke: (
    ..STROKE-KIND,
    hint: "Write stroke: 1pt + black.",
  ),
  align: (
    ..ALIGNMENT-KIND,
    hint: "Write align: center + horizon.",
  ),
  inset: (
    types: (length, ratio, relative, dictionary, auto),
    expected: "a length, a dictionary of sides or auto",
    hint: "Write inset: 4pt or inset: (x: 4pt).",
  ),
)

#let STYLE-PROPERTIES = _property-types.keys()

// Beside its body, `text` takes one paint and one size by position. This names
// them, so that every later reader of `text` sees a dictionary.
#let _text-settings(scope, value) = {
  if type(value) == dictionary { return value }
  let (settings, positional) = if type(value) == arguments {
    (value.named(), value.pos())
  } else {
    ((:), value)
  }
  for item in positional {
    let name = if type(item) == length { "size" } else if type(item) in (color, gradient, tiling) { "fill" }
    check(
      name != none and name not in settings,
      scope,
      "text takes a paint and a size by position, once each",
      value: value,
      hint: "Name the setting, such as text: (font: \"Libertinus Serif\").",
    )
    settings.insert(name, item)
  }
  settings
}

// Check the type of each property, and return the properties with `text` as a
// dictionary, or without it when it is `none`. Typst judges the keys of a
// `text`, `stroke` or `inset` dictionary.
#let _checked(scope, properties) = {
  for (name, (types, expected, hint)) in _property-types {
    if name in properties {
      check-type(scope, name, properties.at(name), types, expected, hint: hint)
    }
  }
  let out = properties
  if "inset" in out { out.inset = check-inset(scope, "inset", out.inset) }
  if "text" in out {
    if out.text == none {
      _ = out.remove("text")
    } else {
      out.text = _text-settings(scope, out.text)
    }
  }
  out
}

// Only the properties that are set appear, so a merge of a later style over an
// earlier one keeps the other properties.
#let style(text: none, fill: none, stroke: none, align: none, inset: none) = {
  let out = (:)
  if text != none { out.insert("text", text) }
  if fill != none { out.insert("fill", fill) }
  if stroke != none { out.insert("stroke", stroke) }
  if align != none { out.insert("align", align) }
  if inset != none { out.insert("inset", inset) }
  _checked("style", out)
}

#let table-style(properties, locations: none) = {
  if type(properties) != dictionary {
    fail-type(
      "table-style",
      "style",
      properties,
      "a dictionary built with style()",
      hint: "Write table-style(style(fill: aqua)).",
    )
  }
  for key in properties.keys() {
    if key not in STYLE-PROPERTIES { fail-enum("table-style", "style property", key, STYLE-PROPERTIES) }
  }
  (
    kind: "style",
    style: _checked("table-style", properties),
    locations: locations,
  )
}

// The keys that Typst accepts in a dictionary of sides, each with the narrow
// keys that it covers. A stroke dictionary with `paint` or `thickness` is one
// value, and Typst refuses a mix of the two kinds.
#let _covered-sides = (
  left: (),
  right: (),
  top: (),
  bottom: (),
  x: ("left", "right"),
  y: ("top", "bottom"),
  rest: ("left", "right", "top", "bottom", "x", "y"),
)

// The serialised spec accepts the same sides for an inset.
#let INSET-SIDES = _covered-sides.keys()

#let _is-sides(value) = {
  type(value) == dictionary and value.keys().all(key => key in _covered-sides)
}

// Typst gives a narrow side priority over a broad one. Thus a later broad key
// must remove the earlier keys that it covers, or they stay in effect.
#let _merge-sides(earlier, later) = {
  if not _is-sides(later) { return later }
  let out = if _is-sides(earlier) { earlier } else { (rest: earlier) }
  for key in later.keys() {
    for covered in _covered-sides.at(key) {
      _ = out.remove(covered, default: none)
    }
  }
  out + later
}

// The one merge of two styles, for `table-style` and for `data-colour`.
#let merge-styles(earlier, later) = {
  let out = earlier + later
  if "text" in earlier and "text" in later {
    out.insert("text", earlier.text + later.text)
  }
  for name in ("stroke", "inset") {
    if name in earlier and name in later {
      out.insert(name, _merge-sides(earlier.at(name), later.at(name)))
    }
  }
  out
}

// One key per addressable cell. `repr` of the row keeps `none` and an integer
// apart without a second dictionary level.
#let _key(part, row, column) = part + "|" + repr(row) + "|" + repr(column)

#let build-index(spec) = {
  let index = (:)
  for directive in spec.styles {
    // A style with nowhere to go is a mistake worth naming: silently styling
    // nothing would look like the style itself failing.
    if directive.locations == none {
      fail(
        "table-style",
        "no locations given",
        hint: "Name cells with cells-body(), cells-column-labels(), and the rest.",
      )
    }
    for address in expand(directive.locations, spec) {
      let key = _key(address.part, address.row, address.column)
      // Later directives win, which makes "style the column, then override one
      // row" read in the order it is written.
      index.insert(key, merge-styles(index.at(key, default: (:)), directive.style))
    }
  }
  index
}

#let style-for(index, part, row, column) = {
  index.at(_key(part, row, column), default: (:))
}
