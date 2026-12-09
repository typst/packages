// Table of contents and lists of figures and tables (`report.cls`
// `\l@chapter` and `\@dottedtocline`, with hyperref link colors).
//
// The entries are laid out here rather than by Typst's outline element: TeX
// shrinks the glue between entries to fit more of them on a page, and its
// penalties keep a chapter entry with the entry after it. Every entry is a
// line or two of known height, so the pages are filled here as TeX fills
// them, and each page's shrink ratio is applied to its gaps. The entries are
// then set with explicit page breaks, which needs no extra layout pass.

#import "metrics.typ": *
#import "state.typ": chapter-number-at
#import "headings.typ": starred-chapter, starred-chapter-baseline, starred-chapter-below, starred-chapter-shrink

/// `\@pnumwidth`: box for the page number.

/// The page number of a location as printed there.
#let page-label(location) = numbering(location.page-numbering(), ..counter(page).at(location))

#let page-number-width = 1.55 * 12 * tpt
/// `\@tocrmarg`: right margin for entry text that is not a page number.
#let toc-right-margin = 2.55 * 12 * tpt
/// Width of one leader cell: a period between two 4.5mu kerns.
#let leader-cell = 9 * tpt
/// `\vskip 1.0em` before a chapter entry.
#let chapter-entry-skip = 12 * tpt
/// `\addvspace{10pt}` that each chapter writes to the lists of figures and tables.
#let list-chapter-skip = 10 * tpt
/// Shrinkability of the `\parskip` above each entry.
#let entry-shrink = 1.5 * tpt
/// Room left below a page's last entry, so rounding never pushes it over.
#let fit-margin = 0.2pt

/// Dot leaders that fill the rest of the line and run `overhang` further.
/// Like TeX's `\leaders`, the dots sit on a grid that starts at the left edge
/// of the text, so dots line up from one entry to the next.
#let leaders(overhang) = box(width: 1fr, context layout(size => {
  let start = here().position().x - margin-left
  let offset = calc.ceil(start / leader-cell) * leader-cell - start
  let count = calc.max(calc.floor((size.width + overhang - offset) / leader-cell), 0)
  // Placed dots may run past the leaders' own box without wrapping; line
  // boxes end at the baseline, so the bottom of this box is the baseline.
  place(bottom + left, dx: offset, box(width: count * leader-cell, for _ in range(count) {
    box(width: leader-cell, align(center, "."))
  }))
}))

/// One entry, built like `\l@chapter` or `\@dottedtocline`: the text stays
/// `right-margin` clear of the right edge, while the leaders and the page
/// number on the last line reach into that margin.
///
/// - entry (dictionary): `indent`, `number-width`, `number` (or none),
///   `title`, `bold`, `dotted`, `right-margin`, `location`, `page`.
/// - link-color (color): color of the linked text.
#let entry-line(entry, link-color) = {
  let overhang = entry.right-margin - page-number-width
  let page-number = box(width: page-number-width, align(right, entry.page))
  set text(weight: if entry.bold { "bold" } else { "regular" })
  // An explicit paragraph, since a block of inline content forms none.
  block(width: 100%, inset: (right: entry.right-margin), par(
    first-line-indent: 0pt,
    hanging-indent: entry.indent + entry.number-width,
    justify: false,
  )[
    #h(entry.indent)
    #link(entry.location, text(fill: link-color, {
      if entry.number != none { box(width: entry.number-width, entry.number) }
      entry.title
    }))#if entry.dotted { leaders(overhang) } else { h(1fr) }#box(
      width: 0pt,
      // Line boxes end at the baseline, so a box placed at the bottom of this
      // empty box sits on the line's baseline.
      place(bottom + left, dx: overhang, page-number),
    )
  ])
}

/// Entries of the table of contents: chapters (bold, `\vskip 1em` above,
/// kept with the next entry) and sections (dotted).
#let toc-entries() = {
  query(heading.where(outlined: true))
    .filter(h => h.level <= 2)
    .map(h => {
      let location = h.location()
      let chapter = h.level == 1
      (
        indent: if chapter { 0pt } else { 1.5 * 12 * tpt },
        number-width: if chapter { 1.5 * 12 * tpt } else { 2.3 * 12 * tpt },
        number: if h.numbering != none { numbering(h.numbering, ..counter(heading).at(location)) },
        title: h.body,
        bold: chapter,
        dotted: not chapter,
        right-margin: if chapter { page-number-width } else { toc-right-margin },
        skip: if chapter { chapter-entry-skip } else { 0pt },
        sticky: chapter,
        location: location,
        page: page-label(location),
      )
    })
}

/// Entries of a list of figures or tables, with `\addvspace{10pt}` before
/// the first entry of each chapter.
#let list-entries(kind) = {
  let figures = query(figure.where(kind: kind)).filter(f => f.outlined and f.numbering != none)
  let chapters = figures.map(f => counter(heading).at(f.location()).first())
  figures
    .enumerate()
    .map(((index, f)) => {
      let location = f.location()
      let new-chapter = index == 0 or chapters.at(index - 1) != chapters.at(index)
      (
        indent: 1.5 * 12 * tpt,
        number-width: 2.3 * 12 * tpt,
        number: chapter-number-at(location) + "." + str(f.counter.at(location).first()),
        title: if f.caption == none { [] } else { f.caption.body },
        bold: false,
        dotted: true,
        right-margin: toc-right-margin,
        skip: if new-chapter { list-chapter-skip } else { 0pt },
        sticky: false,
        location: location,
        page: page-label(location),
      )
    })
}

