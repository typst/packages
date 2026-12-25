#import "design.typ": zero, footnote-probe-height, footnote-probe-threshold, tiling-pad
#import "design.typ": probe-unit, probe-em
#let unwrap-sized(it) = if it.has("body") and (
  it.at("width", default: auto) != auto or it.at("height", default: auto) != auto
) { it.body } else { it }
#let collect-cells(children) = {
  let out = ()
  for c in children {
    if c.func() in (grid.header, grid.footer, table.header, table.footer) {
      out += collect-cells(c.children)
    } else if c.func() in (grid.cell, table.cell) {
      out.push(c.body)
    } else if c.func() not in (grid.hline, grid.vline, table.hline, table.vline) {
      out.push(c)
    }
  }
  out
}
#let flatten-cells(children) = collect-cells(children).join()
#let has-hidden-footnote(node) = {
  let probe = {
    show grid: it => flatten-cells(it.children)
    show table: it => flatten-cells(it.children)
    show box: it => if it.has("label") and it.label == <monash-fn-probe> {
      it
    } else { unwrap-sized(it) }
    show block: unwrap-sized
    show rect: unwrap-sized
    show square: unwrap-sized
    show circle: unwrap-sized
    show ellipse: unwrap-sized
    show scale: it => it.body
    show move: it => it.body
    show place: it => it.body
    show rotate: it => it.body
    show hide: it => it.body
    show footnote: [#box(width: zero, height: footnote-probe-height)[]<monash-fn-probe>]
    node
  }
  let base = {
    show grid: it => flatten-cells(it.children)
    show table: it => flatten-cells(it.children)
    show box: unwrap-sized
    show block: unwrap-sized
    show rect: unwrap-sized
    show square: unwrap-sized
    show circle: unwrap-sized
    show ellipse: unwrap-sized
    show scale: it => it.body
    show move: it => it.body
    show place: it => it.body
    show rotate: it => it.body
    show hide: it => it.body
    show footnote: none
    node
  }
  measure(probe).height - measure(base).height > footnote-probe-threshold
}
#let open-map = (
  "\u{E001}": ("\u{E002}", strong),
  "\u{E003}": ("\u{E004}", emph),
  "\u{E005}": ("\u{E006}", smallcaps),
  "\u{E007}": ("\u{E008}", underline),
  "\u{E009}": ("\u{E00A}", strike),
  "\u{E00B}": ("\u{E00C}", overline),
  "\u{E00D}": ("\u{E00E}", sub),
  "\u{E00F}": ("\u{E010}", super),
)
#let close-set = (
  "\u{E002}", "\u{E004}", "\u{E006}", "\u{E008}",
  "\u{E00A}", "\u{E00C}", "\u{E00E}", "\u{E010}",
)
#let is-default-line(it) = (
  it.at("stroke", default: auto) == auto and it.at("offset", default: auto) == auto
  and it.at("extent", default: zero) == zero
)
#let is-default-script(it) = (
  it.at("typographic", default: true) and it.at("baseline", default: auto) == auto
  and it.at("size", default: auto) == auto
)
#let mark-if(pred, open, close, reject) = it => if pred(it) {
  [#open#it.body#close]
} else if reject { line(length: probe-unit) } else { it }
#let measure-marked(node, on-match, reject-custom: false) = measure({
  show footnote: none
  show grid: it => if reject-custom { line(length: probe-unit) } else { it }
  show table: it => if reject-custom { line(length: probe-unit) } else { it }
  show stack: it => if reject-custom { line(length: probe-unit) } else { it }
  show parbreak: it => if reject-custom { line(length: probe-unit) } else { it }
  show linebreak: it => if reject-custom { line(length: probe-unit) } else { it }
  show strong: it => [\u{E001}#it.body\u{E002}]
  show emph: it => [\u{E003}#it.body\u{E004}]
  show smallcaps: it => [\u{E005}#it.body\u{E006}]
  show underline: mark-if(is-default-line, "\u{E007}", "\u{E008}", reject-custom)
  show strike: mark-if(is-default-line, "\u{E009}", "\u{E00A}", reject-custom)
  show overline: mark-if(is-default-line, "\u{E00B}", "\u{E00C}", reject-custom)
  show highlight: it => if reject-custom { line(length: probe-unit) } else { it }
  show sub: mark-if(is-default-script, "\u{E00D}", "\u{E00E}", reject-custom)
  show super: mark-if(is-default-script, "\u{E00F}", "\u{E010}", reject-custom)
  show regex("(?s).+"): on-match
  node
})
// Validate RFC 3629 UTF-8 byte sequences before decoding so `str(bytes(...))` never panics.
#let valid-utf8(bs) = {
  let (i, n) = (0, bs.len())
  while i < n {
    let b0 = bs.at(i)
    if b0 < 0 or b0 > 255 { return false }
    if b0 <= 0x7F {
      i += 1
    } else if b0 >= 0xC2 and b0 <= 0xDF {
      if i + 1 >= n { return false }
      let b1 = bs.at(i + 1)
      if b1 < 0x80 or b1 > 0xBF { return false }
      i += 2
    } else if b0 >= 0xE0 and b0 <= 0xEF {
      if i + 2 >= n { return false }
      let (b1, b2) = (bs.at(i + 1), bs.at(i + 2))
      if b1 < 0x80 or b1 > 0xBF or b2 < 0x80 or b2 > 0xBF { return false }
      if (b0 == 0xE0 and b1 < 0xA0) or (b0 == 0xED and b1 > 0x9F) { return false }
      i += 3
    } else if b0 >= 0xF0 and b0 <= 0xF4 {
      if i + 3 >= n { return false }
      let (b1, b2, b3) = (bs.at(i + 1), bs.at(i + 2), bs.at(i + 3))
      if b1 < 0x80 or b1 > 0xBF or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF {
        return false
      }
      if (b0 == 0xF0 and b1 < 0x90) or (b0 == 0xF4 and b1 > 0x8F) { return false }
      i += 4
    } else { return false }
  }
  true
}
#let parse-rich-text(s) = {
  let stack = ((close: none, fn: none, parts: ()),)
  let buf = ""
  for ch in s.codepoints() {
    if ch in open-map {
      if buf != "" { stack.at(-1).parts.push(text(buf)); buf = "" }
      let (close, fn) = open-map.at(ch)
      stack.push((close: close, fn: fn, parts: ()))
    } else if ch in close-set {
      if buf != "" { stack.at(-1).parts.push(text(buf)); buf = "" }
      if stack.len() <= 1 or stack.last().close != ch { return none }
      let frame = stack.pop()
      stack.at(-1).parts.push((frame.fn)(frame.parts.join()))
    } else {
      buf += ch
    }
  }
  if stack.len() != 1 { return none }
  if buf != "" { stack.at(-1).parts.push(text(buf)) }
  stack.first().parts.join()
}
// Extract live UTF-8 text (including semantic inline wrappers such as strong, emph,
// smallcaps, sub, and super) at the caller's real location via sandboxed `measure()`.
#let extract-rich-text(node, sz, full-sz) = {
  let non-text = measure-marked(node, none, reject-custom: true)
  if non-text.width > zero or non-text.height > zero { return none }
  let unit-sz = measure-marked(node, it => box(width: probe-unit, height: probe-unit))
  if unit-sz.width == zero and unit-sz.height == zero and sz.width == zero and sz.height == zero {
    return []
  }
  let tol = probe-unit / 10
  if calc.abs(unit-sz.width - probe-unit) > tol or calc.abs(unit-sz.height - probe-unit) > tol {
    return none
  }
  let (f, s, c, w, st) = (text.font, text.size, text.fill, text.weight, text.style)
  let (tr, sp, sr) = (text.tracking, text.spacing, text.stretch)
  let stats = measure-marked(node, it => context {
    let same = (
      text.font == f and text.size == s and text.fill == c and text.weight == w
      and text.style == st and text.tracking == tr and text.spacing == sp and text.stretch == sr
    )
    box(
      width: if same { probe-unit } else { 2 * probe-unit },
      height: bytes(it.text).len() * probe-unit,
    )
  })
  let n-nodes = int(calc.round(stats.width / probe-unit))
  let n-bytes = int(calc.round(stats.height / probe-unit))
  if n-nodes != 1 or n-bytes <= 0 or n-bytes > 256 { return none }
  let out = ()
  let i = 0
  while i < n-bytes {
    let chunk = measure-marked(node, it => {
      let bs = bytes(it.text)
      let b0 = bs.at(i, default: 0)
      let b1 = bs.at(i + 1, default: 0)
      let b2 = bs.at(i + 2, default: 0)
      let b3 = bs.at(i + 3, default: 0)
      box(width: (b0 + b1 * 256) * probe-unit, height: (b2 + b3 * 256) * probe-unit)
    })
    let wv = int(calc.round(chunk.width / probe-unit))
    let hv = int(calc.round(chunk.height / probe-unit))
    if wv < 0 or wv > 65535 or hv < 0 or hv > 65535 { return none }
    let vals = (calc.rem(wv, 256), calc.quo(wv, 256), calc.rem(hv, 256), calc.quo(hv, 256))
    for k in range(4) {
      if i + k < n-bytes { out.push(vals.at(k)) }
    }
    i += 4
  }
  if not valid-utf8(out) { return none }
  let rebuilt = parse-rich-text(str(bytes(out)))
  if rebuilt == none { return none }
  let check-sz = measure(rebuilt)
  let check-full = measure({
    set text(top-edge: "ascender", bottom-edge: "descender")
    rebuilt
  })
  if check-sz == sz and check-full == full-sz { rebuilt } else { none }
}
// Render a live context node in running furniture (including inside math) without
// letting hidden footnotes enter `query(footnote)` or inflate `counter(footnote)`.
#let safe-live-context(node, wrap: x => x) = context {
  if not has-hidden-footnote(node) { return node }
  let body = { show footnote: none; node }
  let sz = measure(body)
  let above = measure({ set text(top-edge: "ascender", bottom-edge: "baseline"); body })
  let full-sz = measure({ set text(top-edge: "ascender", bottom-edge: "descender"); body })
  let rich = extract-rich-text(node, sz, full-sz)
  if rich != none { return rich }
  if full-sz.width > zero and full-sz.height > zero {
    let (f, c, w, st) = (text.font, text.fill, text.weight, text.style)
    let (tr, sp, sr) = (text.tracking, text.spacing, text.stretch)
    let (te, be) = (text.top-edge, text.bottom-edge)
    let expand = full-sz.height > sz.height or full-sz.width > sz.width
    let box-w = if expand { full-sz.width } else { sz.width }
    let box-h = if expand { full-sz.height } else { sz.height }
    let eff-size = probe-em.to-absolute()
    let tile-w = box-w + tiling-pad
    let tile-h = box-h + tiling-pad
    box(
      width: box-w, height: sz.height,
      place(top + left, dy: if expand { sz.height - above.height } else { zero }, box(
        width: box-w, height: box-h,
        fill: tiling(size: (tile-w, tile-h), relative: "self", {
          set text(
            font: f, size: eff-size, fill: c, weight: w, style: st, tracking: tr, spacing: sp,
            stretch: sr,
            top-edge: if expand { "ascender" } else { te },
            bottom-edge: if expand { "descender" } else { be },
          )
          show footnote: none
          wrap(node)
        }),
      )),
    )
  }
}
