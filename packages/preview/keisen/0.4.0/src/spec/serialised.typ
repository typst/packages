///! Specifications that reach Typst as data.
///!
///! A specification from `json()`, or from a generator in another language,
///! cannot carry closures. It therefore names what it wants, and the names are
///! resolved here into the directives a Typst caller would have written.
///!
///! The subset is deliberately small: comparisons composed with and, or, and
///! not, and built-ins named as strings. Anything more expressive belongs in a
///! Typst literal specification, which keeps this from drifting into an
///! expression language nobody wanted to write.
///!
///! A failure here names the directive the key resolves into, so a reader can
///! look the name up: `colours` gives `data-colour`, `widths`, `moves` and
///! `alignments` give `columns-width`, `columns-move` and `columns-align`, and
///! `header`, `stub`, `row-groups`, `combines`, `spanners` and `footnotes` give
///! `table-header`, `table-stub`, `table-row-group`, `columns-combine`,
///! `table-spanner` and `table-footnote`.
///!
///! Two keys resolve through one shared reader and are still named apart, since
///! each answers to a directive of its own: `summaries` gives `summary-rows` and
///! `grand-summaries` gives `grand-summary-rows`.
///!
///! Where no one directive answers to the key, the scope becomes `display-table`
///! and the key opens the problem instead. `format`, `style` and `inset` are
///! there: each resolves into a family or into a property of one, and the
///! `align` of a style is a property of `style()` rather than the directive
///! `columns-align`. So is `substitutions`, whose `test` picks between
///! `substitute-missing` and `substitute-zero`: one key, two directives, and no
///! single name to take.
///!
///! Every directive is built by its public constructor, which checks its own
///! arguments. This module checks only what fails before a constructor runs: the
///! keys, the names that JSON writes for Typst values, and the shape it reads.
///!
///! No key reports under a name of its own invention. A scope here is a public
///! directive, or it is `display-table` with the key said in the problem.
///!
///! `predicate` is the one scope outside that rule, and it is not a key. A row
///! predicate is a value the subset spells out, `(column: .., op: .., value:
///! ..)`, where a Typst caller writes a closure and so has no name to share.
///! The scope names what the reader wrote, which the reference calls a
///! predicate too.

#import "../format/bytes.typ": format-bytes
#import "../format/currency.typ": format-currency
#import "../format/date.typ": format-date
#import "../format/markup.typ": format-markup
#import "../format/number.typ": format-integer, format-number
#import "../format/percent.typ": format-percent
#import "../format/scientific.typ": format-scientific
#import "../locations.typ": (
  PARTS, TITLE-PARTS, cells-body, cells-column-labels, cells-column-spanners, cells-footnotes, cells-grand-summary,
  cells-row-groups, cells-source-notes, cells-stub, cells-stubhead, cells-summary, cells-title,
)
#import "../parts/colour.typ": data-colour
#import "../parts/columns.typ": columns-align, columns-combine, columns-hide, columns-label, columns-move, columns-width
#import "../parts/header.typ": table-header
#import "../parts/notes.typ": table-footnote, table-source-note
#import "../parts/spanners.typ": table-spanner
#import "../parts/stub.typ": table-row-group, table-stub
#import "../parts/substitutions.typ": is-missing, substitute-missing, substitute-zero
#import "../parts/summaries.typ": (
  aggregate-count, aggregate-max, aggregate-mean, aggregate-median, aggregate-min,
  aggregate-standard-deviation, aggregate-sum, grand-summary-rows, summary-rows,
)
#import "../style.typ": INSET-SIDES, STYLE-PROPERTIES, table-style
#import "../theme/options.typ": DEFAULTS, option-kind
#import "../utils/colour.typ": is-hex-colour, resolve-colour
#import "../utils/errors.typ": check, check-inset, check-type, fail, fail-enum, fail-type

// Every formatter that takes no closure. `format`, `format-cell` and
// `format-nanoplot` are absent by nature rather than by omission: each is given
// a function, and JSON has no way to write one.
#let FORMATTERS = (
  "format-number": format-number,
  "format-integer": format-integer,
  "format-percent": format-percent,
  "format-currency": format-currency,
  "format-scientific": format-scientific,
  "format-bytes": format-bytes,
  "format-date": format-date,
  "format-markup": format-markup,
)

#let AGGREGATIONS = (
  "aggregate-sum": aggregate-sum,
  "aggregate-mean": aggregate-mean,
  "aggregate-median": aggregate-median,
  "aggregate-min": aggregate-min,
  "aggregate-max": aggregate-max,
  "aggregate-count": aggregate-count,
  "aggregate-standard-deviation": aggregate-standard-deviation,
)

#let SUBSTITUTIONS = ("missing": substitute-missing, "zero": substitute-zero)

// `op` is one of OPERATORS, held to it by resolve-predicate before the closure
// that calls this is built. A caller that skips that check reads none rather
// than a boolean, so the check belongs there and is not repeated here.
#let _compare(op, left, right) = {
  if op == "<" { left < right } else if op == "<=" { left <= right } else if op == ">" {
    left > right
  } else if op == ">=" { left >= right } else if op == "==" { left == right } else if op == "!=" {
    left != right
  }
}

