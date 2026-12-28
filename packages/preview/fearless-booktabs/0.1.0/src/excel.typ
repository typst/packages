// Excel/spreadsheet import for fearless-booktabs, based on the Typst packages
//
//   spreet   - reads the raw values (xlsx, xls, xlsb, ods)
//   rexllent - reads xlsx including number formats, fill colors, alignment,
//              fonts and merged cells
//
// The package cannot open the files of a document. The document reads the file
// with `read("file.xlsx", encoding: none)` and passes the bytes.

#import "@preview/spreet:0.2.0"
#import "@preview/rexllent:0.4.1"
#import "data.typ": _select, _to-content, _plain, _booktabs-from, _bold-rows, _bold-cols, _merge-options
#import "template.typ": _flat, _read-xlsx-defaults, _xlsx-defaults

// Sheet: integer (1 = first sheet) or name.
#let _sheet-sel(sheet) = {
  if type(sheet) == int {
    assert(sheet >= 1, message: "fearless-booktabs: sheet counts from 1 (1 = first sheet) or is a sheet name")
    sheet - 1
  } else {
    sheet
  }
}

// Value from spreet -> text.
#let _val-str(v) = {
  if v == none { "" }
  else if type(v) == str { v }
  else if type(v) == bool { if v { "TRUE" } else { "FALSE" } }
  else if type(v) == int { str(v) }
  else if type(v) == float {
    if v != 0 and calc.abs(v) < 1e-4 { return str(v).replace("−", "-") }  // do not round 4.11e-12 to 0
    let r = calc.round(v, digits: 12)  // remove rounding noise (0.30000000000000004)
    if r == calc.round(r) and calc.abs(r) < 1e15 { str(int(r)).replace("−", "-") } else { str(r).replace("−", "-") }
  }
  else if type(v) == datetime {
    if v.hour() == none { v.display("[year]-[month]-[day]") } else { v.display("[year]-[month]-[day] [hour]:[minute]") }
  }
  else { str(v) }
}

// Number with a fixed number of decimal places: "8.2" -> "8.20".
// Rounds in decimal arithmetic, so that 1.275 becomes 1.28 as in Excel (the
// nearest float lies below 1.275); very long numbers fall back to float.
#let _fixed(s, n) = {
  let v = if s.len() <= 28 { decimal(s) } else { float(s) }
  let r = str(calc.round(v, digits: n))
  let parts = r.split(".")
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  if n == 0 { parts.at(0) } else { parts.at(0) + "." + frac + "0" * calc.max(0, n - frac.len()) }
}

#let _dot-number = regex("^[+-]?[0-9]+(\\.[0-9]+)?$")
#let _dot-decimal = regex("^[+−-]?[0-9]+\\.[0-9]+$")

// Numbers in Excel/Typst notation, also with an exponent: 2100, 4.11e-12, 1E+5
#let _any-number = regex("^[+−-]?([0-9]+(\\.[0-9]*)?|\\.[0-9]+)([eE][+−-]?[0-9]+)?$")

// Scientific notation: 2100 -> "2.10E+03", 4.11e-12 -> "4.11E-12".
// `n` = decimal places of the mantissa, `comma` = decimal comma instead of point.
#let _sci(s, n, comma) = {
  let v = float(s.replace("−", "-"))
  let neg = v < 0
  let a = calc.abs(v)
  let m = 0.0
  let e = 0
  if a != 0 {
    e = int(calc.floor(calc.log(a, base: 10)))
    m = a / calc.pow(10.0, e)
    // Catch floating-point errors of log10 and rounding up (9.996 -> 10.00)
    if m >= 10 { m = m / 10; e += 1 }
    if m < 1 { m = m * 10; e -= 1 }
    m = calc.round(m, digits: 12)  // remove rounding noise of the division
    if calc.round(m, digits: n) >= 10 { m = m / 10; e += 1 }
  }
  let mant = _fixed(str(m), n)
  let ex = str(calc.abs(e))
  if ex.len() < 2 { ex = "0" + ex }
  let out = (if neg { "-" } else { "" }) + mant + "E" + (if e < 0 { "-" } else { "+" }) + ex
  if comma { out.replace(".", ",") } else { out }
}

