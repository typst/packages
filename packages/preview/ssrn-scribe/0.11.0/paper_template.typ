///////////////////////////////
// A clean academic working-paper and preprint template.
// Copyright (c) 2026
// Author:  Academic Template Collective
// License: MIT
// Version: 0.11.0
// Date:    2026-11-29
// Email:   maintainers@example.invalid
///////////////////////////////

#let default-paper-font = ("Times New Roman", "Libertinus Serif")
#let default-math-font = ("STIX Two Math", "New Computer Modern Math")

#let default-paper-style = (
  text: rgb("#111111"),
  heading: rgb("#111111"),
  muted: rgb("#444444"),
  accent: rgb("#111111"),
  rule: rgb("#8a8a8a"),
  heading-font: default-paper-font,
  math-font: default-math-font,
)

#let _space-func = [ ].func()

// Extract plain text from arbitrary content for PDF metadata without failing on rich elements.
#let _plain-text(it) = {
  if it == none {
    ""
  } else if type(it) == str {
    it
  } else if type(it) == content {
    let f = it.func()
    if f == text {
      it.text
    } else if f == _space-func or f == linebreak {
      " "
    } else if f == smartquote {
      if it.double { "\"" } else { "'" }
    } else if f == footnote {
      ""
    } else if it.has("text") and type(it.text) == str {
      it.text
    } else if it.has("child") {
      _plain-text(it.child)
    } else if it.has("body") {
      _plain-text(it.body)
    } else if it.has("children") {
      it.children.map(_plain-text).join("")
    } else {
      ""
    }
  } else {
    ""
  }
}

#let _clean-text(it) = _plain-text(it).split().join(" ")

// Narrowest width that keeps the wrapped line count, so display lines come out
// even; the longest word bounds the search so nothing overflows.
#let _balanced(plain, body) = layout(size => {
  if measure(body).width <= size.width { return body }
  let height-at(width) = measure(block(width: width, body)).height
  let target = height-at(size.width)
  let longest = plain.split().map(word => measure(word).width).fold(0pt, calc.max)
  let (lo, hi) = (calc.min(longest, size.width), size.width)
  for _ in range(16) {
    let mid = (lo + hi) / 2
    if height-at(mid) > target { lo = mid } else { hi = mid }
  }
  block(width: hi, body)
})

#let _extract-keywords(kw) = {
  if kw == none {
    ()
  } else if type(kw) == array {
    kw.map(_clean-text).filter(s => s != "")
  } else {
    _clean-text(kw).split(",").map(s => s.trim()).filter(s => s != "")
  }
}

// Typst's par.leading is the gap between cap-height (~0.66em) and baseline,
// so 0.64em / 0.84em / 1.34em target ~1.3B / 1.5B / 2.0B baseline distance.
#let _line-spacing-leading(mode, single-leading) = if mode == "double" {
  1.34em
} else if mode == "onehalf" {
  0.84em
} else {
  single-leading
}

#let paper-rhythm(preset, body-size: 12pt) = {
  let B = body-size
  if preset == "compact" {
    (
      cover-subtitle-gap: 0.48 * B,
      cover-spacing: 1.6 * B,
      cover-meta-gap: 1.28 * B,
      cover-abstract-gap: 1.92 * B,
      cover-author-row-gap: 0.96 * B,
      cover-line-leading: 0.56em,
      cover-paragraph-spacing: 0.56em,
      frontmatter-gap: 0.55 * B,
      frontmatter-heading-gap: 0.45 * B,
      inline-subtitle-gap: 0.36 * B,
      inline-author-gap: 0.96 * B,
      inline-meta-gap: 0.8 * B,
      inline-abstract-gap: 1.12 * B,
      inline-author-row-gap: 0.72 * B,
      body-line-leading: 0.56em,
      body-start-gap: 4pt,
      figure-spacing: 1.1 * B,
      heading-1-before: 1.6 * B,
      heading-1-after: 0.72 * B,
      heading-2-before: 1.28 * B,
      heading-2-after: 0.56 * B,
      heading-3-before: 1.04 * B,
      heading-3-after: 0.48 * B,
    )
  } else if preset == "relaxed" or preset == "spacious" {
    (
      cover-subtitle-gap: 0.72 * B,
      cover-spacing: 2.4 * B,
      cover-meta-gap: 1.92 * B,
      cover-abstract-gap: 2.88 * B,
      cover-author-row-gap: 1.44 * B,
      cover-line-leading: 0.74em,
      cover-paragraph-spacing: 0.74em,
      frontmatter-gap: 0.85 * B,
      frontmatter-heading-gap: 0.65 * B,
      inline-subtitle-gap: 0.54 * B,
      inline-author-gap: 1.44 * B,
      inline-meta-gap: 1.2 * B,
      inline-abstract-gap: 1.68 * B,
      inline-author-row-gap: 1.08 * B,
      body-line-leading: 0.74em,
      body-start-gap: 8pt,
      figure-spacing: 1.8 * B,
      heading-1-before: 2.4 * B,
      heading-1-after: 1.08 * B,
      heading-2-before: 1.92 * B,
      heading-2-after: 0.84 * B,
      heading-3-before: 1.56 * B,
      heading-3-after: 0.72 * B,
    )
  } else {
    (
      cover-subtitle-gap: 0.6 * B,
      cover-spacing: 2.0 * B,
      cover-meta-gap: 1.6 * B,
      cover-abstract-gap: 2.4 * B,
      cover-author-row-gap: 1.2 * B,
      cover-line-leading: 0.64em,
      cover-paragraph-spacing: 0.64em,
      frontmatter-gap: 0.7 * B,
      frontmatter-heading-gap: 0.55 * B,
      inline-subtitle-gap: 0.45 * B,
      inline-author-gap: 1.2 * B,
      inline-meta-gap: 1.0 * B,
      inline-abstract-gap: 1.4 * B,
      inline-author-row-gap: 0.9 * B,
      body-line-leading: 0.64em,
      body-start-gap: 6pt,
      figure-spacing: 1.5 * B,
      heading-1-before: 2.0 * B,
      heading-1-after: 0.9 * B,
      heading-2-before: 1.6 * B,
      heading-2-after: 0.7 * B,
      heading-3-before: 1.3 * B,
      heading-3-after: 0.6 * B,
    )
  }
}

