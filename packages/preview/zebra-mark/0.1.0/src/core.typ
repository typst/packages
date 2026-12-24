// Core helpers: config resolution, i18n, filtering, numbering, metadata, badges, and live spans.

#import "state.typ": (
  _zm-cfg,
  _mono-fonts,
  default-config,
  default-types,
  default-dbend-symbol,
  i18n-dict,
)

#let _lbl-item = <zebra-mark>
#let _lbl-sentinel = <__zm-sentinel>
#let _lbl-span = <__zm-span>
#let _lbl-ctx = <__zm-ctx>
#let _lbl-tail-open = <__zm-tail-open>
#let _lbl-tail-close = <__zm-tail-close>
#let _lbl-init-end = <__zm-init-end>

#let is-empty(x) = x == none or x == [] or x == ""

#let _valid-filter-keys = ("types", "by", "tags")
#let _valid-margins = (auto, none, left, right, "left", "right", "outside", "nearest")
#let _rtl-langs = ("ar", "dv", "fa", "he", "ks", "pa", "ps", "sd", "ug", "ur", "yi")

#let is-rtl-context() = {
  text.dir == rtl or (text.dir == auto and text.lang in _rtl-langs)
}

// Falls back to `default-config` if `zebra-init` was not installed.
#let get-config() = {
  let c = _zm-cfg.get()
  if c == none { default-config } else { c }
}

#let validate-margin(m) = {
  assert(
    m in _valid-margins,
    message: "zebra-mark: invalid margin '" + repr(m) + "'. Expected one of: auto, none, left, \"left\", right, \"right\", \"outside\", \"nearest\".",
  )
}

#let validate-filter(f) = {
  if f == auto or f == none { return }
  assert(
    type(f) == dictionary,
    message: "zebra-mark: filter must be auto, none, or a dictionary with keys from (types, by, tags).",
  )
  for k in f.keys() {
    assert(
      k in _valid-filter-keys,
      message: "zebra-mark: unknown filter key '" + str(k) + "'. Expected one of: types, by, tags.",
    )
  }
}

#let validate-lang(lang) = {
  if lang == auto or type(lang) == dictionary { return }
  assert(
    type(lang) == str and lang in i18n-dict,
    message: "zebra-mark: invalid lang '" + repr(lang) + "'. Expected auto, one of (" + i18n-dict.keys().map(k => "\"" + k + "\"").join(", ") + "), or a dictionary.",
  )
}

#let resolve-i18n(cfg) = {
  let lang-opt = cfg.at("lang", default: auto)
  let fallback-key = if text.lang == "zh" { "zh" } else { "en" }
  let base-key = if type(lang-opt) == str {
    if lang-opt in i18n-dict { lang-opt } else { "en" }
  } else {
    fallback-key
  }
  let base = i18n-dict.at(base-key)
  if type(lang-opt) == dictionary {
    let merged = base + lang-opt
    if "kind-labels" in lang-opt {
      merged.kind-labels = base.kind-labels + lang-opt.kind-labels
    }
    merged
  } else {
    base
  }
}

// Grapheme-safe capitalization so non-ASCII custom kinds never panic on UTF-8 boundaries.
#let capitalize(s) = {
  let cs = s.clusters()
  if cs.len() == 0 { "" } else { upper(cs.at(0)) + cs.slice(1).join() }
}

#let kind-label(kind, dict) = {
  dict.kind-labels.at(kind, default: capitalize(kind))
}

#let normalize-list(val) = {
  let items = if val == none { () }
    else if type(val) == str { if val.len() > 0 { (val,) } else { () } }
    else if type(val) == array { val.map(x => str(x)).filter(x => x.len() > 0) }
    else { (str(val),) }
  let dedup = ()
  for item in items {
    if item not in dedup { dedup.push(item) }
  }
  dedup
}

#let format-by(by-list) = {
  if by-list.len() == 0 { "" } else { "@" + by-list.join(", ") }
}

