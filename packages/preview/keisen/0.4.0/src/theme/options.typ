///! Option dictionary and merging.
///!
///! A theme is an option dictionary, so a preset and a `table-options()` call
///! are the same kind of thing and compose by merging. Roughly forty curated
///! keys rather than one per conceivable property: an option nobody sets is a
///! maintenance cost with no reader.

#import "../utils/errors.typ": ALIGNMENT-KIND, FILL-KIND, STROKE-KIND, check, check-inset, check-type, fail-enum, fail-type
#import "../format/number.typ": TEXT-TYPES

#let DEFAULTS = (
  // Table
  "table-font": none,
  "table-font-size": none,
  // `auto` lets the table size itself to its content. Given a width, the columns
  // no columns-width names share whatever the named ones leave.
  "table-width": auto,
  "table-border-top": none,
  "table-border-bottom": none,
  "breakable": true,
  "infer-alignment": true,
  "decimal-align": true,
  // Vertical rules between columns and horizontal rules between rows, both off
  // by default: a table reads better ruled by part than ruled as a grid.
  "column-border": none,
  "row-border": none,
  // Header
  "header-title-size": 1.1em,
  "header-title-weight": "bold",
  "header-subtitle-size": 1em,
  "header-align": start,
  "header-border-bottom": none,
  // Column labels
  // `auto` follows the column beneath, which is what a label usually wants.
  "column-labels-align": auto,
  "column-labels-weight": "bold",
  "column-labels-size": 1em,
  "column-labels-border-top": none,
  "column-labels-border-bottom": none,
  "spanner-border-bottom": none,
  // Stub and groups
  "stub-weight": "regular",
  "stub-indent-step": 1em,
  "row-group-weight": "bold",
  "row-group-fill": none,
  "row-group-border-top": none,
  "row-group-repeat": true,
  // Body
  "row-striping": false,
  "row-striping-fill": luma(245),
  "cell-inset": 0.5em,
  "body-border-top": none,
  "body-border-bottom": none,
  // `auto` leaves the vertical placement to Typst, which puts a cell at the top
  // of its row. `horizon` centres each one against the tallest cell beside it,
  // which is what a row of unequal heights usually wants.
  "cell-vertical-align": auto,
  // Summaries
  "summary-weight": "bold",
  "summary-fill": none,
  "summary-border-top": none,
  "grand-summary-border-top": none,
  // Formatter defaults
  //
  // What a formatter uses where its own argument is `auto`, so a French or
  // German table sets its convention once rather than on every directive.
  "number-group-separator": sym.space.thin,
  "number-decimal-separator": ".",
  "number-rounding": "half-up",

  // Footer
  "footer-align": start,
  "footnote-marks": "numbers",
  "footnote-size": 0.8em,
  "source-note-size": 0.8em,
  "footer-border-top": none,
)

// Every option belongs to one kind: a switch, a fixed set of choices, or a row
// of `_KINDS`. A wrong value can fail inside Typst, or
// change the table with no message.
#let _SWITCHES = ("breakable", "infer-alignment", "decimal-align", "row-striping", "row-group-repeat")
#let _CHOICES = (
  "footnote-marks": ("numbers", "letters", "symbols"),
  "number-rounding": ("half-up", "half-even"),
)

