// Page geometry and the low-level page fitting algorithm.
//
// The flow functions measure the page, decide how much content fits into the
// available height and emit isolated boxes that match the measured height.
// These helpers are shared by all flow functions and are not part of the public
// API.

#import "content.typ": (
  is-block-close,
  is-block-open,
  is-close-marker,
  is-marker,
  is-open-marker,
  is-space-unit,
  is-styled-close,
  is-styled-open,
  is-styled-text,
  join-units,
  open-frames,
  transparent,
  wrap-frame,
)

// Resolve a relative length (ratio + length) against a base length.
#let resolve-rel(value, base) = {
  let value = 0% + 0pt + value
  value.ratio * base + value.length.to-absolute()
}

// Extract horizontal page margin dictionary when `margin` can be determined
// statically outside `context`, or `none` when it depends on ambient page
// settings (e.g. `"symmetric"`, `auto`, or an incomplete dictionary).
#let static-horizontal-margin(margin) = {
  if type(margin) in (length, ratio, relative) {
    return (left: margin, right: margin)
  }
  if type(margin) == dictionary {
    let horizontal = (:)
    for key in ("left", "right", "inside", "outside", "x") {
      if key in margin { horizontal.insert(key, margin.at(key)) }
    }
    if "x" in horizontal {
      let x = horizontal.remove("x")
      horizontal.insert("left", x)
      horizontal.insert("right", x)
    }
    if ("left" in horizontal and "right" in horizontal) or ("inside" in horizontal and "outside" in horizontal) {
      return horizontal
    }
    return none
  }
  none
}

#let get-padding(pad-required, pn) = {
  let (padl, padr) = if "inside" in pad-required {
    if calc.odd(pn) { (pad-required.inside, pad-required.outside) } else {
      (pad-required.outside, pad-required.inside)
    }
  } else {
    (0pt, 0pt)
  }
  pad.with(left: -padl - pad-required.left, right: -padr - pad-required.right, rest: 0pt)
}

#let calc-content-dims(margin) = {
  let page-margin = if type(page.margin) == dictionary { page.margin } else { (x: page.margin, y: page.margin) }
  let dims = (width: page.width, height: page.height)
  let auto-margin = (2.5 / 21) * calc.min(dims.width, dims.height)
  let resolve-dim(val, base) = if val == auto { auto-margin } else { resolve-rel(val, base) }

  let current-x = if "inside" in page-margin {
    (
      inside: resolve-dim(page-margin.inside, dims.width),
      outside: resolve-dim(page-margin.outside, dims.width),
    )
  } else if "left" in page-margin {
    (
      left: resolve-dim(page-margin.left, dims.width),
      right: resolve-dim(page-margin.right, dims.width),
    )
  } else {
    let x = resolve-dim(page-margin.at("x", default: auto), dims.width)
    (left: x, right: x)
  }
  let raw-top = if "top" in page-margin {
    page-margin.top
  } else if "y" in page-margin {
    page-margin.y
  } else {
    auto
  }
  let raw-bottom = if "bottom" in page-margin {
    page-margin.bottom
  } else if "y" in page-margin {
    page-margin.y
  } else {
    auto
  }
  let current-y = (
    top: resolve-dim(raw-top, dims.height),
    bottom: resolve-dim(raw-bottom, dims.height),
  )
  let target-margin = if type(margin) == dictionary {
    let horizontal = (:)
    for key in ("left", "right", "inside", "outside", "x") {
      if key in margin { horizontal.insert(key, margin.at(key)) }
    }
    (top: current-y.top, bottom: current-y.bottom) + horizontal
  } else if type(margin) in (length, ratio, relative) {
    (top: current-y.top, bottom: current-y.bottom) + (x: margin)
  } else if margin == "symmetric" {
    (top: current-y.top, bottom: current-y.bottom, x: calc.min(..current-x.values()))
  } else if margin == auto {
    (top: current-y.top, bottom: current-y.bottom) + current-x
  } else {
    panic("margin is of unexptected type")
  }
  if "x" in target-margin {
    target-margin = target-margin + (left: target-margin.x, right: target-margin.x)
    let _ = target-margin.remove("x")
  }
  assert("left" in target-margin or "inside" in target-margin)
  let (target-x, target-x-occupy) = if "left" in target-margin {
    let l = resolve-dim(target-margin.left, dims.width)
    let r = resolve-dim(target-margin.right, dims.width)
    ((left: l, right: r), l + r)
  } else {
    let i = resolve-dim(target-margin.inside, dims.width)
    let o = resolve-dim(target-margin.outside, dims.width)
    ((inside: i, outside: o), i + o)
  }
  let width = dims.width - target-x-occupy
  let pad-required = (inside: 0pt, outside: 0pt, left: 0pt, right: 0pt)
  pad-required = pad-required + current-x
  for (k, v) in pad-required {
    if k in target-x {
      let _ = pad-required.insert(k, v - target-x.at(k))
    }
  }
  return (current-y, target-margin, pad-required, width)
}

