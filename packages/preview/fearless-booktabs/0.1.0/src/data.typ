// Data import for fearless-booktabs: read CSV, select columns, evaluate cell
// contents as Typst markup (including formulas).
//
// IMPORTANT: Typst resolves paths relative to the file they appear in, so a
// package cannot access the files of a document by itself. The document reads
// the file with `read("data.csv")` and passes the text to the package.

#import "core.typ": booktabs, _match, _count-rows
#import "template.typ": _flat, _table-defaults, _csv-defaults, _booktabs-keys
#import "rules.typ": toprule, midrule, bottomrule

// Builds a field from the collected characters.
#let _field(buf, quoted, trim) = {
  let s = if buf.len() == 0 { "" } else { buf.join() }
  if trim and not quoted { s.trim() } else { s }
}

/// Parses CSV text and returns an array of rows (row = array of strings).
///
/// - source: text or bytes, e.g. `read("data.csv")`
/// - delimiter: `auto` (detects `,` `;` tab `|`) or any string, also several
///   characters or `"`
/// - quote: character enclosing fields (default `"`); `none` switches quoting
///   off. If the delimiter itself is `"`, quoting is off automatically.
/// - trim: remove whitespace around fields that are not enclosed
#let parse-csv(source, delimiter: auto, quote: "\"", trim: true) = {
  let text = if type(source) == bytes { str(source) } else { source }
  text = text.replace("\u{feff}", "")  // remove BOM

  let delim = delimiter
  if delim == auto {
    let first-line = text.split(regex("\r?\n")).first()
    let best = ","
    let best-n = 0
    for cand in (",", ";", "\t", "|") {
      let k = first-line.matches(cand).len()
      if k > best-n { best = cand; best-n = k }
    }
    delim = best
  }
  assert(delim != "", message: "parse-csv: the delimiter must not be empty")

  let use-quote = quote != none and quote != delim
  let chars = text.clusters()
  let n = chars.len()
  let dch = delim.clusters()
  let dl = dch.len()

  let rows = ()
  let row = ()
  let buf = ()
  let inq = false
  let quoted = false
  let i = 0
  while i < n {
    let ch = chars.at(i)
    if inq {
      if ch == quote {
        if i + 1 < n and chars.at(i + 1) == quote {
          buf.push(quote)
          i += 2
        } else {
          inq = false
          i += 1
        }
      } else {
        buf.push(ch)
        i += 1
      }
    } else if use-quote and ch == quote and buf.len() == 0 and not quoted {
      inq = true
      quoted = true
      i += 1
    } else if ch == "\n" or ch == "\r" or ch == "\r\n" {
      row.push(_field(buf, quoted, trim))
      rows.push(row)
      row = ()
      buf = ()
      quoted = false
      i += 1
    } else if (dl == 1 and ch == dch.first()) or (dl > 1 and i + dl <= n and chars.slice(i, i + dl).join() == delim) {
      row.push(_field(buf, quoted, trim))
      buf = ()
      quoted = false
      i += dl
    } else {
      buf.push(ch)
      i += 1
    }
  }
  if buf.len() > 0 or row.len() > 0 or quoted {
    row.push(_field(buf, quoted, trim))
    rows.push(row)
  }
  // Remove blank lines
  rows.filter(r => not (r.len() == 1 and r.first() == ""))
}

// Selection of rows and columns (1-based, negative values count from the end).
#let _select(rows, cols, row-sel, skip) = {
  let rows = rows.slice(calc.min(skip, rows.len()))
  if row-sel != auto {
    let sel = if type(row-sel) == int { (row-sel,) } else { row-sel }
    rows = sel.map(i => {
      let k = if i < 0 { rows.len() + i } else { i - 1 }
      assert(0 <= k and k < rows.len(), message: "fearless-booktabs: row " + str(i) + " does not exist (the data has " + str(rows.len()) + " rows)")
      rows.at(k)
    })
  }
  let width = rows.map(r => r.len()).fold(0, calc.max)
  rows = rows.map(r => r + ("",) * (width - r.len()))
  if cols != auto {
    let sel = if type(cols) == int { (cols,) } else { cols }
    rows = rows.map(r => sel.map(c => {
      let k = if c < 0 { width + c } else { c - 1 }
      assert(0 <= k and k < width, message: "fearless-booktabs: column " + str(c) + " does not exist (the data has " + str(width) + " columns)")
      r.at(k)
    }))
  }
  rows
}