#let author-column-count(count, override) = if override != none {
  calc.max(1, override)
} else if count <= 1 {
  1
} else if count == 2 {
  2
} else if count == 4 {
  2
} else {
  calc.min(count, 3)
}

#let author-block(
  author,
  body-size: 12pt,
  name-size: 12.6pt,
  heading-font: default-paper-font,
  heading-colour: rgb("#111111"),
  text-colour: rgb("#111111"),
  muted-colour: rgb("#444444"),
) = box(width: auto)[
  #set par(leading: 0.55em, spacing: 0.35em)
  #text(name-size, font: heading-font, fill: heading-colour)[#strong(author.name)#if "note" in author { footnote(author.note) }]
  #if "department" in author [
    \ #text(0.95 * body-size, fill: text-colour, style: "italic")[#author.department]
  ]
  #if "affiliation" in author [
    \ #text(0.95 * body-size, fill: text-colour, style: "italic")[#author.affiliation]
  ]
  #if "email" in author [
    \ #link("mailto:" + author.email, text(0.9 * body-size, fill: muted-colour)[#author.email])
  ]
]

#let render-author-grid(
  authors,
  body-size: 12pt,
  columns: none,
  alignment: center,
  name-size: 12.6pt,
  heading-font: default-paper-font,
  heading-colour: rgb("#111111"),
  text-colour: rgb("#111111"),
  muted-colour: rgb("#444444"),
  gutter: 24pt,
  row-gap: 14.4pt,
) = {
  if authors.len() == 0 {
    none
  } else {
    let total = authors.len()
    let column-count = author-column-count(total, columns)
    let rows = calc.ceil(total / column-count)
    {
      for row in range(rows) {
        let start = row * column-count
        let end = calc.min((row + 1) * column-count, total)
        let slice = authors.slice(start, end)
        grid(
          columns: slice.len() * (1fr,),
          gutter: gutter,
          ..slice.map(author => align(alignment, author-block(
            author,
            body-size: body-size,
            name-size: name-size,
            heading-font: heading-font,
            heading-colour: heading-colour,
            text-colour: text-colour,
            muted-colour: muted-colour,
          )))
        )
        if row < rows - 1 {
          v(row-gap, weak: true)
        }
      }
    }
  }
}

#let render-frontmatter(
  abstract,
  keywords,
  JEL,
  body-size: 12pt,
  text-width: 86%,
  section-gap: 8.4pt,
  leading: 0.64em,
  paragraph-spacing: 0.64em,
  heading-gap: 6.6pt,
  heading-font: default-paper-font,
  text-colour: rgb("#111111"),
) = {
  if abstract == none and keywords == none and JEL == none {
    none
  } else {
    align(center, block(width: text-width)[
      #set par(
        leading: leading,
        spacing: paragraph-spacing,
        first-line-indent: 0em,
        justify: true,
      )
      #set text(size: 0.95 * body-size, fill: text-colour)
      #set align(left)
      #if abstract != none {
        block(width: 100%, sticky: true, below: heading-gap)[
          #align(center, text(
            body-size,
            font: heading-font,
            fill: text-colour,
            weight: "bold",
          )[Abstract])
        ]
        par(justify: true)[#abstract]
      }
      #if abstract != none and (keywords != none or JEL != none) {
        v(leading + section-gap, weak: true)
      }
      #if keywords != none {
        par(justify: true)[
          #text(font: heading-font, fill: text-colour, style: "italic")[Keywords:] #keywords
        ]
      }
      #if keywords != none and JEL != none {
        v(leading, weak: true)
      }
      #if JEL != none {
        par(justify: true)[
          #text(font: heading-font, fill: text-colour, style: "italic")[JEL Classification:] #JEL
        ]
      }
    ])
  }
}

