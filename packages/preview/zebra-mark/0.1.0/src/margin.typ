// Page-foreground margin overlay with adaptive side routing, same-line clustering,
// narrow-margin fitting, and vertical collision avoidance.

#import "core.typ": (
  _lbl-item,
  is-empty,
  get-config,
  is-rtl-context,
  validate-margin,
  render-symbol,
  split-leading-space,
  is-block-leading,
)

#let _pill-size = 6.8pt
#let _pill-inset-x = 2.5pt
#let _pill-inset-y = 1pt
#let _pill-stroke = 0.45pt
#let _num-size = 7.8pt
#let _chip-part-gap = 1.8pt
#let _chip-stack-gap = 1.2pt
#let _min-tag-scale = 0.65

#let _to-length(val, total) = {
  if type(val) == length { val.to-absolute() }
  else if type(val) == ratio { total * val }
  else if type(val) == relative { val.length.to-absolute() + total * val.ratio }
  else { none }
}

#let _eff-binding(is-rtl) = {
  if page.binding == auto {
    if is-rtl { right } else { left }
  } else {
    page.binding
  }
}

#let _resolve-lr-margins(page-size, page-num, binding) = {
  let m = page.margin
  let auto-m = if page.width == auto or page.height == auto {
    2.5cm
  } else {
    (2.5 / 21) * calc.min(page-size.width, page-size.height)
  }

  if m == auto {
    return (left: auto-m, right: auto-m)
  }
  if type(m) != dictionary {
    let resolved = _to-length(m, page-size.width)
    let v = if resolved != none { resolved } else { auto-m }
    return (left: v, right: v)
  }

  let is-odd = calc.odd(page-num)
  let inside-is-left = if binding == right { not is-odd } else { is-odd }

  let raw-l = m.at("left", default: auto)
  if raw-l == auto {
    raw-l = if inside-is-left { m.at("inside", default: auto) } else { m.at("outside", default: auto) }
  }
  if raw-l == auto { raw-l = m.at("x", default: auto) }
  if raw-l == auto { raw-l = m.at("rest", default: auto) }

  let raw-r = m.at("right", default: auto)
  if raw-r == auto {
    raw-r = if inside-is-left { m.at("outside", default: auto) } else { m.at("inside", default: auto) }
  }
  if raw-r == auto { raw-r = m.at("x", default: auto) }
  if raw-r == auto { raw-r = m.at("rest", default: auto) }

  let left-len = if raw-l == auto { auto-m } else { _to-length(raw-l, page-size.width) }
  let right-len = if raw-r == auto { auto-m } else { _to-length(raw-r, page-size.width) }

  (
    left: if left-len != none { left-len } else { auto-m },
    right: if right-len != none { right-len } else { auto-m },
  )
}

#let _choose-side(margin-opt, pos, margins, page-size, page-num, binding) = {
  let mid-x = margins.left + (page-size.width - margins.left - margins.right) / 2
  if margin-opt == left or margin-opt == "left" { "left" }
  else if margin-opt == right or margin-opt == "right" { "right" }
  else if margin-opt == "outside" {
    let is-odd = calc.odd(page-num)
    let outside-is-right = if binding == right { not is-odd } else { is-odd }
    if outside-is-right { "right" } else { "left" }
  }
  else if margin-opt == "nearest" {
    if pos.x < mid-x { "left" } else { "right" }
  }
  else {
    // `auto`: nearest margin in multi-column page layouts, right margin otherwise.
    if page.columns > 1 {
      if pos.x < mid-x { "left" } else { "right" }
    } else {
      "right"
    }
  }
}