// Names after which a `#` counts as Typst code; everything else (`#`, `##`,
// `#N/A`, `#foo` ...) is protected as ordinary text.
#let _code-names = ("strong", "emph", "text", "super", "sub", "underline", "strike", "overline",
  "highlight", "smallcaps", "upper", "lower", "box", "h", "v", "linebreak", "calc", "str", "int",
  "float", "repr", "link", "raw", "rgb", "luma", "image", "sym", "math", "numbering", "datetime",
  "lorem", "footnote", "ref", "cite", "label", "bold", "none", "auto", "true", "false")

// Keep `#` as code only where a known name, a number or a bracket
// actually follows.
#let _protect-hash(s, scope) = {
  let parts = s.split("#")
  let out = parts.first()
  for p in parts.slice(1) {
    let m = p.match(regex("^[A-Za-z_][A-Za-z0-9_]*"))
    let ok = if m != none {
      m.text in _code-names or m.text in scope
    } else {
      p.starts-with(regex("([0-9]+([^A-Za-z0-9_]|$)|[(\\[{])"))
    }
    out += (if ok { "#" } else { "\\#" }) + p
  }
  out
}

// Defuse list, heading and enumeration markers at the start of a cell so that
// e.g. "1. Semester" does not become a numbered list. Also protects `#` in
// cells (e.g. "#", "##", Excel errors such as #N/A).
#let _protect(s, scope: (:)) = {
  _protect-hash(s, scope)
    .replace(regex("^([0-9]+)\\.( |$)"), m => m.captures.at(0) + "\\." + m.captures.at(1))
    .replace(regex("^([-+/=])( |$)"), m => "\\" + m.captures.at(0) + m.captures.at(1))
}

// Does the text contain markup/code that should be evaluated?
// `#name` (known name), `$..$`, `*..*`, `_.._` and raw text in backticks count.
#let _looks-like-markup(s, scope) = {
  let code = s.matches(regex("#([A-Za-z_][A-Za-z0-9_]*)")).any(m => m.captures.at(0) in _code-names or m.captures.at(0) in scope)
  code or s.contains(regex("\\$[^$]+\\$")) or s.contains(regex("(^|[^A-Za-z0-9])\\*[^*\\s][^*]*\\*")) or s.contains(regex("(^|[^A-Za-z0-9])_[^_\\s][^_]*_($|[^A-Za-z0-9])")) or s.contains(regex("`[^`]+`")) or s.contains(regex("#[0-9(\\[{]"))
}

// String -> content (markup/formulas are evaluated).
#let _to-content(s, j, parse, scope, plain-cols) = {
  if parse == false or (j + 1) in plain-cols {
    s
  } else if type(parse) == function {
    parse(s)
  } else if not _looks-like-markup(s, scope) {
    // No recognizable markup/code -> keep as plain text (prevents syntax errors
    // caused by special characters such as # $ * _ ` in raw data).
    s
  } else {
    eval(_protect(s, scope: scope), mode: "markup", scope: scope)
  }
}

// Makes cells bold; also works for finished `table.cell` cells.
#let _strong-cell(c) = {
  if type(c) == content and c.func() == table.cell {
    let f = c.fields()
    let body = f.remove("body")
    table.cell(strong(body), ..f)
  } else {
    strong(c)
  }
}

// Makes selected rows bold (1 = first row read).
#let _bold-rows(data, sel) = {
  let total = data.len()
  data.enumerate().map(((i, r)) => if _match(sel, i + 1, total) { r.map(_strong-cell) } else { r })
}