#let OPERATORS = ("<", "<=", ">", ">=", "==", "!=")

// A descriptor is read by its keys. A value of a different type has none, so it
// is refused here before a key is read. `name` is what the caller wrote.
#let _dictionary(value, scope, name) = {
  if type(value) != dictionary {
    fail-type(scope, name, value, "a dictionary", hint: "Write it as keys with values, in braces in JSON.")
  }
}

// The same for a value that is read as a list.
#let _list(value, scope, name, expected: "an array") = {
  if type(value) != array {
    fail-type(scope, name, value, expected, hint: "Write it as items in square brackets in JSON.")
  }
  value
}

// `null` means "not given", so the key takes its default.
#let _given(descriptor, key, default) = {
  let value = descriptor.at(key, default: none)
  if value == none { default } else { value }
}

// The named arguments of a constructor: each key that the descriptor gives, read
// by its reader. A key that is not given is left out, so the default stays with
// the constructor.
#let _arguments(descriptor, readers) = {
  let out = (:)
  for (key, read) in readers {
    let value = descriptor.at(key, default: none)
    if value != none { out.insert(key, read(value)) }
  }
  out
}

// The reader of a value that JSON writes as Typst does.
#let _written(value) = value

// The same dictionary without its `null` values. A key in `keep` has a meaning
// for `null` and stays.
#let _present(dictionary, keep: ()) = {
  dictionary.pairs().filter(((key, value)) => value != none or key in keep).to-dict()
}

// The entries of a list key of the specification. An empty dictionary carries
// nothing, and it is what some generators write for no entries.
#let _entries(serialised, key, scope) = {
  let value = _given(serialised, key, ())
  if value == (:) { () } else { _list(value, scope, key) }
}

// The two halves of one reading of a descriptor: the keys it may carry, and the
// keys it must. They sit together because a directive is usually held to both,
// and because a reader looking for one goes looking for the other.
// `subject` names the descriptor the key was written in, for the callers whose
// scope is the directive rather than the key. Several of them share the scope
// `display-table`, and without it a bad key in a format, a style, an inset, an
// alignment or the specification itself would all read the same.
#let _keys(descriptor, allowed, scope, subject: none, name: "a descriptor") = {
  _dictionary(descriptor, scope, name)
  for key in descriptor.keys() {
    if key not in allowed {
      fail(
        scope,
        if subject == none { "unknown key " + key } else { subject + " has an unknown key " + key },
        hint: "Known keys: " + allowed.join(", ") + ".",
      )
    }
  }
}

// The hint belongs to the caller, since each descriptor says a different thing
// about what it needs.
#let _required(descriptor, keys, scope, hint) = {
  for key in keys {
    if key not in descriptor {
      fail(scope, "missing " + key, value: descriptor, hint: hint)
    }
  }
}

// An operand of and, or, not is called for each row, so it is a comparison, a
// composite, or a function that a Typst caller wrote.
#let _operand(value, name) = {
  if type(value) != function { _dictionary(value, "predicate", name) }
  value
}

// A comparison, or and/or/not over comparisons, as a one-argument predicate.
// Anything that is already a selector in its own right passes straight through,
// so an index or an array of indices means what it means everywhere else.
#let resolve-predicate(descriptor) = {
  if type(descriptor) != dictionary { return descriptor }

  if "and" in descriptor {
    _keys(descriptor, ("and",), "predicate")
    let parts = _list(descriptor.at("and"), "predicate", "and")
      .map(part => resolve-predicate(_operand(part, "an item of and")))
    return row => parts.all(test => test(row))
  }
  if "or" in descriptor {
    _keys(descriptor, ("or",), "predicate")
    let parts = _list(descriptor.at("or"), "predicate", "or")
      .map(part => resolve-predicate(_operand(part, "an item of or")))
    return row => parts.any(test => test(row))
  }
  if "not" in descriptor {
    _keys(descriptor, ("not",), "predicate")
    let inner = resolve-predicate(_operand(descriptor.at("not"), "not"))
    return row => not inner(row)
  }

  _keys(descriptor, ("column", "op", "value"), "predicate")
  _required(
    descriptor,
    ("column", "op", "value"),
    "predicate",
    "A comparison is (column: .., op: .., value: ..), composed with and, or, not.",
  )

  // Reported while resolving, not on the first row: a location matching no rows
  // would otherwise never reach the comparison and never complain.
  if descriptor.op not in OPERATORS {
    fail-enum("predicate", "op", descriptor.op, OPERATORS)
  }

  row => {
    let value = row.at(descriptor.column, default: none)

    // Comparing against null is how the subset asks whether a cell is empty:
    // there would otherwise be no way to write it, and JSON has no other
    // spelling for absence.
    if descriptor.value == none {
      let missing = is-missing(value)
      return if descriptor.op == "==" { missing } else if descriptor.op == "!=" {
        not missing
      } else {
        fail(
          "predicate",
          "null compares only with == and !=",
          value: descriptor.op,
          hint: "Ordering an empty cell has no meaning.",
        )
      }
    }

    // A gap satisfies nothing. It is whatever the package calls missing, not
    // just none: an empty string is what a generator writes for NA.
    if is-missing(value) { return false }

    let numeric = (int, float, decimal)
    let comparable = type(value) == type(descriptor.value) or (
      type(value) in numeric and type(descriptor.value) in numeric
    )
    if not comparable {
      fail(
        "predicate",
        "cannot compare " + descriptor.column + " with the given value",
        value: (value, descriptor.value),
        hint: "The column and the value must be the same kind of thing.",
      )
    }

    _compare(descriptor.op, value, descriptor.value)
  }
}