// Measure chip geometry via dedicated proxy spans that are never emitted into the document,
// avoiding Typst's introspector closest-match churn on multi-pass documents with `#outline()`.
#let _measure-sym(sym-spec, color) = {
  if sym-spec == none { (width: 0pt, height: 0pt) }
  else if sym-spec == auto { (width: (0.68em).to-absolute(), height: (0.86em).to-absolute()) }
  else if type(sym-spec) == function {
    let el = render-symbol(sym-spec, color)
    if el == none { (width: 0pt, height: 0pt) } else {
      let s = measure(el)
      (width: s.width, height: s.height)
    }
  } else {
    let s = measure(text(fill: color)[#sym-spec])
    (width: s.width, height: s.height)
  }
}

#let _measure-pill(tag-text) = {
  let s = measure(text(size: _pill-size, weight: "semibold")[#tag-text])
  (
    width: s.width + 2 * _pill-inset-x + 2 * _pill-stroke,
    height: s.height + 2 * _pill-inset-y + 2 * _pill-stroke,
  )
}

#let _measure-num(num) = {
  let s = measure(text(size: _num-size, weight: "bold")[#num])
  (width: s.width, height: s.height)
}

#let _render-tag-pill(tag-text, color) = {
  box(
    fill: color.lighten(90%),
    stroke: _pill-stroke + color.lighten(45%),
    inset: (x: _pill-inset-x, y: _pill-inset-y),
    radius: 1.5pt,
    text(size: _pill-size, weight: "semibold", fill: color.darken(15%))[#tag-text],
  )
}

#let _fit-dims(el, w, h, max-w) = {
  if w > max-w and w > 0pt {
    let factor = max-w / w
    (
      el: scale(x: factor * 100%, y: factor * 100%, reflow: true, el),
      width: max-w,
      height: h * factor,
    )
  } else {
    (el: el, width: w, height: h)
  }
}

// Fit a tag pill within `max-w`, truncating with "…" instead of shrinking below `_min-tag-scale`.
#let _fit-tag-pill(tag-text, color, max-w) = {
  let d = _measure-pill(tag-text)
  let unscaled-cap = max-w / _min-tag-scale
  let display = tag-text
  if d.width > unscaled-cap {
    let cs = tag-text.clusters()
    if cs.len() > 1 {
      display = "…"
      d = _measure-pill(display)
      let k = cs.len() - 1
      while k > 0 {
        let cand = cs.slice(0, k).join() + "…"
        let cd = _measure-pill(cand)
        if cd.width <= unscaled-cap {
          display = cand
          d = cd
          break
        }
        k -= 1
      }
    }
  }
  _fit-dims(_render-tag-pill(display, color), d.width, d.height, max-w)
}

#let _atomic-row(parts, spacing: _chip-part-gap) = {
  box(grid(
    columns: parts.len(),
    column-gutter: spacing,
    align: horizon,
    ..parts,
  ))
}

#let _build-chip(entry, side, cfg, max-w) = {
  let v = entry.val
  let color = v.color
  let align-dir = if side == "right" { left } else { right }
  let tags = v.at("tags", default: ())

  let sym-el = render-symbol(v.symbol, color)
  let sym-dim = _measure-sym(v.symbol, color)
  let num-el = if cfg.numbering {
    text(size: _num-size, weight: "bold", fill: color)[#entry.num]
  } else {
    none
  }
  let num-dim = if cfg.numbering { _measure-num(entry.num) } else { (width: 0pt, height: 0pt) }

  // Keep the symbol closest to the text column:
  // - Left margin:  [tags...] [num] [symbol]
  // - Right margin: [symbol] [num] [tags...]
  let head-parts = if side == "left" {
    (num-el, sym-el).filter(p => p != none)
  } else {
    (sym-el, num-el).filter(p => p != none)
  }
  let head-w = sym-dim.width + num-dim.width + (if head-parts.len() == 2 { _chip-part-gap } else { 0pt })
  let head-h = calc.max(sym-dim.height, num-dim.height)

  let tag-items = tags.map(t => {
    let d = _measure-pill(t)
    (el: _render-tag-pill(t, color), width: d.width, height: d.height)
  })
  let all-parts = if side == "left" {
    tag-items.map(t => t.el) + head-parts
  } else {
    head-parts + tag-items.map(t => t.el)
  }
  if all-parts.len() == 0 { return none }

  let total-w = (
    head-w
      + tag-items.fold(0pt, (acc, t) => acc + t.width)
      + _chip-part-gap * calc.max(0, all-parts.len() - 1)
  )
  let total-h = calc.max(head-h, tag-items.fold(0pt, (acc, t) => calc.max(acc, t.height)))

  if total-w <= max-w {
    return (el: _atomic-row(all-parts), width: total-w, height: total-h)
  }

  // Narrow-margin fallback: fit head and tag pills, then greedily pack rows within `max-w`.
  let rows = ()
  let cur-parts = ()
  let cur-w = 0pt
  let cur-h = 0pt
  let has-head-on-row0 = false

  if head-parts.len() > 0 {
    let h-item = _fit-dims(_atomic-row(head-parts), head-w, head-h, max-w)
    cur-parts.push(h-item.el)
    cur-w = h-item.width
    cur-h = h-item.height
    has-head-on-row0 = true
  }
  for t in tags {
    let p = _fit-tag-pill(t, color, max-w)
    let needed = if cur-parts.len() == 0 { p.width } else { cur-w + _chip-part-gap + p.width }
    if cur-parts.len() > 0 and needed > max-w {
      rows.push((parts: cur-parts, width: cur-w, height: cur-h))
      cur-parts = (p.el,)
      cur-w = p.width
      cur-h = p.height
    } else {
      cur-parts.push(p.el)
      cur-w = needed
      cur-h = calc.max(cur-h, p.height)
    }
  }
  if cur-parts.len() > 0 {
    rows.push((parts: cur-parts, width: cur-w, height: cur-h))
  }
  // On the left margin, keep `head` at the right end of row 0 so the icon stays closest to text.
  let rendered-rows = rows.enumerate().map(((idx, r)) => {
    let ordered = if side == "left" and idx == 0 and has-head-on-row0 and r.parts.len() > 1 {
      r.parts.slice(1) + (r.parts.at(0),)
    } else {
      r.parts
    }
    let row-el = if ordered.len() == 1 { ordered.first() } else { _atomic-row(ordered) }
    (el: row-el, width: r.width, height: r.height)
  })
  if rendered-rows.len() == 1 {
    return rendered-rows.first()
  }
  let stack-w = rendered-rows.fold(0pt, (acc, x) => calc.max(acc, x.width))
  let stack-h = (
    rendered-rows.fold(0pt, (acc, x) => acc + x.height)
      + _chip-stack-gap * (rendered-rows.len() - 1)
  )
  (
    el: box(stack(
      dir: ttb,
      spacing: _chip-stack-gap,
      ..rendered-rows.map(x => align(align-dir, x.el)),
    )),
    width: stack-w,
    height: stack-h,
  )
}

