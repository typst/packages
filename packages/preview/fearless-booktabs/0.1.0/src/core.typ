// Core module of fearless-booktabs.
//
// Idea: `booktabs(...)` translates a sequence of cells and control elements
// (toprule, midrule, ...) into an ordinary Typst `table`. Rules and spacing
// become narrow table rows of their own. This keeps the spacing part of the
// layout (as in LaTeX booktabs), allows rules to be trimmed, and lets
// background colors run through the spacing without gaps.

#import "rules.typ": _align-of, _valign-of, _wrap
#import "template.typ": _flat, _booktabs-keys

#let _is-marker(x) = type(x) == dictionary and x.at("__bt", default: false)

// ---------------------------------------------------------------------------
// Column specification as in LaTeX: "lrr", "@{}lcr@{}", "lp{3cm}X"
// ---------------------------------------------------------------------------
#let _parse-columns(spec) = {
  let tracks = ()
  let aligns = ()
  let justs = ()
  let valigns = ()
  let trim-left = false
  let trim-right = false
  let ch = spec.clusters()
  let n = ch.len()
  let i = 0
  let letters = ("l", "c", "r", "j")
  // Alignment letter -> alignment
  let al(x) = if x == "c" { center } else if x == "r" { right } else { left }
  // Text between { and } starting at position k (ch.at(k) == "{")
  let braces(k) = {
    assert(ch.at(k, default: "") == "{", message: "fearless-booktabs: expected `{...}` in the column specification \"" + spec + "\"")
    let m = k + 1
    let buf = ""
    while m < n and ch.at(m) != "}" {
      buf += ch.at(m)
      m += 1
    }
    assert(m < n, message: "fearless-booktabs: missing closing brace in \"" + spec + "\"")
    (buf, m + 1)
  }
  while i < n {
    let c = ch.at(i)
    if c.trim() == "" {
      i += 1
    } else if c in letters {
      tracks.push(auto); aligns.push(al(c)); justs.push(c == "j"); valigns.push(none); i += 1
    } else if c == "X" {
      // X = remaining width, left-aligned; X{c}, X{r}, X{j} choose the alignment
      let a = "l"
      i += 1
      if ch.at(i, default: "") == "{" {
        let (buf, next) = braces(i)
        assert(buf in letters, message: "fearless-booktabs: X{..} expects l, c, r or j (column specification \"" + spec + "\")")
        a = buf
        i = next
      }
      tracks.push(1fr); aligns.push(al(a)); justs.push(a == "j"); valigns.push(none)
    } else if c == "p" or c == "m" or c == "b" {
      // p{3cm} left, pl{..} left, pc{..} centered, pr{..} right, pj{..} justified
      // m{..}: like p, but vertically centered (horizon); b{..}: bottom-aligned
      let a = "l"
      i += 1
      if ch.at(i, default: "") in letters {
        a = ch.at(i)
        i += 1
      }
      let (buf, next) = braces(i)
      tracks.push(eval(buf)); aligns.push(al(a)); justs.push(a == "j")
      valigns.push(if c == "m" { horizon } else if c == "b" { bottom } else { none })
      i = next
    } else if c == "@" {
      let (buf, next) = braces(i + 1)
      assert(buf.trim() == "", message: "fearless-booktabs: only `@{}` (without content) is supported")
      if tracks.len() == 0 { trim-left = true } else { trim-right = true }
      i = next
    } else if c == "|" {
      panic("fearless-booktabs: never, ever use vertical rules! (`|` in the column specification \"" + spec + "\")")
    } else {
      panic("fearless-booktabs: unknown column type `" + c + "` in \"" + spec + "\" (allowed: l c r j X p{..} m{..} b{..} (optionally followed by l/c/r/j) @{})")
    }
  }
  (tracks: tracks, aligns: aligns, justs: justs, valigns: valigns, trim-left: trim-left, trim-right: trim-right)
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

// Trimming of the rule ends: none | "l" | "r" | "lr" | (l: 1em, r: true) ...
#let _trim(spec, kern) = {
  if spec == none or spec == false { return (l: 0pt, r: 0pt) }
  if spec == true { return (l: kern, r: kern) }
  if type(spec) == str {
    return (
      l: if spec.contains("l") { kern } else { 0pt },
      r: if spec.contains("r") { kern } else { 0pt },
    )
  }
  if type(spec) == dictionary {
    let get(k) = {
      let v = spec.at(k, default: none)
      if v == true { kern } else if v == none or v == false { 0pt } else { v }
    }
    return (l: get("l"), r: get("r"))
  }
  panic("fearless-booktabs: invalid trim value: " + repr(spec))
}