// `subject` names the descriptor, as in `_keys`, for the caller whose scope is
// the directive rather than the key. It travels with `what`, since a message
// that names the key must also say what the name it wanted stands for.
#let _named(table, descriptor, scope, subject: none, what: "built-in") = {
  if "name" not in descriptor {
    fail(
      scope,
      if subject == none { "no name given" } else { subject + " names no " + what },
      value: descriptor,
      hint: "Name the built-in: (name: \"" + table.keys().first() + "\", ..).",
    )
  }
  let name = descriptor.name
  check-type(
    scope,
    if subject == none { "name" } else { subject + " name" },
    name,
    str,
    "a string",
    hint: "Name the built-in: (name: \"" + table.keys().first() + "\", ..).",
  )
  if name not in table {
    fail(
      scope,
      if subject == none { "unknown name" } else { subject + " names an unknown " + what },
      value: name,
      hint: "Known names: " + table.keys().join(", ") + ".",
    )
  }
  table.at(name)
}

// Text arrives as strings, since JSON has no content type.
#let _content(value) = if type(value) == str { [#value] } else { value }

// JSON has no `rgb()`, so a colour arrives as a string. The string must start
// with a hash, and a string that is not a colour stops with an error here.
#let _colour = resolve-colour.with(require-hash: true)

// Alignments are Typst values, so a serialised one arrives as the name it is
// written under. Only the horizontal set: a column has no vertical alignment of
// its own, and the theme carries cell-vertical-align.
#let ALIGNMENTS = (
  "start": start,
  "end": end,
  "center": center,
  "left": left,
  "right": right,
)

// A currency symbol sits at one end of its number, so `format-currency` reads
// two of the five names. The serialised path refuses the other three here rather
// than passing them on, which would report them a second time, under the
// formatter's scope and against a shorter list than the one just offered.
#let POSITIONS = ("start": start, "end": end)
#let SIDES = ("top": top, "bottom": bottom)

// `key` is the key the caller wrote, since one directive spells this `alignment`
// and a currency option spells it `position`, and the scope names neither.
// `names` is what that key takes, which is not the same set for the two.
#let _alignment(value, scope, key, names: ALIGNMENTS) = {
  if type(value) != str { return value }
  if value not in names {
    fail-enum(scope, key, value, names.keys())
  }
  names.at(value)
}

// A cell places itself on both axes, unlike a column: the renderer takes an
// explicit style's alignment as written, its vertical part included. So a cell
// style reads the vertical names too, and the two axes are written together the
// way Typst writes them, "center + horizon".
#let VERTICAL-ALIGNMENTS = (
  "top": top,
  "horizon": horizon,
  "bottom": bottom,
)

// The theme options that take an alignment, each with the names it reads. An
// option places its cells on one axis, so it takes the names of that axis only.
// `auto` is a name where the option has it as its default.
#let OPTION-ALIGNMENTS = (
  "header-align": ALIGNMENTS,
  "column-labels-align": ALIGNMENTS + ("auto": auto),
  "cell-vertical-align": VERTICAL-ALIGNMENTS + ("auto": auto),
  "footer-align": ALIGNMENTS,
)

#let _cell-alignment(value) = {
  if type(value) != str { return value }
  let names = value.split("+").map(name => name.trim())
  let known = ALIGNMENTS + VERTICAL-ALIGNMENTS
  for name in names {
    if name not in known { fail-enum("display-table", "align", name, known.keys()) }
  }
  // One name per axis. Two horizontal names are a contradiction rather than a
  // sum, and Typst reports the sum in its own words.
  check(
    names.filter(name => name in ALIGNMENTS).len() <= 1,
    "display-table",
    "align names two horizontal edges",
    value: value,
    hint: "Write one of " + ALIGNMENTS.keys().join(", ") + ", optionally added to a vertical name.",
  )
  check(
    names.filter(name => name in VERTICAL-ALIGNMENTS).len() <= 1,
    "display-table",
    "align names two vertical edges",
    value: value,
    hint: "Write one of " + VERTICAL-ALIGNMENTS.keys().join(", ") + ", optionally added to a horizontal name.",
  )
  names.map(name => known.at(name)).sum()
}