// Format displayed page numbers as a plain string (for strict-mode diagnostics).
// Always uses `counter(page)` even when `page.numbering` is `none` (matching Typst's `#outline()`),
// and falls back to the Arabic counter for custom functions so string concatenation stays safe.
#let format-page-num(loc) = {
  let pn = loc.page-numbering()
  if type(pn) == str {
    numbering(pn, ..counter(page).at(loc))
  } else {
    str(counter(page).at(loc).first())
  }
}

// Rich-content page number formatter for `zebra-summary()`, supporting custom variadic
// `page.numbering` functions as well as string patterns and logical `counter(page)` fallback.
#let format-page-num-content(loc) = {
  let pn = loc.page-numbering()
  if type(pn) == str or type(pn) == function {
    numbering(pn, ..counter(page).at(loc))
  } else {
    str(counter(page).at(loc).first())
  }
}

// Precedence: cfg.types > item fallback > built-in default.
#let resolve-type-style(cfg, kind, fallback-color: none, fallback-symbol: auto) = {
  let builtin = default-types.at(kind, default: (
    category: "note",
    color: rgb("#6b7280"),
    symbol: auto,
  ))
  let user-override = cfg.types.at(kind, default: (:))
  let fill = user-override.at(
    "fill",
    default: builtin.at("fill", default: rgb("#fef08a")),
  )
  let default-color = if kind == "hl" and "fill" in user-override and "color" not in user-override and type(fill) == color {
    fill.darken(55%)
  } else if fallback-color != none {
    fallback-color
  } else {
    builtin.at("color", default: rgb("#6b7280"))
  }
  let color = user-override.at("color", default: default-color)
  let del-color = user-override.at(
    "del-color",
    default: builtin.at("del-color", default: rgb("#dc2626")),
  )
  let symbol = if "symbol" in user-override and user-override.symbol != auto {
    user-override.symbol
  } else if fallback-symbol != auto {
    fallback-symbol
  } else {
    builtin.at("symbol", default: auto)
  }
  (color: color, del-color: del-color, fill: fill, symbol: symbol)
}

#let render-symbol(sym-spec, color) = {
  if sym-spec == none { none }
  else if sym-spec == auto { default-dbend-symbol(color) }
  else if type(sym-spec) == function {
    let out = sym-spec(color)
    if out == none { none }
    else if type(out) == content and out.func() == box { out }
    else { box(baseline: 12%, out) }
  }
  else { text(fill: color)[#sym-spec] }
}

#let passes-filter(cfg, kind, by-list, tag-list) = {
  let f = cfg.at("filter", default: auto)
  if f == auto or f == none or type(f) != dictionary { return true }

  if "types" in f and f.types != auto and f.types != none {
    let allowed = normalize-list(f.types)
    if kind not in allowed { return false }
  }
  if "by" in f and f.by != auto and f.by != none {
    let allowed = normalize-list(f.by)
    if not by-list.any(p => p in allowed) { return false }
  }
  if "tags" in f and f.tags != auto and f.tags != none {
    let allowed = normalize-list(f.tags)
    if not tag-list.any(t => t in allowed) { return false }
  }
  true
}

#let is-visible-in-mode(mode, category, kind) = {
  if mode == "final" { false }
  else if mode == "draft" { true }
  else if mode == "diff" { category == "change" }
  else if mode == "revised" {
    category == "change" and kind != "del"
  }
  else { true }
}

// Derive 1-based sequential numbers via `query` instead of per-item `state.update` chains
// so documents converge within Typst's layout pass limit.
#let compute-item-number(kind, loc) = {
  let prev = query(selector(_lbl-item).before(loc, inclusive: false))
  let count = 0
  for item in prev {
    let v = item.value
    if v.at("visible", default: false) and v.at("kind", default: none) == kind {
      count += 1
    }
  }
  count + 1
}