#let _option(source, key, default) = if source == none {
  default
} else {
  source.at(key, default: default)
}

#let _option-any(source, keys, default) = {
  let value = default
  if source != none {
    for key in keys {
      value = source.at(key, default: value)
    }
  }
  value
}

#let _fallback(value, default) = if value != none { value } else { default }

#let resolve-paper-config(flat, meta: none, theme: none, layout: none) = {
  let preset = _option-any(layout, ("density", "preset"), "default")
  let font = _option-any(theme, ("font", "body-font"), flat.font)
  let fontsize = _option-any(theme, ("fontsize", "font-size", "body-size"), flat.fontsize)
  let B = fontsize
  let rhythm = paper-rhythm(preset, body-size: B)
  let line-spacing = _option(layout, "line-spacing", "single")
  let single-leading = rhythm.body-line-leading
  let explicit-leading = _option(layout, "body-line-leading", flat.body-line-leading)
  let body-line-leading = _fallback(explicit-leading, _line-spacing-leading(line-spacing, single-leading))
  let body-first-line-indent = _option(layout, "body-first-line-indent", 1.5em)
  let zero-indent = body-first-line-indent == 0em or (
    type(body-first-line-indent) == dictionary and body-first-line-indent.at("amount", default: 1.5em) == 0em
  )
  let explicit-par-spacing = _option(layout, "body-paragraph-spacing", flat.body-paragraph-spacing)
  let default-par-spacing = if zero-indent {
    body-line-leading + 0.18em
  } else {
    body-line-leading
  }
  let body-paragraph-spacing = _fallback(explicit-par-spacing, default-par-spacing)
  let explicit-cover-spacing = _option(layout, "cover-spacing", flat.cover-spacing)

  (
    font: font,
    heading-font: _option-any(theme, ("display-font", "heading-font"), font),
    math-font: _option(theme, "math-font", default-paper-style.math-font),
    text: _option(theme, "text", default-paper-style.text),
    heading: _option(theme, "heading", default-paper-style.heading),
    muted: _option(theme, "muted", default-paper-style.muted),
    accent: _option(theme, "accent", default-paper-style.accent),
    rule: _option(theme, "rule", default-paper-style.rule),
    lang: _fallback(_option(meta, "lang", none), _fallback(_option(theme, "lang", none), "en")),
    region: _fallback(_option(meta, "region", none), _option(theme, "region", none)),
    fontsize: B,
    paper: _option(layout, "paper", none),
    margin: _option(layout, "margin", (left: 2.54cm, right: 2.54cm, top: 2.54cm, bottom: 2.54cm)),
    title: _option(meta, "title", flat.title),
    subtitle: _option(meta, "subtitle", flat.subtitle),
    short-title: _option(meta, "short-title", none),
    maketitle: _option(layout, "maketitle", flat.maketitle),
    authors: _option(meta, "authors", flat.authors),
    date: _option(meta, "date", flat.date),
    draft-note: _option(meta, "draft-note", none),
    abstract: _option(meta, "abstract", flat.abstract),
    keywords: _option(meta, "keywords", flat.keywords),
    JEL: _option-any(meta, ("JEL", "jel"), flat.JEL),
    acknowledgments: _option-any(meta, ("acknowledgments", "acknowledgements"), flat.acknowledgments),
    bibliography: _option(meta, "bibliography", flat.bibliography),
    author-columns: _option(layout, "author-columns", flat.author-columns),
    author-alignment: _option(layout, "author-alignment", flat.author-alignment),
    cover-title-size: _fallback(_option(theme, "title-size", _option(layout, "cover-title-size", flat.cover-title-size)), 1.6 * B),
    cover-subtitle-size: _fallback(_option(theme, "subtitle-size", _option(layout, "cover-subtitle-size", flat.cover-subtitle-size)), 1.15 * B),
    cover-author-name-size: _fallback(_option(theme, "author-size", _option(layout, "cover-author-name-size", flat.cover-author-name-size)), 1.05 * B),
    cover-subtitle-gap: _option(layout, "cover-subtitle-gap", rhythm.cover-subtitle-gap),
    cover-spacing: _fallback(explicit-cover-spacing, rhythm.cover-spacing),
    cover-abstract-gap: _option(layout, "cover-abstract-gap", _fallback(explicit-cover-spacing, rhythm.cover-abstract-gap)),
    cover-author-gutter: _fallback(_option(layout, "cover-author-gutter", flat.cover-author-gutter), 2.0 * B),
    cover-author-row-gap: _option(layout, "cover-author-row-gap", _fallback(flat.cover-author-row-gap, rhythm.cover-author-row-gap)),
    cover-text-width: _option(layout, "cover-text-width", flat.cover-text-width),
    cover-line-leading: _option(layout, "cover-line-leading", _fallback(flat.cover-line-leading, rhythm.cover-line-leading)),
    cover-paragraph-spacing: _option(layout, "cover-paragraph-spacing", _fallback(flat.cover-paragraph-spacing, rhythm.cover-paragraph-spacing)),
    frontmatter-gap: _option(layout, "frontmatter-gap", _fallback(flat.frontmatter-gap, rhythm.frontmatter-gap)),
    frontmatter-heading-gap: _option(layout, "frontmatter-heading-gap", rhythm.frontmatter-heading-gap),
    inline-title-size: _fallback(_option(layout, "inline-title-size", flat.inline-title-size), 1.45 * B),
    inline-subtitle-size: _fallback(_option(layout, "inline-subtitle-size", flat.inline-subtitle-size), 1.15 * B),
    inline-author-name-size: _fallback(_option(layout, "inline-author-name-size", flat.inline-author-name-size), 1.05 * B),
    inline-author-gutter: _fallback(_option(layout, "inline-author-gutter", flat.inline-author-gutter), 1.6 * B),
    inline-author-row-gap: _option(layout, "inline-author-row-gap", _fallback(flat.inline-author-row-gap, rhythm.inline-author-row-gap)),
    inline-subtitle-gap: _option(layout, "inline-subtitle-gap", rhythm.inline-subtitle-gap),
    inline-author-gap: _option(layout, "inline-author-gap", rhythm.inline-author-gap),
    inline-meta-gap: _option(layout, "inline-meta-gap", rhythm.inline-meta-gap),
    inline-abstract-gap: _option(layout, "inline-abstract-gap", rhythm.inline-abstract-gap),
    line-spacing: line-spacing,
    single-leading: single-leading,
    line-numbers: _option(layout, "line-numbers", false),
    header: _option(layout, "header", auto),
    heading-numbering: _option(layout, "heading-numbering", "1.1"),
    table-style: _option(layout, "table-style", "booktabs"),
    bibliography-pagebreak: _option(layout, "bibliography-pagebreak", auto),
    body-line-leading: body-line-leading,
    body-paragraph-spacing: body-paragraph-spacing,
    body-text-spacing: _option(layout, "body-text-spacing", flat.body-text-spacing),
    body-first-line-indent: body-first-line-indent,
    body-start-gap: _option(layout, "body-start-gap", rhythm.body-start-gap),
    figure-spacing: _fallback(_option(layout, "figure-spacing", none), rhythm.figure-spacing),
    heading-1-before: _option(layout, "heading-1-before", rhythm.heading-1-before),
    heading-1-after: _option(layout, "heading-1-after", rhythm.heading-1-after),
    heading-2-before: _option(layout, "heading-2-before", rhythm.heading-2-before),
    heading-2-after: _option(layout, "heading-2-after", rhythm.heading-2-after),
    heading-3-before: _option(layout, "heading-3-before", rhythm.heading-3-before),
    heading-3-after: _option(layout, "heading-3-after", rhythm.heading-3-after),
    cover-meta-gap: _option(layout, "cover-meta-gap", rhythm.cover-meta-gap),
    preset: preset,
  )
}