// Makes selected columns bold (1 = first column of the data read).
#let _bold-cols(data, sel) = {
  if sel == () or sel == none { return data }
  data.map(r => {
    let n = r.len()
    r.enumerate().map(((j, c)) => if _match(sel, j + 1, n) { _strong-cell(c) } else { c })
  })
}

// Merges template + explicit arguments + defaults.
// Result: reading = all reading options, rest = other options (for `booktabs`).
#let _merge-options(template, explicit, defaults) = {
  let read-keys = defaults.keys()
  let tpl = _flat(template).pairs().filter(p => p.at(0) in read-keys or p.at(0) in _booktabs-keys or p.at(0) == "table-args").to-dict()
  let o = defaults + tpl + explicit
  (
    reading: read-keys.map(k => (k, o.at(k))).to-dict(),
    rest: o.pairs().filter(p => p.at(0) not in read-keys).to-dict(),
  )
}

/// Reads CSV text and returns the selected rows as an array of arrays of
/// content. Insert them into `booktabs(...)` with `..rows.flatten()`.
///
/// - source: text, e.g. `read("data.csv")`
/// - template: template from `booktabs-template(..)`; its reading options apply
/// - delimiter, quote: see `parse-csv`
/// - cols: array of the columns to take over (1 = first column, negative values
///   count from the end); the order may be changed
/// - rows: array of the rows to take over (after `skip`)
/// - skip: number of rows skipped at the start of the file
/// - parse: `true` (evaluate Typst markup and formulas), `false` (plain text) or
///   a function `str => content`
/// - scope: additional names for the evaluation, e.g. `(my-function: f)`
/// - plain-cols: columns (1-based, after `cols`) that are never evaluated
/// - bold-rows: rows set in bold (1 = first row read); number, array,
///   `"even"`/`"odd"`, `"all"` or function, e.g. `bold-rows: (1,)`
/// - bold-cols: columns set in bold (1 = first column read, after `cols`);
///   selector as for `bold-rows`, e.g. `bold-cols: (1,)`
#let read-table(source, template: none, ..args) = {
  let named = args.named()
  for k in named.keys() {
    assert(k in _table-defaults, message: "read-table: unknown argument `" + k + "`")
  }
  let o = _table-defaults + _flat(template).pairs().filter(p => p.at(0) in _table-defaults).to-dict() + named
  let data = _select(parse-csv(source, delimiter: o.delimiter, quote: o.quote), o.cols, o.rows, o.skip)
  _bold-cols(_bold-rows(data.map(r => r.enumerate().map(((j, s)) => _to-content(s, j, o.parse, o.scope, o.plain-cols))), o.bold-rows), o.bold-cols)
}

#let _numeric = regex("^[+−-]?[0-9]+([.,][0-9]+)?([eE][+−-]?[0-9]+)?$")

// Plain text of a content value (for detecting number columns).
#let _plain(c) = {
  if c == none { "" }
  else if type(c) == str { c }
  else if type(c) != content { str(c) }
  else if c.has("text") { c.text }
  else if c.has("child") { _plain(c.child) }
  else if c.has("body") { _plain(c.body) }
  else if c.has("children") { c.children.map(_plain).fold("", (a, b) => a + b) }
  else { "" }
}