// Match a split mark's closing tail/note context back to its own opening `<zebra-mark>`,
// preserving exact 1-based numbering even when marks of the same kind are nested.
#let compute-tail-number(kind, loc) = {
  let events = query(
    selector(_lbl-item).or(_lbl-tail-open).or(_lbl-tail-close).before(loc, inclusive: false),
  )
  let count = 0
  let stack = ()
  for ev in events {
    let lbl = ev.label
    if lbl == _lbl-item {
      let v = ev.value
      if v.at("visible", default: false) and v.at("kind", default: none) == kind {
        count += 1
      }
    } else if lbl == _lbl-tail-open and ev.value == kind {
      stack.push(count)
    } else if lbl == _lbl-tail-close and ev.value == kind and stack.len() > 0 {
      let _ = stack.pop()
    }
  }
  if stack.len() > 0 { stack.last() } else { count }
}

// Inline label badge, e.g. "TODO 1 @alice:" (outer brackets are added by callers).
// Zero vertical inset with vertical outset preserves the surrounding baseline and line pitch.
#let render-inline-badge(
  kind,
  num,
  by-list,
  tag-list,
  color,
  dict,
  show-num: true,
  show-colon: true,
  box-fill: luma(246),
  box-stroke: none,
) = {
  let label-color = color.darken(28%)
  let raw-label = kind-label(kind, dict)
  let label-el = if raw-label.len() == raw-label.clusters().len() {
    smallcaps(raw-label)
  } else {
    raw-label
  }
  let num-part = if show-num and num != none { [ #num] } else { none }
  let by-str = format-by(by-list)
  let by-part = if by-str.len() > 0 {
    [#h(0.32em)#text(font: _mono-fonts, size: 0.92em)[#by-str]]
  } else {
    none
  }
  let tag-part = if tag-list.len() > 0 {
    [ #tag-list.map(t => "#" + t).join(" ")]
  } else {
    none
  }
  let colon = if show-colon { [:] } else { none }

  box(
    fill: box-fill,
    stroke: box-stroke,
    inset: (x: 2.5pt, y: 0pt),
    outset: (y: 1.5pt),
    radius: 1.5pt,
    baseline: 0pt,
    text(fill: label-color, size: 0.88em, weight: "regular", style: "normal")[#label-el#num-part#by-part#tag-part#colon],
  )
}

// Emit structured `<zebra-mark>` metadata for margins, summary, and CLI inspection.
#let emit-mark-meta(
  kind: "todo",
  category: "note",
  visible: true,
  margin-visible: true,
  by: (),
  tags: (),
  body: none,
  old: none,
  anchor: none,
  note: none,
  color: rgb("#8b1e8b"),
  del-color: rgb("#dc2626"),
  fill: none,
  symbol: auto,
  is-block: false,
) = {
  [#metadata((
    kind: kind,
    category: category,
    visible: visible,
    margin-visible: margin-visible,
    by: by,
    tags: tags,
    body: body,
    old: old,
    anchor: anchor,
    note: note,
    color: color,
    del-color: del-color,
    fill: fill,
    symbol: symbol,
    is-block: is-block,
  ))#_lbl-item]
}

// Attach an internal sentinel at the end so `#show ref` identifies user `<label>`s on any mark
// without sitting before live inline prose (preserving leading kerning/ligatures in `final` mode).
#let _seq-func = [].func()
#let _seq(items) = {
  let clean = items.filter(x => not is-empty(x))
  if clean.len() == 0 { [] }
  else if clean.len() == 1 { clean.first() }
  else { _seq-func(clean) }
}
#let wrap-mark(inner) = _seq-func((inner, [#metadata(none)#_lbl-sentinel]))

#let _space-func = [ ].func()
#let _text-func = [a].func()
#let _ctx-func = (context {}).func()
#let _block-funcs = (
  heading,
  block,
  table,
  grid,
  figure,
  list,
  list.item,
  enum,
  enum.item,
  terms,
  terms.item,
  align,
  pad,
  rect,
  stack,
  columns,
  line,
  pagebreak,
  colbreak,
  parbreak,
  place,
  par,
  outline,
  bibliography,
  v,
)

// Split leading whitespace tokens out of content so inline anchoring binds
// cleanly without preventing paragraph-start space trimming or space collapsing.
#let split-leading-space(body) = {
  if type(body) != content {
    return (none, body)
  }
  let f = body.func()
  if f == _space-func {
    return (body, [])
  }
  if f != _seq-func {
    return (none, body)
  }
  let kids = body.children
  let i = 0
  while i < kids.len() and kids.at(i).func() == _space-func {
    i += 1
  }
  if i == 0 {
    (none, body)
  } else if i >= kids.len() {
    (body, [])
  } else {
    (_seq(kids.slice(0, i)), _seq(kids.slice(i)))
  }
}

