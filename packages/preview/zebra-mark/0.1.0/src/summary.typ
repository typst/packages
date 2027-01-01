// Summary count table and clickable detailed list of marks.

#import "state.typ": _mono-fonts, default-types
#import "core.typ": (
  _lbl-item,
  _lbl-span,
  is-empty,
  get-config,
  is-rtl-context,
  validate-filter,
  resolve-i18n,
  resolve-type-style,
  kind-label,
  format-by,
  format-page-num-content,
  passes-filter,
  is-visible-in-mode,
  render-symbol,
  unwrap-live-span,
  rebuild-container,
  zebra-suppress,
)

#let _canonical-order = ("todo", "comment", "note", "placeholder", "fixed", "add", "del", "replace", "hl")
#let _valid-sorts = ("document", "type", "author")

#let _render-sym-gap(sym-spec, color, gap) = {
  let sym = render-symbol(sym-spec, color)
  if sym != none [#sym#h(gap)]
}

// Strip labels and neutralize structural/counted elements (including citations) before
// replaying mark content inside the summary so previews never duplicate labels, headings,
// figures, footnotes, citations, or counters.
#let _sanitize-preview(it, dict) = {
  if type(it) != content { return it }
  if it.has("label") and it.label == _lbl-span {
    return _sanitize-preview(unwrap-live-span(it).raw, dict)
  }
  let f = it.func()
  if f == [].func() {
    return it.children.map(c => _sanitize-preview(c, dict)).join()
  }
  if f in (metadata, pagebreak, colbreak, outline, bibliography) {
    return none
  }
  if f == heading {
    return strong(_sanitize-preview(it.body, dict))
  }
  if f == figure {
    let cap = if it.has("caption") and it.caption != none {
      _sanitize-preview(it.caption.body, dict)
    } else {
      [#dict.at("figure-label", default: "Figure")]
    }
    return [\[#cap\]]
  }
  if f == footnote {
    return super[\[fn\]]
  }
  if f == cite {
    return [\[\@#str(it.key)\]]
  }
  if f == ref and query(it.target).len() == 0 {
    return [\[\@#str(it.target)\]]
  }
  if f == math.equation {
    return math.equation(
      block: it.at("block", default: false),
      numbering: none,
      _sanitize-preview(it.body, dict),
    )
  }
  if f in (place, columns) {
    return _sanitize-preview(it.body, dict)
  }
  if f == raw {
    let fields = it.fields()
    let _ = fields.remove("label", default: none)
    let txt = fields.remove("text")
    return raw(..fields, txt)
  }
  let rebuilt = rebuild-container(it, c => _sanitize-preview(c, dict), keep-label: false)
  if rebuilt != none { return rebuilt }
  if it.has("child") {
    return _sanitize-preview(it.child, dict)
  }
  if it.has("label") {
    if it.has("children") { return it.children.map(c => _sanitize-preview(c, dict)).join() }
    if it.has("body") { return _sanitize-preview(it.body, dict) }
    if it.has("text") { return [#it.text] }
    return none
  }
  it
}

#let _render-entry(entry, dict, cfg, rtl-mode) = {
  let v = entry.val
  let color = v.color
  let loc = entry.loc
  let page-num = format-page-num-content(loc)
  let label-text = kind-label(v.kind, dict)
  let num-str = if cfg.numbering and entry.num != none { [ #entry.num] } else { none }
  let by-str = format-by(v.by)
  let by-part = if by-str.len() > 0 {
    [#h(0.35em)#text(font: _mono-fonts, size: 0.9em)[#by-str]]
  } else {
    none
  }
  let tags = v.at("tags", default: ())
  let tag-part = if tags.len() > 0 {
    tags.map(t => [#h(0.3em)#box(
      fill: color.lighten(90%),
      stroke: 0.45pt + color.lighten(45%),
      inset: (x: 3pt, y: 0pt),
      outset: (y: 1.2pt),
      radius: 1.5pt,
      text(size: 0.8em, weight: "semibold", fill: color.darken(15%), bottom-edge: "descender")[#t],
    )]).join()
  } else {
    none
  }

  let page-link = link(
    loc,
    text(fill: color.darken(10%), weight: "medium")[#dict.page-prefix#page-num#dict.page-suffix],
  )

  // Keep only the entry header sticky in normal flow so long previews break across pages
  // without separating the header from its preview or orphaning headings.
  // `grid` keeps symbol/title/page-link cleanly grouped in both LTR and RTL, while
  // `bottom-edge: "baseline"` stops descenders (like "p" in "p. 1") from dragging dots low.
  block(breakable: false, sticky: true, width: 100%, above: 0pt, below: 0.48em, {
    show underline: it => it.body
    set par(leading: 0.55em)
    set text(bottom-edge: "baseline")
    grid(
      columns: (auto, 1fr, auto),
      column-gutter: 0.4em,
      align: (start + bottom, bottom, end + bottom),
      link(loc, text(fill: color)[#_render-sym-gap(v.symbol, color, 0.3em)*#label-text#num-str*#by-part#tag-part]),
      box(width: 1fr, text(fill: luma(175))[#repeat(gap: 2pt)[.]]),
      page-link,
    )
  })

  let has-change-note = v.category == "change" and cfg.mode == "draft" and not is-empty(v.note)

  // Sanitized preview (outer list is wrapped in `zebra-suppress`).
  block(width: 100%, above: 0pt, below: 0.85em, pad(
    left: if rtl-mode { 1.2em } else { 1.6em },
    right: if rtl-mode { 1.6em } else { 1.2em },
    {
      set text(size: 0.92em)
      show math.equation.where(block: true): set block(above: 0.4em, below: 0.4em)
      block(width: 100%, above: 0pt, below: 0pt, sticky: has-change-note, {
        if v.category == "note" {
          if not is-empty(v.anchor) {
            block(
              above: 0pt,
              below: 0.35em,
              inset: if rtl-mode { (right: 0.5em) } else { (left: 0.5em) },
              stroke: if rtl-mode { (right: 1.5pt + color.lighten(45%)) } else { (left: 1.5pt + color.lighten(45%)) },
              text(fill: luma(100), style: "italic")[#_sanitize-preview(v.anchor, dict)],
            )
          }
          if not is-empty(v.body) { _sanitize-preview(v.body, dict) }
        } else if v.kind == "add" {
          text(fill: color)[#_sanitize-preview(v.body, dict)]
        } else if v.kind == "del" {
          if v.at("is-block", default: false) {
            block(
              width: 100%,
              above: 0pt,
              below: 0pt,
              inset: if rtl-mode { (right: 0.6em, left: 0.4em, y: 0.35em) } else { (left: 0.6em, right: 0.4em, y: 0.35em) },
              stroke: if rtl-mode { (right: 1.5pt + v.del-color) } else { (left: 1.5pt + v.del-color) },
              fill: v.del-color.lighten(95%),
              radius: if rtl-mode { (left: 2pt) } else { (right: 2pt) },
              text(fill: v.del-color.darken(8%))[#_sanitize-preview(v.old, dict)],
            )
          } else {
            strike(stroke: 0.65pt + v.del-color, text(fill: v.del-color)[#_sanitize-preview(v.old, dict)])
          }
        } else if v.kind == "replace" {
          let arrow = if rtl-mode { sym.arrow.l } else { sym.arrow.r }
          strike(stroke: 0.65pt + v.del-color, text(fill: v.del-color)[#_sanitize-preview(v.old, dict)])
          [ #arrow ]
          text(fill: color)[#_sanitize-preview(v.body, dict)]
        } else if v.kind == "hl" {
          let hl-fill = v.at("fill", default: none)
          highlight(fill: hl-fill)[#_sanitize-preview(v.body, dict)]
        }
      })

      if has-change-note {
        let curve-arrow = if rtl-mode { sym.arrow.l.curve } else { sym.arrow.r.curve }
        block(
          above: 0.3em,
          below: 0pt,
          breakable: false,
          text(fill: luma(90), size: 0.92em)[#curve-arrow #_sanitize-preview(v.note, dict)],
        )
      }
    },
  ))
}

/// Render the summary count table and clickable detailed list of marks.
///
/// Invoked automatically by `zebra-init(summary: auto)` in `draft` mode, or placed
/// manually anywhere in the document (with `summary: false` in `zebra-init`).
#let zebra-summary(sort: auto, filter: auto) = context {
  let cfg = get-config()
  let eff-sort = if sort == auto { cfg.sort } else { sort }
  assert(
    eff-sort in _valid-sorts,
    message: "zebra-mark: invalid sort '" + str(eff-sort) + "'. Expected one of: document, type, author.",
  )
  validate-filter(filter)

  let eff-cfg = if filter == auto { cfg } else { cfg + (filter: filter) }
  let dict = resolve-i18n(cfg)

  let all = query(selector(_lbl-item))

  // Keep body-visible numbers for visible marks and omit numbers for body-hidden marks
  // surfaced by an explicit `filter:` override so numbering never collides or skips.
  let visible-counts = (:)
  let entries = ()
  for item in all {
    let v = item.value
    let k = v.kind
    let vis = v.at("visible", default: false)
    let mode-vis = is-visible-in-mode(cfg.mode, v.category, k)

    let vis-n = if vis {
      let n = visible-counts.at(k, default: 0) + 1
      visible-counts.insert(k, n)
      n
    } else {
      none
    }

    let keep = if filter == auto {
      vis
    } else {
      mode-vis and passes-filter(eff-cfg, k, v.by, v.at("tags", default: ()))
    }

    if keep {
      entries.push((
        loc: item.location(),
        num: vis-n,
        val: v,
      ))
    }
  }

  if entries.len() == 0 { return none }

  let type-counts = (:)
  let type-meta = (:)
  let seen-kinds = ()
  for e in entries {
    let k = e.val.kind
    if k not in seen-kinds {
      seen-kinds.push(k)
      let st = if k in default-types {
        resolve-type-style(cfg, k)
      } else {
        resolve-type-style(cfg, k, fallback-color: e.val.color, fallback-symbol: e.val.symbol)
      }
      type-meta.insert(k, (color: st.color, symbol: st.symbol))
    }
    type-counts.insert(k, type-counts.at(k, default: 0) + 1)
  }

  let ordered-kinds = (
    _canonical-order.filter(k => k in seen-kinds)
      + seen-kinds.filter(k => k not in _canonical-order)
  )

  let rtl-mode = is-rtl-context()

  set align(start)
  set text(weight: "regular", style: "normal", tracking: 0pt)
  set par(first-line-indent: 0pt, justify: false)
  set grid(stroke: none, inset: 0pt, fill: none)
  set box(stroke: none, inset: 0pt, outset: 0pt, fill: none, baseline: 0pt)
  set block(stroke: none, inset: 0pt, outset: 0pt, fill: none, radius: 0pt)

  // Non-outlined section divider & title bundled together so the rule never orphans across pages.
  v(1.2em, weak: true)
  block(breakable: false, sticky: true, width: 100%, above: 0pt, below: 0pt, {
    line(length: 100%, angle: 0deg, stroke: (paint: luma(180), thickness: 0.6pt, dash: "dotted"))
    v(0.5em)
    text(size: 1.25em, weight: "bold")[#dict.summary-title]
  })
  v(0.5em)

  // Count summary table (booktabs style, capped to available column width).
  layout(avail => align(center, block(
    width: calc.min((18em).to-absolute(), avail.width),
    above: 0pt,
    below: 0pt,
    breakable: ordered-kinds.len() > 12,
    table(
      columns: (1fr, auto),
      gutter: 0pt,
      fill: none,
      inset: (x: 10pt, y: 5.5pt),
      align: (start, end),
      stroke: (_, y) => (
        top: if y == 0 { 1pt + luma(40) } else if y == 1 or y == ordered-kinds.len() + 1 { 0.5pt + luma(120) } else { none },
        bottom: if y == ordered-kinds.len() + 1 { 1pt + luma(40) } else { none },
      ),
      table.header(
        [*#dict.col-type*],
        [*#dict.col-count*],
      ),
      ..for k in ordered-kinds {
        let meta = type-meta.at(k)
        (
          text(fill: meta.color)[#_render-sym-gap(meta.symbol, meta.color, 0.45em)#kind-label(k, dict)],
          [#type-counts.at(k)],
        )
      },
      [*#dict.total*],
      [*#entries.len()*],
    ),
  )))

  v(0.9em)
  block(breakable: false, sticky: true, above: 0pt, below: 0pt, text(size: 1.02em, weight: "bold")[#dict.list-title])
  v(0.4em)

  set text(size: 0.92em)

  // Suppress nested mark registration lexically across the detailed list.
  zebra-suppress({
    if eff-sort == "type" {
      for k in ordered-kinds {
        let group = entries.filter(e => e.val.kind == k)
        let meta = type-meta.at(k)
        block(
          breakable: false,
          sticky: true,
          width: 100%,
          above: 0.9em,
          below: 0.4em,
          inset: (bottom: 0.25em),
          stroke: (bottom: 0.4pt + luma(220)),
          text(size: 1.04em, fill: meta.color, weight: "bold")[
            #_render-sym-gap(meta.symbol, meta.color, 0.35em)#kind-label(k, dict) (#group.len())
          ],
        )
        for e in group {
          _render-entry(e, dict, cfg, rtl-mode)
        }
      }
    } else if eff-sort == "author" {
      let authors = ()
      let unassigned = ()
      for e in entries {
        if e.val.by.len() == 0 {
          unassigned.push(e)
        } else {
          for person in e.val.by {
            if person not in authors { authors.push(person) }
          }
        }
      }
      authors = authors.sorted()

      for person in authors {
        let group = entries.filter(e => person in e.val.by)
        block(
          breakable: false,
          sticky: true,
          width: 100%,
          above: 0.9em,
          below: 0.4em,
          inset: (bottom: 0.25em),
          stroke: (bottom: 0.4pt + luma(220)),
          text(size: 1.04em, weight: "bold")[
            #text(font: _mono-fonts, size: 0.9em)[\@#person] (#group.len())
          ],
        )
        for e in group {
          _render-entry(e, dict, cfg, rtl-mode)
        }
      }

      if unassigned.len() > 0 {
        block(
          breakable: false,
          sticky: true,
          width: 100%,
          above: 0.9em,
          below: 0.4em,
          inset: (bottom: 0.25em),
          stroke: (bottom: 0.4pt + luma(220)),
          text(size: 1.04em, weight: "bold", fill: luma(90))[#dict.unassigned (#unassigned.len())],
        )
        for e in unassigned {
          _render-entry(e, dict, cfg, rtl-mode)
        }
      }
    } else {
      for e in entries {
        _render-entry(e, dict, cfg, rtl-mode)
      }
    }
  })
}