// A width arrives as a string, since JSON has no length type. The number and the
// unit are read apart, so an unknown unit is named rather than parsed into
// silence, and a bare number is refused rather than guessed at.
#let UNITS = (
  "pt": 1pt,
  "mm": 1mm,
  "cm": 1cm,
  "in": 1in,
  "em": 1em,
  "fr": 1fr,
  "%": 1%,
)

// The units of a length that takes no share of anything else.
#let LENGTH-UNITS = UNITS.pairs().filter(((unit, _)) => unit not in ("fr", "%")).to-dict()

// `what` names the thing being measured, since the same reading serves a column
// width, a cell inset and the thickness of a rule, and a message about a width
// sends the reader to the wrong key. `units` are the ones that Typst takes
// there. `alternative` is what else the caller reads in the same place.
#let _length(value, scope, what, units: LENGTH-UNITS, allow-auto: false, alternative: none) = {
  if allow-auto and value == "auto" { return auto }
  if type(value) in (int, float) {
    let example = if "fr" in units { "1fr" } else if "%" in units { "100%" } else { "0.5em" }
    fail(
      scope,
      what + " needs a unit",
      value: value,
      hint: "Write it as a string, for example \"2cm\" or \"" + example + "\".",
    )
  }
  if type(value) != str { return value }
  let found = value.trim().match(regex("^(-?[0-9]*\\.?[0-9]+)(pt|mm|cm|in|em|fr|%)$"))
  if found == none or found.captures.last() not in units {
    let alternative = if allow-auto { "\"auto\"" } else { alternative }
    fail(
      scope,
      "not " + what,
      value: value,
      hint: "Write a number and one of "
        + units.keys().join(", ")
        + if alternative != none { ", or " + alternative }
        + ".",
    )
  }
  float(found.captures.first()) * units.at(found.captures.last())
}

// An inset is one length, or one per side, and each side is a length. A side the
// caller invented is reported against the ones that exist rather than handed to
// Typst, which reads a key it does not know as no inset at all.
//
// `name` is the key that the caller wrote. Only the inset of a style takes
// `auto`, and only in its single form.
#let _inset(value, name: "inset", what: "an inset", allow-auto: false) = {
  let side(value, allow-auto: false) = {
    // A percentage is read as a ratio, so that `check-inset` says why it is
    // refused.
    let ratio = type(value) == str and value.trim().ends-with("%")
    let units = LENGTH-UNITS + if ratio { ("%": 1%) }
    check-inset("display-table", name, _length(value, "display-table", what, units: units, allow-auto: allow-auto))
  }
  // An array gives one inset per column. JSON has no form for it, so a string or
  // a number in one is refused, and an array of Typst lengths passes.
  if type(value) == array {
    let entries = value.map(entry => if type(entry) == dictionary { entry.values() } else { entry }).flatten()
    if entries.any(entry => type(entry) in (str, int, float)) {
      fail-type(
        "display-table",
        name,
        value,
        "a length or a dictionary of sides",
        hint: "Write \"4pt\" or (x: \"4pt\"), in braces in JSON.",
      )
    }
  }
  if type(value) != dictionary { return side(value, allow-auto: allow-auto) }
  _keys(value, INSET-SIDES, "display-table", subject: name)
  let out = (:)
  for (key, length) in _present(value) {
    out.insert(key, side(length))
  }
  out
}

// `data-colour` also takes a string with no hash, so a colour of a palette is read
// here.
#let _palette-colour(value) = _colour(value, "data-colour", "palette")

// One item of a palette: a colour, or a pair of a colour and its place between 0%
// and 100%.
#let _stop(value) = {
  if type(value) != array { return _palette-colour(value) }
  let (paint, offset) = if value.len() == 2 { value } else { (none, none) }
  check(
    type(paint) in (str, color)
      and (type(offset) == ratio or (type(offset) == str and offset.match(regex("^[0-9]*\\.?[0-9]+%$")) != none)),
    "data-colour",
    "a palette stop must be a colour, or a colour and a percentage",
    value: value,
    hint: "Write \"#08519c\" or (\"#08519c\", \"100%\"), in square brackets in JSON.",
  )
  (_palette-colour(paint), _length(offset, "data-colour", "an offset", units: UNITS))
}

// The keys Typst reads in one stroke written as a dictionary.
#let STROKE-KEYS = ("paint", "thickness", "cap", "join", "dash", "miter-limit")

// A dash is a name that Typst reads, a list of lengths and "dot", or a
// dictionary of that list and a phase. `what` names each length in it.
#let _dash(value, what) = {
  let length(value) = _length(value, "display-table", what, alternative: "\"dot\"")
  let list(items) = if type(items) != array { items } else {
    items.map(item => if item == "dot" { item } else { length(item) })
  }
  if type(value) != dictionary { return list(value) }
  let out = value
  if "array" in out { out.insert("array", list(out.array)) }
  if "phase" in out { out.insert("phase", _length(out.phase, "display-table", what)) }
  out
}

