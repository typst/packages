// =============================================================================
// extarticle.typ — Clean, compact Typst port of LaTeX `extarticle.cls`
// =============================================================================

#let extarticle-known-papers = (
  "a4", "a5", "b5", "us-letter", "us-legal", "executive",
)

#let extarticle-page-dims = (
  "a4":        (width: 210mm,  height: 297mm),
  "a5":        (width: 148mm,  height: 210mm),
  "b5":        (width: 176mm,  height: 250mm),
  "us-letter": (width: 8.5in,  height: 11in),
  "us-legal":  (width: 8.5in,  height: 14in),
  "executive": (width: 7.25in, height: 10.5in),
)

// Physical TeX point. Rows follow the eight size options of extsizes.
#let tex-pt = 1in / 72.27
// tiny through Huge, baseline, single-column width limit, top skip, indent
#let metrics = (
  (5,5,6,7,8,10,10.95,12,14.4,17.28, 9.5,330,9,12),
  (5,6,7,8,9,10,10.95,12,14.4,17.28, 10.95,330,9,14),
  (5,7,8,9,10,12,14.4,17.28,20.74,24.88, 12,345,10,15),
  (6,8,9,10,10.95,12,14.4,17.28,20.74,24.88, 13.6,360,11,17),
  (6,8,10,10.95,12,14.4,17.28,20.74,24.88,24.88, 14.5,390,12,17.625),
  (6,8,10,12,14.4,17.28,20.74,24.88,29.86,35.83, 17,430,14,21.15),
  (8,10,12,14.4,17.28,20.74,24.88,29.86,35.83,42.99, 22,480,17,23.775),
  (10,12,14.4,17.28,20.74,24.88,29.86,35.83,42.99,51.59, 25,480,20,28.535),
)

#let extarticle-font-scale(body) = {
  let i = (8pt,9pt,10pt,11pt,12pt,14pt,17pt,20pt).position(x => x == body)
  assert(body > 0pt, message: "Use a positive absolute font size.")
  // Preserve continuous scaling for non-class sizes.
  let unit = if i == none { body / 10 } else { tex-pt }
  let row = metrics.at(if i == none { 2 } else { i })
  let keys = ("tiny","scriptsize","footnotesize","small","normal","large",
    "Large","LARGE","huge","Huge","baseline","measure","topskip","indent")
  let result = (:)
  for (key, n) in keys.zip(row) { result.insert(key, n * unit) }
  result
}


#let class-margin(w, h, scale, columns, duplex) = {
  let width = calc.floor(calc.min(w - 2in, scale.measure * columns) / tex-pt) * tex-pt
  let height = calc.floor((h - 3.5in) / scale.baseline) * scale.baseline + scale.topskip
  let high = scale.topskip >= 17 * tex-pt
  let head = calc.max(12 * tex-pt, scale.topskip) + (if high { 30 } else { 25 }) * tex-pt
  let foot = (if high { 35 } else { 30 }) * tex-pt
  let top = (h - height + head - foot) / 2
  let space = w - width
  let x = if duplex { (inside: 40% * space, outside: 60% * space) } else { (x: space / 2) }
  (..x, top: top, bottom: h - height - top)
}

#let options = state("kestrel-extarticle.options",
  (size: 10pt, cover: false, two: false, open: false))

// -----------------------------------------------------------------------------
// maketitle
// -----------------------------------------------------------------------------
#let maketitle(
  title: [],
  author: [],
  date: none,
  titlepage: auto,
  fontsize: auto,
) = context {
  let opt = options.get()
  let titlepage = if titlepage == auto { opt.cover } else { titlepage }
  let scale = extarticle-font-scale(if fontsize == auto { opt.size } else { fontsize })
  let resolved-date = if date == none {
    datetime.today().display("[month repr:long] [day], [year]")
  } else {
    date
  }

  if not titlepage { metadata("kestrel-title") }
  let title-block = block(width: 100%, above: if titlepage { 0pt } else { 1.5em }, below: 1.5em)[
    #set par(justify: false, first-line-indent: 0pt, leading: 0.6em)
    #align(center)[
      #text(size: scale.LARGE, weight: "regular")[#title]
    ]
    #v(if titlepage { 3em } else { 1.5em })
    #align(center)[
      #text(size: scale.large)[#author]
    ]
    #v(if titlepage { 1.5em } else { 1em })
    #align(center)[
      #text(size: scale.large)[#resolved-date]
    ]
  ]

  if titlepage {
    pagebreak(weak: true)
    metadata("kestrel-cover")
    v(60 * tex-pt)
    v(1fr)
    title-block
    v(1fr)
    pagebreak(weak: true)
    counter(page).update(1)
  } else if opt.two {
    place(top, scope: "parent", float: true, title-block)
  } else {
    title-block
  }
}