// Common core of booktabs-csv and booktabs-xlsx.
// raw = rows as text or cells (number columns, arguments for head/foot),
// data = rows as content, o = reading options, rest = other options for `booktabs`.
#let _booktabs-from(raw, data, o, rest) = {
  let raw = raw.map(r => r.map(_plain))  // with style: true, raw contains finished cells
  let header = o.header
  let ncol = raw.first().len()
  let spec = if o.columns != auto {
    o.columns
  } else {
    range(ncol).map(j => {
      let vals = raw.slice(calc.min(header, raw.len())).map(r => r.at(j)).filter(v => v != "")
      if vals.len() > 0 and vals.all(v => v.match(_numeric) != none) { "r" } else { "l" }
    }).join()
  }
  let nh = calc.min(header, data.len())
  let head-rows = data.slice(0, nh)
  let body-rows = data.slice(nh)
  // Array, function (rows, text) => array or none -> array
  let items(x, rows, text) = {
    let v = if type(x) == function { x(rows, text) } else { x }
    if v == none { () } else { v }
  }
  let hb = items(o.head-before, head-rows, raw.slice(0, nh))
  let hd = if o.head == auto {
    (..head-rows.flatten(), ..(if nh > 0 { (midrule(),) } else { () }))
  } else {
    items(o.head, head-rows, raw.slice(0, nh))
  }
  let ft = items(o.foot, body-rows, raw.slice(nh))

  // Rules inside the data part
  let total = raw.len()
  let sel = o.midrule-after
  let after(i) = {
    // i = 1-based row number of the data read
    if i <= nh or i >= total { return false }
    let hit = if type(sel) == function { sel(i, raw.at(i - 1)) }
      else if sel == none or sel == () { false }
      else { _match(sel, i, total) }
    let ch = o.midrule-on-change
    if ch != none {
      let k = if ch < 0 { raw.at(i - 1).len() + ch } else { ch - 1 }
      assert(0 <= k and k < raw.at(i - 1).len(), message: "fearless-booktabs: midrule-on-change: column " + str(ch) + " does not exist")
      hit = hit or raw.at(i - 1).at(k) != raw.at(i).at(k)
    }
    hit
  }
  let body-items = body-rows.enumerate().map(((k, row)) => (..row, ..(if after(nh + k + 1) { (midrule(),) } else { () }))).flatten()

  let r = rest
  let table-args = r.remove("table-args", default: (:))
  let header-rows = r.remove("header-rows", default: auto)
  if header-rows == auto {
    header-rows = if o.repeat-header { _count-rows((..hb, ..hd), ncol) } else { 0 }
  }
  booktabs(
    columns: spec,
    header-rows: header-rows,
    ..(r + table-args),
    toprule(),
    ..hb,
    ..hd,
    ..body-items,
    ..ft,
    bottomrule(),
  )
}

/// Typesets a complete table directly from CSV text:
/// toprule, header row(s), midrule, data, bottomrule.
///
/// - template: template from `booktabs-template(..)` (or an array of templates);
///   explicit arguments take precedence
/// - header: number of header rows (default 1, `0` = none)
/// - header-bold: set the header row(s) in bold (default `false`)
/// - bold-rows: set further rows in bold, see `read-table`
/// - bold-cols: set columns in bold, see `read-table`
/// - midrule-after: rows after which a `midrule()` is inserted (1 = first row
///   read, including the header); number, array, `"odd"`/`"even"` or function
///   `(row, texts) => bool`. No additional rule is ever placed after the header
///   or after the last row.
/// - midrule-on-change: column (1-based, after `cols`); a `midrule()` follows
///   whenever the value in this column changes in the next row (grouping)
/// - columns: column specification as for `booktabs`; `auto` = number columns
///   right-aligned, all others left-aligned
/// - head-before, head, foot: structure of head and foot, see `booktabs-template`
/// - all other arguments of `read-table`/`booktabs` are possible as well
///   (`cols`, `delimiter`, `row-colors`, ...)
#let booktabs-csv(source, template: none, ..args) = {
  let m = _merge-options(template, args.named(), _csv-defaults)
  let o = m.reading
  let raw = _select(parse-csv(source, delimiter: o.delimiter, quote: o.quote), o.cols, o.rows, o.skip)
  assert(raw.len() > 0, message: "booktabs-csv: the data contains no rows")
  let data = raw.map(r => r.enumerate().map(((j, s)) => _to-content(s, j, o.parse, o.scope, o.plain-cols)))
  data = _bold-rows(data, (o.bold-rows, if o.header-bold { range(1, o.header + 1) } else { () }))
  data = _bold-cols(data, o.bold-cols)
  _booktabs-from(raw, data, o, m.rest)
}
