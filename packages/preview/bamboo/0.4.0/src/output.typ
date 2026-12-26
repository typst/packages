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

#let check-number-args(fn, digits, thousands, decimal, negative, negative-fill) = {
  if digits != none and (type(digits) != int or digits < 0) { fail(fn, "digits must be a non-negative integer or none") }
  if thousands != none and type(thousands) != str { fail(fn, "thousands must be text or none, e.g. \",\"") }
  if type(decimal) != str { fail(fn, "decimal must be text, e.g. \",\"") }
  if negative not in ("minus", "parens") { fail(fn, "negative must be \"minus\" (−5) or \"parens\" ((5)), found " + repr(negative)) }
  if negative-fill != none and type(negative-fill) not in (color, gradient, tiling) { fail(fn, "negative-fill must be a color such as red, or none") }
}

// A formatted number's text, `body` without its sign, as `negative` and `negative-fill` ask.
#let signed(sign, body, negative, negative-fill) = {
  let s = if sign == "" { body } else if negative == "parens" { "(" + body + ")" } else { sign + body }
  if sign != "" and negative-fill != none { text(fill: negative-fill, s) } else { [#s] }
}

/// A `format` function for numbers: `digits` decimals (default: as Typst shows the value),
/// digits grouped by `thousands` (e.g. `","`), `decimal` for the point, and `prefix` and
/// `suffix` around it, e.g. `number(digits: 2, thousands: ",", prefix: "$")`; a minus sign
/// goes before the prefix. `negative: "parens"` writes negative numbers as accountants do,
/// (1,234.50) or ($5.00), and `negative-fill` colours them, e.g. `negative-fill: red`.
/// Missing values show as "–".
#let number(digits: none, thousands: none, decimal: ".", prefix: "", suffix: "", negative: "minus", negative-fill: none) = {
  check-number-args("number", digits, thousands, decimal, negative, negative-fill)
  v => if v == none { [–] } else if type(v) not in numeric {
    fail("number", "expected a number, found " + type-name(v))
  } else {
    let s = number-text(v, digits, thousands, decimal)
    // the sign before the prefix: −$5.00, not $−5.00
    let sign = if s.starts-with("−") { "−" } else { "" }
    let s = s.slice(sign.len())
    // one piece of text when it can be, so it reads (and compares) as plain text
    if type(prefix) == str and type(suffix) == str { signed(sign, prefix + s + suffix, negative, negative-fill) }
    else {
      let body = if sign != "" and negative == "parens" { [(#prefix#s#suffix)] } else { [#sign#prefix#s#suffix] }
      if sign != "" and negative-fill != none { text(fill: negative-fill, body) } else { body }
    }
  }
}

/// A `format` function that shows fractions as percentages: 0.256 as "25.6%" with
/// `digits: 1` (default 0). `thousands`, `decimal`, `negative` and `negative-fill` are as for
/// `number`.
#let percent(digits: 0, thousands: none, decimal: ".", negative: "minus", negative-fill: none) = {
  // none would show float noise such as 28.999999999999996%
  if type(digits) != int { fail("percent", "digits must be a non-negative integer") }
  check-number-args("percent", digits, thousands, decimal, negative, negative-fill)
  v => if v == none { [–] } else if type(v) not in numeric {
    fail("percent", "expected a number, found " + type-name(v))
  } else {
    let s = number-text(v * 100, digits, thousands, decimal) + "%"
    let sign = if s.starts-with("−") { "−" } else { "" }
    signed(sign, s.slice(sign.len()), negative, negative-fill)
  }
}

/// A p-value as papers write it, never as 0.000: `p-value(0.188)` for running text gives
/// _p_ = 0.188, and _p_ < 0.001 below what `digits` (1 to 14, default 3) can show, or
/// _p_ > 0.999 for one below 1 that would round to it. Without a value, a
/// `format` function for a table column, which leaves out the _p_: 0.188 or <0.001.
/// `decimal` is the point. A missing p-value shows as "–".
#let p-value(..args, digits: 3, decimal: ".") = {
  let fail = fail.with("p-value")
  if args.named().len() > 0 { fail("unexpected argument " + repr(args.named().keys().first())) }
  if args.pos().len() > 1 { fail("expected one p-value, found " + str(args.pos().len())) }
  if type(digits) != int or digits < 1 or digits > 14 { fail("digits must be a whole number from 1 to 14") }
  if type(decimal) != str { fail("decimal must be text, e.g. \",\"") }
  // the relation and the number, or none for a missing value
  let parts(p) = {
    if p == none { return none }
    if type(p) not in numeric { fail("expected a number, found " + type-name(p)) }
    if p != p or p < 0 or p > 1 { fail("a p-value is between 0 and 1, found " + repr(p)) }
    let least = calc.pow(10.0, -digits)
    let most = fixed(1 - least, digits)
    let (rel, s) = if p < least { ("<", fixed(least, digits)) }
      else if p < 1 and fixed(p, digits) == fixed(1, digits) { (">", most) }
      else { ("=", fixed(p, digits)) }
    (rel, s.replace(".", decimal))
  }
  if args.pos().len() == 0 {
    return p => { let r = parts(p); if r == none { [–] } else { [#(if r.at(0) == "=" { "" } else { r.at(0) } + r.at(1))] } }
  }
  let r = parts(args.pos().first())
  // boxed, so no line breaks after the sign
  if r == none { [–] } else { box($p #(("<": sym.lt, ">": sym.gt, "=": sym.eq).at(r.at(0))) #r.at(1)$) }
}

#let show-value(v) = if v == none { [–] } else if type(v) == datetime { v.display() } else if type(v) == bool { if v [true] else [false] } else { [#v] }

// A length above zero, such as 2cm or 1em (`.abs` alone is 0pt for 1em).
#let positive-length(v) = type(v) == length and v.abs >= 0pt and v.em >= 0 and (v.abs > 0pt or v.em > 0)

/// A small line chart of numbers, for a table cell or running text: `sparkline((3, 5, 4, 8))`.
/// Each line is scaled to its own smallest and largest value; `none` (and infinity) leaves a
/// gap, and the last value (and any value with gaps on both sides) gets a dot. `stroke` sets
/// the line, e.g. `1pt + green`.
#let sparkline(values, width: 2cm, height: 1em, stroke: 0.8pt + rgb("#3a6ea5")) = {
  if type(values) != array { fail("sparkline", "expected an array of numbers, found " + type-name(values)) }
  for v in values { if v != none and type(v) not in numeric { fail("sparkline", "the values must be numbers or none, found " + type-name(v)) } }
  for (name, v) in (("width", width), ("height", height)) {
    if not positive-length(v) { fail("sparkline", name + " must be a positive length, e.g. 2cm") }
  }
  if stroke == none or stroke == auto or type(stroke) not in (length, color, gradient, tiling, dictionary, std.stroke) {
    fail("sparkline", "stroke must be a stroke such as 1pt + green, found " + type-name(stroke))
  }
  // NaN and infinity leave gaps, like none
  let vs = values.map(v => if v == none or v != v or calc.abs(float(v)) == float.inf { none } else { v })
  let present = vs.filter(v => v != none)
  let (lo, hi) = if present.len() == 0 { (0, 0) } else { (calc.min(..present), calc.max(..present)) }
  let n = vs.len()
  let thickness = std.stroke(stroke).thickness
  if thickness == auto { thickness = 1pt }
  // each value's point as a share of the box (none for gaps), and which get a dot: worked
  // out before `context`, so only the lengths are resolved at layout (em is known only there)
  let pts = ()
  let dots = ()
  let last = none
  for (i, v) in vs.enumerate() {
    if v == none { pts.push(none); continue }
    // floats, so the span of the largest ints doesn't overflow
    pts.push((
      if n < 2 { 0.5 } else { i / (n - 1) },
      if hi == lo { 0.5 } else { (float(hi) - float(v)) / (float(hi) - float(lo)) },
    ))
    // gaps on both sides (the last value gets its dot below)
    if vs.at(i - 1, default: none) == none or i == 0 {
      if vs.at(i + 1, default: none) == none and vs.slice(i + 1).any(w => w != none) { dots.push(i) }
    }
    last = i
  }
  if last != none { dots.push(last) }
  let paint = std.stroke(stroke).paint
  if paint == auto { paint = black }
  context {
    let (width, height) = (width.to-absolute(), height.to-absolute())
    // the dot's radius, at least the line's thickness so the line doesn't hide it; the line
    // keeps clear of the box's edges by it (a box smaller than the dot shrinks it)
    let r = calc.min(calc.max(1.2pt, thickness.to-absolute()), width / 2, height / 2)
    let xy(f) = (r + (width - 2 * r) * f.at(0), r + (height - 2 * r) * f.at(1))
    box(width: width, height: height, {
      let segs = ()
      for (i, f) in pts.enumerate() {
        if f == none { continue }
        segs.push(if i > 0 and pts.at(i - 1) != none { curve.line(xy(f)) } else { curve.move(xy(f)) })
      }
      place(curve(stroke: stroke, ..segs))
      for i in dots {
        let (x, y) = xy(pts.at(i))
        place(dx: x - r, dy: y - r, circle(radius: r, fill: paint, stroke: none))
      }
    })
  }
}

// A value with a bar behind it, `frac` of `width` long. The value's box is `width` wide, or
// the value's width if wider, and sits where the cell's alignment puts it; the bar starts
// where a `width`-wide box would, so every bar of a column shares a start and a scale. (A
// share of the cell would stretch an auto-sized column.)
// `reserve` is room kept free in the cell, for an icon. Inline, so it can follow the icon.
#let bar-cell(body, frac, fill, width, reserve: 0pt) = box(layout(size => {
  let room = calc.max(0pt, size.width - reserve.to-absolute())
  // no wider than a fixed-width column (every cell of a column has the same width, so the
  // bars still share a scale); in an auto-sized column `size` is the whole page width
  let width = calc.min(width.to-absolute(), room)
  // a value wider than the cell wraps inside it
  let w = calc.min(room, calc.max(width, measure(body).width))
  // a `width`-wide slot placed as the cell aligns its content (place resolves start and end
  // by the text's direction, also when only `lang` sets it), with the bar at its left
  let x = align.alignment.x
  box(width: w, {
    place(horizon + if x == none { start } else { x }, box(width: width, align(left, box(width: frac * width, height: 0.8em, fill: fill))))
    body
  })
}))

// What a column with bars beside its values shows without a bar (a missing value, a total),
// in the room the values get, so that it lines up with them.
#let in-slot(values, body) = context box(width: calc.max(measure(values).width, measure(body).width), {
  set par(first-line-indent: 0pt)
  align(right, body)
})