// A stroke is a colour, a thickness, or a dictionary carrying both and whatever
// else Typst reads: `dash`, `cap`, `join`, `miter-limit`. Written as one string
// it is a colour when it is spelled as one and a thickness otherwise, which are
// the two things a single value can mean. `name` is the key that the caller
// wrote.
#let _stroke(value, name: "stroke", what: "a thickness") = {
  // `rgb` rather than `_colour`: the string was just read as a colour, so the
  // check `_colour` would run again cannot fail.
  if is-hex-colour(value) { return rgb(value) }
  if type(value) != dictionary {
    return _length(value, "display-table", what, alternative: "a colour such as \"#08519c\"")
  }
  _keys(value, STROKE-KEYS, "display-table", subject: name)
  let out = _present(value)
  if "paint" in out { out.insert("paint", _colour(out.paint, "display-table", name + " paint")) }
  if "dash" in out { out.insert("dash", _dash(out.dash, "a length for " + name + " dash")) }
  if "thickness" in out {
    out.insert("thickness", _length(out.thickness, "display-table", what, allow-auto: true))
  }
  out
}

// A stroke is one value, or one per side. Typst takes the same sides for a
// stroke as for an inset, and each side is read as the single form is.
#let _strokes(value) = {
  if type(value) != dictionary { return _stroke(value) }
  for key in value.keys() {
    if key not in INSET-SIDES and key not in STROKE-KEYS {
      fail(
        "display-table",
        "stroke has an unknown key " + key,
        value: value.at(key),
        hint: "A stroke takes the sides "
          + INSET-SIDES.join(", ")
          + ", or the keys "
          + STROKE-KEYS.join(", ")
          + ".",
      )
    }
  }
  let sides = value.keys().filter(key => key in INSET-SIDES)
  if sides.len() == 0 { return _stroke(value) }
  check(
    sides.len() == value.len(),
    "display-table",
    "stroke mixes sides and stroke keys",
    value: value,
    hint: "Write one stroke for all sides, or one for each side.",
  )
  let out = (:)
  for (side, stroke) in value {
    out.insert(side, _stroke(stroke, name: "stroke " + side))
  }
  out
}

// The style properties a cell understands, resolved out of what JSON can write.
// `table-style` checks the type of what comes out.
//
// `null` means "not given", as everywhere else, except for a fill and a stroke,
// where it says no fill and no rule.
#let _properties(given) = {
  _keys(given, STYLE-PROPERTIES, "display-table", subject: "the style dictionary", name: "style")
  let out = (:)
  for (key, value) in _present(given, keep: ("fill", "stroke")) {
    if key == "text" { _dictionary(value, "display-table", "text") }
    out.insert(
      key,
      if key == "fill" {
        _colour(value, "display-table", "fill")
      } else if key == "align" {
        _cell-alignment(value)
      } else if key == "inset" {
        _inset(value, allow-auto: true)
      } else if key == "stroke" {
        _strokes(value)
      } else {
        // The two properties inside `text` that JSON cannot spell: a colour and
        // a length. Everything else Typst reads as written.
        let inner = _present(value, keep: ("stroke",))
        if "fill" in inner { inner.insert("fill", _colour(inner.fill, "display-table", "text fill")) }
        if "size" in inner {
          inner.insert("size", _length(inner.size, "display-table", "a text size"))
        }
        inner
      },
    )
  }
  out
}

#let FORMAT-OPTIONS = (
  "format-number": (
    "decimals",
    "significant",
    "grouping",
    "group-separator",
    "decimal-separator",
    "scale",
    "sign",
    "rounding",
    "negative-zero",
    "negative",
    "compact",
    "prefix",
    "suffix",
    "infinity",
  ),
  "format-integer": ("grouping", "group-separator", "scale", "sign", "negative", "compact", "prefix", "suffix"),
  "format-percent": ("decimals", "significant", "scale", "symbol", "space", "negative", "compact"),
  "format-currency": ("currency", "decimals", "significant", "symbol", "position", "space", "negative", "compact"),
  "format-scientific": (
    "decimals",
    "exponent",
    "decimal-separator",
    "sign",
    "rounding",
    "negative-zero",
    "infinity",
  ),
  "format-bytes": (
    "base",
    "decimals",
    "grouping",
    "group-separator",
    "decimal-separator",
    "sign",
    "rounding",
    "infinity",
  ),
  "format-date": ("pattern",),
  "format-markup": (),
)

// Options whose Typst value is not a JSON scalar. Everything else passes
// through as written.
#let OPTION-KINDS = (
  "prefix": "content",
  "suffix": "content",
  "symbol": "content",
  "infinity": "content",
  "position": "alignment",
  "pattern": "auto",
)