// Groups consecutive equal values: (start, cnt, key)
#let _runs(keys) = {
  let runs = ()
  let i = 0
  while i < keys.len() {
    let j = i
    while j + 1 < keys.len() and keys.at(j + 1) == keys.at(i) {
      j += 1
    }
    runs.push((start: i, cnt: j - i + 1, key: keys.at(i)))
    i = j + 1
  }
  runs
}

// Does the selector `sel` match index `idx` (1-based) out of `total`?
#let _match(sel, idx, total) = {
  if type(sel) == int {
    return idx == (if sel < 0 { total + 1 + sel } else { sel })
  } else if type(sel) == array {
    return sel.any(s => _match(s, idx, total))
  } else if type(sel) == str {
    if sel == "odd" { return calc.odd(idx) }
    if sel == "even" { return calc.even(idx) }
    if sel == "all" { return true }
    panic("fearless-booktabs: unknown selector \"" + sel + "\" (allowed: \"odd\", \"even\", \"all\")")
  } else if type(sel) == function {
    return sel(idx)
  }
  panic("fearless-booktabs: invalid selector: " + repr(sel))
}

// The last matching entry wins; `auto` = nothing found.
#let _lookup(entries, idx, total) = {
  let res = auto
  for e in entries {
    assert(type(e) == array and e.len() == 2, message: "fearless-booktabs: row/column options must be given as an array of pairs, e.g. `((2, luma(230)),)`")
    if _match(e.at(0), idx, total) { res = e.at(1) }
  }
  res
}

// Splits a cell (str, content or table.cell) into (span, body, fields).
#let _unpack(child) = {
  if type(child) == content and child.func() in (table.hline, table.vline, table.header, table.footer) {
    panic("fearless-booktabs: table.hline/vline/header/footer are not supported here. Use toprule(), midrule(), cmidrule(..), bottomrule() and the parameter `header-rows`.")
  } else if type(child) == content and child.func() == table.cell {
    let f = child.fields()
    let body = f.remove("body")
    assert(f.at("rowspan", default: 1) == 1, message: "fearless-booktabs: rowspan is not supported")
    assert("x" not in f and "y" not in f, message: "fearless-booktabs: explicit cell positions (x/y) are not supported")
    (f.at("colspan", default: 1), body, f)
  } else {
    (1, child, (:))
  }
}

// Finished row; missing cells are filled up one by one.
#let _finish(cur, n) = {
  let cells = cur.cells
  for j in range(cur.used, n) {
    cells.push((col: j, span: 1, body: [], f: (:)))
  }
  (type: "row", cells: cells, fill: cur.fill)
}


// Number of table rows produced by a sequence of cells/control elements
// (same logic as when building the table).
#let _count-rows(children, n) = {
  let rows = 0
  let used = 0
  for child in children {
    if _is-marker(child) {
      let k = child.kind
      if k == "endrow" {
        rows += 1
        used = 0
      } else if k != "rowcolor" {
        if used > 0 { rows += 1 }
        used = 0
      }
    } else {
      let (span, _, _) = _unpack(child)
      used += span
      if used >= n {
        rows += 1
        used = 0
      }
    }
  }
  if used > 0 { rows += 1 }
  rows
}

// ---------------------------------------------------------------------------
// Creating the rows for spacing and rules
// ---------------------------------------------------------------------------

#let _space-row(amount, fills) = (
  cells: _runs(fills).map(r => table.cell(colspan: r.cnt, inset: 0pt, fill: r.key, [])),
  heights: (amount,),
)

// A rule is drawn without affecting the column width: `place` takes up no
// space, the empty block provides the row height.
#let _rule-body(w, l, r, color) = {
  let bar(c) = rect(width: 100% - l - r, height: w, fill: c, stroke: none, inset: 0pt, outset: 0pt, radius: 0pt)
  if color == auto {
    place(top + left, dx: l, context bar(text.fill))
  } else {
    place(top + left, dx: l, bar(color))
  }
  block(width: 0pt, height: w)
}

#let _col(i, n) = if i < 0 { n + 1 + i } else { i }

#let _width(rr, p) = {
  if rr.kind == "specialrule" { rr.width }
  else if rr.width != auto { rr.width }
  else if rr.kind == "toprule" or rr.kind == "bottomrule" { p.heavy }
  else if rr.kind == "cmidrule" { p.cm }
  else { p.light }
}