// The types of each option. For an option that keisen hands to Typst, they are
// those that Typst takes where the option is used. Only the type is read: Typst
// judges the rest, such as the keys of a stroke dictionary or the name of a
// weight.
//
// `kind` names the kind of an option whose value JSON cannot write, for the
// serialised form, which decodes it. The other options are written alike.
#let _KINDS = (
  // `none` turns the group separator off. A number with no decimal mark reads
  // as a different number, so the decimal separator does not take it.
  (
    names: ("number-group-separator",),
    types: (..TEXT-TYPES, none),
    expected: "a string, a symbol, content or none",
  ),
  (
    names: ("number-decimal-separator",),
    types: TEXT-TYPES,
    expected: "a string, a symbol or content",
  ),
  (
    names: (
      "header-title-size",
      "header-subtitle-size",
      "column-labels-size",
      "footnote-size",
      "source-note-size",
    ),
    kind: "size",
    types: (length,),
    expected: "a length",
    hint: "Write 9pt or 0.9em.",
  ),
  (
    names: (
      "header-title-weight",
      "column-labels-weight",
      "stub-weight",
      "row-group-weight",
      "summary-weight",
    ),
    types: (str, int),
    expected: "a string or an integer",
    hint: "Write \"bold\" or 700.",
  ),
  (
    names: ("row-group-fill", "row-striping-fill", "summary-fill"),
    kind: "fill",
    ..FILL-KIND,
    hint: "Write red, luma(245) or none.",
  ),
  (
    names: (
      "table-border-top",
      "table-border-bottom",
      "column-border",
      "row-border",
      "header-border-bottom",
      "column-labels-border-top",
      "column-labels-border-bottom",
      "spanner-border-bottom",
      "row-group-border-top",
      "body-border-top",
      "body-border-bottom",
      "summary-border-top",
      "grand-summary-border-top",
      "footer-border-top",
    ),
    kind: "border",
    ..STROKE-KIND,
    hint: "Write 0.5pt + black or none.",
  ),
  (
    names: ("header-align", "column-labels-align", "footer-align"),
    ..ALIGNMENT-KIND,
    hint: "Write start, center or end.",
  ),
  // The theme adds this one to the horizontal alignment of each cell, so it
  // takes the vertical axis only, which `_check-value` reads after the type.
  (
    names: ("cell-vertical-align",),
    types: (alignment, auto),
    expected: "a vertical alignment or auto",
    hint: "Write top, horizon or bottom.",
  ),
  // A symbol is a font name that Typst does not know, so it warns and goes on.
  (
    names: ("table-font",),
    types: (str, symbol, array, dictionary, none),
    expected: "a font name, an array, a dictionary or none",
    hint: "Write \"Libertinus Serif\".",
  ),
  (
    names: ("table-font-size",),
    kind: "size",
    types: (length, none),
    expected: "a length or none",
    hint: "Write 9pt or 0.9em.",
  ),
  (
    names: ("table-width",),
    kind: "width",
    types: (length, ratio, relative, auto),
    expected: "a length, a ratio or auto",
    hint: "Write 12cm or 100%.",
  ),
  (
    names: ("cell-inset",),
    kind: "inset",
    types: (length, ratio, relative, dictionary, array, function),
    expected: "a length, a dictionary, an array or a function",
    hint: "Write 0.5em or (x: 0.5em).",
  ),
  (
    names: ("stub-indent-step",),
    kind: "indent",
    types: (length, ratio, relative, fraction),
    expected: "a length, a ratio or a fraction",
    hint: "Write 1em.",
  ),
)

// The row of `_KINDS` that holds an option, or none for a switch and a choice.
#let option-kind(name) = _KINDS.find(kind => name in kind.names)

#let _check-value(name, value, scope) = {
  if name in _SWITCHES and type(value) != bool {
    fail-type(scope, name, value, "a boolean")
  }
  if name in _CHOICES and value not in _CHOICES.at(name) {
    fail-enum(scope, name, value, _CHOICES.at(name))
  }
  let kind = option-kind(name)
  if kind != none {
    check-type(scope, name, value, kind.types, kind.expected, hint: kind.at("hint", default: none))
  }
  if name == "cell-vertical-align" and value != auto and value.axis() != "vertical" {
    fail-type(scope, name, value, kind.expected, hint: kind.hint)
  }
}

// One reading of "that is not an option", shared by a theme and by a
// table-options() call: a typo in either is reported rather than ignored.
// The caller holds `options` to a dictionary first, since the two paths differ
// on what a reader wrote and so on what the hint should say.
//
// It returns the options, with the inset as `check-inset` leaves it.
#let validate-options(options, scope) = {
  for (name, value) in options {
    check(
      name in DEFAULTS,
      scope,
      "unknown option " + name,
      hint: "See the reference for the option names this version reads.",
    )
    _check-value(name, value, scope)
  }
  let out = options
  if "cell-inset" in out { out.cell-inset = check-inset(scope, "cell-inset", out.cell-inset) }
  out
}

#let table-options(..keys) = {
  check(
    keys.pos().len() == 0,
    "table-options",
    "options are named, not positional",
    hint: "Write table-options(row-striping: true).",
  )
  (kind: "options", options: validate-options(keys.named(), "table-options"))
}

// An option read through here always has a value, so the renderer never carries
// a default of its own.
#let option(options, name) = options.at(name, default: DEFAULTS.at(name))