// -----------------------------------------------------------------------------
// abstract (9pt at 10pt base; no negative v-skip)
// -----------------------------------------------------------------------------
#let abstract(
  body,
  twocolumn: auto,
  fontsize: auto,
) = context {
  let opt = options.get()
  let scale = extarticle-font-scale(if fontsize == auto { opt.size } else { fontsize })
  if opt.cover {
    pagebreak(weak: true)
    metadata("kestrel-cover")
    v(1fr)
    align(center, strong[Abstract])
    body
    v(1fr)
    pagebreak(weak: true)
    counter(page).update(1)
  } else if (if twocolumn == auto { opt.two } else { twocolumn }) {
    heading(numbering: none, outlined: false)[Abstract]
    body
  } else {
    block(width: 100%, above: 1em, below: 1.2em)[
      #set text(size: scale.small)
      #align(center)[#text(weight: "bold")[Abstract]]
      #v(0.4em)
      #pad(x: 2.5em)[
        #set par(justify: true, first-line-indent: 1.5em, leading: 0.58em, spacing: 0.58em)
        #body
      ]
    ]
  }
}

// -----------------------------------------------------------------------------
// description / verse / quotation / quote-block
// -----------------------------------------------------------------------------
#let description(items) = {
  block(width: 100%, above: 0.6em, below: 0.6em)[
    #set par(justify: true, first-line-indent: 0pt)
    #for (term, def) in items {
      par(hanging-indent: 1.5em)[
        *#term:* #h(0.3em) #def
      ]
    }
  ]
}

#let verse(body) = {
  block(width: 100%, inset: (left: 1.5em, right: 1.5em), above: 0.6em, below: 0.6em)[
    #set par(first-line-indent: 0pt, justify: false)
    #body
  ]
}

#let quotation(body) = {
  block(width: 100%, inset: (x: 2.5em), above: 0.6em, below: 0.6em)[
    #set par(first-line-indent: 1.5em, justify: true)
    #body
  ]
}

#let quote-block(body) = {
  block(width: 100%, inset: (x: 2.5em), above: 0.6em, below: 0.6em)[
    #set par(first-line-indent: 0pt, justify: true)
    #body
  ]
}

// -----------------------------------------------------------------------------
// Float & bibliography helpers
// -----------------------------------------------------------------------------
#let extarticle-float(
  body,
  kind: "figure",
  caption: none,
  numbering: "1",
) = {
  figure(
    body,
    kind: if kind == "figure" { image } else { table },
    caption: caption,
    numbering: numbering,
  )
}

#let extarticle-bibliography(title: "References", body) = context {
  let indent = if options.get().open { 3em } else { 1.5em }
  heading(level: 1, numbering: none, outlined: false, title)
  set par(justify: true, hanging-indent: indent, first-line-indent: 0pt, spacing: 0.7em)
  body
}

