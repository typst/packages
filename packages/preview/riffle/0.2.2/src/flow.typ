// The public flow functions.

#import "content.typ": is-close-marker, is-open-marker, join-units, open-frames, split-units
#import "geometry.typ": (
  calc-content-dims,
  ends-block-before,
  get-padding,
  has-visible-content,
  page-block,
  page-split,
  starts-block,
  starts-block-at,
  static-horizontal-margin,
)
#import "footnotes.typ": fn-area, fn-rewrite-all, fn-scan

#let empty-spacer = pad(rest: 0pt, block(width: 0pt, height: 0pt, above: 0pt, below: 0pt, spacing: 0pt))

#let no-indent(cont) = {
  set par(first-line-indent: 0em)
  cont
}

// Join remaining units for native Typst pagination (`set-page-margin: true`),
// cancelling `first-line-indent` on ONLY the first continued paragraph when
// `cont` is true. Using a scoped `set par(first-line-indent: 0em)` avoids
// negative `h(-amt)` leaking into the left margin on single-paragraph columns.
#let join-left(units, cont) = {
  if not cont or units.len() == 0 {
    return join-units(units)
  }
  let start = 0
  while start < units.len() and is-open-marker(units.at(start)) {
    start += 1
  }
  let end = start
  while end < units.len() {
    let u = units.at(end)
    if is-open-marker(u) or is-close-marker(u) or starts-block(u) {
      break
    }
    end += 1
  }
  if end <= start {
    return join-units(units)
  }
  let first-para = no-indent(join-units(units.slice(start, end)))
  join-units(units.slice(0, start) + (first-para,) + units.slice(end))
}

#let rebuild-columns(fields, body) = {
  let count = if "count" in fields { fields.remove("count") } else { 2 }
  if count > 1 { columns(count, body, ..fields) } else {
    body
  }
}

#let validate-page() = {
  assert(type(page.height) == length and type(page.width) == length, message: "page dimension cannot be auto")
  if type(page.margin) == dictionary {
    if "inside" in page.margin {
      assert("outside" in page.margin, message: "page margin should have both inside & outside or none")
    } else if "left" in page.margin {
      assert("right" in page.margin, message: "page margin should have both left & right or none")
    }
  }
}

#let make-fn-entry(footnote-style) = {
  let fn-entry = (
    gap: footnote.entry.gap,
    indent: footnote.entry.indent,
    clearance: footnote.entry.clearance,
    separator: footnote.entry.separator,
  )
  if footnote-style == none {
    fn-entry + (style: (:))
  } else if type(footnote-style) == dictionary or type(footnote-style) == function {
    fn-entry + (style: footnote-style)
  } else {
    panic("footnote-style is of unexptected type")
  }
}

// Find the matching `"open"` anchor placed immediately before the current
// `margin-reflow` call, skipping any balanced nested `"open"`/`"close"` pairs.
#let find-open-anchor() = {
  let anchors = query(selector(<_riffle_anchor>).before(here()))
  let depth = 0
  let i = anchors.len() - 1
  while i >= 0 {
    let m = anchors.at(i)
    if m.value == "close" {
      depth += 1
    } else if m.value == "open" {
      if depth == 0 {
        return m.location()
      }
      depth -= 1
    }
    i -= 1
  }
  none
}