#let _rule-row(rules, fills, n, p) = {
  let cov = (none,) * n
  let spans = ()
  for (ri, rr) in rules.enumerate() {
    let a = 0
    let b = n - 1
    if rr.kind == "cmidrule" {
      a = _col(rr.start, n) - 1
      b = _col(rr.end, n) - 1
      assert(0 <= a and a <= b and b < n, message: "cmidrule: column range " + str(rr.start) + "-" + str(rr.end) + " is outside the table (" + str(n) + " columns)")
    }
    spans.push((a, b))
    for j in range(a, b + 1) {
      cov.at(j) = ri
    }
  }
  let cells = ()
  for r in _runs(range(n).map(j => (fills.at(j), cov.at(j)))) {
    let (bg, ri) = r.key
    if ri == none {
      cells.push(table.cell(colspan: r.cnt, inset: 0pt, fill: bg, []))
    } else {
      let rr = rules.at(ri)
      let (a, b) = spans.at(ri)
      let tr = _trim(rr.trim, p.kern)
      let l = if r.start == a { tr.l } else { 0pt }
      let rt = if r.start + r.cnt - 1 == b { tr.r } else { 0pt }
      let color = if rr.color != auto { rr.color } else { p.color }
      cells.push(table.cell(
        colspan: r.cnt, inset: 0pt, fill: bg, align: top,
        _rule-body(_width(rr, p), l, rt, color),
      ))
    }
  }
  (cells: cells, heights: (auto,))
}

// Default spacing of an element (corresponds to the booktabs parameters).
#let _desc(e, p) = {
  let k = e.kind
  if k == "toprule" {
    (above: p.above-top, below: p.below, exact: false, cls: 1)
  } else if k == "midrule" {
    (above: p.above, below: p.below, exact: false, cls: 1)
  } else if k == "bottomrule" {
    (above: p.above, below: p.below-bottom, exact: false, cls: 1)
  } else if k == "cm" {
    (above: p.above, below: p.below, exact: false, cls: "cm")
  } else if k == "specialrule" {
    (above: e.above, below: e.below, exact: true, cls: 2)
  } else if k == "addlinespace" {
    (above: 0pt, below: if e.height == auto { p.add } else { e.height }, exact: true, cls: 2)
  } else if k == "row-edge" {
    (above: 0pt, below: 0pt, exact: false, cls: "row")
  } else {
    panic("fearless-booktabs: unknown element " + repr(k))
  }
}

// Space between two consecutive elements.
#let _space(a, b, p) = {
  if a.exact and b.exact { a.below + b.above }
  else if a.exact { a.below }
  else if b.exact { b.above }
  else if a.cls == 1 and (b.cls == 1 or b.cls == "cm") { p.dbl }
  else if a.cls == "cm" and b.cls == "cm" { p.cm-sep }
  else { a.below + b.above }
}

// Everything between two data rows (rules, spacing).
// `up`/`lo`: background colors per column of the row above and below.
#let _gap(items, up, lo, n, p) = {
  if items.len() == 0 { return (cells: (), heights: ()) }
  let up = if up == none { (none,) * n } else { up }
  let lo = if lo == none { (none,) * n } else { lo }

  // 1) Combine the cmidrules of one row
  let els = ()
  let more = false
  for it in items {
    if it.kind == "morecmidrules" {
      more = true
    } else if it.kind == "cmidrule" {
      if els.len() > 0 and els.last().kind == "cm" and not more {
        els.at(-1) = (kind: "cm", rules: els.last().rules + (it,))
      } else {
        els.push((kind: "cm", rules: (it,)))
      }
      more = false
    } else {
      els.push(it)
      more = false
    }
  }

  // 2) Create spacing and rules in order
  let seq = ((kind: "row-edge"),) + els + ((kind: "row-edge"),)
  let descs = seq.map(e => _desc(e, p))
  let out = ()
  for i in range(1, seq.len()) {
    let s = _space(descs.at(i - 1), descs.at(i), p)
    if out.len() > 0 and out.last().kind == "space" {
      out.at(-1) = (kind: "space", amount: out.last().amount + s)
    } else {
      out.push((kind: "space", amount: s))
    }
    let e = seq.at(i)
    if e.kind in ("toprule", "midrule", "bottomrule", "specialrule", "cm") {
      out.push((kind: "rule", e: e))
    }
  }
  out = out.filter(o => o.kind != "space" or o.amount != 0pt)

  // 3) Assign background colors and output the rows
  let rule-pos = range(out.len()).filter(k => out.at(k).kind == "rule")
  let mid = range(n).map(j => if up.at(j) == lo.at(j) { up.at(j) } else { none })
  let cells = ()
  let heights = ()
  if rule-pos.len() == 0 {
    for o in out {
      if up == lo {
        let sr = _space-row(o.amount, up)
        cells += sr.cells; heights += sr.heights
      } else {
        // Space without a rule between differently colored rows: split in half
        let s1 = _space-row(o.amount / 2, up)
        let s2 = _space-row(o.amount / 2, lo)
        cells += s1.cells + s2.cells
        heights += s1.heights + s2.heights
      }
    }
  } else {
    for (k, o) in out.enumerate() {
      let res = if o.kind == "space" {
        let fl = if k < rule-pos.first() { up } else if k > rule-pos.last() { lo } else { mid }
        _space-row(o.amount, fl)
      } else {
        _rule-row(if o.e.kind == "cm" { o.e.rules } else { (o.e,) }, mid, n, p)
      }
      cells += res.cells
      heights += res.heights
    }
  }
  (cells: cells, heights: heights)
}