// Applies decimal places, scientific notation and decimal comma to number cells.
#let _post-numbers(rows, decimals, decimal-comma, scientific: none) = {
  if decimals == none and scientific == none and not decimal-comma { return rows }
  let smap = (:)
  if scientific != none {
    for pair in scientific {
      assert(type(pair) == array and pair.len() == 2, message: "fearless-booktabs: scientific expects an array of pairs (column, digits), e.g. `((4, 2),)` or `((\"all\", 2),)`")
      smap.insert(str(pair.at(0)), pair.at(1))
    }
  }
  let dmap = (:)
  if decimals != none {
    for pair in decimals {
      assert(type(pair) == array and pair.len() == 2, message: "fearless-booktabs: decimals expects an array of pairs (column, digits), e.g. `((4, 2),)`")
      dmap.insert(str(pair.at(0)), pair.at(1))
    }
  }
  rows.map(r => r.enumerate().map(((j, s)) => {
    let out = s
    let sn = smap.at(str(j + 1), default: smap.at("all", default: none))
    if sn != none and out.match(_any-number) != none { return _sci(out, sn, decimal-comma) }
    let n = dmap.at(str(j + 1), default: none)
    if n != none and out.match(_dot-number) != none { out = _fixed(out, n) }
    if decimal-comma and out.match(_dot-decimal) != none { out = out.replace(".", ",") }
    out
  }))
}

// --- Backend spreet --------------------------------------------------------
#let _spreet-rows(data, sheet) = {
  let d = spreet.decode(data, options: (sheets: (_sheet-sel(sheet),), full: false))
  assert(d.len() > 0, message: "fearless-booktabs: sheet " + repr(sheet) + " was not found in the file")
  d.values().first().map(r => r.map(_val-str))
}

// --- Backend rexllent ------------------------------------------------------
// rexllent returns a finished `table`. We extract its cells and put them on a
// regular grid (merged cells are resolved: the content goes into the first
// cell, the others stay empty).
#let _rexllent-grid(data, sheet, formatted, style, markup) = {
  let sel = if type(sheet) == int { (sheet-index: sheet - 1) } else { (sheet-name: sheet) }
  let t = rexllent.xlsx-parser(
    data, ..sel,
    parse-table-style: false, parse-stroke: false, parse-header: false,
    parse-alignment: style, parse-fill: style, parse-font: style,
    parse-formatted-cell: formatted,
    eval-as-markup: markup,
  )
  let n = if type(t.columns) == array { t.columns.len() } else { t.columns }
  let grid = (:)
  let maxr = -1
  let r = 0
  let c = 0
  for ch in t.children {
    if not (type(ch) == content and ch.func() == table.cell) { continue }
    while (str(r) + "," + str(c)) in grid {
      c += 1
      if c >= n { c = 0; r += 1 }
    }
    let f = ch.fields()
    let rs = f.at("rowspan", default: 1)
    let cs = f.at("colspan", default: 1)
    for dr in range(rs) {
      for dc in range(cs) {
        if c + dc < n {
          grid.insert(str(r + dr) + "," + str(c + dc), if dr == 0 and dc == 0 { ch } else { false })
        }
      }
    }
    maxr = calc.max(maxr, r + rs - 1)
    c += cs
    if c >= n { c = 0; r += 1 }
  }
  range(maxr + 1).map(i => range(n).map(j => grid.at(str(i) + "," + str(j), default: false)))
}

// Remove empty columns at the right and empty rows at the bottom edge
// (Excel often reports a larger range than actually contains data).
#let _trim-empty(rows) = {
  let blank(v) = v.trim() == ""
  let keep = rows.filter(r => not r.all(blank))
  if keep.len() == 0 { return rows }
  let last-row = rows.len() - 1
  while last-row > 0 and rows.at(last-row).all(blank) { last-row -= 1 }
  let w = keep.map(r => {
    let k = r.len() - 1
    while k >= 0 and blank(r.at(k)) { k -= 1 }
    k + 1
  }).fold(0, calc.max)
  rows.slice(0, last-row + 1).map(r => r.slice(0, calc.min(w, r.len())))
}

