// Constructors for the control elements that may appear between the cells in
// `booktabs(...)`. Every control element is a dictionary tagged with `__bt`;
// `booktabs` evaluates them while building the table.

#let _mk(kind, ..fields) = (__bt: true, kind: kind) + fields.named()

// First positional argument OR named argument `key`.
#let _first(args, key, default) = {
  if args.pos().len() > 0 { args.pos().first() } else { args.named().at(key, default: default) }
}

#let _full(kind, args) = _mk(
  kind,
  width: _first(args, "width", auto),
  color: args.named().at("color", default: auto),
  trim: args.named().at("trim", default: none),
)

/// Heavy rule at the top of the table (`\toprule`).
#let toprule(..args) = _full("toprule", args)

/// Light rule across the full table width (`\midrule`).
#let midrule(..args) = _full("midrule", args)

/// Heavy rule at the bottom of the table (`\bottomrule`).
#let bottomrule(..args) = _full("bottomrule", args)

/// Partial rule across columns a to b (`\cmidrule(trim){a-b}`).
/// Usage: `cmidrule(2, 3)`, `cmidrule("2-3")`, `cmidrule(2)`.
#let cmidrule(..args) = {
  let pos = args.pos()
  let (a, b) = if pos.len() == 1 and type(pos.first()) == str {
    let parts = pos.first().replace("–", "-").split("-")
    (int(parts.first().trim()), int(parts.last().trim()))
  } else if pos.len() == 1 {
    (pos.first(), pos.first())
  } else if pos.len() == 2 {
    (pos.at(0), pos.at(1))
  } else {
    panic("cmidrule: expected `cmidrule(a, b)`, `cmidrule(a)` or `cmidrule(\"a-b\")`")
  }
  _mk(
    "cmidrule", start: a, end: b,
    width: args.named().at("width", default: auto),
    color: args.named().at("color", default: auto),
    trim: args.named().at("trim", default: none),
  )
}

/// Starts a new row of `cmidrule`s (`\morecmidrules`).
#let morecmidrules() = _mk("morecmidrules")

/// Rule with exactly specified spacing (`\specialrule{w}{above}{below}`).
#let specialrule(..args) = {
  let pos = args.pos()
  let named = args.named()
  let get(i, key) = if pos.len() > i { pos.at(i) } else {
    assert(key in named, message: "specialrule: missing argument `" + key + "` (width, above, below)")
    named.at(key)
  }
  _mk(
    "specialrule",
    width: get(0, "width"), above: get(1, "above"), below: get(2, "below"),
    color: named.at("color", default: auto),
    trim: named.at("trim", default: none),
  )
}

/// Additional vertical space (`\addlinespace[h]`).
#let addlinespace(..args) = _mk("addlinespace", height: _first(args, "height", auto))

/// Ends the current row early; missing cells are filled with empty ones
/// (counterpart of `\\`).
#let endrow() = _mk("endrow")

/// Background color of the row in which the element is placed (like `\rowcolor`).
#let rowcolor(color) = _mk("rowcolor", color: color)

// Alignment value -> (Typst alignment, justified?)
// Allowed: "l"/"left", "c"/"center", "r"/"right", "j"/"justify" or a
// Typst alignment (left, center, right, ...).
#let _align-of(a) = {
  if type(a) == str {
    if a == "l" or a == "left" { (left, false) }
    else if a == "c" or a == "center" { (center, false) }
    else if a == "r" or a == "right" { (right, false) }
    else if a == "j" or a == "justify" { (left, true) }
    else { panic("fearless-booktabs: unknown alignment \"" + a + "\" (allowed: \"l\", \"c\", \"r\", \"j\")") }
  } else {
    (a, false)
  }
}

// Justification inside a cell
#let _wrap(body, just) = if just { { set par(justify: true); body } } else { body }

// Vertical alignment -> Typst alignment or none (= default, top).
// Allowed: "t"/"top", "m"/"middle"/"h"/"horizon", "b"/"bottom" or top/horizon/bottom.
#let _valign-of(v) = {
  if v == none or v == auto { none }
  else if type(v) == str {
    if v == "t" or v == "top" { top }
    else if v == "m" or v == "middle" or v == "h" or v == "horizon" { horizon }
    else if v == "b" or v == "bottom" { bottom }
    else { panic("fearless-booktabs: unknown vertical alignment \"" + v + "\" (allowed: \"top\", \"horizon\", \"bottom\")") }
  } else {
    v
  }
}

/// Cell spanning several columns (`\multicolumn{n}{c}{text}`).
/// `align`: "l", "c", "r", "j" (justified) or a Typst alignment.
/// `valign` (optional): "top", "horizon" or "bottom".
#let multicolumn(span, align, body, valign: none, ..rest) = {
  let (a, j) = _align-of(align)
  let v = _valign-of(valign)
  table.cell(colspan: span, align: if v == none { a } else { a + v }, _wrap(body, j), ..rest.named())
}

/// Single cell with its own horizontal alignment.
/// `align`: "l", "c", "r", "j" (justified) or a Typst alignment;
/// `valign` (optional): "top", "horizon" or "bottom".
#let cellalign(align, body, valign: none, ..rest) = multicolumn(1, align, body, valign: valign, ..rest)

/// Single cell with its own vertical alignment (like `align: horizon`).
/// `valign`: "top", "horizon" (midway between top and bottom edge) or "bottom".
#let cellvalign(valign, body, ..rest) = {
  let v = _valign-of(valign)
  assert(v != none, message: "cellvalign: expected \"top\", \"horizon\" or \"bottom\"")
  table.cell(align: v, body, ..rest.named())
}
