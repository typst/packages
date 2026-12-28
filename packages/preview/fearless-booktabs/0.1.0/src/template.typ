// Templates for fearless-booktabs.
//
// A template is a named collection of options (alignment, colors, structure of
// the table head, foot, rule widths, ...) that is defined once in the document
// and used for any number of tables:
//
//   #let my-template = booktabs-template(align: ("l", "r"), header-bold: true)
//   #booktabs-csv(read("data.csv"), template: my-template)
//
// Precedence (from low to high): defaults < template(s) < arguments of the call.

// Options of `booktabs(..)`
#let _booktabs-keys = (
  "columns", "align", "colsep", "row-padding", "trim-outer",
  "heavy-rule-width", "light-rule-width", "cmidrule-width",
  "above-rule-sep", "below-rule-sep", "above-top-sep", "below-bottom-sep",
  "cmidrule-sep", "cmidrule-kern", "double-rule-sep", "default-add-space",
  "rule-color", "row-colors", "col-colors", "row-aligns", "valign", "row-valigns",
  "header-rows",
)

// Options of `read-table(..)` with defaults
#let _table-defaults = (
  delimiter: auto, quote: "\"", cols: auto, rows: auto, skip: 0,
  parse: true, scope: (:), plain-cols: (), bold-rows: (), bold-cols: (),
)

// Options of `booktabs-csv(..)` (reading + structure of the head) with defaults
#let _csv-defaults = _table-defaults + (
  header: 1, header-bold: false, columns: auto, repeat-header: true,
  head-before: none, head: auto, foot: none,
  midrule-after: (), midrule-on-change: none,
)

// Options of `read-xlsx(..)` with defaults
#let _read-xlsx-defaults = (
  sheet: 1, backend: "spreet", cols: auto, rows: auto, skip: 0,
  parse: true, scope: (:), plain-cols: (), bold-rows: (), bold-cols: (),
  decimals: none, decimal-comma: false, scientific: none, formatted: true, style: false,
)

// Options of `booktabs-xlsx(..)` with defaults
#let _xlsx-defaults = _read-xlsx-defaults + (
  header: 1, header-bold: false, columns: auto, repeat-header: true,
  head-before: none, head: auto, foot: none,
  midrule-after: (), midrule-on-change: none,
)

#let _all-keys = (
  _booktabs-keys
    + _csv-defaults.keys()
    + _xlsx-defaults.keys()
    + ("table-args",)
).dedup()

#let _is-template(x) = type(x) == dictionary and x.at("__bt-template", default: false)

// Template, array of templates or none -> plain dictionary of options
// (later templates override earlier ones).
#let _flat(t) = {
  if t == none {
    (:)
  } else if type(t) == array {
    t.fold((:), (acc, x) => acc + _flat(x))
  } else {
    assert(_is-template(t), message: "fearless-booktabs: `template` expects a template from `booktabs-template(..)` (or an array of them)")
    let d = t
    let _ = d.remove("__bt-template")
    d
  }
}

/// Creates a template.
///
/// Positional arguments are other templates to be extended (later ones override
/// earlier ones); the named arguments override all of them. Every option of
/// `booktabs`, `booktabs-csv` and `booktabs-xlsx` is allowed (e.g. `align`,
/// `valign`, `row-colors`, `col-colors`, `row-aligns`, `header`, `header-bold`,
/// `bold-rows`, `columns`, `cols`, `decimal-comma`, rule widths, ...) as well as
///
/// - head-before: elements (cells, rules) between `toprule` and the header row of
///   the file, e.g. a group heading; array or function `(rows, text) => array`
/// - head: replaces the header row of the file and the rule after it; array or
///   function `(rows, text) => array`. Default `auto`: header row(s) of the
///   file + `midrule()`
/// - foot: elements between the data and `bottomrule`, e.g. a totals row; array
///   or function `(rows, text) => array`
/// - bold-cols: columns (1-based, after `cols`) set in bold
/// - midrule-after: rows after which a `midrule()` is inserted
/// - midrule-on-change: column whose change of value triggers a `midrule()`
/// - table-args: dictionary with further arguments for Typst's `table`
///
/// Options from a template that a function does not know (e.g. `sheet` for
/// `booktabs-csv`) are ignored there, so one template can serve different tables.
#let booktabs-template(..args) = {
  let t = (:)
  for base in args.pos() {
    t += _flat(base)
  }
  for (k, v) in args.named() {
    assert(
      k in _all-keys,
      message: "booktabs-template: unknown option `" + k + "`. Allowed: " + _all-keys.join(", "),
    )
    t.insert(k, v)
  }
  (__bt-template: true) + t
}