#let is-block-leading(body) = {
  if is-empty(body) { return true }
  if type(body) != content { return false }
  let f = body.func()
  if f == _seq-func {
    for child in body.children {
      let cf = child.func()
      if cf == _space-func or cf == metadata { continue }
      return is-block-leading(child)
    }
    return true
  }
  if f in _block-funcs { return true }
  if f == raw and body.at("block", default: false) { return true }
  if f == math.equation and body.at("block", default: false) { return true }
  if f == quote and body.at("block", default: false) { return true }
  if body.has("child") { return is-block-leading(body.child) }
  false
}

#let is-mark-seq(el) = {
  type(el) == content and el.func() == _seq-func and el.has("children") and el.children.len() > 0 and el.children.last().has("label") and el.children.last().label == _lbl-sentinel
}

#let _contains-mark-or-ctx(el) = {
  if type(el) != content { return false }
  if is-mark-seq(el) { return true }
  let f = el.func()
  if f == _ctx-func { return true }
  if f == _seq-func and el.has("children") {
    return el.children.any(_contains-mark-or-ctx)
  }
  if el.has("child") { return _contains-mark-or-ctx(el.child) }
  if el.has("body") { return _contains-mark-or-ctx(el.body) }
  false
}

#let _is-cjk-char(ch) = {
  if ch.len() != 3 or ch.codepoints().len() != 1 { return false }
  let cp = str.to-unicode(ch)
  (
    (cp >= 0x3040 and cp <= 0x30FF)
      or (cp >= 0x3400 and cp <= 0x9FFF)
      or (cp >= 0xAC00 and cp <= 0xD7AF)
      or (cp >= 0xF900 and cp <= 0xFAFF)
  )
}