#let _format(descriptor) = {
  _dictionary(descriptor, "display-table", "a formats entry")
  let builder = _named(FORMATTERS, descriptor, "display-table", subject: "format", what: "formatter")
  _keys(
    descriptor,
    ("name", "columns", "rows") + FORMAT-OPTIONS.at(descriptor.name),
    "display-table",
    subject: "format",
    name: "a formats entry",
  )
  let options = (:)
  for (key, value) in descriptor {
    if key in ("name", "columns", "rows") { continue }
    let kind = OPTION-KINDS.at(key, default: none)
    options.insert(
      key,
      if kind == "content" { _content(value) } else if kind == "alignment" {
        _alignment(value, "display-table", key, names: POSITIONS)
      } else if kind == "auto" and value == "auto" { auto } else { value },
    )
  }
  builder(
    _given(descriptor, "columns", auto),
    rows: resolve-predicate(_given(descriptor, "rows", auto)),
    ..options,
  )
}

// The keys a location descriptor may carry, named once: a style and a footnote
// address cells the same way, and two lists would drift.
#let LOCATION-KEYS = ("part", "columns", "rows", "groups", "spanners", "notes", "parts")

// The keys each part takes are the arguments of its `cells-*` function. A
// location records each argument under the same name, so the keys are read from
// the function itself and cannot differ from it.
#let PART-KEYS = (
  (
    cells-body,
    cells-stub,
    cells-stubhead,
    cells-row-groups,
    cells-column-labels,
    cells-column-spanners,
    cells-title,
    cells-summary,
    cells-grand-summary,
    cells-source-notes,
    cells-footnotes,
  )
    .map(cells => {
      let location = cells()
      (location.part, location.keys().filter(key => key not in ("kind", "part")))
    })
    .to-dict()
)

// A key of another part selects nothing, so it is refused, unless it is `null`,
// which is how the serialised form says "not given". An unknown part
// passes through, and `expand` reports it.
#let _part-keys(descriptor, scope, subject) = {
  let part = _given(descriptor, "part", PARTS.body)
  if type(part) != str or part not in PART-KEYS { return }
  let allowed = PART-KEYS.at(part)
  for key in descriptor.keys() {
    if key in LOCATION-KEYS and key != "part" and key not in allowed and descriptor.at(key) != none {
      fail(
        scope,
        subject + " in " + part + " takes no " + key,
        value: descriptor.at(key),
        hint: "cells-" + part + "() takes " + if allowed.len() == 0 { "no arguments" } else { allowed.join(", ") } + ".",
      )
    }
  }
}

#let _location(descriptor) = (
  kind: "location",
  part: _given(descriptor, "part", PARTS.body),
  columns: _given(descriptor, "columns", auto),
  rows: resolve-predicate(_given(descriptor, "rows", auto)),
  groups: _given(descriptor, "groups", auto),
  // Spanner labels are content once resolved, so a selector written as a
  // string would never match the label it plainly names.
  spanners: {
    let given = _given(descriptor, "spanners", auto)
    if given == auto { auto } else if type(given) == array {
      given.map(_content)
    } else { _content(given) }
  },
  notes: _given(descriptor, "notes", auto),
  parts: {
    let given = _given(descriptor, "parts", TITLE-PARTS)
    if type(given) == array { given } else { (given,) }
  },
)

#let _footnote-location(descriptor) = {
  _keys(descriptor, LOCATION-KEYS, "table-footnote", subject: "a location", name: "a location")
  _part-keys(descriptor, "table-footnote", "a location")
  _location(descriptor)
}

#let _style(descriptor) = {
  _keys(descriptor, ("style",) + LOCATION-KEYS, "display-table", subject: "style", name: "a styles entry")
  _part-keys(descriptor, "display-table", "style")
  table-style(_properties(_given(descriptor, "style", (:))), locations: _location(descriptor))
}

// `key` is the key the caller wrote and `directive` the public name it resolves
// into, which is the scope of every error here.
//
// `groups` has no effect in a grand summary, so it is not read there.
#let _summary(descriptor, key, directive, constructor) = {
  _keys(descriptor, ("name", "label", "columns", "groups", "side"), directive, name: "a " + key + " entry")
  let label = _given(descriptor, "label", "Total")
  check-type(directive, "label", label, str, "a string", hint: "Write \"Total\".")
  constructor(
    functions: ((label): _named(AGGREGATIONS, descriptor, directive)),
    .._arguments(descriptor, (
      columns: _written,
      ..if key == "summaries" { (groups: _written) },
      side: value => _alignment(value, directive, "side", names: SIDES),
    )),
  )
}

