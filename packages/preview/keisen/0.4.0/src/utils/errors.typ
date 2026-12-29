///! Error grammar and validation helpers.
///!
///! Every failure in keisen is reported through this module, so the messages
///! read the same wherever they come from:
///!
///!   <scope>: <problem>; got <repr(value)>. <hint>
///!
///! Typst has no `try`, so callers pre-check anything fallible and call these
///! helpers on the failing branch rather than attempting and recovering.

// The default of `value`. A function equals only itself, so no value that a
// caller reports, `auto` and `none` included, reads as absent.
#let _no-value() = none

// Build a message without raising it, which is what makes the grammar testable.
#let message(scope, problem, value: _no-value, hint: none) = {
  let text = scope + ": " + problem
  if value != _no-value { text = text + "; got " + repr(value) }
  if hint != none { text = text + ". " + hint }
  text
}

#let fail(scope, problem, value: _no-value, hint: none) = {
  panic(message(scope, problem, value: value, hint: hint))
}

// A hint says what to write instead.
// Give one wherever naming the type does not show how to write one.
// An integer shows itself, so `decimals` and `significant` carry no hint.
// A selector, a renderer, a style, a row store and a date do not, so each of
// those names an example.
#let fail-type(scope, name, value, expected, hint: none) = {
  fail(scope, name + " must be " + expected, value: value, hint: hint)
}

#let fail-enum(scope, name, value, valid) = {
  fail(
    scope,
    name + " must be one of " + valid.map(repr).join(", "),
    value: value,
  )
}

#let check(condition, scope, problem, value: _no-value, hint: none) = {
  if not condition { fail(scope, problem, value: value, hint: hint) }
}

// The types of a number that a caller writes. A numeric string is data, not an
// argument, so it is not one of them.
#let NUMBER-TYPES = (int, float, decimal)

// What Typst takes for a paint, a line and an alignment, with the words that say
// so. A style property and a table option take the same.
#let FILL-KIND = (
  types: (color, gradient, tiling, none, auto),
  expected: "a colour, a gradient, a tiling, none or auto",
)
#let STROKE-KIND = (
  types: (stroke, length, color, gradient, tiling, dictionary, none),
  expected: "a stroke, a length, a colour, a gradient, a tiling, a dictionary or none",
)
#let ALIGNMENT-KIND = (types: (alignment, auto), expected: "an alignment or auto")

// Refuse a ratio and a relative length as an inset, on every side and entry. A
// ratio inset can panic the Typst compiler where a height or a width is not
// known yet (typst/typst#6863). Remove this check when Typst fixes that.
//
// It returns the inset, with a function wrapped so that what it returns is
// checked when Typst calls it. Typst judges every other value.
#let check-inset(scope, name, value) = {
  if type(value) in (ratio, relative) {
    fail-type(
      scope,
      name,
      value,
      "a length, since a ratio can crash the Typst compiler",
      hint: "Write 0.5em or (x: 0.5em).",
    )
  }
  if type(value) == function { return (..cell) => check-inset(scope, name, value(..cell)) }
  if type(value) in (array, dictionary) {
    let entries = if type(value) == array { value } else { value.values() }
    for entry in entries { _ = check-inset(scope, name, entry) }
  }
  value
}

// Refuse an argument of the wrong type, in the function that the user calls.
//
// - `types` is one type or an array of types. `none` and `auto` stand for
//   themselves in it, so an optional length is `(length, none)`.
// - `expected` says the same in words, and completes "<name> must be ..".
// - `hint` is optional, under the rule given at `fail-type`.
//
// It reads the type and nothing else. A range, the items of an array and a fact
// about the table each need a check of their own, and a fixed set of values
// takes `fail-enum`. It returns nothing, so a constructor calls it on a line
// before its dictionary:
//
//   check-type("table-stub", "rowname", rowname, (str, none), "a column name or none")
#let check-type(scope, name, value, types, expected, hint: none) = {
  let types = if type(types) == array { types } else { (types,) }
  // Only `none` and `auto` are compared as values: a caller who passes the type
  // `int` itself has not passed an integer.
  if type(value) in types or (value in (none, auto) and value in types) { return }
  fail-type(scope, name, value, expected, hint: hint)
}

// The same for an argument that the table prints as text: a title, a label, a
// note. `allow-auto` is for an argument whose default is `auto`.
//
// A number passes and is stored as written, because a location compares the
// stored label. The code that prints the argument turns it into content.
#let check-content(scope, name, value, allow-auto: false) = check-type(
  scope,
  name,
  value,
  (content, str, symbol, ..NUMBER-TYPES, none) + if allow-auto { (auto,) } else { () },
  "content, a string, a symbol, a number" + if allow-auto { ", none or auto" } else { " or none" },
  hint: "Write [text] or \"text\".",
)

// A column name is written into the problem clause as it reads, so an unknown
// `price` is reported as `unknown column price`. A name that is not a string
// cannot be added to a string at all, and writing it as its repr is what lets
// the builder report whatever it is handed: a directive that takes its names
// positionally can pass one of any type, and the reader is owed the name they
// wrote rather than a line of this package.
#let column-name(name) = if type(name) == str { name } else { repr(name) }

// Every directive that names a column reports an unknown one the same way. The
// hint is built inside the failing branch, so listing the known columns costs
// nothing on the path where the name is fine.
//
// The list is written through `column-name` for the same reason the problem
// clause is: what a table knows about is not always a string. The stub carries
// whatever name it was given, and alignment resolves before the folded spec is
// validated, so a stub named by an integer reaches this hint first.
#let check-column(known, scope, name) = {
  if name in known { return }
  fail(
    scope,
    "unknown column " + column-name(name),
    hint: if known.len() == 0 {
      "The table has no columns."
    } else {
      "Known columns: " + known.map(column-name).join(", ") + "."
    },
  )
}

// A domain is the low and the high that a column is scaled over, so both are
// finite numbers. NaN fails every comparison, so it is tested by its method.
#let check-domain(scope, domain) = check(
  domain == auto
    or (
      type(domain) == array
        and domain.len() == 2
        and domain.all(edge => (
          type(edge) in NUMBER-TYPES and not float(edge).is-nan() and not float(edge).is-infinite()
        ))
    ),
  scope,
  "domain must be auto or a low and a high",
  value: domain,
  hint: "Write domain: (0, 100), or leave it auto to span the data.",
)
