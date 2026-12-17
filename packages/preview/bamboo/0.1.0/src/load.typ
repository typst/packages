#import "frame.typ": fail, make, type-name, midnight

#let csv-plugin = plugin("bamboo.wasm")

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

#let parse-as(s, kind) = {
  if kind == "int" {
    if s.match(int-re) != none { int(s) } else { no-match }
  } else if kind == "float" {
    if s.match(float-re) != none { float(s) } else { no-match }
  } else if kind == "bool" {
    if s in ("true", "TRUE", "True") { true } else if s in ("false", "FALSE", "False") { false } else { no-match }
  } else if kind == "date" {
    parse-date(s)
  } else if kind == "datetime" {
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
#let parse-typst(data, delimiter, na, forced) = {
  let rows = csv(data, delimiter: delimiter)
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
        kinds.keys().find(k => present.all(v => parse-as(v, k) != no-match))
      }
    }
    types.push(kind)
    cols.push(raw.enumerate().map(((i, v)) => {
      if v == none { return none }
      let out = parse-as(v, kind)
      if out == no-match {
        fail("read-csv", "column `" + name + "`, row " + str(i + 2) + ": cannot read `" + v + "` as " + kind)
      }
      out
    }))
  }
  (names: names, types: types, cols: cols)
}

#let epoch-date = datetime(year: 1970, month: 1, day: 1)
#let epoch-time = datetime(year: 1970, month: 1, day: 1, hour: 0, minute: 0, second: 0)

// Plugin engine: dates arrive as day offsets and datetimes as second offsets from the epoch.
#let parse-plugin(data, delimiter, na, forced) = {
  let out = cbor(csv-plugin.read_csv(data, cbor.encode((delimiter: delimiter, na: na, types: forced))))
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
/// - engine: `"plugin"` (fast, default) or `"typst"` (pure Typst, same results and
///   errors, except that malformed CSV, such as a row with too few fields, stops with
///   Typst's own `csv()` error).
///
/// Row numbers in error messages count the header as row 1 and skip blank lines.
/// Integers have at most 18 digits; longer ones are read as floats (force `str` for IDs).
/// Numbers too large or small for a float become infinity or ±0.0, as with `float()`.
#let read-csv(source, schema: (:), na: ("", "NA"), delimiter: ",", engine: "plugin") = {
  let data = if type(source) == bytes { source }
    else if type(source) == path { read(source, encoding: none) }
    else if type(source) == str {
      fail("read-csv", "pass path(" + repr(source) + ") instead of a plain string, so the file is found in your project")
    } else { fail("read-csv", "expected a path or bytes, found " + type-name(source)) }
  if type(na) != array or na.any(v => type(v) != str) { fail("read-csv", "na must be an array of strings") }
  if type(delimiter) != str or delimiter.len() != 1 or delimiter in ("\"", "\n", "\r") {
    fail("read-csv", "delimiter must be a single ASCII character other than a quote or line break")
  }
  if type(schema) != dictionary { fail("read-csv", "schema must be a dictionary, found " + type-name(schema)) }
  let forced = schema.pairs().map(((name, v)) => (name, kind-of(name, v))).to-dict()

  let parsed = if engine == "plugin" { parse-plugin(data, delimiter, na, forced) }
    else if engine == "typst" { parse-typst(data, delimiter, na, forced) }
    else { fail("read-csv", "engine must be \"plugin\" or \"typst\", found " + repr(engine)) }

  let (names, types, cols) = parsed
  if names.dedup().len() != names.len() {
    fail("read-csv", "duplicate column names: " + names.filter(n => names.filter(m => m == n).len() > 1).dedup().map(repr).join(", "))
  }
  // Checked here, after both engines finish, so they fail in the same order.
  for name in forced.keys() { if name not in names { fail("read-csv", "schema: no column named `" + name + "`") } }
  make(
    names.zip(types).map(((n, k)) => (n, kinds.at(k))).to-dict(),
    names.zip(cols).to-dict(),
    cols.at(0, default: ()).len(),
  )
}
