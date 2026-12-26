#import "frame.typ": fail, make, type-name, midnight, near-names, column-list

#let wasm-plugin = plugin("bamboo.wasm")

#let kinds = (int: int, float: float, bool: bool, date: datetime, datetime: datetime, str: str)

// Schema values may be a type or a kind name; `datetime` also accepts plain dates (read as midnight).
#let kind-of(name, v) = {
  if type(v) == str and v in kinds { return v }
  let k = (int: "int", float: "float", bool: "bool", datetime: "datetime", str: "str").at(repr(v), default: none)
  if type(v) != type or k == none {
    fail("read-csv", "schema type for column " + repr(name) + " must be int, float, bool, datetime, str or \"date\", found " + repr(v))
  }
  k
}

// The same rules as the plugin (plugin/src/lib.rs); `[0-9]` because `\d` also matches non-ASCII digits.
#let int-re = regex("^[+-]?[0-9]{1,18}$")
#let float-re = regex("^[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?$")
#let date-re = regex("^([0-9]{4})-([0-9]{2})-([0-9]{2})$")
#let datetime-re = regex("^([0-9]{4})-([0-9]{2})-([0-9]{2})[T ]([0-9]{2}):([0-9]{2}):([0-9]{2})$")
#let no-match = (no-match: true) // sentinel: never a parsed value

#let valid-date(y, m, d) = {
  let leap = calc.rem(y, 4) == 0 and calc.rem(y, 100) != 0 or calc.rem(y, 400) == 0
  1 <= m and m <= 12 and 1 <= d and d <= (31, if leap { 29 } else { 28 }, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31).at(m - 1)
}

#let parse-date(s) = {
  let m = s.match(date-re)
  if m == none { return no-match }
  let (y, mo, d) = m.captures.map(int)
  if valid-date(y, mo, d) { datetime(year: y, month: mo, day: d) } else { no-match }
}

// Text as a regex that matches it literally: every character as \x{…}.
#let re-escape(s) = s.codepoints().map(c => "\\x{" + str(str.to-unicode(c), base: 16) + "}").join(default: "")

#let parts = ("year", "month", "day", "hour", "minute", "second")

// A date format such as "[day]/[month]/[year]" as a regex, with its components in order.
// The rules are the plugin's (`parse_format` in plugin/src/lib.rs): [year] takes 4 digits,
// the others 1 or 2, or exactly 2 right before another component or a digit.
#let compile-format(f) = {
  let bad(msg) = fail("read-csv", "date-format " + repr(f) + ": " + msg)
  let items = ()
  let rest = f
  for _ in range(f.len() + 1) {
    if rest == "" { break }
    if rest.starts-with("[") {
      let end = rest.position("]")
      if end == none { bad("a [ has no matching ]") }
      let name = rest.slice(1, end)
      if name not in parts { bad("unknown component [" + name + "]; use [year], [month], [day], [hour], [minute] and [second]") }
      items.push((part: name))
      rest = rest.slice(end + 1)
    } else {
      let end = rest.position("[")
      if end == none { end = rest.len() }
      items.push((lit: rest.slice(0, end)))
      rest = rest.slice(end)
    }
  }
  let order = items.filter(it => "part" in it).map(it => it.part)
  let count(p) = order.filter(q => q == p).len()
  if ("year", "month", "day").any(p => count(p) != 1) { bad("needs [year], [month] and [day], once each") }
  if ("hour", "minute", "second").any(p => count(p) > 1) { bad("has a component twice") }
  if count("minute") > count("hour") or count("second") > count("minute") { bad("[minute] needs [hour], and [second] needs [minute]") }
  let re = "^"
  for (i, it) in items.enumerate() {
    if "lit" in it { re += re-escape(it.lit); continue }
    let next = items.at(i + 1, default: none)
    let fixed = next != none and ("part" in next or next.lit.match(regex("^[0-9]")) != none)
    re += if it.part == "year" { "([0-9]{4})" } else if fixed { "([0-9]{2})" } else { "([0-9]{1,2})" }
  }
  (re: regex(re + "$"), order: order, time: "hour" in order)
}

// A date or datetime (as the format has a time or not) if `s` matches the format.
#let parse-formatted(s, fmt) = {
  let m = s.match(fmt.re)
  if m == none { return no-match }
  let v = (hour: 0, minute: 0, second: 0) + fmt.order.zip(m.captures.map(int)).to-dict()
  if not valid-date(v.year, v.month, v.day) or v.hour > 23 or v.minute > 59 or v.second > 59 { return no-match }
  if fmt.time { datetime(..v) } else { datetime(year: v.year, month: v.month, day: v.day) }
}