// Split a single text node at its first embedded ASCII space or right after its first CJK
// ideograph/kana (whichever occurs first) so CJK/mixed spans pin to line 1 while Latin/Arabic
// words keep intact ligatures and kerning.
#let _split-text-token(el) = {
  let cs = el.text.clusters()
  if cs.len() <= 1 { return (el, none) }
  let i = 0
  while i < cs.len() {
    let ch = cs.at(i)
    if i > 0 and ch == " " {
      return ([#cs.slice(0, i).join()], [#cs.slice(i).join()])
    }
    if i < cs.len() - 1 and _is-cjk-char(ch) {
      return ([#cs.slice(0, i + 1).join()], [#cs.slice(i + 1).join()])
    }
    i += 1
  }
  (el, none)
}

#let _inline-wrap-funcs = (
  strong,
  emph,
  underline,
  strike,
  overline,
  highlight,
  smallcaps,
  super,
  sub,
)

// Place bare metadata right after the first inline token of `target-body` (avoiding
// zero-width boxes / `#sym.wj` that break kerning, ligatures, and punctuation rules),
// or before block-leading / empty / nested-mark-leading content.
#let inject-inline-meta(meta, target-body) = {
  if is-block-leading(target-body) {
    return [#meta#target-body]
  }
  let target-body = if type(target-body) != content { [#target-body] } else { target-body }
  let f = target-body.func()
  if f == _text-func {
    let (head, tail) = _split-text-token(target-body)
    return if tail != none { [#head#meta#tail] } else { [#head#meta] }
  }
  if f == _seq-func and target-body.has("children") {
    let kids = target-body.children
    let i = 0
    while i < kids.len() {
      let c = kids.at(i)
      let cf = c.func()
      if cf == _space-func or cf == linebreak or _contains-mark-or-ctx(c) or is-block-leading(c) {
        break
      }
      if cf == _text-func {
        let (head, tail) = _split-text-token(c)
        if tail != none {
          return _seq(kids.slice(0, i) + (head, meta, tail) + kids.slice(i + 1))
        }
      } else if cf in _inline-wrap-funcs or cf == link or cf == quote or (c.has("child") and c.has("styles")) {
        let injected = inject-inline-meta(meta, c)
        return _seq(kids.slice(0, i) + (injected,) + kids.slice(i + 1))
      }
      i += 1
    }
    if i == 0 {
      return _seq((meta, target-body))
    }
    return _seq(kids.slice(0, i) + (meta,) + kids.slice(i))
  }
  if _contains-mark-or-ctx(target-body) {
    return _seq((meta, target-body))
  }
  if target-body.has("child") and target-body.has("styles") {
    let res = f(inject-inline-meta(meta, target-body.child), target-body.styles)
    return if target-body.has("label") { [#res#target-body.label] } else { res }
  }
  if f == link {
    let fields = target-body.fields()
    let lbl = fields.remove("label", default: none)
    let dest = fields.remove("dest")
    if "body" in fields {
      let res = link(dest, inject-inline-meta(meta, fields.remove("body")))
      return if lbl != none { [#res#lbl] } else { res }
    }
    return _seq((target-body, meta))
  }
  if (f in _inline-wrap-funcs or (f == quote and not target-body.at("block", default: false))) and target-body.has("body") {
    let fields = target-body.fields()
    let lbl = fields.remove("label", default: none)
    let b = inject-inline-meta(meta, fields.remove("body"))
    let res = f(..fields, b)
    return if lbl != none { [#res#lbl] } else { res }
  }
  _seq((target-body, meta))
}

// Wrap live prose with untouched `raw` in compile-time metadata outside `context` so PDF
// bookmarks stay intact, `zebra-init` honors `mode`/`filter`/`types`, and nested `#text`/`#set`
// rules inside `raw` are never stripped.
#let wrap-live-span(span-meta, raw, default-styled) = {
  let seq = [#metadata(span-meta + (raw: raw))#default-styled]
  [#seq#_lbl-span]
}

#let unwrap-live-span(it) = {
  let meta = it.children.at(0).value
  (meta: meta, raw: meta.at("raw", default: none))
}

#let _is-labeled-mark-seq(el) = {
  type(el) == content and el.has("label") and is-mark-seq(el)
}

#let has-mark-label(el) = {
  if type(el) != content { return false }
  if _is-labeled-mark-seq(el) { return true }
  if el.has("children") and el.children.any(has-mark-label) { return true }
  if el.has("child") and has-mark-label(el.child) { return true }
  if el.has("body") and has-mark-label(el.body) { return true }
  if el.has("term") and has-mark-label(el.term) { return true }
  if el.has("description") and has-mark-label(el.description) { return true }
  if el.has("attribution") and has-mark-label(el.attribution) { return true }
  false
}

#let _container-body-funcs = (
  strong,
  emph,
  underline,
  strike,
  overline,
  highlight,
  smallcaps,
  super,
  sub,
  box,
  block,
  pad,
  rect,
  circle,
  ellipse,
  square,
  par,
  scale,
  move,
  skew,
  hide,
  list.item,
  table.cell,
  grid.cell,
)

#let _container-children-funcs = (
  grid,
  table,
  table.header,
  table.footer,
  grid.header,
  grid.footer,
  stack,
  list,
  enum,
  terms,
)

#let _as-content(x) = if x == none { [] } else { x }

// Shared structural/formatting container walker for `strip-mark-labels` and `_sanitize-preview`.
// Returns `none` when `it` is not a recognized container.
#let rebuild-container(it, visit, keep-label: true) = {
  let f = it.func()
  let reattach(res, lbl) = if keep-label and lbl != none { [#res#lbl] } else { res }

  if f == link {
    let fields = it.fields()
    let lbl = fields.remove("label", default: none)
    let dest = fields.remove("dest")
    let res = if "body" in fields {
      link(dest, _as-content(visit(fields.remove("body"))))
    } else {
      link(dest)
    }
    return reattach(res, lbl)
  }
  if f == terms.item {
    let fields = it.fields()
    let lbl = fields.remove("label", default: none)
    let t = _as-content(visit(fields.remove("term")))
    let d = _as-content(visit(fields.remove("description")))
    return reattach(terms.item(t, d), lbl)
  }
  if f == enum.item {
    let fields = it.fields()
    let lbl = fields.remove("label", default: none)
    let num = fields.remove("number", default: none)
    let b = _as-content(visit(fields.remove("body")))
    let res = if num != none { enum.item(num, b) } else { enum.item(b) }
    return reattach(res, lbl)
  }
  if f == align {
    let fields = it.fields()
    let lbl = fields.remove("label", default: none)
    let al = fields.remove("alignment", default: start)
    let res = align(al, _as-content(visit(fields.remove("body"))))
    return reattach(res, lbl)
  }
  if f == rotate {
    let fields = it.fields()
    let lbl = fields.remove("label", default: none)
    let angle = fields.remove("angle", default: 0deg)
    let b = _as-content(visit(fields.remove("body")))
    return reattach(rotate(angle, ..fields, b), lbl)
  }
  if f == quote {
    let fields = it.fields()
    let lbl = fields.remove("label", default: none)
    let b = _as-content(visit(fields.remove("body")))
    if "attribution" in fields and fields.attribution != none {
      fields.attribution = visit(fields.attribution)
    }
    return reattach(quote(..fields, b), lbl)
  }
  if f in _container-children-funcs {
    let fields = it.fields()
    let lbl = fields.remove("label", default: none)
    let kids = fields.remove("children", default: ()).map(visit)
    return reattach(f(..fields, ..kids), lbl)
  }
  if f in _container-body-funcs {
    let fields = it.fields()
    let lbl = fields.remove("label", default: none)
    let res = if "body" in fields {
      let b = _as-content(visit(fields.remove("body")))
      f(..fields, b)
    } else {
      f(..fields)
    }
    return reattach(res, lbl)
  }
  none
}

#let strip-mark-labels(it) = {
  if type(it) != content { return it }
  if it.has("label") and it.label == _lbl-span {
    return strip-mark-labels(unwrap-live-span(it).raw)
  }
  if it.has("label") and it.label == _lbl-ctx {
    return none
  }
  if is-mark-seq(it) {
    return _seq(it.children.slice(0, -1).map(strip-mark-labels))
  }
  let f = it.func()
  if f == footnote {
    return none
  }
  if f == _seq-func and it.has("children") {
    let kids = _seq(it.children.map(strip-mark-labels))
    return if it.has("label") { [#kids#it.label] } else { kids }
  }
  if it.has("child") {
    return if has-mark-label(it.child) {
      let stripped = _as-content(strip-mark-labels(it.child))
      if it.has("styles") {
        let res = f(stripped, it.styles)
        if it.has("label") { [#res#it.label] } else { res }
      } else {
        stripped
      }
    } else {
      it
    }
  }
  let rebuilt = rebuild-container(it, strip-mark-labels, keep-label: true)
  if rebuilt != none { return rebuilt }
  it
}

/// Suppress zebra-mark rendering and metadata emission within `body`.
/// Useful inside custom running headers (e.g., `hydra`) that replay heading text.
#let zebra-suppress(body) = {
  show _lbl-span: it => unwrap-live-span(it).raw
  show _lbl-ctx: none
  if has-mark-label(body) { strip-mark-labels(body) } else { body }
}