#let _is-pre-block-entry(v, mode) = {
  if v.at("is-block", default: false) { return false }
  let target = if v.category == "note" {
    v.at("anchor", default: none)
  } else if v.kind == "del" {
    v.at("old", default: none)
  } else if v.kind == "replace" {
    let old = v.at("old", default: none)
    if mode in ("draft", "diff") and not is-empty(old) and not is-empty(split-leading-space(old).at(1)) {
      old
    } else {
      v.at("body", default: none)
    }
  } else {
    v.at("body", default: none)
  }
  if is-empty(target) { return false }
  let (_, rest) = split-leading-space(target)
  not is-empty(rest) and is-block-leading(rest)
}

// Pack same-line atomic chips into rows within `box-w` and track exact vertical extent.
#let _pack-cluster(chips, box-w, align-dir) = {
  let h-gap = 3pt
  let v-gap = 2pt
  let rows = ()
  let cur-items = ()
  let cur-w = 0pt
  let cur-h = 0pt

  for chip in chips {
    let needed = if cur-items.len() == 0 { chip.width } else { cur-w + h-gap + chip.width }
    if cur-items.len() > 0 and needed > box-w {
      rows.push((items: cur-items, height: cur-h))
      cur-items = (chip.el,)
      cur-w = chip.width
      cur-h = chip.height
    } else {
      cur-items.push(chip.el)
      cur-w = needed
      cur-h = calc.max(cur-h, chip.height)
    }
  }
  if cur-items.len() > 0 {
    rows.push((items: cur-items, height: cur-h))
  }

  let total-h = rows.fold(0pt, (acc, r) => acc + r.height) + v-gap * calc.max(0, rows.len() - 1)
  let first-h = rows.first().height
  let rendered-rows = rows.map(r => align(align-dir, _atomic-row(r.items, spacing: h-gap)))
  (
    el: box(width: box-w, stack(dir: ttb, spacing: v-gap, ..rendered-rows)),
    height: calc.max(8.5pt, total-h),
    first-h: first-h,
  )
}

// Render all margin marks for one side of the current page with same-line clustering
// (within 4.5pt vertical delta) and top-coordinate vertical collision avoidance.
#let _render-side(entries, side, margins, page-size, cfg) = {
  if entries.len() == 0 { return none }

  let sorted = entries.sorted(key: e => e.y.pt())

  let clusters = ()
  for e in sorted {
    if clusters.len() > 0 and calc.abs(e.y - clusters.last().y) <= 4.5pt {
      let last = clusters.pop()
      last.items.push(e)
      clusters.push(last)
    } else {
      clusters.push((y: e.y, items: (e,)))
    }
  }

  let side-margin = if side == "right" { margins.right } else { margins.left }
  let edge-pad = if side-margin >= 2cm { 6pt } else if side-margin >= 1.6cm { 4pt } else { 2.5pt }
  let gap = if side-margin < 1.6cm {
    calc.min(5.5pt, calc.max(3pt, side-margin * 0.14))
  } else {
    5.5pt
  }
  let box-w = calc.max(0pt, side-margin - gap - edge-pad)
  if box-w < 6pt { return none }
  let dx = if side == "right" {
    page-size.width - margins.right + gap
  } else {
    edge-pad
  }
  let align-dir = if side == "right" { left } else { right }

  let min-gap = 1.8pt
  let last-bottom = -100pt
  let placed = ()

  for cluster in clusters {
    let chips = if cfg.mode == "revised" {
      // Revised mode shows only deduplicated [tag] pills per line.
      let seen-tags = ()
      let pills = ()
      for e in cluster.items {
        for t in e.val.at("tags", default: ()) {
          if t not in seen-tags {
            seen-tags.push(t)
            pills.push(_fit-tag-pill(t, e.val.color, box-w))
          }
        }
      }
      pills
    } else {
      cluster.items.map(e => _build-chip(e, side, cfg, box-w)).filter(c => c != none)
    }

    if chips.len() == 0 { continue }

    let packed = _pack-cluster(chips, box-w, align-dir)
    let pre-block = cluster.items.all(e => _is-pre-block-entry(e.val, cfg.mode))
    let y-offset = if pre-block { 0pt } else { calc.min(10pt, packed.first-h * 0.72) }
    let top-y = calc.max(cluster.y - y-offset, last-bottom + min-gap)
    last-bottom = top-y + packed.height
    placed.push((top: top-y, height: packed.height, el: packed.el))
  }

  // Clamp overflowing bottom clusters upward so dense lines near page end stay on-page.
  let max-bottom = page-size.height - 6pt
  if placed.len() > 0 and placed.last().top + placed.last().height > max-bottom {
    let limit = max-bottom
    let i = placed.len() - 1
    while i >= 0 {
      let p = placed.at(i)
      let clamped-top = calc.min(p.top, limit - p.height)
      placed.at(i).top = calc.max(6pt, clamped-top)
      limit = placed.at(i).top - min-gap
      i -= 1
    }
  }

  for p in placed {
    place(
      top + left,
      dx: dx,
      dy: p.top,
      p.el,
    )
  }
}