// ---------------------------------------------------------------------------
// Main function
// ---------------------------------------------------------------------------

// Internal main function; the public one is `booktabs` (see end of file), which
// merges in a template and then calls this function.
#let _booktabs(
  columns: "l",
  align: auto,
  colsep: 6pt,
  row-padding: (top: 0.2em, bottom: 0.4em),
  trim-outer: false,
  heavy-rule-width: 0.08em,
  light-rule-width: 0.05em,
  cmidrule-width: 0.03em,
  above-rule-sep: 0.17em,
  below-rule-sep: 0.28em,
  above-top-sep: 0pt,
  below-bottom-sep: 0pt,
  cmidrule-sep: 2pt,
  cmidrule-kern: 0.5em,
  double-rule-sep: 2pt,
  default-add-space: 0.5em,
  rule-color: auto,
  row-colors: (),
  col-colors: (),
  row-aligns: (),
  valign: auto,
  row-valigns: (),
  header-rows: 0,
  ..args,
) = {
  // --- Columns ---------------------------------------------------------
  let tracks = ()
  let aligns = ()
  let justs = ()
  let valigns = ()
  let tl = trim-outer
  let tr = trim-outer
  if type(columns) == str {
    let spec = _parse-columns(columns)
    tracks = spec.tracks
    aligns = spec.aligns
    justs = spec.justs
    valigns = spec.valigns
    tl = tl or spec.trim-left
    tr = tr or spec.trim-right
  } else if type(columns) == int {
    tracks = (auto,) * columns
    aligns = (left,) * columns
    justs = (false,) * columns
    valigns = (none,) * columns
  } else {
    tracks = columns
    aligns = (left,) * columns.len()
    justs = (false,) * columns.len()
    valigns = (none,) * columns.len()
  }
  let n = tracks.len()
  assert(n > 0, message: "fearless-booktabs: the table needs at least one column")
  if align != auto {
    // `align:` overrides the alignment from the column specification
    let list = if type(align) == array { align } else { (align,) * n }
    let norm = range(n).map(j => _align-of(list.at(j, default: list.last())))
    aligns = norm.map(x => x.at(0))
    justs = norm.map(x => x.at(1))
  }
  if valign != auto {
    // `valign:` overrides the vertical alignment from the column specification (m{..}, b{..})
    let vlist = if type(valign) == array { valign } else { (valign,) * n }
    valigns = range(n).map(j => _valign-of(vlist.at(j, default: vlist.last())))
  }
  // Table-wide alignment per column: horizontal (+ vertical)
  let col-aligns = range(n).map(j => if valigns.at(j) == none { aligns.at(j) } else { aligns.at(j) + valigns.at(j) })

  let rp = if type(row-padding) == dictionary {
    (top: row-padding.at("top", default: 0pt), bottom: row-padding.at("bottom", default: 0pt))
  } else {
    (top: row-padding, bottom: row-padding)
  }
  let p = (
    heavy: heavy-rule-width, light: light-rule-width, cm: cmidrule-width,
    above: above-rule-sep, below: below-rule-sep,
    above-top: above-top-sep, below-bottom: below-bottom-sep,
    cm-sep: cmidrule-sep, kern: cmidrule-kern, dbl: double-rule-sep,
    add: default-add-space, color: rule-color,
  )

  // --- Split the input into rows and control elements ------------------
  let entries = ()
  let cur = none
  for child in args.pos() {
    if _is-marker(child) {
      let k = child.kind
      if k == "rowcolor" {
        if cur == none { cur = (cells: (), used: 0, fill: none) }
        cur.fill = child.color
      } else if k == "endrow" {
        if cur == none { cur = (cells: (), used: 0, fill: none) }
        entries.push(_finish(cur, n))
        cur = none
      } else {
        // Rules end an unfinished row (like `\\` before `\midrule`)
        if cur != none and cur.used > 0 { entries.push(_finish(cur, n)) }
        cur = none
        entries.push(child)
      }
    } else {
      let (span, body, f) = _unpack(child)
      if cur == none { cur = (cells: (), used: 0, fill: none) }
      assert(
        cur.used + span <= n,
        message: "fearless-booktabs: the cell does not fit into the row (row " + str(entries.filter(e => "type" in e).len() + 1) + ", " + str(n) + " columns). Hint: `endrow()` ends a row early.",
      )
      cur.cells.push((col: cur.used, span: span, body: body, f: f))
      cur.used += span
      if cur.used == n {
        entries.push(_finish(cur, n))
        cur = none
      }
    }
  }
  if cur != none and cur.used > 0 { entries.push(_finish(cur, n)) }

  // --- Build the table -------------------------------------------------
  let total-rows = entries.filter(e => "type" in e).len()
  let out-cells = ()
  let out-heights = ()
  let gap = ()
  let prev = none
  let r = 0
  let hdr-end = none  // number of cells that belong to the repeated header
  for e in entries {
    if _is-marker(e) {
      gap.push(e)
      continue
    }
    r += 1
    let fills = (none,) * n
    let cell-objs = ()
    for c in e.cells {
      let f = c.f
      // Precedence: cell fill > rowcolor > row-colors > col-colors
      let bg = if "fill" in f {
        f.fill
      } else if e.fill != none {
        e.fill
      } else {
        let rc = _lookup(row-colors, r, total-rows)
        if rc != auto {
          rc
        } else {
          // Spanning cell: column color only if all spanned columns share it
          let ccs = range(c.col, c.col + c.span).map(j => _lookup(col-colors, j + 1, n))
          if ccs.first() != auto and ccs.all(x => x == ccs.first()) { ccs.first() } else { none }
        }
      }
      for j in range(c.col, c.col + c.span) {
        fills.at(j) = bg
      }
      let ins = (
        left: if c.col == 0 and tl { 0pt } else { colsep },
        right: if c.col + c.span == n and tr { 0pt } else { colsep },
        top: rp.top,
        bottom: rp.bottom,
      )
      // Horizontal alignment: cell > row-aligns > column
      let extra = (:)
      let just = false
      if "align" in f {
        // Cell alignment stays unchanged (see cellalign/multicolumn/cellvalign)
      } else {
        let ra = _lookup(row-aligns, r, total-rows)
        let rv = _lookup(row-valigns, r, total-rows)
        let parts = ()
        if ra != auto {
          let (a, j) = _align-of(ra)
          parts.push(a)
          just = j
        } else {
          just = justs.at(c.col)
        }
        if rv != auto {
          let v = _valign-of(rv)
          if v != none { parts.push(v) }
        }
        if parts.len() > 0 { extra.insert("align", parts.sum()) }
      }
      cell-objs.push(table.cell(_wrap(c.body, just), ..((colspan: c.span, fill: bg, inset: ins) + extra + f)))
    }
    let g = _gap(gap, prev, fills, n, p)
    out-cells += g.cells
    out-heights += g.heights
    if header-rows > 0 and r == header-rows + 1 { hdr-end = out-cells.len() }
    out-cells += cell-objs
    out-heights.push(auto)
    prev = fills
    gap = ()
  }
  let g = _gap(gap, prev, none, n, p)
  out-cells += g.cells
  out-heights += g.heights
  if header-rows > 0 and hdr-end == none and total-rows == header-rows { hdr-end = out-cells.len() }
  let all-cells = if hdr-end != none {
    (table.header(..out-cells.slice(0, hdr-end)), ..out-cells.slice(hdr-end))
  } else {
    out-cells
  }

  table(
    columns: tracks,
    rows: out-heights,
    align: col-aligns,
    stroke: none,
    inset: 0pt,
    ..args.named(),
    ..all-cells,
  )
}

/// Table in the style of LaTeX booktabs.
///
/// The control elements `toprule()`, `midrule()`, `bottomrule()`,
/// `cmidrule(..)`, `addlinespace()`, `specialrule(..)`, `morecmidrules()`,
/// `endrow()` and `rowcolor(..)` may appear between the cells.
///
/// - template: template from `booktabs-template(..)` (or an array of templates);
///   explicitly given parameters override the template
#let booktabs(template: none, ..args) = {
  let tpl = _flat(template).pairs().filter(p => p.at(0) in _booktabs-keys or p.at(0) == "table-args").to-dict()
  let named = tpl + args.named()
  let table-args = named.remove("table-args", default: (:))
  _booktabs(..(named + table-args), ..args.pos())
}
