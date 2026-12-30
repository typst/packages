#import "frame.typ": fail, expect-frame, expect-columns, numeric

// A float with exactly `d` decimals, e.g. 2.5 → "2.50" (infinities and NaN as is).
// Halves round away from zero. Past about 15 significant digits rounding adds noise, so
// there the shortest form is cut (not rounded) to `d` decimals instead.
#let fixed(v, d) = {
  if v != v or calc.abs(v) == float.inf { return str(v) }
  if calc.abs(v) < 0.5 * calc.pow(10.0, -d) { v = 0.0 } // no "−0.00"
  let s = if d > 14 or calc.abs(v) * calc.pow(10.0, d) >= 9e15 { str(v) } else { str(calc.round(v, digits: d)) }
  let (whole, frac) = if s.contains(".") { s.split(".") } else { (s, "") }
  if d == 0 { return whole }
  frac = frac.slice(0, calc.min(d, frac.len()))
  // cutting (not rounding) can leave only zeros behind a minus sign
  if whole == "−0" and frac.trim("0") == "" { whole = "0" }
  whole + "." + frac + "0" * (d - frac.len())
}

#let show-value(v) = if v == none { [–] } else if type(v) == datetime { v.display() } else if type(v) == bool { if v [true] else [false] } else { [#v] }

/// Renders a frame with Typst's `table()`. Its header repeats on every page.
///
/// - format: per-column functions from value to content, e.g. `(price: v => [\$#v])`;
///   they also receive `none` for missing values.
/// - digits: decimals to show for float columns, e.g. `digits: 2` shows 2.50 (default
///   `none`: as Typst displays them). A `format` function for a column takes precedence.
/// - max-rows: rows to show before truncating (default 50; `none` shows all). Large tables are
///   slow and memory-hungry to lay out, so summarise before displaying.
/// - ..args: passed to `table()` (e.g. `columns`, `align`, `stroke`). By default number
///   columns are right-aligned and others left-aligned.
#let table(t, format: (:), digits: none, max-rows: 50, ..args) = {
  expect-frame("table", t)
  if args.pos().len() > 0 { fail("table", "extra cells can't be added; use named table() arguments only") }
  if type(format) != dictionary { fail("table", "format must be a dictionary of column name to function") }
  expect-columns("table", t, format.keys())
  for (name, f) in format { if type(f) != function { fail("table", "format for " + repr(name) + " must be a function") } }
  if digits != none and (type(digits) != int or digits < 0) { fail("table", "digits must be a non-negative integer or none") }
  if max-rows != none and (type(max-rows) != int or max-rows < 0) { fail("table", "max-rows must be a non-negative integer or none") }

  let names = t.cols.keys()
  if names.len() == 0 { fail("table", "the frame has no columns") }
  let shown = if max-rows == none { t.n } else { calc.min(max-rows, t.n) }
  let float-value(v) = if v == none { show-value(v) } else { [#fixed(v, digits)] }
  let fmts = names.map(n => format.at(n, default: if digits != none and t.schema.at(n) == float { float-value } else { show-value }))
  // slice and zip the columns: a per-row closure capturing the frame would hash it on every row
  let body = array.zip(..names.map(n => t.cols.at(n).slice(0, shown))).map(vals => vals.zip(fmts).map(((v, f)) => [#f(v)])).flatten()
  let more = if shown < t.n { (std.table.cell(colspan: names.len())[… #(t.n - shown) more rows],) } else { () }
  std.table(
    ..((columns: names.len(), align: names.map(n => if t.schema.at(n) in numeric { right } else { left })) + args.named()),
    std.table.header(..names.map(n => [#n])),
    ..body,
    ..more,
  )
}