// `s` as the number rules read it (the plugin's `number_text`): without thousands
// separators, when they group the integer part in threes, and with the decimal separator
// as a point (a point of its own then makes it no number: none).
#let number-text(s, rules) = {
  if rules.thousands != none and s.contains(rules.thousands) {
    let m = s.match(rules.thousands-re)
    if m != none { s = m.captures.at(0).replace(rules.thousands, "") + if m.captures.at(1) == none { "" } else { m.captures.at(1) } }
  }
  if rules.decimal == "." { s } else if s.contains(".") { none } else { s.replace(rules.decimal, ".") }
}

#let parse-as(s, kind, rules) = {
  if kind == "int" {
    let s = number-text(s, rules)
    if s != none and s.match(int-re) != none { int(s) } else { no-match }
  } else if kind == "float" {
    let s = number-text(s, rules)
    if s != none and s.match(float-re) != none { float(s) } else { no-match }
  } else if kind == "bool" {
    if s in ("true", "TRUE", "True") { true } else if s in ("false", "FALSE", "False") { false } else { no-match }
  } else if kind == "date" {
    let d = if rules.fmt != none and not rules.fmt.time { parse-formatted(s, rules.fmt) } else { no-match }
    if d != no-match { d } else { parse-date(s) }
  } else if kind == "datetime" {
    let d = if rules.fmt != none { parse-formatted(s, rules.fmt) } else { no-match }
    if d != no-match { return if rules.fmt.time { d } else { midnight(d) } }
    let m = s.match(datetime-re)
    if m == none {
      let d = parse-date(s)
      return if d == no-match { d } else { midnight(d) }
    }
    let (y, mo, d, h, mi, sec) = m.captures.map(int)
    if valid-date(y, mo, d) and h <= 23 and mi <= 59 and sec <= 59 {
      datetime(year: y, month: mo, day: d, hour: h, minute: mi, second: sec)
    } else { no-match }
  } else { s }
}

// Pure-Typst engine: the reference implementation the plugin must match.
#let parse-typst(data, delimiter, na, forced, trim, rules) = {
  let rows = csv(data, delimiter: delimiter)
  if trim { rows = rows.map(r => r.map(c => c.trim())) }
  let names = rows.at(0, default: ())
  let body = rows.slice(calc.min(1, rows.len()))
  let types = ()
  let cols = ()
  for (j, name) in names.enumerate() {
    let raw = body.map(r => { let v = r.at(j); if v in na { none } else { v } })
    let kind = forced.at(name, default: none)
    if kind == none {
      let present = raw.filter(v => v != none)
      kind = if present.len() == 0 { "str" } else {
        kinds.keys().find(k => present.all(v => parse-as(v, k, rules) != no-match))
      }
    }
    types.push(kind)
    cols.push(raw.enumerate().map(((i, v)) => {
      if v == none { return none }
      let out = parse-as(v, kind, rules)
      if out == no-match {
        fail("read-csv", "column " + repr(name) + ", row " + str(i + 2) + ": cannot read " + repr(v) + " as " + kind + " (give the column another type in schema, or add the value to na)")
      }
      out
    }))
  }
  (names: names, types: types, cols: cols)
}

#let epoch-date = datetime(year: 1970, month: 1, day: 1)
#let epoch-time = datetime(year: 1970, month: 1, day: 1, hour: 0, minute: 0, second: 0)

// Plugin engine: dates arrive as day offsets and datetimes as second offsets from the epoch.
#let parse-plugin(data, delimiter, na, forced, trim, thousands, decimal, date-format) = {
  let opts = (delimiter: delimiter, na: na, types: forced, trim: trim, thousands: thousands, decimal: decimal, date-format: date-format)
  let out = cbor(wasm-plugin.read_csv(data, cbor.encode(opts)))
  out.cols = out.cols.zip(out.types).map(((c, kind)) => {
    if kind == "date" { c.map(v => if v == none { none } else { epoch-date + duration(days: v) }) }
    else if kind == "datetime" { c.map(v => if v == none { none } else { epoch-time + duration(seconds: v) }) }
    else { c }
  })
  out
}