#let split-one-page(
  units-ori,
  avail-y,
  pn,
  fn-base,
  column-params,
  fn-entry,
  width,
  pad-required,
  allow-empty: false,
  cont: false,
) = {
  if allow-empty and avail-y <= 0pt {
    return (body: none, left: units-ori, included: 0, consumed: 0, cont: cont)
  }
  let fns = fn-scan(units-ori, fn-base)
  let units-rw = fn-rewrite-all(units-ori, fns)
  let reserve = 0pt
  let limit = none
  let included = 0
  let j = 0
  // Find suitable footnote(s) whose reference unit fits on this page.
  while j < fns.notes.len() {
    let gu = fns.unit-of-note.at(j)
    if gu >= units-ori.len() { break }
    let h = (
      measure(
        fn-area(fns.notes.slice(0, j + 1), entry: fn-entry),
        width: width,
      ).height
        + 0.5pt
    )
    let try = page-split(
      column-params,
      units-rw,
      width,
      avail-y - h,
      allow-empty: allow-empty,
      cont: cont,
    )
    if h < avail-y and try.consumed >= gu + 1 {
      reserve = h
      included = j + 1
      j += 1
    } else {
      limit = gu
      break
    }
  }
  // Split page and compose page body with footnote area.
  let r = page-split(
    column-params,
    units-rw,
    width,
    avail-y - reserve,
    max-units: limit,
    allow-empty: allow-empty,
    cont: cont,
  )
  let consumed = r.consumed
  // Keep footnote inclusion strictly inside `consumed` (orphan-heading
  // rollback under `max-units: limit` may have moved a footnote-bearing
  // heading to the next page).
  let shrunk = false
  while included > 0 and fns.unit-of-note.at(included - 1) >= consumed {
    included -= 1
    shrunk = true
  }
  let area = if included > 0 {
    fn-area(fns.notes.slice(0, included), entry: fn-entry)
  } else {
    none
  }
  if shrunk {
    reserve = if area != none {
      measure(area, width: width).height + 0.5pt
    } else {
      0pt
    }
  }
  let body = if consumed > 0 {
    get-padding(pad-required, pn)(page-block(
      column-params,
      r.chunks,
      width,
      avail-y,
      area: area,
      reserve: reserve,
    ))
  } else {
    none
  }
  // Build remaining units: reopen any frames split across the boundary and
  // track whether the next page resumes mid-paragraph.
  let (left-units, next-cont) = if consumed == 0 {
    (units-ori, cont)
  } else if consumed >= units-ori.len() {
    ((), false)
  } else {
    let tail = units-ori.slice(consumed)
    if not has-visible-content(tail) {
      ((), false)
    } else {
      let reopened = open-frames(units-ori.slice(0, consumed))
      let is-end = ends-block-before(units-ori, consumed)
      let next-block = starts-block-at(units-ori, consumed)
      (reopened + tail, not is-end and not next-block)
    }
  }
  (body: body, left: left-units, included: included, consumed: consumed, cont: next-cont)
}