// A value with its bar beside it: the bar at `side` of a `width`-wide slot, the value on the
// other side. `values` is all the column's, stacked to measure the widest, so each cell keeps
// the same room for its value and the bars share a start and a scale. `reserve` as in
// `bar-cell`.
#let bar-beside(body, frac, fill, width, side: left, values: [], reserve: 0pt) = box(layout(size => {
  let room = calc.max(0pt, size.width - reserve.to-absolute())
  let gap = 0.5em.to-absolute()
  let value-width = calc.min(room, measure(values).width)
  let width = calc.min(width.to-absolute(), calc.max(0pt, room - gap - value-width))
  box(width: calc.min(room, width + gap + value-width), {
    set par(first-line-indent: 0pt) // an indent would push the value onto its bar
    place(horizon + side, box(width: width, align(side, box(width: frac * width, height: 0.8em, fill: fill))))
    align(side.inv(), box(width: value-width, align(right, body)))
  })
}))

// Icons for `table(icons: ...)`, drawn rather than typed so they don't depend on the font.
#let icon-size = 0.6em
#let tri(points, fill) = box(baseline: -0.05em, polygon(fill: fill, stroke: none, ..points))
#let icon-shapes = (
  up: tri(((0pt, 0.55em), (0.3em, 0pt), (0.6em, 0.55em)), rgb("#2e7d32")),
  down: tri(((0pt, 0pt), (0.3em, 0.55em), (0.6em, 0pt)), rgb("#c62828")),
  flat: tri(((0.05em, 0pt), (0.55em, 0.275em), (0.05em, 0.55em)), rgb("#9e9e9e")),
  high: box(baseline: -0.05em, circle(radius: 0.28em, fill: rgb("#2e7d32"), stroke: none)),
  mid: box(baseline: -0.05em, circle(radius: 0.28em, fill: rgb("#f9a825"), stroke: none)),
  low: box(baseline: -0.05em, circle(radius: 0.28em, fill: rgb("#c62828"), stroke: none)),
)
// A value with its icon at the cell's start (left, or right in right-to-left text); the space
// before the value keeps them apart.
#let icon-room = icon-size + 0.35em
#let with-icon(icon, body) = [#place(start + horizon, icon)#h(icon-room)#body]

