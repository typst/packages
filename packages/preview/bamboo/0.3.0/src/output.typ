#import "frame.typ": fail, expect-frame, expect-columns, numeric, type-name
#import "agg.typ": is-agg, expect-input, input-of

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

// A number as text: `digits` decimals (none: as `str` writes it), the integer part grouped
// in threes by `thousands`, and `decimal` for the point. Minus signs are typographic (−).
#let number-text(v, digits, thousands, decimal) = {
  // ints exactly, without a detour through float
  let s = if type(v) == int { str(v) + if digits != none and digits > 0 { "." + "0" * digits } else { "" } }
    else if digits == none { str(v) } else { fixed(v, digits) }
  if s.contains("∞") { return s }
  let sign = if s.starts-with("−") { "−" } else { "" }
  let body = s.slice(sign.len())
  let (whole, frac) = if body.contains(".") { body.split(".") } else { (body, none) }
  if thousands != none and whole.len() > 3 {
    let cs = whole.clusters()
    let first = calc.rem(cs.len(), 3)
    let groups = if first > 0 { (cs.slice(0, first).join(),) } else { () }
    for i in range(first, cs.len(), step: 3) { groups.push(cs.slice(i, i + 3).join()) }
    whole = groups.join(thousands)
  }
  sign + whole + if frac == none { "" } else { decimal + frac }
}

#let check-number-args(fn, digits, thousands, decimal) = {
  if digits != none and (type(digits) != int or digits < 0) { fail(fn, "digits must be a non-negative integer or none") }
  if thousands != none and type(thousands) != str { fail(fn, "thousands must be text or none, e.g. \",\"") }
  if type(decimal) != str { fail(fn, "decimal must be text, e.g. \",\"") }
}