#let _zebra-margin-layer(margin: auto, from-init: false) = {
  set block(stroke: none, inset: 0pt, outset: 0pt, fill: none, above: 0pt, below: 0pt, radius: 0pt)
  place(top + left, context {
    validate-margin(margin)
    let cfg = get-config()
    if from-init and cfg.margin == none { return none }
    let eff-margin = if margin != auto {
      margin
    } else if cfg.margin != none {
      cfg.margin
    } else {
      auto
    }
    if cfg.mode == "final" or eff-margin == none { return none }

    let cur-page = here().page()
    let all = query(selector(_lbl-item))
    if not all.any(item => item.location().page() == cur-page and item.value.at("margin-visible", default: false)) {
      return none
    }

    let is-rtl = is-rtl-context()
    let binding = _eff-binding(is-rtl)

    let counts = (:)
    let page-entries = ()
    for item in all {
      let v = item.value
      if not v.at("visible", default: false) { continue }
      let k = v.kind
      let next-n = counts.at(k, default: 0) + 1
      counts.insert(k, next-n)

      if v.at("margin-visible", default: false) and item.location().page() == cur-page {
        let pos = item.location().position()
        page-entries.push((
          loc: item.location(),
          y: pos.y,
          pos: pos,
          num: next-n,
          val: v,
        ))
      }
    }

    if page-entries.len() == 0 { return none }

    // Full-page block inside `place(top + left, ...)` pins `(0, 0)` to the top-left page
    // corner and never displaces sibling foreground content (such as centered watermarks).
    layout(page-size => {
      // Resolve margins under the host text scale and direction before normalizing chip typography.
      let margins = _resolve-lr-margins(page-size, cur-page, binding)
      let left-entries = ()
      let right-entries = ()

      for entry in page-entries {
        let side = _choose-side(eff-margin, entry.pos, margins, page-size, cur-page, binding)
        if side == "left" {
          left-entries.push(entry)
        } else {
          right-entries.push(entry)
        }
      }

      block(
        width: page-size.width,
        height: page-size.height,
        inset: 0pt,
        outset: 0pt,
        above: 0pt,
        below: 0pt,
        radius: 0pt,
        stroke: none,
        fill: none,
        {
          set par(first-line-indent: 0pt, justify: false, leading: 0.25em)
          set text(size: 9pt, weight: "regular", style: "normal", tracking: 0pt, dir: ltr)
          set grid(stroke: none, inset: 0pt, fill: none)
          set box(stroke: none, inset: 0pt, outset: 0pt, fill: none, baseline: 0pt)
          set block(stroke: none, inset: 0pt, outset: 0pt, fill: none, above: 0pt, below: 0pt, radius: 0pt)

          _render-side(left-entries, "left", margins, page-size, cfg)
          _render-side(right-entries, "right", margins, page-size, cfg)
        },
      )
    })
  })
}

/// Page-foreground margin overlay. Installed automatically by `zebra-init`
/// when `margin != none` and `mode != "final"`. Exported for templates that
/// compose a custom `page.foreground` (pass `margin: none` to `zebra-init` and
/// optionally override placement via `#zebra-margin-layer(margin: "outside")`).
#let zebra-margin-layer(margin: auto) = _zebra-margin-layer(margin: margin, from-init: false)