/// Reads CSV data with a header row into a frame, detecting each column's type
/// (int, float, bool, date, datetime, str).
///
/// - source: `path("data.csv")` (a plain string would be resolved inside this package) or `bytes`.
/// - schema: forces column types, e.g. `(zip: str, day: "date")`.
/// - na: cell values that mean "missing" (become `none`).
/// - delimiter: a single ASCII character.
/// - trim: removes whitespace around every field and column name, before `na` is matched.
/// - thousands: a separator grouping digits in threes, e.g. `","` reads `"1,234.5"` as
///   1234.5. A number grouped any other way stays text.
/// - decimal: the decimal separator, e.g. `","` with `thousands: "."` reads `"1.234,5"`
///   as 1234.5. With a decimal other than `"."`, a value such as `"2.5"` is text.
/// - date-format: how dates are written, with `[year]`, `[month]`, `[day]`, `[hour]`,
///   `[minute]` and `[second]`, e.g. `"[day]/[month]/[year]"`. With a time, values are
///   datetimes. Values it doesn't match are still read as ISO dates (`2025-03-01`). A format
///   of digits only, such as `"[year][month][day]"`, also reads as numbers, which are
///   detected first: force the column with `schema: (day: "date")`.
/// - skip: lines to skip before the header, e.g. a title above the table.
/// - comment: a character that marks lines to ignore when they start with it, e.g. `"#"`.
/// - header: `false` when the first line already holds data; give `names` then.
/// - names: the column names, replacing the header's (or naming the columns without one).
/// - engine: `"plugin"` (fast, default) or `"typst"` (pure Typst, same results and
///   errors, except that malformed CSV, such as a row with too few fields, stops with
///   Typst's own `csv()` error).
///
/// Row numbers in error messages count the header (or with `header: false`, the line before
/// the data) as row 1, and leave out blank, skipped and comment lines.
/// Integers have at most 18 digits; longer ones are read as floats (force `str` for IDs).
/// Numbers too large or small for a float become infinity or ±0.0, as with `float()`.
#let read-csv(source, schema: (:), na: ("", "NA"), delimiter: ",", trim: false, thousands: none, decimal: ".", date-format: none, skip: 0, comment: none, header: true, names: none, engine: "plugin") = {
  let data = if type(source) == bytes { source }
    else if type(source) == path { read(source, encoding: none) }
    else if type(source) == str {
      if source.contains("\n") or source.contains("\r") {
        fail("read-csv", "got CSV text, not a file name; pass the file as path(\"data.csv\"), or the text as bytes(...)")
      }
      fail("read-csv", "pass path(" + repr(source) + ") instead of a plain string, so the file is found in your project")
    } else { fail("read-csv", "expected a path or bytes, found " + type-name(source)) }
  if type(na) != array or na.any(v => type(v) != str) {
    fail("read-csv", "na must be an array of strings" + if type(na) == str { ", e.g. na: (" + repr(na) + ",) with the comma" } else { ", found " + type-name(na) })
  }
  if type(delimiter) != str or delimiter.len() != 1 or delimiter in ("\"", "\n", "\r") {
    fail("read-csv", "delimiter must be a single ASCII character other than a quote or line break")
  }
  if type(schema) != dictionary { fail("read-csv", "schema must be a dictionary, found " + type-name(schema)) }
  let forced = schema.pairs().map(((name, v)) => (name, kind-of(name, v))).to-dict()
  if type(trim) != bool { fail("read-csv", "trim must be true or false") }
  let separator(v) = type(v) == str and v.codepoints().len() == 1 and v.match(regex("^[0-9+eE-]$")) == none
  if thousands != none and not separator(thousands) {
    fail("read-csv", "thousands must be a single character other than a digit, a sign or e, e.g. \",\"")
  }
  if not separator(decimal) { fail("read-csv", "decimal must be a single character other than a digit, a sign or e, e.g. \",\"") }
  if thousands == decimal {
    fail("read-csv", "thousands and decimal must differ (the decimal separator is " + repr(decimal) + "); for \"1.234,5\" pass thousands: \".\", decimal: \",\"")
  }
  if date-format != none and type(date-format) != str { fail("read-csv", "date-format must be a string such as \"[day]/[month]/[year]\"") }
  if type(skip) != int or skip < 0 { fail("read-csv", "skip must be a number of lines (0 or more)") }
  if comment != none and (type(comment) != str or comment.codepoints().len() != 1 or comment in ("\"", "\n", "\r", delimiter)) {
    fail("read-csv", "comment must be a single character other than a quote, a line break or the delimiter, e.g. \"#\"")
  }
  if type(header) != bool { fail("read-csv", "header must be true or false") }
  if names != none and (type(names) != array or names.len() == 0 or names.any(n => type(n) != str or n == "")) {
    fail("read-csv", "names must be an array of non-empty column names, e.g. (\"date\", \"units\")")
  }
  if not header and names == none { fail("read-csv", "without a header, give the column names, e.g. names: (\"date\", \"units\")") }
  // The options that change the lines are applied here, before either engine, so both
  // read the same text.
  if skip > 0 or comment != none or names != none {
    // shortcut: text that isn't UTF-8 stops here with Typst's own error, as Typst can't catch it
    let s = str(data).trim("\u{feff}", at: start) // a byte order mark would land in the data
    // line breaks below are "\n"; old Mac files end lines with "\r" alone, as the first
    // line break tells
    // shortcut: a lone "\r" inside a quoted field there becomes "\n"; fine for real files
    let br = s.match(regex("\r\n?|\n"))
    if br != none and br.text == "\r" { s = s.replace("\r", "\n") }
    if skip > 0 {
      let lines = s.split("\n")
      s = lines.slice(calc.min(skip, lines.len())).join("\n", default: "")
      if s.trim() == "" { fail("read-csv", "skip: " + str(skip) + " leaves no lines to read") }
    }
    // shortcut: a comment line inside a multi-line quoted field is removed too; fine for real files
    if comment != none { s = s.replace(regex("(?m)^" + re-escape(comment) + ".*(?:\n|$)"), "") }
    if names != none {
      // The first record (after blank lines): a field opens a quote only at its start, and a
      // quoted field may hold delimiters, doubled quotes and line breaks.
      let d = re-escape(delimiter)
      let field = "(?:\"(?:[^\"]|\"\")*\"[^" + d + "\r\n]*|[^\"" + d + "\r\n][^" + d + "\r\n]*)?"
      let record = regex("^(?:\r?\n)*(" + field + "(?:" + d + field + ")*)(?:\r?\n)?")
      // the header gives way to the names
      if header { s = s.slice(s.match(record).end) }
      // a clear error for a wrong number of names (the engines' own would count the names as
      // the first row); an empty match (e.g. an unclosed quote) is left to the engines
      let first = s.match(record).captures.first()
      if first != "" {
        let k = csv(bytes(first), delimiter: delimiter).first().len()
        if k != names.len() { fail("read-csv", "names has " + str(names.len()) + " names, but the data has " + str(k) + " columns") }
      }
      let quoted = names.map(n => "\"" + n.replace("\"", "\"\"") + "\"")
      s = quoted.join(delimiter) + "\n" + s
    }
    data = bytes(s)
  }
  let rules = (
    thousands: thousands,
    decimal: decimal,
    thousands-re: if thousands != none { regex("^([+-]?[0-9]{1,3}(?:" + re-escape(thousands) + "[0-9]{3})+)((?:" + re-escape(decimal) + "|[eE]).*)?$") },
    fmt: if date-format != none { compile-format(date-format) },
  )

  let parsed = if engine == "plugin" { parse-plugin(data, delimiter, na, forced, trim, thousands, decimal, date-format) }
    else if engine == "typst" { parse-typst(data, delimiter, na, forced, trim, rules) }
    else { fail("read-csv", "engine must be \"plugin\" or \"typst\", found " + repr(engine)) }

  let (names, types, cols) = parsed
  if names.dedup().len() != names.len() {
    fail("read-csv", "duplicate column names: " + names.filter(n => names.filter(m => m == n).len() > 1).dedup().map(repr).join(", "))
  }
  // Checked here, after both engines finish, so they fail in the same order.
  for name in forced.keys() {
    if name not in names {
      let near = near-names(name, names)
      fail("read-csv", "schema: no column named " + repr(name) + if near.len() > 0 { "; did you mean " + near.map(repr).join(" or ") + "?" } else { "" } + " (columns: " + column-list(names) + ")")
    }
  }
  make(
    names.zip(types).map(((n, k)) => (n, kinds.at(k))).to-dict(),
    names.zip(cols).to-dict(),
    cols.at(0, default: ()).len(),
  )
}