#let is-para-break(u) = type(u) == content and u.func() == parbreak

// Invisible/spacing units that carry no inline text of their own when scanning
// chunk boundaries.
#let is-ignorable-unit(u) = {
  if type(u) != content { return false }
  let f = u.func()
  let rf = repr(f)
  if f == parbreak or f == metadata or f == v or rf == "space" or rf == "counter-update" or rf == "state-update" {
    return true
  }
  if is-space-unit(u) { return true }
  if rf == "sequence" {
    return u.children.all(is-ignorable-unit)
  }
  false
}

// Whether a unit is (or ends with) a heading or sticky block that must not be
// orphaned at the bottom of a column or page.
#let is-sticky-unit(u) = {
  if type(u) != content { return false }
  let f = u.func()
  if f == heading { return true }
  if f == block {
    if u.at("sticky", default: false) { return true }
    if u.has("body") and u.at("body", default: none) != none {
      return is-sticky-unit(u.body)
    }
    return false
  }
  if is-styled-text(u) {
    return is-sticky-unit(u.child)
  }
  if (f in transparent or f in (pad, box)) and u.has("body") {
    return is-sticky-unit(u.body)
  }
  if repr(f) == "sequence" {
    let i = u.children.len() - 1
    while i >= 0 and is-ignorable-unit(u.children.at(i)) {
      i -= 1
    }
    if i >= 0 { return is-sticky-unit(u.children.at(i)) }
    return false
  }
  false
}

// Whether a unit ends a block, in which case the next chunk is a fresh
// paragraph rather than a continuation.
#let ends-block(u) = {
  if is-block-close(u) { return true }
  if type(u) != content { return false }
  let f = u.func()
  if repr(f) == "sequence" {
    let ch = u.children
    if ch.len() == 0 { return false }
    return ends-block(ch.last())
  }
  if f == parbreak { return true }
  if f in (figure, heading, block, list, enum, terms, table, quote, grid, stack, columns) {
    return true
  }
  if repr(f) == "equation" and u.at("block", default: false) { return true }
  false
}

// Whether a unit starts a new block/paragraph, so the preceding chunk does not
// continue into it.
#let starts-block(u) = {
  if is-block-open(u) { return true }
  if type(u) != content { return false }
  let f = u.func()
  if repr(f) == "sequence" {
    let ch = u.children
    if ch.len() == 0 { return false }
    return starts-block(ch.first())
  }
  if f == parbreak { return true }
  if f in (figure, heading, block, list, enum, terms, table, quote, grid, stack, columns) {
    return true
  }
  if repr(f) == "equation" and u.at("block", default: false) { return true }
  false
}

#let ends-block-before(units, idx) = {
  let i = idx - 1
  while i >= 0 {
    let u = units.at(i)
    if is-block-close(u) { return true }
    if is-styled-close(u) or is-open-marker(u) {
      i -= 1
      continue
    }
    if type(u) == content {
      let f = u.func()
      let rf = repr(f)
      if f == metadata or f == v or rf == "counter-update" or rf == "state-update" {
        i -= 1
        continue
      }
    }
    return ends-block(u)
  }
  true
}

#let starts-block-at(units, idx) = {
  let i = idx
  while i < units.len() {
    let u = units.at(i)
    if is-block-open(u) { return true }
    if is-styled-open(u) or is-close-marker(u) {
      i += 1
      continue
    }
    if type(u) == content {
      let f = u.func()
      let rf = repr(f)
      if f == metadata or f == v or rf == "counter-update" or rf == "state-update" {
        i += 1
        continue
      }
    }
    return starts-block(u)
  }
  true
}

// Whether `units` contains any real content beyond pure whitespace, parbreaks,
// and frame markers.
#let has-visible-content(units) = units.any(u => {
  if is-marker(u) { return false }
  if is-space-unit(u) or is-para-break(u) { return false }
  true
})

// Trim trailing sticky elements (headings, sticky blocks) and dangling
// open-frame markers from `units.slice(0, k)` when more content follows after
// index `k`.
#let trim-trailing-sticky(units, k) = {
  let cur = k
  while cur > 0 {
    // Drop any dangling open-frame markers at the end of the prefix so we
    // never emit an empty block/styled box at a split boundary.
    let i = cur - 1
    let last-open = none
    while i >= 0 {
      let u = units.at(i)
      if is-open-marker(u) {
        last-open = i
        i -= 1
      } else if is-ignorable-unit(u) {
        i -= 1
      } else {
        break
      }
    }
    if last-open != none {
      cur = last-open
      continue
    }

    // Scan backwards past ignorable units and close-frame markers to inspect
    // the last effective unit of the prefix.
    let j = cur - 1
    while j >= 0 {
      let u = units.at(j)
      if is-ignorable-unit(u) or is-close-marker(u) {
        j -= 1
      } else {
        break
      }
    }
    if j >= 0 and is-sticky-unit(units.at(j)) {
      cur = j
    } else {
      break
    }
  }
  cur
}

