// Vertical glue shrinking, as TeX's page builder does it.
//
// TeX fills a page with as much material as fits when every shrinkable gap
// (such as `\parskip`, 4pt minus 1.5pt) is shrunk to its limit, then sets all
// gaps on the page with one common shrink ratio: just enough to fit, and none
// when the material fits naturally. Typst never shrinks spacing, so its pages
// often end one line earlier.
//
// Emulation, in two steps that do not feed back into each other:
// 1. Every shrinkable gap is laid out at its fully shrunk size, so Typst's own
//    page breaker fits exactly the material TeX fits.
// 2. Markers record each page's gaps and lines. From them, the TeX shrink
//    ratio of each page is computed once, and in later passes the gaps on
//    that page are set to natural size minus shrinkability times the ratio.
//    This only uses the page's own free space, so it never changes what is on
//    a page, and the layout settles in four passes (Typst allows five).
//
// Modelled: paragraph gaps, section headings and display equations in the
// main text (the table of contents and lists are paginated in
// `outlines.typ`). Paragraphs nested in lists, quotes, figures, footnotes or the
// bibliography keep their spacing; they are told apart by their paragraph
// settings (LaTeX separates them by `\parsep` or sets them more tightly),
// which needs no extra layout pass.

#import "metrics.typ": *

/// A stream of markers with its own ratios: `label` marks a shrinkable gap,
/// a paragraph or the end of a block; `ratios` holds the shrink ratio of
/// each marker, in document order (the ratio of the page the marker was on),
/// computed once from a pass laid out at full shrink, with the `signature`
/// of the material it was computed for. Indexing by marker keeps each ratio
/// with its gap even while pages are still moving between passes. Markers
/// without an entry take the full shrink.
///
/// Streams keep separate sets of ratios; the template uses one, for the main
/// text (the table of contents and lists are paginated in `outlines.typ`).
///
/// Markers do not carry ratios themselves: a marker whose value changes from
/// pass to pass counts as a new element, and the layout would never settle.
#let new-stream(name) = (
  label: label("meliora-rochester-" + name),
  ratios: state("meliora-rochester-shrink-" + name, (current: (), prior: (), signature: none)),
)
#let body-stream = new-stream("body")

/// Index of the stream's next marker after the current location (call in
/// context).
#let next-marker-index(stream) = query(selector(stream.label).before(here(), inclusive: false)).len()

/// `\parskip` shrinkability.
#let par-skip-shrink = 1.5 * tpt

/// Top of the content area and the lowest allowed baseline.
#let content-top = text-top - top-overhang
#let content-bottom = text-top + text-height

/// Paragraph spacing inside containers (lists, quotes, figures, the
/// bibliography): LaTeX's `\parsep`.
#let nested-par-skip = 5 * tpt

/// Mark content whose paragraphs keep their spacing.
#let nested(body) = {
  set par(spacing: nested-par-skip)
  body
}

/// The ratio the gap of the stream's next marker is laid out with (call in
/// context, before placing that marker): full shrink until it is known.
#let effective-ratio(stream) = stream.ratios.final().current.at(next-marker-index(stream), default: 1.0)

/// Where a marker's content really starts: `(page, y, top)`, with `top`
/// true at the top of the content area, where gaps are discarded as at the
/// top of a TeX page. Content pushed to the next page can leave its marker at
/// the bottom of the previous one; a marker with no room below it for a line
/// belongs to the top of the next page.
#let placement(location) = {
  let (page, y) = (location.page(), location.position().y)
  if y + line-top > content-bottom + 0.01pt { return (page: page + 1, y: content-top, top: true) }
  (page: page, y: y, top: calc.abs((y - content-top) / 1pt) < 0.01)
}

/// Block spacing of `natural` length that TeX may shrink by `shrink`, set
/// with its page's ratio in `stream` (none: no shrinking; call in context).
#let shrunk(natural, shrink, stream) = if stream == none { natural } else {
  natural - shrink * effective-ratio(stream)
}

/// Record a block gap with `shrink` shrinkability in `stream` (none: no
/// marker); place at the block's top, after the gap.
#let gap-marker(shrink, stream) = if stream != none {
  [#metadata((kind: "gap", shrink: shrink))#stream.label]
}

/// Whether the current location is in the main text flow (call in context):
/// main-text paragraphs alone have `\parskip` spacing and no leading.
#let in-main-flow() = par.spacing == par-skip and par.leading == 0pt

/// Record the bottom of a block in `stream` (its last baseline); place at its
/// end. Nested blocks need no marker: their container has one.
#let end-marker(stream) = if stream != none {
  context if in-main-flow() { [#metadata((kind: "end"))#stream.label] }
}

/// Number of lines of a main-text paragraph. Measured on its own, a
/// paragraph loses the first-line indent it may get in the text, so the
/// larger count with and without indent is taken: counting a line too many
/// only shrinks a page a little more than TeX would, counting one too few
/// makes the layout passes disagree.
#let line-count(it) = {
  let count(body) = calc.ceil(measure(block(width: text-width, body)).height / line-top - 0.01)
  // Inline content, not a paragraph, so this rule does not apply again.
  calc.max(count(it), count(h(par-indent) + it.body))
}