/// A `format` function for numbers: `digits` decimals (default: as Typst shows the value),
/// digits grouped by `thousands` (e.g. `","`), `decimal` for the point, and `prefix` and
/// `suffix` around it, e.g. `number(digits: 2, thousands: ",", prefix: "$")`; a minus sign
/// goes before the prefix. Missing values show as "–".
#let number(digits: none, thousands: none, decimal: ".", prefix: "", suffix: "") = {
  check-number-args("number", digits, thousands, decimal)
  v => if v == none { [–] } else if type(v) not in numeric {
    fail("number", "expected a number, found " + type-name(v))
  } else {
    let s = number-text(v, digits, thousands, decimal)
    // the sign before the prefix: −$5.00, not $−5.00
    let sign = if s.starts-with("−") { "−" } else { "" }
    let s = s.slice(sign.len())
    // one piece of text when it can be, so it reads (and compares) as plain text
    if type(prefix) == str and type(suffix) == str { [#(sign + prefix + s + suffix)] } else { [#sign#prefix#s#suffix] }
  }
}

/// A `format` function that shows fractions as percentages: 0.256 as "25.6%" with
/// `digits: 1` (default 0). `thousands` and `decimal` are as for `number`.
#let percent(digits: 0, thousands: none, decimal: ".") = {
  // none would show float noise such as 28.999999999999996%
  if type(digits) != int { fail("percent", "digits must be a non-negative integer") }
  check-number-args("percent", digits, thousands, decimal)
  v => if v == none { [–] } else if type(v) not in numeric {
    fail("percent", "expected a number, found " + type-name(v))
  } else { [#(number-text(v * 100, digits, thousands, decimal) + "%")] }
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
/// - totals: a bold row at the end, written `column: aggregation` over all rows, e.g.
///   `(units: sum("units"))`, shown with the column's format. The first column shows "Total", or the text given for it,
///   e.g. `(region: [Gesamt], units: sum("units"))`.
/// - group: a column whose values become full-width heading rows wherever they change (sort
///   by it first); the column itself is left out.
/// - highlight: per-column functions from a present value to a cell fill or `none`, e.g.
///   `(profit: v => if v < 0 { red.lighten(70%) })`.
/// - ..args: passed to `table()` (e.g. `columns`, `align`, `stroke`). By default number
///   columns are right-aligned and others left-aligned.
#let table(t, format: (:), digits: none, max-rows: 50, totals: none, group: none, highlight: (:), ..args) = {
  expect-frame("table", t)
  if args.pos().len() > 0 { fail("table", "extra cells can't be added; use named table() arguments only") }
  if type(format) != dictionary { fail("table", "format must be a dictionary of column name to function") }
  expect-columns("table", t, format.keys())
  for (name, f) in format {
    if type(f) != function { fail("table", "format for " + repr(name) + " must be a function, found " + type-name(f)) }
    for (k, maker) in (("number", number), ("percent", percent)) {
      if f == maker { fail("table", "format for " + repr(name) + " is bamboo." + k + " itself; call it to make a format, e.g. " + k + "() or " + k + "(digits: 2)") }
    }
  }
  if digits != none and (type(digits) != int or digits < 0) { fail("table", "digits must be a non-negative integer or none") }
  if max-rows != none and (type(max-rows) != int or max-rows < 0) { fail("table", "max-rows must be a non-negative integer or none") }

  if type(highlight) != dictionary { fail("table", "highlight must be a dictionary of column name to function") }
  expect-columns("table", t, highlight.keys())
  for (name, f) in highlight { if type(f) != function { fail("table", "highlight for " + repr(name) + " must be a function") } }
  if group != none {
    if type(group) != str { fail("table", "group must name one column") }
    expect-columns("table", t, (group,))
    if t.cols.len() == 1 { fail("table", "group needs another column to show") }
    if group in highlight { fail("table", "the group column isn't shown, so it can't be highlighted") }
  }

  let names = t.cols.keys().filter(n => n != group)
  if names.len() == 0 { fail("table", "the frame has no columns") }
  let shown = if max-rows == none { t.n } else { calc.min(max-rows, t.n) }
  let float-value(v) = if v == none { show-value(v) } else { [#fixed(v, digits)] }
  let fmt-of(n) = format.at(n, default: if digits != none and t.schema.at(n) == float { float-value } else { show-value })
  let fmts = names.map(fmt-of)
  let fills = names.map(n => highlight.at(n, default: none))

  // the totals row, one cell per shown column
  let total-row = if totals == none { () } else {
    if type(totals) != dictionary { fail("table", "totals must be a dictionary of column name to aggregation, e.g. (units: bamboo.sum(\"units\"))") }
    expect-columns("table", t, totals.keys())
    let label = [Total]
    for (name, a) in totals {
      if name == group { fail("table", "the group column isn't shown, so it can't have a total") }
      if name == names.first() and type(a) in (str, content) { label = a; continue }
      if not is-agg(a) { fail("table", "the total for " + repr(name) + " must be an aggregation such as bamboo.sum(\"x\")" + if name == names.first() { ", or its label" } else { "" } + ", found " + type-name(a) + if type(a) == function { " (call it: " + repr(a) + "(\"x\"), not " + repr(a) + ")" } else { "" }) }
      expect-input("table", t, a)
    }
    let cells = names.zip(fmts).map(((n, f)) => {
      let a = totals.at(n, default: none)
      if is-agg(a) {
        let v = (a.reduce)(input-of(t, a))
        // `digits` also applies to a float total, such as a mean, in an int column
        let f = if n not in format and digits != none and type(v) == float { float-value } else { f }
        [#f(v)]
      }
      else if n == names.first() { label } else { [] }
    })
    (std.table.hline(),) + cells.map(c => std.table.cell(strong(c)))
  }

  // a loop over zipped columns, not a per-row closure capturing the frame (which would hash
  // it on every row)
  let body = ()
  let gvals = if group == none { none } else { t.cols.at(group) }
  let gfmt = if group == none { none } else { fmt-of(group) }
  let prev = none
  for (i, vals) in array.zip(..names.map(n => t.cols.at(n).slice(0, shown))).enumerate() {
    if group != none and (i == 0 or gvals.at(i) != prev) {
      body.push(std.table.cell(colspan: names.len(), strong[#gfmt(gvals.at(i))]))
      prev = gvals.at(i)
    }
    for (((v, f), h), n) in vals.zip(fmts).zip(fills).zip(names) {
      let fill = if h != none and v != none { h(v) }
      if type(fill) not in (type(none), color, gradient, tiling) {
        fail("table", "highlight for " + repr(n) + " must return a fill such as red.lighten(70%) or none, found " + type-name(fill))
      }
      body.push(if fill == none { [#f(v)] } else { std.table.cell(fill: fill)[#f(v)] })
    }
  }
  let more = if shown < t.n { (std.table.cell(colspan: names.len())[… #(t.n - shown) more rows],) } else { () }
  std.table(
    ..((columns: names.len(), align: names.map(n => if t.schema.at(n) in numeric { right } else { left })) + args.named()),
    std.table.header(..names.map(n => [#n])),
    ..body,
    ..more,
    ..total-row,
  )
}