#let columns-width(fields, width) = {
  let count = fields.at("count", default: 2)
  let gutter = resolve-rel(fields.at("gutter", default: 4%), width)
  (width - (count - 1) * gutter) / count
}

#let get-fli() = {
  let fli = par.first-line-indent
  let amt = if type(fli) == dictionary { fli.amount } else { fli }
  let all = type(fli) == dictionary and fli.at("all", default: false)
  return (amt, all)
}

// Parse flat units containing frame markers into a nested tree of leaf units
// and block/styled container nodes.
#let parse-chunk-tree(units) = {
  let stack = ((children: ()),)
  for u in units {
    if is-open-marker(u) {
      stack.push((frame: u, children: ()))
    } else if is-close-marker(u) {
      if stack.len() > 1 {
        let top = stack.pop()
        stack.last().children.push(top)
      }
    } else {
      stack.last().children.push(u)
    }
  }
  while stack.len() > 1 {
    let top = stack.pop()
    stack.last().children.push(top)
  }
  stack.at(0).children
}

#let render-chunk-nodes(nodes, amt, all, cont, fill-last) = {
  let segs = ()
  let cur = ()
  let flush-cur(segs, cur) = {
    if cur.len() > 0 and not cur.all(is-space-unit) {
      segs.push(cur)
    }
    segs
  }
  for node in nodes {
    if type(node) == dictionary {
      segs = flush-cur(segs, cur)
      cur = ()
      segs.push(node)
    } else if is-para-break(node) {
      segs = flush-cur(segs, cur)
      cur = ()
    } else {
      cur.push(node)
    }
  }
  segs = flush-cur(segs, cur)

  let out = []
  for (j, seg) in segs.enumerate() {
    let is-first = j == 0
    let is-last = j == segs.len() - 1
    if j > 0 { out += parbreak() }
    if type(seg) == dictionary {
      let inner = render-chunk-nodes(
        seg.children,
        amt,
        all,
        if is-first { cont } else { false },
        if is-last { fill-last } else { false },
      )
      out += wrap-frame(seg.frame, inner)
    } else {
      let para = seg
      if is-last and fill-last {
        para.push(linebreak(justify: true))
      }
      let ind = if is-first {
        if cont { 0pt } else if all { amt } else { 0pt }
      } else {
        amt
      }
      if ind != 0pt { out += h(ind) }
      out += para.join()
    }
  }
  out
}

// Build the content of one column chunk. Because each chunk is placed in its
// own isolated box (a grid cell), paragraphs must get their first-line indent
// explicitly: `columns`/`block`/`grid` do not apply the ambient
// `first-line-indent` to the first paragraph of their content.
#let chunk-content(units, cont, fill-last: false) = {
  let (amt, all) = get-fli()
  let out = if units.any(is-marker) {
    render-chunk-nodes(parse-chunk-tree(units), amt, all, cont, fill-last)
  } else {
    let paras = ()
    let cur = ()
    for u in units {
      if is-para-break(u) {
        paras.push(cur)
        cur = ()
      } else {
        cur.push(u)
      }
    }
    paras.push(cur)
    while paras.len() > 0 and paras.at(0).len() == 0 { paras = paras.slice(1) }
    while paras.len() > 0 and paras.last().len() == 0 { paras = paras.slice(0, paras.len() - 1) }
    if fill-last and paras.len() > 0 {
      let last = paras.pop()
      last.push(linebreak(justify: true))
      paras.push(last)
    }
    let built = []
    for (j, para) in paras.enumerate() {
      if j > 0 { built += parbreak() }
      let ind = if j == 0 {
        if cont { 0pt } else if all { amt } else { 0pt }
      } else {
        amt
      }
      if ind != 0pt { built += h(ind) }
      built += join-units(para)
    }
    built
  }
  // Disable the ambient first-line indent so that the measured height matches
  // the rendered height: the indentation above is added explicitly as `h(ind)`,
  // and `page-block` also neutralises the ambient indent. Without this, the
  // ambient indent is counted twice during measurement, which overestimates the
  // height and leaves the last column short of the bottom.
  {
    set par(first-line-indent: 0em)
    out
  }
}