// -----------------------------------------------------------------------------
// Main show rule
// -----------------------------------------------------------------------------
#let extarticle(
  paper: "us-letter",
  landscape: false,
  margin: auto,
  fontsize: 10pt,
  font: "New Computer Modern",
  sides: "oneside",
  columns: 1,
  draft: false,
  titlepage: false,
  leqno: false,
  fleqn: false,
  openbib: false,
  page-style: "plain",
  manual-mark: [],
  body,
) = {
  assert(paper in extarticle-known-papers, message: "Unsupported paper size.")
  assert(columns in (1, 2), message: "Choose one or two columns.")
  assert(sides in ("oneside", "twoside"))
  assert(page-style in ("plain", "empty", "headings", "myheadings"))
  let dims = extarticle-page-dims.at(paper)
  let w = if landscape { dims.height } else { dims.width }
  let ht = if landscape { dims.width } else { dims.height }
  let duplex = sides == "twoside"
  let scale = extarticle-font-scale(fontsize)
  let m = if margin == auto { class-margin(w, ht, scale, columns, duplex) } else { margin }
  let running = page-style in ("headings", "myheadings")
  let cover() = query(metadata.where(value: "kestrel-cover")).any(
    el => el.location().page() == here().page())
  let title-sheet() = query(metadata.where(value: "kestrel-title")).any(
    el => el.location().page() == here().page())
  set text(font: font, size: scale.normal, lang: "en", hyphenate: true,
    top-edge: 0.7em, bottom-edge: 0.2em)
  set page(
    width: w, height: ht, margin: m, columns: columns,
    header-ascent: 25 * tex-pt, footer-descent: 22 * tex-pt,
    header: context {
      if running and not cover() and not title-sheet() {
        let p = counter(page).get().first()
        let even = duplex and calc.even(p)
        let mark = manual-mark
        if page-style == "headings" {
          let headings = query(heading.where(outlined: true)).filter(
            el => el.level <= (if duplex and not even { 2 } else { 1 })
              and el.location().page() <= here().page())
          mark = if headings.len() > 0 {
            let el = headings.last()
            if not duplex or even or el.level == 2 {
              if el.numbering != none {
                numbering(el.numbering, ..counter(heading).at(el.location()))
                h(1em)
              }
              if el.level == 1 { upper(el.body) } else { el.body }
            }
          }
        }
        set text(style: "italic")
        if even { [#p #h(1fr) #mark] } else { [#mark #h(1fr) #p] }
      }
    },
    footer: context {
      if not cover() and page-style != "empty" {
        if draft {
          align(center, text(size: scale.footnotesize, fill: gray)[Draft — #counter(page).display()])
        } else if not running or title-sheet() { align(center, counter(page).display()) }
      }
    },
  )
  options.update((size: fontsize, cover: titlepage, two: columns == 2, open: openbib))
  let gap = scale.baseline - scale.normal * 0.9
  set par(justify: true, leading: gap, spacing: gap,
    first-line-indent: if columns == 2 { 1em } else { scale.indent })
  set std.columns(gutter: 10 * tex-pt)
  show footnote.entry: set text(size: scale.footnotesize)
  set figure(gap: 10 * tex-pt)
  set outline(depth: 3)

  // Captions & figures
  set figure.caption(separator: [: ])
  show figure: set block(above: 1.2em, below: 1.2em)

  // Table of contents
  show outline.entry.where(level: 1): set outline.entry(fill: none)
  show outline.entry.where(level: 1): it => {
    v(0.7em, weak: true)
    strong(it)
  }
  set outline.entry(fill: repeat[.])

  // Equations
  set math.equation(
    numbering: "(1)",
    number-align: if leqno { left + horizon } else { right + horizon },
  )
  show math.equation.where(block: true): set block(above: 1em, below: 1em)
  show math.equation.where(block: true): set align(if fleqn { left } else { center })
  show math.equation.where(block: true): set block(inset: (left: if not fleqn or leqno { 0pt } else if columns == 2 { 2em } else { 2.5em }))

  // Heading numbering stops at level 3 (subsubsection)
  set heading(numbering: "1.1.1")
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 5): set heading(numbering: none)
  show heading.where(level: 6): set heading(numbering: none)
  show heading.where(level: 1): set text(size: scale.Large)
  show heading.where(level: 2): set text(size: scale.large)
  show heading.where(level: 3): set text(size: scale.normal)
  show heading.where(level: 1): set block(above: scale.normal * 1.51, below: scale.normal * 0.99)
  show heading.where(level: 2): set block(above: scale.normal * 1.4, below: scale.normal * 0.65)
  show heading.where(level: 3): set block(above: scale.normal * 1.4, below: scale.normal * 0.65)

  // Paragraph (level 4) — unnumbered run-in
  show heading.where(level: 4): it => {
    v(scale.normal * 1.4, weak: true)
    text(size: scale.normal, weight: "bold")[#it.body]
    h(1em)
  }

  // Subparagraph (level 5) — indented run-in
  show heading.where(level: 5): it => {
    v(scale.normal * 1.4, weak: true)
    h(scale.indent)
    text(size: scale.normal, weight: "bold")[#it.body]
    h(1em)
  }

  body
}

// Wrap all appendix sections in one call after the main text.
#let appendices(body) = {
  counter(heading).update(0)
  set heading(numbering: "A.1.1")
  body
}