// Default colour scales: see-through, so they work on light and dark pages.
#let scale-blue = rgb("#3a6ea5")
#let scale-gradients = (
  sequential: gradient.linear(scale-blue.transparentize(100%), scale-blue.transparentize(40%)),
  diverging: gradient.linear(red.transparentize(45%), luma(255).transparentize(100%), scale-blue.transparentize(40%)),
)

/// Renders a frame with Typst's `table()`. Its header repeats on every page.
///
/// - format: per-column functions from value to content, e.g. `(price: v => [\$#v])`;
///   they also receive `none` for missing values.
/// - digits: decimals to show for float columns, e.g. `digits: 2` shows 2.50 (default
///   `none`: as Typst displays them). A `format` function for a column takes precedence.
/// - labels: header text or content for columns, sparkline columns included, e.g.
///   `(price: [Price (€)], r2: $R^2$)`; other columns show their name. Every other option
///   still takes the column's own name.
/// - max-rows: rows to show before truncating (default 50; `none` shows all). Large tables are
///   slow and memory-hungry to lay out, so summarise before displaying.
/// - totals: a bold row at the end, written `column: aggregation` over all rows, e.g.
///   `(units: sum("units"))`, shown with the column's format. The first column shows "Total", or the text given for it,
///   e.g. `(region: [Gesamt], units: sum("units"))`.
/// - group: a column whose values become full-width heading rows wherever they change (sort
///   by it first); the column itself is left out.
/// - highlight: per-column functions from a present value to a cell fill or `none`, e.g.
///   `(profit: v => if v < 0 { red.lighten(70%) })`.
/// - bars: number columns to draw a bar behind each value in, scaled to the column's largest
///   absolute value: `("units",)`, or with a fill, `(units: green.lighten(60%))`. Negative
///   values get a red bar. `bar-width` is the longest bar (default 2.5cm); bars follow the
///   column's alignment, so they line up when it is left, centred or right. With an `align`,
///   `(units: (align: left, fill: green))`, the bar is on that side of the value (`left`,
///   `right`, `start` or `end`), not behind it; `auto`, the default, draws it behind the value.
/// - sparklines: new columns, shown last, each a small line chart of a row's values in the
///   columns named, e.g. `(trend: ("Q1", "Q2", "Q3", "Q4"))` after a `pivot`.
/// - scale: number columns whose cells are shaded by value, as a heatmap: `("Q1", "Q2")`, or
///   per column `auto` (clear to blue), `"diverging"` (red below 0, blue above, centred
///   on 0) or a `gradient` sampled from low to high, e.g. `(change: "diverging")`.
/// - scale-range: what the shades span: `"column"` (each column's own smallest to largest
///   value, the default), `"all"` (one range over all the scaled columns) or a pair of
///   numbers such as `(0, 1)`, used as given (a diverging scale is then centred on its
///   middle; values outside get the end colours).
/// - icons: number columns with an icon before each value: `"arrows"` (▲ above 0,
///   ▼ below, ▶ at 0) or `"dots"` (green, amber and red for the top, middle and bottom third
///   of the column's range), e.g. `(change: "arrows")`.
/// - header-groups: labels over adjacent columns, as a second header row above them, e.g.
///   `(Sales: ("Q1", "Q2", "Q3", "Q4"))`.
/// - subtotals: with `group`, a bold row after each group's rows, written as `totals` and
///   worked out over the group's rows, e.g. `(units: sum("units"))`; the first column says
///   "Subtotal", or the text given for it. A group cut short by `max-rows` gets none. As
///   with the headings, each run of a group's value counts as a group, so sort by it first.
/// - merge: columns whose repeated values are shown once, in a cell spanning their rows, e.g.
///   `("region", "year")`; a column's runs also end where a group starts or where the run of
///   a column before it in `merge` ends, so later columns nest in earlier ones.
/// - row-fill: a function from a row (a dictionary of every column's value) to a fill for the
///   whole row, or `none`, e.g. `row => if row.units > 100 { yellow.lighten(60%) }`.
/// - striped: `true` for a light grey on every other row (starting afresh in each group run), or
///   a fill for it.
/// - top, bottom: number columns whose largest (or smallest) n values are filled green (or
///   red), ties included: `(units: 3)`, or with a fill, `(units: (3, yellow))`.
///   Cell fills go highlight, then top and bottom, then scale, then row-fill and striped (which
///   leave merged cells spanning several rows alone). Ranges for bars, scales, icons and top
///   and bottom are over all rows, also those `max-rows` hides; infinite values get none.
/// - ..args: passed to `table()` (e.g. `columns`, `align`, `stroke`). By default number
///   columns are right-aligned and others left-aligned.
#let table(t, format: (:), digits: none, labels: (:), max-rows: 50, totals: none, group: none, highlight: (:), bars: (:), bar-width: 2.5cm, sparklines: (:), scale: (:), scale-range: "column", icons: (:), header-groups: (:), subtotals: none, merge: (), row-fill: none, striped: false, top: (:), bottom: (:), ..args) = {
  expect-frame("table", t)
  if args.pos().len() > 0 { fail("table", "extra cells can't be added; use named table() arguments only") }
  if type(format) != dictionary { fail("table", "format must be a dictionary of column name to function") }
  expect-columns("table", t, format.keys())
  for (name, f) in format {
    if type(f) != function { fail("table", "format for " + repr(name) + " must be a function, found " + type-name(f)) }
    for (k, maker) in (("number", number), ("percent", percent), ("p-value", p-value)) {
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

  if type(bars) == array {
    for n in bars { if type(n) != str { fail("table", "bars must name number columns, e.g. bars: (\"units\",), found " + type-name(n)) } }
    bars = bars.map(n => (n, auto)).to-dict()
  }
  if type(bars) != dictionary { fail("table", "bars must name number columns, e.g. bars: (\"units\",) or bars: (units: green.lighten(60%))") }
  expect-columns("table", t, bars.keys())
  if not positive-length(bar-width) { fail("table", "bar-width must be a positive length, e.g. 3cm") }
  // each bar column's fill, side and the largest absolute value it is scaled to
  let bar-of = (:)
  for (name, spec) in bars {
    if name == group { fail("table", "the group column isn't shown, so it can't have bars") }
    if t.schema.at(name) not in numeric and t.cols.at(name).any(v => v != none) { fail("table", "bars need a number column, but " + repr(name) + " has type " + repr(t.schema.at(name))) }
    let (fill, side) = if type(spec) == dictionary {
      for k in spec.keys() { if k not in ("fill", "align") { fail("table", "bars for " + repr(name) + " can set fill and align, found " + repr(k)) } }
      (spec.at("fill", default: auto), spec.at("align", default: auto))
    } else { (spec, auto) }
    if side not in (auto, left, right, start, end) { fail("table", "the bar align for " + repr(name) + " must be left, right, start, end or auto, found " + repr(side)) }
    if fill != auto and type(fill) not in (color, gradient, tiling) { fail("table", "the bar fill for " + repr(name) + " must be a color such as green.lighten(60%), or auto") }
    let top = 0
    // floats, so the smallest int's absolute value doesn't overflow
    for v in t.cols.at(name) { if v != none { let a = calc.abs(float(v)); if a != float.inf and a > top { top = a } } }
    // see-through fills keep the value readable on light and dark pages
    bar-of.insert(name, (fill: if fill == auto { rgb("#3a6ea5").transparentize(60%) } else { fill }, side: side, top: top))
  }
  if type(sparklines) != dictionary { fail("table", "sparklines must be a dictionary of new column to the columns it draws, e.g. (trend: (\"Q1\", \"Q2\", \"Q3\"))") }
  for (name, cols) in sparklines {
    if name in names or name == group { fail("table", "the sparkline column " + repr(name) + " would clash with a column; give it another name") }
    if type(cols) != array or cols.len() < 2 { fail("table", "sparkline " + repr(name) + " needs an array of at least two columns, e.g. (\"Q1\", \"Q2\", \"Q3\")") }
    expect-columns("table", t, cols)
    for c in cols { if t.schema.at(c) not in numeric and t.cols.at(c).any(v => v != none) { fail("table", "sparkline " + repr(name) + " needs number columns, but " + repr(c) + " has type " + repr(t.schema.at(c))) } }
  }
  let spark-names = sparklines.keys()
  let width = names.len() + spark-names.len()

  // the finite present values of a number column, as floats
  let finite(name) = t.cols.at(name).filter(v => v != none and calc.abs(float(v)) != float.inf).map(float)
  let need-numbers(what, name) = {
    if name == group { fail("table", "the group column isn't shown, so it can't have " + what) }
    if t.schema.at(name) not in numeric and t.cols.at(name).any(v => v != none) { fail("table", what + " need a number column, but " + repr(name) + " has type " + repr(t.schema.at(name))) }
  }

  if type(scale) == array {
    for n in scale { if type(n) != str { fail("table", "scale must name number columns, e.g. scale: (\"Q1\", \"Q2\"), found " + type-name(n)) } }
    scale = scale.map(n => (n, auto)).to-dict()
  }
  if type(scale) != dictionary { fail("table", "scale must name number columns, e.g. scale: (\"Q1\", \"Q2\") or scale: (change: \"diverging\")") }
  expect-columns("table", t, scale.keys())
  let fixed-range = type(scale-range) == array
  if fixed-range {
    if scale-range.len() != 2 or scale-range.any(v => type(v) not in numeric) or not (scale-range.at(0) < scale-range.at(1)) {
      fail("table", "scale-range must be \"column\", \"all\" or two increasing numbers such as (0, 1), found " + repr(scale-range))
    }
  } else if scale-range not in ("column", "all") {
    fail("table", "scale-range must be \"column\", \"all\" or two numbers such as (0, 1), found " + repr(scale-range))
  }
  // each scaled column's gradient and the range it spans
  let scale-of = (:)
  let all-values = ()
  for (name, kind) in scale {
    need-numbers("colour scales", name)
    if kind != auto and kind != "diverging" and type(kind) != gradient {
      fail("table", "the scale for " + repr(name) + " must be auto, \"diverging\" or a gradient, found " + repr(kind))
    }
    if scale-range == "all" { all-values += finite(name) }
  }
  for (name, kind) in scale {
    let vs = if scale-range == "all" { all-values } else if fixed-range { () } else { finite(name) }
    let (lo, hi) = if fixed-range { scale-range.map(float) } else if vs.len() == 0 { (0.0, 0.0) } else { (calc.min(..vs), calc.max(..vs)) }
    // diverging scales are centred on 0 (a fixed range is used as given)
    if kind == "diverging" and not fixed-range { let m = calc.max(calc.abs(lo), calc.abs(hi)); (lo, hi) = (-m, m) }
    let g = if kind == auto { scale-gradients.sequential } else if kind == "diverging" { scale-gradients.diverging } else { kind }
    scale-of.insert(name, (gradient: g, lo: lo, hi: hi))
  }

  if type(icons) != dictionary { fail("table", "icons must be a dictionary of column to \"arrows\" or \"dots\", e.g. (change: \"arrows\")") }
  expect-columns("table", t, icons.keys())
  // each icon column's kind, and for dots the column's range
  let icon-of = (:)
  for (name, kind) in icons {
    need-numbers("icons", name)
    if kind not in ("arrows", "dots") { fail("table", "the icons for " + repr(name) + " must be \"arrows\" or \"dots\", found " + repr(kind)) }
    let vs = finite(name)
    let (lo, hi) = if vs.len() == 0 { (0.0, 0.0) } else { (calc.min(..vs), calc.max(..vs)) }
    icon-of.insert(name, (kind: kind, lo: lo, hi: hi))
  }

  // the header: one row, or two with the group labels above their columns
  let shown-names = names + spark-names
  if type(labels) != dictionary { fail("table", "labels must be a dictionary of column name to its header, e.g. (price: [Price (€)])") }
  for (name, label) in labels {
    if name == group { fail("table", "the group column isn't shown, so it can't have a label") }
    if name not in shown-names { expect-columns("table", t, (name,)) }
    if type(label) not in (str, content, symbol) { fail("table", "the label for " + repr(name) + " must be text or content, found " + type-name(label)) }
  }
  let label-for(n) = [#labels.at(n, default: n)]
  if type(header-groups) != dictionary { fail("table", "header-groups must be a dictionary of label to adjacent columns, e.g. (Sales: (\"Q1\", \"Q2\"))") }
  let group-at = (:) // first column's position → (label, column count)
  let grouped = ()
  for (label, cols) in header-groups {
    if type(cols) != array or cols.len() == 0 or cols.any(c => type(c) != str) { fail("table", "header group " + repr(label) + " needs an array of column names, e.g. (\"Q1\", \"Q2\")") }
    let seen = ()
    for c in cols {
      if c == group { fail("table", "the group column isn't shown, so it can't be in a header group") }
      if c not in shown-names { expect-columns("table", t, (c,)) }
      if c in seen { fail("table", "the column " + repr(c) + " is named twice in header group " + repr(label)) }
      if c in grouped { fail("table", "the column " + repr(c) + " is in two header groups") }
      seen.push(c)
      grouped.push(c)
    }
    let pos = cols.map(c => shown-names.position(n => n == c)).sorted()
    if pos.last() - pos.first() + 1 != pos.len() { fail("table", "header group " + repr(label) + " needs adjacent columns; select or reorder the columns first") }
    group-at.insert(str(pos.first()), (label, pos.len()))
  }
  let header = if header-groups.len() == 0 { shown-names.map(label-for) } else {
    let upper = ()
    for (i, n) in shown-names.enumerate() {
      let g = group-at.at(str(i), default: none)
      if g != none { upper.push(std.table.cell(colspan: g.at(1), align: center)[#g.at(0)]) }
      else if n not in grouped { upper.push(std.table.cell(rowspan: 2, align: std.bottom, label-for(n))) }
    }
    upper + shown-names.filter(n => n in grouped).map(label-for)
  }
  let shown = if max-rows == none { t.n } else { calc.min(max-rows, t.n) }
  let float-value(v) = if v == none { show-value(v) } else { [#fixed(v, digits)] }
  let fmt-of(n) = format.at(n, default: if digits != none and t.schema.at(n) == float { float-value } else { show-value })
  let fmts = names.map(fmt-of)
  let fills = names.map(n => highlight.at(n, default: none))

  // the shown values of the columns with bars beside them, to keep room for the widest
  let beside = (:)
  for (n, f) in names.zip(fmts) {
    if n in bar-of and bar-of.at(n).side != auto { beside.insert(n, stack(..t.cols.at(n).slice(0, shown).filter(v => v != none).map(v => [#f(v)]))) }
  }

  // a summary row's aggregations, checked: `what` is "total" or "subtotal"
  let check-summary(what, spec) = {
    if type(spec) != dictionary { fail("table", what + "s must be a dictionary of column name to aggregation, e.g. (units: bamboo.sum(\"units\"))") }
    expect-columns("table", t, spec.keys())
    for (name, a) in spec {
      if name == group { fail("table", "the group column isn't shown, so it can't have a " + what) }
      if name == names.first() and type(a) in (str, content) { continue }
      if not is-agg(a) { fail("table", "the " + what + " for " + repr(name) + " must be an aggregation such as bamboo.sum(\"x\")" + if name == names.first() { ", or its label" } else { "" } + ", found " + type-name(a) + if type(a) == function { " (call it: " + repr(a) + "(\"x\"), not " + repr(a) + ")" } else { "" }) }
      expect-input("table", t, a)
    }
  }
  // a bold summary row, one cell per shown column; `inputs` holds each aggregation's input
  // (passed in, not looked up from the frame, which a closure would hash on every call)
  let summary-cells(spec, label, inputs) = {
    let cells = ()
    for (n, f) in names.zip(fmts) {
      let a = spec.at(n, default: none)
      cells.push(if is-agg(a) {
        let v = (a.reduce)(inputs.at(n))
        // `digits` also applies to a float total, such as a mean, in an int column
        let f = if n not in format and digits != none and type(v) == float { float-value } else { f }
        let c = strong[#f(v)]
        if n in beside { in-slot(beside.at(n), c) } else { c }
      } else { strong(if n != names.first() { [] } else if a != none { a } else { label }) })
    }
    cells.map(c => std.table.cell(c)) + spark-names.map(_ => [])
  }
  let total-row = if totals == none { () } else {
    check-summary("total", totals)
    let ins = (:)
    for (n, a) in totals { if is-agg(a) { ins.insert(n, input-of(t, a)) } }
    (std.table.hline(),) + summary-cells(totals, [Total], ins)
  }
  // each subtotal's input over all rows, sliced per group below
  let sub-inputs = (:)
  if subtotals != none {
    if group == none { fail("table", "subtotals need group: they come after each group's rows") }
    check-summary("subtotal", subtotals)
    for (n, a) in subtotals { if is-agg(a) { sub-inputs.insert(n, input-of(t, a)) } }
  }

  // top and bottom n values of a column: each column's fill and the value a cell must reach
  let rank-fills = (:)
  for (which, spec, default) in (("top", top, rgb("#2e7d32").transparentize(70%)), ("bottom", bottom, rgb("#c62828").transparentize(70%))) {
    if type(spec) != dictionary { fail("table", which + " must be a dictionary of column to a count, e.g. (units: 3) or (units: (3, yellow))") }
    expect-columns("table", t, spec.keys())
    for (name, x) in spec {
      need-numbers(which + " highlights", name)
      let (k, fill) = if type(x) == int { (x, default) } else if type(x) == array and x.len() == 2 and type(x.at(0)) == int { x } else { (none, none) }
      if k == none or k < 0 { fail("table", which + " for " + repr(name) + " must be a count such as 3, or a count and a fill such as (3, yellow), found " + repr(x)) }
      if type(fill) not in (color, gradient, tiling) { fail("table", "the " + which + " fill for " + repr(name) + " must be a color such as yellow, found " + type-name(fill)) }
      let vs = finite(name).sorted()
      if which == "top" { vs = vs.rev() }
      // ties with the k-th value count too, as in spreadsheets
      if k > 0 and vs.len() > 0 {
        let entry = rank-fills.at(name, default: ())
        entry.push((which: which, at: vs.at(calc.min(k, vs.len()) - 1), fill: fill))
        rank-fills.insert(name, entry)
      }
    }
  }

  if row-fill != none and type(row-fill) != function { fail("table", "row-fill must be a function from a row to a fill or none, e.g. row => if row.units > 100 { yellow }") }
  let stripe = if striped == true { luma(128).transparentize(85%) } else if striped == false { none } else if type(striped) in (color, gradient, tiling) { striped } else {
    fail("table", "striped must be true, false or a fill such as luma(240), found " + repr(striped))
  }

  if type(merge) == str { merge = (merge,) }
  if type(merge) != array or merge.any(n => type(n) != str) { fail("table", "merge must name columns, e.g. merge: (\"region\",)") }
  expect-columns("table", t, merge)
  if group in merge { fail("table", "the group column isn't shown, so it can't be merged") }

  // the shown rows each group's heading starts, and where its rows end
  let gvals = if group == none { none } else { t.cols.at(group) }
  let starts = range(shown).map(i => group != none and (i == 0 or gvals.at(i) != gvals.at(i - 1)))
  // merged cells: for each merged column, a row's span (0 when the cell above covers it); a
  // run also ends where a group starts or an earlier merged column's run ends
  let spans = (:)
  let breaks = starts
  for m in merge {
    let vs = t.cols.at(m)
    let own = range(shown).map(i => i == 0 or breaks.at(i) or vs.at(i) != vs.at(i - 1))
    let span = (0,) * shown
    let first = 0
    for i in range(shown) {
      if own.at(i) { first = i }
      span.at(first) += 1
    }
    spans.insert(m, span)
    breaks = own
  }

  // a loop over zipped columns, not a per-row closure capturing the frame (which would hash
  // it on every row)
  let body = ()
  let gfmt = if group == none { none } else { fmt-of(group) }
  let run-start = 0
  // each sparkline's values per row, zipped once (not looked up per row through a closure)
  let spark-rows = spark-names.map(k => array.zip(..sparklines.at(k).map(c => t.cols.at(c).slice(0, shown))))
  let all-names = t.cols.keys()
  let all-rows = if row-fill == none { none } else { array.zip(..all-names.map(n => t.cols.at(n).slice(0, shown)), exact: true) }
  for (i, vals) in array.zip(..names.map(n => t.cols.at(n).slice(0, shown))).enumerate() {
    if starts.at(i) {
      body.push(std.table.cell(colspan: width, strong[#gfmt(gvals.at(i))]))
      run-start = i
    }
    // the row's own fill, under the cells' own
    let base = if row-fill != none {
      let row = all-names.zip(all-rows.at(i)).to-dict()
      let f = row-fill(row)
      if type(f) not in (type(none), color, gradient, tiling) { fail("table", "row-fill must return a fill such as yellow.lighten(60%) or none, found " + type-name(f)) }
      f
    }
    // stripes start afresh in each group
    if base == none and stripe != none and calc.odd(i - run-start) { base = stripe }
    for (((v, f), h), n) in vals.zip(fmts).zip(fills).zip(names) {
      let span = spans.at(n, default: none)
      if span != none and span.at(i) == 0 { continue } // covered by the merged cell above
      let fill = if h != none and v != none { h(v) }
      if type(fill) not in (type(none), color, gradient, tiling) {
        fail("table", "highlight for " + repr(n) + " must return a fill such as red.lighten(70%) or none, found " + type-name(fill))
      }
      let finite-v = type(v) in numeric and calc.abs(float(v)) != float.inf
      // a highlight wins over top and bottom values, which win over the colour scale
      if fill == none and finite-v {
        for r in rank-fills.at(n, default: ()) {
          if fill == none and (if r.which == "top" { float(v) >= r.at } else { float(v) <= r.at }) { fill = r.fill }
        }
      }
      let sc = scale-of.at(n, default: none)
      if fill == none and sc != none and finite-v {
        let frac = if sc.hi == sc.lo { 0.5 } else { calc.clamp((float(v) - sc.lo) / (sc.hi - sc.lo), 0, 1) }
        fill = sc.gradient.sample(frac * 100%)
      }
      let rowspan = if span != none { span.at(i) } else { 1 }
      // a cell spanning rows isn't one row's, so it takes no row fill
      if fill == none and rowspan == 1 { fill = base }
      let b = bar-of.at(n, default: none)
      let ic = icon-of.at(n, default: none)
      let shown-v = if b != none and finite-v {
        let draw = if b.side == auto { bar-cell } else { bar-beside.with(side: b.side, values: beside.at(n)) }
        draw([#f(v)], if b.top == 0 { 0 } else { calc.abs(float(v)) / b.top }, if v < 0 { red.transparentize(55%) } else { b.fill }, bar-width, reserve: if ic != none { icon-room } else { 0pt })
      } else if n in beside { in-slot(beside.at(n), [#f(v)]) } else { [#f(v)] }
      if ic != none and finite-v {
        let icon = if ic.kind == "arrows" { if v > 0 { "up" } else if v < 0 { "down" } else { "flat" } }
          else {
            let third = if ic.hi == ic.lo { 2 } else { calc.min(2, calc.floor(3 * (float(v) - ic.lo) / (ic.hi - ic.lo))) }
            ("low", "mid", "high").at(third)
          }
        shown-v = with-icon(icon-shapes.at(icon), shown-v)
      } else if ic != none { shown-v = [#std.h(icon-room)#shown-v] } // in line with the values that have one
      // no fill: none, which would hide a fill given to table()
      body.push(if fill == none and rowspan == 1 { shown-v } else { std.table.cell(rowspan: rowspan, ..if fill != none { (fill: fill) }, shown-v) })
    }
    for rows in spark-rows { body.push(if base == none { sparkline(rows.at(i)) } else { std.table.cell(fill: base, sparkline(rows.at(i))) }) }
    // a group's subtotal after its last row, when all its rows are shown
    if subtotals != none and (i + 1 == t.n or gvals.at(i + 1) != gvals.at(i)) {
      let ins = (:)
      for (n, xs) in sub-inputs { ins.insert(n, xs.slice(run-start, i + 1)) }
      body += summary-cells(subtotals, [Subtotal], ins)
    }
  }
  let more = if shown < t.n { (std.table.cell(colspan: width)[… #(t.n - shown) more rows],) } else { () }
  std.table(
    ..((columns: width, align: names.map(n => if n in beside { bar-of.at(n).side.inv() } else if t.schema.at(n) in numeric { right } else { left }) + spark-names.map(_ => horizon)) + args.named()),
    std.table.header(..header),
    ..body,
    ..more,
    ..total-row,
  )
}

/// Regression results side by side, as papers show them: a column per fit from `ols`, a row per
/// term with its estimate and significance stars above its standard error in brackets, then
/// each fit's number of rows and R². For example `ols-table(ols(t, "y", "a"), ols(t, "y", "a", "b"))`.
/// - headers: one header per fit, e.g. `([Base], [Full])` (default (1), (2), …).
/// - labels: text or content for terms, e.g. `(price: [Price (€)], intercept: [Constant])`.
/// - digits: decimals of every number but the row count.
/// - stars: p-value levels; a p-value gets a star for each level it is below. `none` for no stars.
/// - stats: the rows below the terms, a dictionary from "n", "r2", "adj-r2" or "sigma" to
///   the row's label.
/// - note: the line under the table (default: what the brackets and stars mean); `none` for none.
/// - ..args: passed to `table()`, e.g. `stroke`.
#let ols-table(..args, headers: auto, labels: (:), digits: 3, stars: (0.05, 0.01, 0.001), stats: (n: $n$, r2: $R^2$, adj-r2: [Adjusted $R^2$]), note: auto) = {
  let fail = fail.with("ols-table")
  let is-label(x) = type(x) in (str, content, symbol)
  let fits = args.pos()
  if fits.len() == 0 { fail("give at least one fit, e.g. ols-table(ols(t, \"y\", \"x\"))") }
  for f in fits {
    if type(f) == array { fail("expected fits, found an array; spread it: ols-table(..fits)") }
    if type(f) != dictionary or ("summary", "n", "r2", "adj-r2", "sigma").any(k => k not in f) { fail("expected the result of ols, found " + type-name(f)) }
  }
  if headers == auto { headers = range(fits.len()).map(i => "(" + str(i + 1) + ")") }
  if type(headers) != array or not headers.all(is-label) { fail("headers must be an array of text or content, e.g. ([Base], [Full])") }
  if headers.len() != fits.len() { fail("needs one header per fit: found " + str(headers.len()) + " for " + str(fits.len())) }
  if type(digits) != int or digits < 0 { fail("digits must be a non-negative integer") }
  if stars == none { stars = () }
  if type(stars) != array or stars.any(p => type(p) not in numeric or p <= 0 or p >= 1) { fail("stars must be an array of p-value levels between 0 and 1, e.g. (0.05, 0.01), or none") }
  stars = stars.dedup().sorted().rev()
  let known = ("n", "r2", "adj-r2", "sigma")
  if type(stats) != dictionary or stats.keys().any(k => k not in known) or not stats.values().all(is-label) {
    fail("stats can show " + known.map(repr).join(", ") + ", each with its label, e.g. (n: [Observations], r2: $R^2$)")
  }

  // each fit's cells by term; a dictionary keeps the terms in the order they first appear
  let num(v) = if v == none { "–" } else { fixed(v, digits) }
  let rows = (:)
  for (i, f) in fits.enumerate() {
    let s = f.summary.cols
    for (term, est, se, p) in array.zip(s.term, s.estimate, s.std-error, s.p-value) {
      let row = rows.at(term, default: ([],) * fits.len())
      row.at(i) = [#(num(est) + if p != none { "*" * stars.filter(l => p < l).len() })#linebreak()#("(" + num(se) + ")")]
      rows.insert(term, row)
    }
  }
  if type(labels) != dictionary or not labels.values().all(is-label) { fail("labels must be a dictionary of term to text or content, e.g. (price: [Price (€)])") }
  for name in labels.keys() { if name not in rows { fail("no term named " + repr(name) + " (terms: " + rows.keys().map(repr).join(", ") + ")") } }

  let tab = std.table(
    ..((columns: 1 + fits.len(), stroke: none, align: (x, _) => if x == 0 { left } else { center }) + args.named()),
    std.table.hline(),
    std.table.header([], ..headers.map(h => [#h])),
    std.table.hline(stroke: 0.5pt),
    ..for (term, row) in rows { ([#labels.at(term, default: term)], ..row) },
    std.table.hline(stroke: 0.5pt),
    ..for (key, label) in stats { ([#label], ..fits.map(f => [#if key == "n" { str(f.n) } else { num(f.at(key)) }])) },
    std.table.hline(),
  )
  if note == auto {
    note = [Standard errors in brackets.#for (i, l) in stars.enumerate() [#if i > 0 [,] #box[#("*" * (i + 1)) $p < #l$]]] // boxed, so no line break within
  } else if note != none and not is-label(note) { fail("note must be text or content, or none for no note; found " + type-name(note)) }
  // under the table, not in it: a cell across the columns would widen them to fit the note
  // shortcut: a table that fills its page leaves the note alone on the next; fine for short tables
  block(if note == none { tab } else { block(below: 0.6em, tab) + block(above: 0.6em, text(0.85em, note)) })
}