// Largest prefix of `units` whose rendered height does not exceed `avail`.
//
// The prefix height is monotonic in its length, so a binary search finds the
// answer. However, measuring the whole remaining content first (`h(n)`) lays
// out every following block just to discover that it does not fit on the
// current page. For content with expensive, context-dependent blocks (large
// figures, plots, ...) this costs a lot of time and memory. Grow the prefix
// exponentially until it overflows instead, then binary-search only inside
// that (one-page-sized) range.
#let cut-chunk(units, width, avail, cont) = {
  let n = units.len()
  if n == 0 { return 0 }
  let h(k) = measure(chunk-content(units.slice(0, k), cont), width: width).height

  let lo = 0
  let hi = 1
  let hi-height = h(hi)
  while hi < n and hi-height <= avail {
    lo = hi
    hi = calc.min(n, hi * 2)
    hi-height = h(hi)
  }
  if hi-height <= avail { return n }

  while lo + 1 < hi {
    let mid = calc.div-euclid(lo + hi, 2)
    if h(mid) <= avail { lo = mid } else { hi = mid }
  }
  lo
}

#let page-split(
  params,
  units,
  width,
  avail,
  max-units: none,
  allow-empty: false,
  cont: false,
) = {
  let full-units = units
  if max-units != none {
    units = units.slice(0, calc.min(units.len(), max-units))
  }
  let count = params.at("count", default: 2)
  let colw = columns-width(params, width)
  // Fit one column at a time. Each chunk is placed in its own isolated box, so
  // its measured height matches its rendered height; filling every box to the
  // available height keeps the columns flush at the bottom.
  let col-specs = ()
  let used = 0
  for i in range(count) {
    if used >= units.len() { break }
    let open = if used > 0 { open-frames(units.slice(0, used)) } else { () }
    let open-n = open.len()
    let col-cont = if i == 0 {
      cont
    } else if used == 0 {
      false
    } else {
      not ends-block-before(units, used) and not starts-block-at(units, used)
    }
    let col-units = open + units.slice(used)
    let raw-k = cut-chunk(col-units, colw, avail, col-cont)
    let k = raw-k
    let delta = calc.max(0, k - open-n)
    // Prevent orphan headings / sticky blocks and dangling open markers
    // whenever more content follows after this column.
    if delta > 0 and used + delta < full-units.len() {
      let trimmed = trim-trailing-sticky(col-units, k)
      delta = calc.max(0, trimmed - open-n)
      k = open-n + delta
    }
    if delta == 0 {
      if used == 0 and not allow-empty {
        // A full page must make forward progress: keep the raw fit if it
        // consumed real content, otherwise advance past leading open markers
        // and at least one real unit.
        let raw-delta = calc.max(0, raw-k - open-n)
        let has-real = raw-delta > 0 and units.slice(0, raw-delta).any(u => not is-marker(u))
        if has-real {
          delta = raw-delta
        } else {
          let min-d = 0
          while min-d < units.len() and (is-open-marker(units.at(min-d)) or is-ignorable-unit(units.at(min-d))) {
            min-d += 1
          }
          delta = calc.min(units.len(), min-d + 1)
        }
        k = open-n + delta
      } else {
        // Partial first page (`allow-empty: true`) or a later column after
        // earlier columns already consumed content: move the rest to the next
        // page rather than forcing an overflow or orphan heading.
        break
      }
    }
    col-specs.push((col-units: col-units.slice(0, k), cont: col-cont, end: used + delta))
    used += delta
  }
  let chunks = ()
  for spec in col-specs {
    let end = spec.end
    let fill = (
      end > 0
        and end < full-units.len()
        and not ends-block-before(full-units, end)
        and not starts-block-at(full-units, end)
    )
    chunks.push(chunk-content(spec.col-units, spec.cont, fill-last: fill))
  }
  (chunks: chunks, consumed: used)
}

// Emit the fitted chunks as a fixed-height `grid` block, optionally followed by
// a footnote area.
#let page-block(params, chunks, width, avail, area: none, reserve: 0pt) = {
  let count = params.at("count", default: 2)
  let colw = columns-width(params, width)
  let gutter = resolve-rel(params.at("gutter", default: 4%), width)
  let cells = ()
  for i in range(count) {
    let c = if i < chunks.len() { chunks.at(i) } else { [] }
    cells.push({
      // Disable the ambient first-line indent; `chunk-content` controls it explicitly per paragraph (otherwise paragraphs would be indented twice, and continuation paragraphs would be indented wrongly).
      set par(first-line-indent: 0em)
      c
    })
  }
  let cols = ()
  for i in range(count) { cols.push(colw) }
  let body = grid(columns: cols, column-gutter: gutter, row-gutter: 0pt, inset: 0pt, ..cells)
  block(
    width: width,
    breakable: true,
    height: avail,
    above: 0pt,
    below: 0pt,
    spacing: 0pt,
    inset: 0pt,
    outset: 0pt,
    if area == none or reserve <= 0pt { body } else {
      body
      v(1fr, weak: true)
      area
    },
  )
}