/// Show rule for paragraphs: in the main text, record the paragraph's lines
/// and shrink the gap below it by the page's ratio.
///
/// The shrink goes after the paragraph, into the gap to whatever follows, so
/// it never lands at the top of a page, where TeX discards gaps; a gap at the
/// bottom of a page does nothing.
#let show-par(it) = context {
  if not in-main-flow() { return it }
  [#metadata((kind: "par", lines: line-count(it)))#body-stream.label]
  it
  context {
    let ratio = effective-ratio(body-stream)
    [#metadata((kind: "gap", shrink: par-skip-shrink))#body-stream.label]
    v(-par-skip-shrink * ratio)
  }
}

/// Lowest baseline the main text may reach on each page: above the footnotes
/// where there are any.
#let page-bottoms(clearance) = {
  let bottoms = (:)
  for entry in query(footnote.entry) {
    let location = entry.location()
    let limit = location.position().y - 3 * tpt - clearance
    let key = str(location.page())
    bottoms.insert(key, calc.min(bottoms.at(key, default: content-bottom), limit))
  }
  bottoms
}

/// Room left below the last line when gaps are set, so rounding never pushes
/// that line onto the next page.
#let fit-margin = 0.2pt

/// Number of lines that fit on a page when the first baseline is at `first`.
#let lines-fitting(first, bottom) = calc.floor((bottom - first) / line-top + 0.001) + 1

/// Compute the shrink ratio of every marker from positions laid out at full
/// shrink. With every gap at full shrink, a page's material ends at its last
/// baseline L; with natural gaps it would end at L + S, where S is the total
/// shrinkability on the page. TeX's ratio is the part of S that must be taken
/// back for the material to fit.
#let compute-ratios(markers, clearance) = {
  let bottoms = page-bottoms(clearance)
  let empty = (shrink: 0pt, last: content-top, orphan: false)
  let pages = (:)
  let marker-pages = ()
  for marker in markers {
    let (page, y, top) = placement(marker.location())
    let key = str(page)
    marker-pages.push(key)
    let info = pages.at(key, default: empty)
    let value = marker.value
    // A gap at the top of a page (pushed there by a page break) has no
    // effect.
    if value.kind == "gap" and not top {
      info.shrink += value.shrink
    }
    if value.kind == "end" { info.last = calc.max(info.last, y) }
    pages.insert(key, info)
    if value.kind != "par" { continue }
    // Lay the paragraph's lines down this page and the following ones.
    let (first, remaining, at) = (y + line-top, value.lines, page)
    while remaining > 0 {
      let at-key = str(at)
      let bottom = bottoms.at(at-key, default: content-bottom)
      let count = calc.max(calc.min(remaining, lines-fitting(first, bottom)), 1)
      let at-info = pages.at(at-key, default: empty)
      at-info.last = calc.max(at-info.last, first + line-top * (count - 1))
      // A paragraph's first line alone at the bottom of a page: relaxing the
      // gaps on such a page could push that line over, so the page stays
      // fully shrunk.
      if at == page and count == 1 and remaining > 1 { at-info.orphan = true }
      pages.insert(at-key, at-info)
      remaining -= count
      at += 1
      first = content-top + line-top
    }
  }
  let page-ratios = pages
    .pairs()
    .map(((key, info)) => {
      if info.shrink == 0pt { return (key, 0.0) }
      if info.orphan { return (key, 1.0) }
      let bottom = bottoms.at(key, default: content-bottom)
      let natural-end = info.last + info.shrink
      (key, calc.clamp((natural-end - bottom + fit-margin) / info.shrink, 0.0, 1.0))
    })
    .to-dict()
  marker-pages.map(key => page-ratios.at(key))
}

/// The material's structure: ratios computed for one structure do not apply
/// to another. Line counts are left out: they can still change in a late
/// pass (citations resolve then), and recomputing would take two more passes
/// than Typst allows.
#let signature(markers) = markers.map(m => m.value.kind)

/// The ratios for the next pass, with `prior`, the ratios this pass is laid
/// out with (the positions read in the next pass come from this layout).
/// Ratios are computed from positions of a layout at full shrink and kept
/// while the material's structure stays the same; if it changes, they are
/// computed afresh from the next layout at full shrink.
#let next-ratios(stream, clearance) = {
  let markers = query(stream.label)
  // `known` came from the previous pass; the positions read here come from
  // the previous layout, laid out with `known.prior`.
  let known = stream.ratios.final()
  let carry(current, signature) = (current: current, prior: known.current, signature: signature)
  // In the first pass nothing has a position yet.
  if markers.all(m => m.location().position().y == 0pt) { return carry((), none) }
  let structure = signature(markers)
  if known.signature == structure and known.current != () { return carry(known.current, structure) }
  if known.prior != () { return carry((), none) }
  carry(compute-ratios(markers, clearance), structure)
}

/// Compute the ratios of `stream` for the next pass; place after the
/// stream's last marker.
///
/// - clearance (length): footnote clearance, to find the text's lowest
///   baseline on pages with footnotes.
/// -> content
#let update-ratios(stream, clearance) = context stream.ratios.update(next-ratios(stream, clearance))

/// Enable the emulation for `body` (the main matter).
/// -> content
#let page-shrink(clearance, body) = {
  show par: show-par
  body
  update-ratios(body-stream, clearance)
}