#let render-title-block(cfg, mode: "cover") = {
  let B = cfg.fontsize
  let is-cover = mode == "cover"
  let title-size = if is-cover { cfg.cover-title-size } else { cfg.inline-title-size }
  let subtitle-size = if is-cover { cfg.cover-subtitle-size } else { cfg.inline-subtitle-size }
  let author-name-size = if is-cover { cfg.cover-author-name-size } else { cfg.inline-author-name-size }
  let author-gutter = if is-cover { cfg.cover-author-gutter } else { cfg.inline-author-gutter }
  let author-row-gap = if is-cover { cfg.cover-author-row-gap } else { cfg.inline-author-row-gap }
  let subtitle-gap = if is-cover { cfg.cover-subtitle-gap } else { cfg.inline-subtitle-gap }
  let author-gap = if is-cover { cfg.cover-spacing } else { cfg.inline-author-gap }
  let meta-gap = if is-cover { cfg.cover-meta-gap } else { cfg.inline-meta-gap }
  let abstract-gap = if is-cover { cfg.cover-abstract-gap } else { cfg.inline-abstract-gap }

  set footnote(numbering: "*")
  set par(
    leading: cfg.cover-line-leading,
    spacing: cfg.cover-paragraph-spacing,
    first-line-indent: 0em,
    justify: false,
  )

  if cfg.title != none {
    align(center, block(width: 85%)[
      #set par(leading: 0.45em, linebreaks: "optimized", justify: false)
      #set text(
        size: title-size,
        font: cfg.heading-font,
        fill: cfg.heading,
        weight: "bold",
        hyphenate: false,
      )
      #_balanced(_clean-text(cfg.title))[#cfg.title#if cfg.acknowledgments != none { footnote(cfg.acknowledgments) }]
    ])
  }

  if cfg.subtitle != none {
    // Count the gap from the title's descenders rather than its baseline.
    context v(
      subtitle-gap + measure(text(
        title-size,
        font: cfg.heading-font,
        weight: "bold",
        top-edge: "baseline",
        bottom-edge: "descender",
      )[x]).height,
      weak: true,
    )
    align(center, block(width: 85%)[
      #set par(leading: 0.55em, linebreaks: "optimized", justify: false)
      #set text(
        size: subtitle-size,
        font: cfg.heading-font,
        fill: cfg.text,
        weight: "regular",
        hyphenate: false,
      )
      #_balanced(_clean-text(cfg.subtitle), cfg.subtitle)
    ])
  }

  if cfg.authors.len() > 0 {
    v(author-gap, weak: true)
    render-author-grid(
      cfg.authors,
      body-size: B,
      columns: cfg.author-columns,
      alignment: cfg.author-alignment,
      name-size: author-name-size,
      heading-font: cfg.heading-font,
      heading-colour: cfg.heading,
      text-colour: cfg.text,
      muted-colour: cfg.muted,
      gutter: author-gutter,
      row-gap: author-row-gap,
    )
  }

  if cfg.date != none or cfg.draft-note != none {
    v(meta-gap, weak: true)
    if cfg.date != none {
      align(center, text(
        0.95 * B,
        font: cfg.heading-font,
        fill: cfg.muted,
        weight: "regular",
      )[This version: #cfg.date])
    }
    if cfg.draft-note != none {
      if cfg.date != none {
        v(0.35 * B, weak: true)
      }
      align(center, text(
        0.9 * B,
        font: cfg.heading-font,
        fill: cfg.muted,
        style: "italic",
      )[#cfg.draft-note])
    }
  }

  let frontmatter = render-frontmatter(
    cfg.abstract,
    cfg.keywords,
    cfg.JEL,
    body-size: B,
    text-width: cfg.cover-text-width,
    section-gap: cfg.frontmatter-gap,
    leading: cfg.cover-line-leading,
    paragraph-spacing: cfg.cover-paragraph-spacing,
    heading-gap: cfg.frontmatter-heading-gap,
    heading-font: cfg.heading-font,
    text-colour: cfg.text,
  )
  if frontmatter != none {
    v(abstract-gap, weak: true)
    frontmatter
  }
}

#let _is-hline(c) = c.func() == table.hline
#let _is-header(c) = c.func() == table.header

#let _paper-bib-config = state("_ssrn-paper-bib-config", none)
#let _paper-appendix-placed-bib = state("_ssrn-paper-appendix-placed-bib", false)
#let _paper-in-appendix = state("_ssrn-paper-in-appendix", false)

#let appendix(pagebreak: true, doc) = {
  // Place meta.bibliography once before the appendix; the unconditional update
  // outside context ensures state convergence without layout warnings.
  context {
    let bib-cfg = _paper-bib-config.get()
    if bib-cfg != none and bib-cfg.bib != none and not _paper-appendix-placed-bib.get() {
      if bib-cfg.pagebreak {
        std.pagebreak(weak: true)
      }
      bib-cfg.bib
    }
  }
  _paper-appendix-placed-bib.update(true)

  if pagebreak {
    std.pagebreak(weak: true)
  }

  _paper-in-appendix.update(true)
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: "Appendix")
  show heading.where(level: 1): it => {
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: raw)).update(0)
    counter(math.equation).update(0)
    it
  }
  set figure(numbering: n => {
    let sec = counter(heading).get().first()
    numbering("A", sec) + numbering("1", n)
  })
  set math.equation(numbering: n => {
    let sec = counter(heading).get().first()
    "(" + numbering("A", sec) + numbering("1", n) + ")"
  })

  doc
}