// Read the rows from the file. `cells: true` means that the rows already contain
// finished cells (rexllent with style: true), otherwise texts.
#let _xlsx-rows(data, sheet, backend, formatted, style, markup, decimals, decimal-comma, scientific) = {
  if backend == "spreet" {
    (rows: _post-numbers(_trim-empty(_spreet-rows(data, sheet)), decimals, decimal-comma, scientific: scientific), cells: false)
  } else if backend == "rexllent" {
    let g = _rexllent-grid(data, sheet, formatted, style, style and markup)
    if style {
      let rows = g.map(r => r.map(ch => {
        if ch == false { [] } else {
          let f = ch.fields()
          let keep = (:)
          if "fill" in f { keep.insert("fill", f.fill) }
          if "align" in f { keep.insert("align", f.align) }
          table.cell(f.body, ..keep)
        }
      }))
      (rows: rows, cells: true)
    } else {
      let rows = g.map(r => r.map(ch => if ch == false { "" } else { _plain(ch.body) }))
      (rows: _post-numbers(_trim-empty(rows), decimals, decimal-comma, scientific: scientific), cells: false)
    }
  } else {
    panic("fearless-booktabs: unknown backend " + repr(backend) + " (allowed: \"spreet\", \"rexllent\")")
  }
}

/// Names of all sheets of an Excel/ODS file (via `spreet`).
///
/// - data: `read("file.xlsx", encoding: none)`
#let xlsx-sheets(data) = spreet.decode(data).keys()

/// Reads a sheet of an Excel file and returns the selected rows as an array of
/// arrays of content (like `read-table` for CSV).
///
/// - data: bytes, `read("file.xlsx", encoding: none)`
/// - template: template from `booktabs-template(..)`; its reading options apply
/// - sheet: sheet name or number (1 = first sheet)
/// - backend: `"spreet"` (raw values; xlsx, xls, xlsb, ods) or `"rexllent"`
///   (xlsx only; number formats, colors, merged cells)
/// - cols, rows, skip, parse, scope, plain-cols: as for `read-table`
/// - decimals: array of pairs `(column, digits)`, e.g. `((4, 2),)` always sets
///   two decimal places in file column 4 (only without `style: true`)
/// - decimal-comma: replace the decimal point in numbers by a comma
/// - scientific: array of pairs `(column, digits)`; numbers in these file columns
///   are set in scientific notation (`2.10E+03`, `4.11E-12`). `"all"` instead of
///   a column number selects all columns. The decimal separator follows
///   `decimal-comma` (only without `style: true`)
/// - formatted: (rexllent) output numbers as Excel displays them (`8.20`)
/// - style: (rexllent) take over fill color, alignment and font from Excel
/// - bold-rows: rows set in bold (1 = first row read); number, array,
///   `"even"`/`"odd"`, `"all"` or function
/// - bold-cols: columns set in bold (1 = first column read)
#let read-xlsx(data, template: none, ..args) = {
  let named = args.named()
  for k in named.keys() {
    assert(k in _read-xlsx-defaults, message: "read-xlsx: unknown argument `" + k + "`")
  }
  let o = _read-xlsx-defaults + _flat(template).pairs().filter(p => p.at(0) in _read-xlsx-defaults).to-dict() + named
  let src = _xlsx-rows(data, o.sheet, o.backend, o.formatted, o.style, o.parse != false, o.decimals, o.decimal-comma, o.scientific)
  let sel = _select(src.rows, o.cols, o.rows, o.skip)
  let out = if src.cells { sel } else {
    sel.map(r => r.enumerate().map(((j, s)) => _to-content(s, j, o.parse, o.scope, o.plain-cols)))
  }
  _bold-cols(_bold-rows(out, o.bold-rows), o.bold-cols)
}

/// Typesets a complete table from an Excel sheet:
/// toprule, header row(s), midrule, data, bottomrule.
/// Parameters as for `read-xlsx`, plus `template`, `header`, `header-bold`,
/// `columns`, `repeat-header`, `head-before`, `head`, `foot`, `midrule-after`
/// and `midrule-on-change` as for `booktabs-csv` and all parameters of
/// `booktabs`.
#let booktabs-xlsx(data, template: none, ..args) = {
  let m = _merge-options(template, args.named(), _xlsx-defaults)
  let o = m.reading
  let src = _xlsx-rows(data, o.sheet, o.backend, o.formatted, o.style, o.parse != false, o.decimals, o.decimal-comma, o.scientific)
  let sel = _select(src.rows, o.cols, o.rows, o.skip)
  assert(sel.len() > 0, message: "booktabs-xlsx: the sheet contains no rows")
  let content-rows = if src.cells { sel } else {
    sel.map(r => r.enumerate().map(((j, s)) => _to-content(s, j, o.parse, o.scope, o.plain-cols)))
  }
  content-rows = _bold-rows(content-rows, (o.bold-rows, if o.header-bold { range(1, o.header + 1) } else { () }))
  content-rows = _bold-cols(content-rows, o.bold-cols)
  _booktabs-from(sel, content-rows, o, m.rest)
}