/// TeX's badness of a page whose natural height misses the goal by `excess`
/// (negative: underfull), given its stretch and shrink: 100 r³ for the
/// stretch or shrink ratio r, at most 10000; none if it does not fit.
#let badness(excess, stretch, shrink) = {
  if excess > 0pt {
    if excess > shrink { return none }
    return 100 * calc.pow(excess / shrink, 3)
  }
  if excess == 0pt { return 0 }
  if stretch == 0pt { return 10000 }
  calc.min(100 * calc.pow(-excess / stretch, 3), 10000)
}

/// Cost TeX assigns to breaking a page with badness `b` at a breakpoint with
/// penalty `p` (`\insertpenalties` are zero here).
#let break-cost(b, p) = if b < 10000 { b + p } else { 100000 }

/// Fill pages with `entries` as TeX's page builder does (call in context).
/// A page may break before any entry; breaking before a chapter entry costs
/// −301 (`\addpenalty{-\@highpenalty}`), right after one +301. Material is
/// added until it overflows even fully shrunk; the page then ends at the
/// cheapest breakpoint so far (the later one on ties). Each page gets the
/// shrink ratio that just fits its entries (stretch is not used: the pages
/// are ragged-bottom). Baselines are measured from the top of LaTeX's text
/// area; the first page starts below the list's heading.
///
/// Returns one `(entries: indices, ratio: float)` per page.
#let paginate(entries, link-color) = {
  let lines = entries.map(e => calc.max(1, calc.round(measure(entry-line(e, link-color), width: text-width).height / line-top)))
  // Glue of an entry: `\vskip` (chapters: 1em plus 1pt; others: plus .2pt)
  // and `\parskip` (4pt plus 1.5pt minus 1.5pt).
  let entry-stretch(entry) = (if entry.sticky { 1 } else { 0.2 }) * tpt + 1.5 * tpt
  let pages = ()
  let start = 0
  while start < entries.len() {
    let first-page = pages.len() == 0
    // Baseline, stretch and shrink before the page's first entry.
    let (y, stretch, shrink) = if first-page {
      (starred-chapter-baseline, 6 * tpt + 1.5 * tpt, starred-chapter-shrink.above)
    } else { (top-skip - line-top, 0pt, 0pt) }
    let best = none
    let index = start
    while index < entries.len() {
      let entry = entries.at(index)
      if index == start and first-page {
        y += starred-chapter-below + entry.skip + line-top
        stretch += 6 * tpt + entry-stretch(entry)
        shrink += starred-chapter-shrink.below
      } else if index == start {
        y += line-top
      } else {
        y += entry.skip + par-skip + line-top
        stretch += entry-stretch(entry)
        shrink += entry-shrink
      }
      y += (lines.at(index) - 1) * line-top
      let b = badness(y - text-height + fit-margin, stretch, shrink)
      if b == none and index > start { break }
      // Breakpoint after this entry.
      let next = entries.at(index + 1, default: none)
      let penalty = if next == none { -10000 } else if next.sticky { -301 } else if entry.sticky { 301 } else { 0 }
      let cost = if b == none { 100000 } else { break-cost(b, penalty) }
      if best == none or cost <= best.cost {
        best = (cost: cost, end: index, natural: y, shrink: shrink)
      }
      if next == none { break }
      index += 1
    }
    let over = best.natural - text-height + fit-margin
    let ratio = if best.shrink == 0pt or over <= 0pt { 0.0 } else { calc.min(over / best.shrink, 1.0) }
    pages.push((entries: range(start, best.end + 1), ratio: ratio))
    start = best.end + 1
  }
  pages
}

/// A list of entries under a `\chapter*`-style heading, paginated as TeX does
/// when `tex-pages` is on (otherwise every gap keeps its natural size and
/// Typst breaks pages).
#let entry-list(title, outlined, entries, link-color, tex-pages) = context {
  let entries = entries()
  let pages = if tex-pages and entries.len() > 0 { paginate(entries, link-color) } else {
    ((entries: range(entries.len()), ratio: 0.0),)
  }
  {
    show heading: it => {
      pagebreak(weak: true)
      starred-chapter(it, shrink: pages.first().ratio)
    }
    heading(level: 1, numbering: none, outlined: outlined, title)
  }
  // A footnote in a heading belongs to the heading, not its entry.
  show footnote: none
  for (page-index, page) in pages.enumerate() {
    if page-index > 0 { pagebreak() }
    for (position, index) in page.entries.enumerate() {
      let entry = entries.at(index)
      // Gaps at the top of a page are discarded.
      if position > 0 or page-index == 0 { v(entry.skip) }
      block(above: par-skip - entry-shrink * page.ratio, below: 0pt, sticky: entry.sticky, {
        entry-line(entry, link-color)
      })
    }
  }
}

/// The table of contents. Only chapters and sections are listed
/// (`tocdepth` 1).
///
/// - tex-pages (bool): fill pages and shrink gaps as TeX does.
/// -> content
#let table-of-contents(link-color, tex-pages) = {
  entry-list([Table of Contents], false, toc-entries, link-color, tex-pages)
}

/// A list of figures or tables, itself listed in the table of contents.
///
/// - title (content): heading of the list.
/// - kind (function): `image` or `table`.
/// - tex-pages (bool): fill pages and shrink gaps as TeX does.
/// -> content
#let list-of(title, kind, link-color, tex-pages) = {
  entry-list(title, true, () => list-entries(kind), link-color, tex-pages)
}
