///! Substitutions for values a formatter should not be handed.
///!
///! A gap is not a number, so it never reaches format-number: the substitution
///! runs first and replaces the cell outright.

#import "../utils/errors.typ": check-content

#let substitute-missing(columns, rows: auto, replacement: [--]) = {
  check-content("substitute-missing", "replacement", replacement)
  (
    kind: "substitute",
    test: "missing",
    columns: columns,
    rows: rows,
    replacement: replacement,
  )
}

#let substitute-zero(columns, rows: auto, replacement: [--]) = {
  check-content("substitute-zero", "replacement", replacement)
  (
    kind: "substitute",
    test: "zero",
    columns: columns,
    rows: rows,
    replacement: replacement,
  )
}

// A missing value is `none`, an empty string, or the one float that differs
// from itself.
#let is-missing(value) = {
  if value == none { return true }
  if type(value) == str and value.trim() == "" { return true }
  if type(value) == float and value != value { return true }
  false
}

#let is-zero(value) = {
  if type(value) in (int, float) { return value == 0 }
  if type(value) == decimal { return value == decimal(0) }
  false
}

#let substitution-applies(directive, value) = {
  if directive.test == "missing" { is-missing(value) } else { is-zero(value) }
}

// The substitution a value takes, or `none`: the last one whose test matches.
// The caller keeps only the directives that reach the cell. Body cells, group
// labels and summary cells all read it, so they cannot disagree.
#let substitution-for(directives, value) = {
  directives.filter(directive => substitution-applies(directive, value)).at(-1, default: none)
}