/// Reflows `content` into (a)symmetric one- or two-column pages when it begins partway down an (a)symmetric page, without starting a new page.
///
/// The current page's margin are converted to the given margin for the reflowed region.
///
/// Footnotes are pulled out of the flow and laid out manually at the bottom of the output block, so their entries match the reflowed content instead of the page width; their numbering and `ref`s to them are preserved.
///
/// It is a `context` function, and it inspects the current page geometry and position itself.
///
/// The function cannot be nested, and `state` updates inside `content` are not supported: `content` is laid out repeatedly while the amount that fits is determined, so any state written inside it would be applied more than once. Counters that Typst resolves after layout (including manual `counter(...).update(...)` / `.step()`) are unaffected.
///
/// == Example
/// ```typ
/// #import "@preview/riffle:0.2.2": margin-reflow
///
/// #lorem(60) // occupies the top of the current asymmetric page
///
/// #margin-reflow(
///   columns: (count: 2, gutter: 14pt),
///   footnote-style: (size: 9pt),
/// )[
///   #lorem(20)#footnote[some footnote]
///
///   #lorem(40)
/// ],
/// ```
/// -> content
#let margin-reflow(
  /// The content to reflow. Paragraph breaks are honored.
  ///
  /// Example: a long sequence of paragraphs.
  /// -> content
  content,
  /// Named arguments forwarded to the column layout. Only `count` (int, default `2`) and `gutter` (length, default `4%`, relative to the reflow width) are meaningful.
  ///
  /// Example: `(count: 2, gutter: 14pt)`.
  /// -> dictionary
  columns: (count: 1, gutter: 4%),
  /// - The asymmetric (horizontal) margin to switch to, given as a page-margin dictionary such as `(inside: 1cm, outside: 3cm)` or `(left: 1cm, right: 3cm)`.
  /// - A plain length is also accepted and yields equal left/right margins. The top and bottom margins are always taken from the current page and thus ignored in this dictionary.
  /// - A string value of "symmetric" indicating symmetric margin with inside & outside set to the minimal of both.
  /// - You may also use `auto` (default value) to inherit the current margin.
  ///
  /// Example: `(inside: 2cm, outside: 4cm)`.
  /// -> auto | length | dictionary | "symmetric"
  margin: auto,
  /// Styling for the manually laid-out footnote entries.
  /// - `none` (default): use inherited defaults.
  /// - `dictionary`: used as `show footnote.entry: set text(...)` configuration (keys such as `size`, `fill`, `size`, `leading`, and of `text`'s arguments).
  /// - `function`: directly applied to the footnote body.
  ///
  /// Example: `(size: 9pt)`.
  /// -> none | dictionary | function
  footnote-style: none,
  /// Whether to set the page margin staring from the second page (or the first one if it is on the start of a page) or not.
  /// - `true` (default): use scpoced `set page(...)`, resulting in trailing pagebreak while simplifies the reflow by far.
  /// - `false`: use no `set page(...)` and reflow *every* page. May be slow in first compilation.
  ///
  /// Example: `false`.
  /// -> bool
  set-page-margin: true,
) = {
  // Check arguments statically before entering `context`.
  assert(type(columns) == dictionary, message: "columns should be a dictionary")
  let column-params = columns
  if "count" not in column-params { column-params.insert("count", 1) }
  assert(column-params.count == 1 or set-page-margin, message: "cannot use set-page-margin == false when # columns > 1")
  assert(
    footnote-style == none or type(footnote-style) == dictionary or type(footnote-style) == function,
    message: "footnote-style is of unexptected type",
  )

  let static-margin = if set-page-margin { static-horizontal-margin(margin) } else { none }

  // Fast static-margin path: keep `set page(margin: ...)` outside `context`
  // so repeated sequential calls across chapters do not introduce cross-pass
  // layout barriers that prevent Typst from converging within 5 attempts.
  if static-margin != none {
    [#metadata("open")<_riffle_anchor>]
    context {
      validate-page()
      let anchor-loc = find-open-anchor()
      if anchor-loc == none { return empty-spacer }
      let fn-entry = make-fn-entry(footnote-style)
      let dims = (width: page.width, height: page.height)
      let pos = anchor-loc.position()
      let (current-y, _, pad-required, width) = calc-content-dims(margin)
      let at-top = pos.y <= current-y.top + 1pt
      if at-top { return none }
      let ori-units = split-units(content)
      if ori-units.len() == 0 { return none }
      let page-avail = dims.height - current-y.bottom - pos.y
      let page-num = anchor-loc.page()
      let footnote-base = counter(footnote).at(anchor-loc).first()
      let res = split-one-page(
        ori-units,
        page-avail,
        page-num,
        footnote-base,
        column-params,
        fn-entry,
        width,
        pad-required,
        allow-empty: true,
      )
      if res.consumed > 0 { res.body } else { empty-spacer }
    }
    {
      set page(margin: static-margin)
      context {
        validate-page()
        let anchor-loc = find-open-anchor()
        if anchor-loc == none {
          return rebuild-columns(column-params, content)
        }
        let fn-entry = make-fn-entry(footnote-style)
        let dims = (width: page.width, height: page.height)
        let pos = anchor-loc.position()
        let (current-y, _, pad-required, width) = calc-content-dims(margin)
        let at-top = pos.y <= current-y.top + 1pt
        if at-top {
          return rebuild-columns(column-params, content)
        }
        let ori-units = split-units(content)
        if ori-units.len() == 0 { return none }
        let page-avail = dims.height - current-y.bottom - pos.y
        let page-num = anchor-loc.page()
        let footnote-base = counter(footnote).at(anchor-loc).first()
        let res = split-one-page(
          ori-units,
          page-avail,
          page-num,
          footnote-base,
          column-params,
          fn-entry,
          width,
          pad-required,
          allow-empty: true,
        )
        if res.left.len() > 0 {
          rebuild-columns(column-params, join-left(res.left, res.cont))
        }
      }
    }
    [#metadata("close")<_riffle_anchor>]
  } else {
    context {
      validate-page()
      let fn-entry = make-fn-entry(footnote-style)
      let dims = (width: page.width, height: page.height)
      let pos = here().position()
      let (current-y, target-margin, pad-required, width) = calc-content-dims(margin)
      let at-top = pos.y > 0pt and pos.y <= current-y.top + 1pt

      // Special case 1: at top & set page
      if at-top and set-page-margin {
        if margin == auto {
          return {
            rebuild-columns(column-params, content)
            pagebreak(weak: true)
          }
        }
        return {
          set page(margin: target-margin)
          rebuild-columns(column-params, content)
        }
      }

      // Start reflow for first page
      let ori-units = split-units(content)
      if ori-units.len() == 0 { return none }
      let page-avail = dims.height - current-y.bottom - pos.y
      let page-num = here().page()
      let footnote-base = counter(footnote).get().first()
      let res = split-one-page(
        ori-units,
        page-avail,
        page-num,
        footnote-base,
        column-params,
        fn-entry,
        width,
        pad-required,
        allow-empty: not at-top,
      )

      // Special case 2: set page
      if set-page-margin {
        return {
          if res.consumed > 0 { res.body } else { empty-spacer }
          if res.left.len() > 0 {
            if margin == auto {
              pagebreak(weak: true)
              rebuild-columns(column-params, join-left(res.left, res.cont))
              pagebreak(weak: true)
            } else {
              set page(margin: target-margin)
              rebuild-columns(column-params, join-left(res.left, res.cont))
            }
          }
        }
      }

      // Otherwise (`set-page-margin: false`), reflow middle pages until all
      // remaining units have been consumed.
      let get-page-parts(p) = if "children" in p.body.body.fields() and p.body.body.children.len() > 2 {
        (p.body.body.children.at(0), p.body.body.children.slice(2).join())
      } else {
        (p.body.body, [])
      }
      let page-body = res.body
      let left-units = res.left
      let footnote-included = res.included
      let consumed = res.consumed
      let next-cont = res.cont
      while left-units.len() > 0 {
        if consumed > 0 {
          page-body
        } else {
          pagebreak(weak: true)
        }
        page-num += 1
        footnote-base += footnote-included
        page-avail = dims.height - current-y.top - current-y.bottom
        let next = split-one-page(
          left-units,
          page-avail,
          page-num,
          footnote-base,
          column-params,
          fn-entry,
          width,
          pad-required,
          allow-empty: false,
          cont: next-cont,
        )
        page-body = next.body
        left-units = next.left
        footnote-included = next.included
        consumed = next.consumed
        next-cont = next.cont
        if consumed == 0 { break }
      }

      // Reflow last page
      if page-body == none { return none }
      let (last-main, last-footer) = get-page-parts(page-body)
      let last-page-setting = page-body.fields()
      let _ = last-page-setting.remove("body")
      pad(..last-page-setting, last-main)
      if last-footer != [] {
        figure(
          caption: none,
          gap: 0pt,
          kind: "footnote",
          numbering: none,
          placement: bottom,
          scope: "parent",
          supplement: none,
          outlined: false,
          pad(..last-page-setting, align(start, last-footer)),
        )
      }
    }
  }
}