#let table-note(body) = [#block(
  width: 100%,
  above: 0.5em,
  below: 0pt,
  breakable: false,
)[
  #set align(left)
  #set text(size: 0.85em)
  #set par(leading: 0.64em, spacing: 0.45em, first-line-indent: 0em, justify: false)
  #body
]<_ssrn-table-note>]

#let paper(
  font: default-paper-font,
  fontsize: 12pt,
  title: none,
  subtitle: none,
  maketitle: true,
  authors: (),
  date: none,
  abstract: none,
  keywords: none,
  JEL: none,
  acknowledgments: none,
  bibliography: none,
  author-columns: none,
  author-alignment: center,
  cover-title-size: none,
  cover-subtitle-size: none,
  cover-author-name-size: none,
  cover-spacing: none,
  cover-author-gutter: none,
  cover-author-row-gap: none,
  cover-text-width: 86%,
  cover-line-leading: none,
  cover-paragraph-spacing: none,
  frontmatter-gap: none,
  inline-title-size: none,
  inline-subtitle-size: none,
  inline-author-name-size: none,
  inline-author-gutter: none,
  inline-author-row-gap: none,
  body-line-leading: none,
  body-paragraph-spacing: none,
  body-text-spacing: 100%,
  preset: none,
  meta: none,
  theme: none,
  layout: none,
  doc,
) = {
  if preset != none {
    layout = if layout == none { (preset: preset) } else { layout + (preset: preset) }
  }
  let cfg = resolve-paper-config(
    (
      font: font,
      fontsize: fontsize,
      title: title,
      subtitle: subtitle,
      maketitle: maketitle,
      authors: authors,
      date: date,
      abstract: abstract,
      keywords: keywords,
      JEL: JEL,
      acknowledgments: acknowledgments,
      bibliography: bibliography,
      author-columns: author-columns,
      author-alignment: author-alignment,
      cover-title-size: cover-title-size,
      cover-subtitle-size: cover-subtitle-size,
      cover-author-name-size: cover-author-name-size,
      cover-spacing: cover-spacing,
      cover-author-gutter: cover-author-gutter,
      cover-author-row-gap: cover-author-row-gap,
      cover-text-width: cover-text-width,
      cover-line-leading: cover-line-leading,
      cover-paragraph-spacing: cover-paragraph-spacing,
      frontmatter-gap: frontmatter-gap,
      inline-title-size: inline-title-size,
      inline-subtitle-size: inline-subtitle-size,
      inline-author-name-size: inline-author-name-size,
      inline-author-gutter: inline-author-gutter,
      inline-author-row-gap: inline-author-row-gap,
      body-line-leading: body-line-leading,
      body-paragraph-spacing: body-paragraph-spacing,
      body-text-spacing: body-text-spacing,
    ),
    meta: meta,
    theme: theme,
    layout: layout,
  )

  let B = cfg.fontsize

  set text(
    font: cfg.font,
    size: B,
    fill: cfg.text,
    lang: cfg.lang,
    hyphenate: auto,
    spacing: cfg.body-text-spacing,
  )
  set text(region: cfg.region) if cfg.region != none
  show link: set text(fill: cfg.accent)

  let header-content = if cfg.header == none {
    none
  } else if cfg.header != auto {
    cfg.header
  } else if cfg.short-title != none {
    align(center, text(
      size: 0.85 * B,
      font: cfg.heading-font,
      fill: cfg.muted,
      style: "italic",
    )[#cfg.short-title])
  } else {
    auto
  }

  set page(paper: cfg.paper) if cfg.paper != none
  set page(
    margin: cfg.margin,
    numbering: "1",
    header: if header-content == none or header-content == auto {
      header-content
    } else {
      context {
        if page.numbering != none and (cfg.maketitle or counter(page).get().first() > 1) {
          header-content
        }
      }
    },
    footer: context {
      let num = page.numbering
      if num != none {
        align(center, text(size: 0.9 * B, fill: cfg.text, counter(page).display(num)))
      }
    },
  )

  let doc-title = _clean-text(cfg.title)
  let doc-authors = cfg.authors.map(author => _clean-text(author.name)).filter(s => s != "")
  let doc-keywords = _extract-keywords(cfg.keywords)
  set document(
    title: if doc-title != "" { doc-title } else { none },
    author: doc-authors,
    keywords: doc-keywords,
  )

  let do-bib-pagebreak = if cfg.bibliography-pagebreak == auto {
    cfg.maketitle == true
  } else {
    cfg.bibliography-pagebreak == true
  }
  _paper-bib-config.update((bib: cfg.bibliography, pagebreak: do-bib-pagebreak))
  _paper-appendix-placed-bib.update(false)
  _paper-in-appendix.update(false)

  set footnote.entry(
    separator: line(length: 30%, stroke: 0.5pt + cfg.rule),
    indent: 0em,
    gap: 0.5em,
  )
  show footnote.entry: set text(size: 0.83 * B)
  show footnote.entry: set par(
    leading: cfg.single-leading,
    spacing: cfg.single-leading,
    first-line-indent: 0em,
  )
  show footnote.entry: set align(left)

  if cfg.maketitle == true {
    page(numbering: none)[
      #let cover-body = render-title-block(cfg, mode: "cover")
      #let fn-count = (if cfg.acknowledgments != none { 1 } else { 0 }) + cfg.authors.filter(a => "note" in a).len()
      #let fn-reserve = if fn-count > 0 { (1.8 + 1.4 * fn-count) * B } else { 0pt }
      // std.layout avoids shadowing by the `layout` parameter; top padding starts
      // the title ~1/5 down the text area and collapses to 0 before overflow.
      #std.layout(size => {
        let content-h = measure(width: size.width, cover-body).height
        let spare = calc.max(0pt, size.height - fn-reserve - content-h)
        let top-pad = calc.min(0.2 * size.height, spare)
        if top-pad > 0pt {
          v(top-pad)
        }
        cover-body
      })
    ]
    counter(page).update(1)
  } else {
    render-title-block(cfg, mode: "inline")
  }

  counter(footnote).update(0)
  set footnote(numbering: "1")
  set align(left)
  if cfg.body-start-gap != none and cfg.body-start-gap != 0pt {
    v(cfg.body-start-gap)
  }

  set math.equation(numbering: "(1)")
  show math.equation: set text(font: cfg.math-font)
  show math.equation.where(block: true): set block(above: 0.8 * B, below: 0.8 * B)
  // Typst's default equation ref drops surrounding parentheses and prepends "Equation";
  // render the equation numbering directly while preserving the link.
  show ref: it => {
    let el = it.element
    if el != none and el.func() == math.equation and el.numbering != none {
      if _paper-in-appendix.at(el.location()) {
        let sec = counter(heading).at(el.location()).first()
        let eq-num = counter(math.equation).at(el.location()).first()
        link(el.location(), "(" + numbering("A", sec) + numbering("1", eq-num) + ")")
      } else {
        link(el.location(), numbering(
          el.numbering,
          ..counter(math.equation).at(el.location()),
        ))
      }
    } else {
      it
    }
  }

  set heading(numbering: cfg.heading-numbering)
  show heading: set text(font: cfg.heading-font, fill: cfg.heading, hyphenate: false)
  show heading: set par(leading: cfg.single-leading, justify: false)
  show heading: set block(sticky: true)
  show heading.where(level: 1): set text(size: 1.2 * B, weight: "bold")
  show heading.where(level: 1): set block(above: cfg.heading-1-before, below: cfg.heading-1-after)
  show heading.where(level: 2): set text(size: 1.05 * B, weight: "bold")
  show heading.where(level: 2): set block(above: cfg.heading-2-before, below: cfg.heading-2-after)
  show heading.where(level: 3): set text(size: 1.0 * B, weight: "regular", style: "italic")
  show heading.where(level: 3): set block(above: cfg.heading-3-before, below: cfg.heading-3-after)
  // Custom heading layout adds the 0.6em number-to-title gap while inheriting level block spacing.
  show heading: it => {
    if it.numbering != none {
      block(sticky: true)[#counter(heading).display(it.numbering)#h(0.6em)#it.body]
    } else {
      block(sticky: true)[#it.body]
    }
  }

  // Figures and captions (S7): scoped by kind so great-theorems figures stay untouched.
  set figure(gap: 0.65 * B)
  set figure.caption(separator: ":")
  show figure.where(kind: table): set block(above: cfg.figure-spacing, below: cfg.figure-spacing)
  show figure.where(kind: image): set block(above: cfg.figure-spacing, below: cfg.figure-spacing)
  show figure.where(kind: raw): set block(above: cfg.figure-spacing, below: cfg.figure-spacing)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): fig => {
    // Read the rendered edges so local styles, offsets and fractional columns
    // are resolved in the table's own container.
    let marker(role) = ("ssrn-scribe.table-note", fig.location(), role)
    show table: t => context {
      if query(metadata.where(value: marker("note"))).len() == 0 {
        return t
      }
      block({
        place(top + left, metadata(marker(left)))
        place(top + right, metadata(marker(right)))
        t
      })
    }
    show <_ssrn-table-note>: note => context {
      metadata(marker("note"))
      let edges(side) = query(metadata.where(value: marker(side)))
        .map(it => it.location().position().x)
      let pairs = edges(left).zip(edges(right))
      if pairs.len() == 0 {
        note
      } else {
        let (start, end) = pairs.sorted(key: pair => pair.last() - pair.first()).last()
        v(note.above, weak: true)
        align(left, std.layout(size => {
          let origin = here().position().x
          pad(left: start - origin, right: origin + size.width - end, note)
        }))
      }
    }
    fig
  }
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(size: 0.92 * B, fill: cfg.text)
  show figure.caption: set par(
    leading: cfg.single-leading,
    spacing: cfg.single-leading,
    first-line-indent: 0em,
  )
  show figure.caption: it => context {
    if it.numbering != none {
      [*#it.supplement #it.counter.display(it.numbering)#it.separator* #it.body]
    } else {
      it.body
    }
  }

  // Tables (S7): booktabs by default; plain grid via layout.table-style or set table(stroke: ...).
  set table(
    stroke: if cfg.table-style == "plain" { 0.5pt + cfg.rule } else { none },
    inset: (x: 0.6em, y: 0.4em),
  )
  set table.cell(breakable: false)
  show table: set text(size: 0.92 * B)
  show table: set par(
    leading: cfg.single-leading,
    spacing: cfg.single-leading,
    first-line-indent: 0em,
    justify: false,
  )
  show table: it => {
    if cfg.table-style == "plain" or it.stroke != none or it.children.len() == 0 {
      it
    } else {
      let children = it.children
      let header-idx = children.position(_is-header)
      let hline-at(child, row) = _is-hline(child) and child.at("y", default: auto) == row
      let has-top = hline-at(children.first(), auto) or children.any(c => hline-at(c, 0))
      let has-bottom = hline-at(children.last(), auto)
      let explicit-mid = children.any(c => hline-at(c, 1))
      let needs-mid = if header-idx != none {
        let header = children.at(header-idx)
        let next = children.at(header-idx + 1, default: none)
        not explicit-mid and not (
          (header.children.len() > 0 and _is-hline(header.children.last())) or
          (next != none and hline-at(next, auto))
        )
      } else {
        let cols = if type(it.columns) == int {
          it.columns
        } else if type(it.columns) == array {
          it.columns.len()
        } else {
          1
        }
        let cells = children.filter(c => not _is-hline(c) and c.func() != table.vline)
        not explicit-mid and cells.len() > cols
      }
      if has-top and has-bottom and not needs-mid {
        it
      } else {
        let new-children = ()
        if not has-top {
          new-children.push(table.hline(y: 0, stroke: 0.8pt + cfg.text))
        }
        if header-idx == none and needs-mid {
          new-children.push(table.hline(y: 1, stroke: 0.5pt + cfg.text))
        }
        for (i, child) in children.enumerate() {
          new-children.push(child)
          if i == header-idx and needs-mid {
            new-children.push(table.hline(stroke: 0.5pt + cfg.text))
          }
        }
        if not has-bottom {
          new-children.push(table.hline(stroke: 0.8pt + cfg.text))
        }

        let fields = it.fields()
        let _ = fields.remove("children")
        table(..fields, ..new-children)
      }
    }
  }

  // Bibliography defaults (S8): std.bibliography avoids shadowing by the flat parameter.
  set std.bibliography(style: "chicago-author-date", title: "References")
  show std.bibliography: set text(size: 0.95 * B)
  show std.bibliography: set par(
    leading: cfg.single-leading,
    spacing: 1.2 * B,
    first-line-indent: 0em,
  )
  show std.bibliography: set block(spacing: 1.2 * B)
  show std.bibliography: set grid(row-gutter: 1.2 * B)

  set par.line(
    numbering: if cfg.line-numbers {
      n => {
        if cfg.maketitle or counter(page).get().first() > 1 {
          text(size: 0.75 * B, fill: cfg.muted)[#n]
        }
      }
    } else {
      none
    },
    numbering-scope: "document",
  )

  // List text lines up with the paragraph indent; block quotes add 0.25B to the
  // paragraph spacing instead of Typst's 2.4em / 1.8em.
  set list(indent: 0.6em)
  set enum(indent: 0.3em)
  show quote.where(block: true): set block(
    above: cfg.body-paragraph-spacing + 0.25 * B,
    below: cfg.body-paragraph-spacing + 0.25 * B,
  )

  set par(
    leading: cfg.body-line-leading,
    spacing: cfg.body-paragraph-spacing,
    first-line-indent: cfg.body-first-line-indent,
    justify: true,
  )

  doc

  context {
    if cfg.bibliography != none and not _paper-appendix-placed-bib.get() {
      if do-bib-pagebreak {
        pagebreak(weak: true)
      }
      cfg.bibliography
    }
  }
}