// A combine pattern arrives as a template, because JSON cannot carry a closure.
// Positions count from one in `from` order, which is how a person writing the
// generator would number them.
//
// The returned function takes a sink rather than fixed parameters: Typst
// closures fail on arity mismatch, and the arity here is whatever `from` turned
// out to be.
#let _template(text) = (..parts) => {
  let values = parts.pos()
  let out = []
  let at = 0
  for found in text.matches(regex("\{(\d+)\}")) {
    out += [#text.slice(at, found.start)]
    let position = int(found.captures.first())
    if position < 1 or position > values.len() {
      fail(
        "columns-combine",
        "pattern names source " + str(position),
        value: text,
        hint: "Sources count from 1 in from order, and this combine has " + str(values.len()) + ".",
      )
    }
    out += values.at(position - 1)
    at = found.end
  }
  out + [#text.slice(at)]
}

// The readers of the option kinds that JSON cannot write, by the name that the
// kind has in the theme.
#let OPTION-READERS = (
  "size": (name, value) => _length(value, "display-table", "a length for " + name),
  "fill": (name, value) => _colour(value, "display-table", name),
  "border": (name, value) => _stroke(value, name: name, what: "a thickness for " + name),
  "width": (name, value) => _length(
    value,
    "display-table",
    "a width for " + name,
    units: LENGTH-UNITS + ("%": 1%),
    allow-auto: true,
  ),
  "inset": (name, value) => _inset(value, name: name, what: "a length for " + name),
  "indent": (name, value) => _length(value, "display-table", "a length for " + name, units: UNITS),
)

// The options as `table-options` takes them. The fold checks them as it checks a
// theme, an unknown name included.
//
// `null` stays for an option that takes `none`, where it turns a border or a
// fill off. For any other option it means "not given".
#let _options(given) = {
  let out = (:)
  for (name, value) in given {
    let kind = option-kind(name)
    if value == none and name in DEFAULTS and (kind == none or none not in kind.types) { continue }
    let reader = if kind != none and "kind" in kind { OPTION-READERS.at(kind.kind) }
    out.insert(
      name,
      if name in OPTION-ALIGNMENTS {
        _alignment(value, "table-options", name, names: OPTION-ALIGNMENTS.at(name))
      } else if reader != none { reader(name, value) } else { value },
    )
  }
  out
}

#let SERIALISED-KEYS = (
  "kind",
  "data",
  "header",
  "stub",
  "row-groups",
  "labels",
  "hidden",
  "combines",
  "moves",
  "spanners",
  "widths",
  "alignments",
  "formats",
  "substitutions",
  "colours",
  "summaries",
  "grand-summaries",
  "styles",
  "footnotes",
  "source-notes",
  "options",
)

// A serialised specification is turned back into ordinary directives and folded
// through the same path as a hand-written table, so the two cannot drift: there
// is one pipeline, entered two ways.
#let resolve-serialised(serialised, build, theme: (:)) = {
  _keys(serialised, SERIALISED-KEYS, "display-table", subject: "the specification", name: "spec")

  let directives = ()

  let header = _given(serialised, "header", (:))
  _keys(header, ("title", "subtitle"), "table-header", name: "header")
  let given = _arguments(header, (title: _content, subtitle: _content))
  if given.len() > 0 { directives.push(table-header(..given)) }

  let stub = _given(serialised, "stub", (:))
  _keys(stub, ("rowname", "group", "label", "indent"), "table-stub", name: "stub")
  let given = _arguments(stub, (rowname: _written, group: _written, label: _content, indent: _written))
  if given.len() > 0 { directives.push(table-stub(..given)) }

  for descriptor in _entries(serialised, "row-groups", "table-row-group") {
    _keys(descriptor, ("label", "rows"), "table-row-group", name: "a row-groups entry")
    _required(
      descriptor,
      ("label", "rows"),
      "table-row-group",
      "A declared group needs a label and the rows it claims.",
    )
    directives.push(table-row-group(_content(descriptor.label), resolve-predicate(descriptor.rows)))
  }

  let labels = _given(serialised, "labels", (:))
  if labels != () { _dictionary(labels, "columns-label", "labels") }
  if labels.len() > 0 {
    let mapped = (:)
    for (name, label) in labels { mapped.insert(name, _content(label)) }
    directives.push(columns-label(..mapped))
  }

  let hidden = _given(serialised, "hidden", ())
  let hidden = if type(hidden) == str { (hidden,) } else if hidden == (:) { () } else {
    _list(hidden, "columns-hide", "hidden", expected: "a column name or an array")
  }
  if hidden.len() > 0 { directives.push(columns-hide(hidden)) }

  for descriptor in _entries(serialised, "combines", "columns-combine") {
    _keys(descriptor, ("into", "from", "pattern", "label", "hide-sources"), "columns-combine", name: "a combines entry")
    _required(
      descriptor,
      ("into", "from", "pattern"),
      "columns-combine",
      "A combine needs the column it builds, the columns it reads, and the pattern joining them.",
    )
    check-type(
      "columns-combine",
      "pattern",
      descriptor.pattern,
      str,
      "a string",
      hint: "Write \"{1} ({2})\", numbering the sources from one.",
    )
    directives.push(columns-combine(
      descriptor.into,
      descriptor.from,
      _template(descriptor.pattern),
      .._arguments(descriptor, (label: _content, hide-sources: _written)),
    ))
  }

  for descriptor in _entries(serialised, "moves", "columns-move") {
    _keys(descriptor, ("columns", "before", "after"), "columns-move", name: "a moves entry")
    let columns = descriptor.at("columns", default: ())
    directives.push(columns-move(
      if type(columns) == str { columns } else {
        _list(columns, "columns-move", "columns", expected: "a column name or an array")
      },
      .._arguments(descriptor, (before: _written, after: _written)),
    ))
  }

  for spanner in _entries(serialised, "spanners", "table-spanner") {
    _keys(spanner, ("label", "columns", "level"), "table-spanner", name: "a spanners entry")
    _required(
      spanner,
      ("label", "columns"),
      "table-spanner",
      "A spanner needs a label and the columns it covers.",
    )
    directives.push(table-spanner(_content(spanner.label), spanner.columns, .._arguments(spanner, (level: _written))))
  }

  let widths = _given(serialised, "widths", (:))
  if widths != () { _dictionary(widths, "columns-width", "widths") }
  if widths.len() > 0 {
    let mapped = (:)
    for (name, given) in widths {
      let width = if given == none { auto } else { given }
      mapped.insert(name, _length(width, "columns-width", "a width", units: UNITS, allow-auto: true))
    }
    directives.push(columns-width(mapped))
  }

  for descriptor in _entries(serialised, "alignments", "columns-align") {
    _keys(descriptor, ("alignment", "columns"), "columns-align", name: "an alignments entry")
    if "alignment" not in descriptor {
      fail(
        "columns-align",
        "no alignment named",
        value: descriptor,
        hint: "Name one of " + ALIGNMENTS.keys().join(", ") + ".",
      )
    }
    directives.push(columns-align(
      _alignment(descriptor.alignment, "columns-align", "alignment"),
      .._arguments(descriptor, (columns: _written)),
    ))
  }

  for descriptor in _entries(serialised, "formats", "display-table") { directives.push(_format(descriptor)) }

  for descriptor in _entries(serialised, "substitutions", "display-table") {
    // One key, two directives: `test` picks between `substitute-missing` and
    // `substitute-zero`, so there is no single name to report under. The scope
    // is `display-table` and the key opens the problem, as it does for a format,
    // a style and an inset.
    _keys(
      descriptor,
      ("test", "columns", "rows", "replacement"),
      "display-table",
      subject: "substitutions",
      name: "a substitutions entry",
    )
    let test = _given(descriptor, "test", "missing")
    if test not in SUBSTITUTIONS.keys() {
      fail-enum("display-table", "substitutions test", test, SUBSTITUTIONS.keys())
    }
    directives.push((SUBSTITUTIONS.at(test))(
      _given(descriptor, "columns", auto),
      .._arguments(descriptor, (rows: resolve-predicate, replacement: _content)),
    ))
  }

  for descriptor in _entries(serialised, "colours", "data-colour") {
    _keys(
      descriptor,
      ("palette", "columns", "rows", "domain", "target", "missing", "reverse"),
      "data-colour",
      name: "a colours entry",
    )
    if "palette" not in descriptor {
      fail(
        "data-colour",
        "no palette given",
        value: descriptor,
        hint: "Give one hex string, or an array of them for a gradient.",
      )
    }
    let palette = descriptor.palette
    directives.push(data-colour(
      if type(palette) == array { palette.map(_stop) } else { _palette-colour(palette) },
      .._arguments(descriptor, (
        columns: _written,
        rows: resolve-predicate,
        domain: _written,
        target: _written,
        missing: value => _colour(value, "data-colour", "missing"),
        reverse: _written,
      )),
    ))
  }

  for descriptor in _entries(serialised, "summaries", "summary-rows") {
    directives.push(_summary(descriptor, "summaries", "summary-rows", summary-rows))
  }
  for descriptor in _entries(serialised, "grand-summaries", "grand-summary-rows") {
    directives.push(_summary(descriptor, "grand-summaries", "grand-summary-rows", grand-summary-rows))
  }

  for descriptor in _entries(serialised, "styles", "display-table") { directives.push(_style(descriptor)) }

  for descriptor in _entries(serialised, "footnotes", "table-footnote") {
    _keys(descriptor, ("note", "locations", "mark"), "table-footnote", name: "a footnotes entry")
    if "note" not in descriptor {
      fail(
        "table-footnote",
        "no note given",
        value: descriptor,
        hint: "A footnote needs the text it prints.",
      )
    }
    let locations(given) = if type(given) == array { given.map(_footnote-location) } else { _footnote-location(given) }
    directives.push(table-footnote(
      _content(descriptor.note),
      .._arguments(descriptor, (locations: locations, mark: _content)),
    ))
  }

  for note in _entries(serialised, "source-notes", "table-source-note") {
    directives.push(table-source-note(_content(note)))
  }

  let options = _given(serialised, "options", (:))
  _dictionary(options, "table-options", "options")

  // The third argument is the theme, not the option set: passing options there
  // silently replaced the theme, so a serialised table drew none of its rules.
  // Options belong on top of whatever theme the caller asked for.
  build(
    serialised.at("data", default: ()),
    directives,
    theme + _options(options),
  )
}
