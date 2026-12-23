// RLJ rolling submission kit. The cover is a separate, unnumbered sheet.
#let bib-style = read("rlj.csl", encoding: none)

#let panel(label, body) = block(
  width: 100%, inset: 10.6pt, fill: rgb("#f1f4f7"),
  stroke: .6pt + rgb("#d8dce1"), radius: 3pt, breakable: false, {
    set par(spacing: 0pt, justify: true)
    align(center, text(size: 14.346pt, weight: "bold", label))
    v(15.1pt)
    body
  },
)

// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Nimbus Roman", "TeX Gyre Termes", "Times New Roman", "Liberation Serif", "Libertinus Serif"),
  sans: ("Nimbus Sans", "TeX Gyre Heros", "Arial", "Liberation Sans", "DejaVu Sans Mono"),
  mono: ("TeX Gyre Cursor", "Courier New", "DejaVu Sans Mono"),
  equation: ("Latin Modern Math", "New Computer Modern Math"),
)
#let font-mode = sys.inputs.at("fonts", default: "auto")
#let builtin = font-mode == "builtin"
#let families(role, system: none) = {
  let names = font-order.at(role)
  if builtin { return names.last() }
  if font-mode == "system" {
    if system != none { return system }
    return names.last()
  }
  names
}

// Like \appendix in article.cls, change only the section counter and its format.
#let appendix(body) = {
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  // Natural section skips in rlj.sty, independent of page stretching.
  show heading.where(level: 1, numbering: "A.1"): set block(above: 20.76pt, below: 17.88pt)
  show heading.where(level: 2, numbering: "A.1"): set block(above: 19.23pt, below: 14.75pt)
  show heading.where(level: 3, numbering: "A.1"): set block(above: 17.88pt, below: 13.40pt)
  show heading.where(numbering: "A.1"): it => context {
    let prefix = text(tracking: 0pt, counter(heading).display(it.numbering)) + h(1em)
    block(sticky: true, par(hanging-indent: measure(prefix).width, prefix + it.body))
  }
  body
}

// RLJ's \beginSupplementaryMaterials starts a new sheet without resetting
// section, equation, page or review line numbers.
#let supplementary(body) = {
  pagebreak(weak: true)
  block(width: 100%, breakable: false, sticky: true, below: 11.35pt, inset: (top: .116pt), {
    set align(center)
    set text(spacing: 100%, tracking: 0pt)
    set par(spacing: 0pt, justify: false)
    text(size: 17.215pt, weight: "bold")[Supplementary Materials]
    v(8.02pt)
    emph[The following content was not necessarily subject to peer review.]
    v(9.54pt)
    box(width: 100%, height: 0pt, line(length: 100%, stroke: .4pt))
  })
  body
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  summary: auto, contributions: (), font: families("serif", system: "Times New Roman"),
  sans: families("sans", system: "Arial"),
  mono: families("mono", system: "Courier New"),
  body,
) = {
  let names = authors.map(a => a.name)
  set document(title: title, keywords: keywords, author: if review { () } else { names })
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: mono)
  // Match inline \texttt at the surrounding size, undoing Typst's 80% scaling.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: 5.18pt, spacing: 11.16pt)
  let short = if running-title == none { title } else { running-title }
  let warning = [In submission – Do not distribute]
  let header(content) = {
    place(top + left, dy: 37.7pt, block(width: 100%, content))
    place(top + left, dy: 48.3pt, line(length: 100%, stroke: .4pt))
  }
  set page(
    paper: "us-letter", margin: (x: 1.5in, top: 73pt, bottom: 71pt),
    header-ascent: 0pt, footer-descent: 0pt,
    header: if review { header([#warning#h(1fr)*| Cover Page*]) },
  )
  let cover = block(width: 100%, breakable: false, {
    set par(justify: false, spacing: 0pt, leading: 8.2pt)
    align(center, text(size: 17.215pt, weight: "bold", hyphenate: false, title))
    v(15.8pt)
    set par(leading: 5.18pt)
    align(center, text(size: 11.955pt, if review {
      set par(leading: 3.82pt)
      [*Anonymous authors* \ Paper under double-blind review]
    } else { strong(names.join(", ")) }))
    v(15.1pt)
    align(center)[*Keywords:* #keywords.join(", ")]
    v(22.2pt)
    panel([Summary], if summary == auto { abstract } else { summary })
    v(20.4pt)
    panel([Contribution(s)], {
      set enum(body-indent: 5pt, spacing: 5pt)
      enum(..contributions.map(c => [#c.claim \ *Context:* #c.contextualization]))
    })
  })
  context {
    assert(measure(cover, width: 5.5in).height <= 9in,
      message: "RLJ cover exceeds one page. Shorten the summary or contributions.")
    cover
  }
  pagebreak()
  set page(
    header: if review { context header(if calc.even(here().page()) { short } else { warning }) },
    footer: if review { context place(top + center, dy: 23pt, counter(page).display()) },
  )
  counter(page).update(1)
  show cite: set text(fill: rgb("#0000b3"))
  show ref: set text(fill: rgb("#0000b3"))
  show link: set text(fill: rgb("#0000b3"))
  set math.equation(numbering: "(1)")
  // TeX uses the surrounding text face for the equation tag.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  show math.equation.where(block: true): set block(above: 10pt, below: 13pt)
  show cite: set text(hyphenate: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 9.963pt, weight: "bold", hyphenate: false)
  show heading: set par(justify: false)
  show heading: set block(above: 18.7pt, below: 15.25pt, sticky: true)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set block(above: 22.1pt, below: 18.7pt)
  show heading: it => block(sticky: true, {
    if it.numbering != none {
      counter(heading).display(it.numbering)
      h(1em)
    }
    it.body
  })
  set footnote.entry(separator: line(length: 144pt, stroke: .4pt))
  show footnote.entry: set text(size: 8pt)
  // lineno skips the contents of floats, including their captions.
  show figure: set par.line(numbering: none)
  show figure: set par(spacing: 2pt)
  set figure.caption(separator: [: ])
  set figure(gap: 10pt)
  show figure.where(kind: table): set block(above: 17pt, below: 15pt)
  show table: set text(top-edge: 0.6em)
  show figure.where(kind: table): set figure(gap: 13.3pt)
  show figure.where(kind: table): set figure.caption(position: top)
  block(width: 100%, inset: (top: 16.9pt), below: 16.2pt, {
    set par(justify: false, leading: 8.2pt, spacing: 0pt)
    text(size: 17.215pt, weight: "bold", hyphenate: false, title)
    set par(leading: 5.18pt)
    if review {
      v(29.1pt)
      [*Anonymous authors* \ Paper under double-blind review]
    } else {
      v(20pt)
      let institutions = authors.map(a => a.affiliation).dedup()
      let mark(a) = super(str(1 + institutions.position(i => i == a)))
      text(size: 11.955pt, authors.map(a => [*#a.name*#mark(a.affiliation)]).join([, ]))
      v(6pt)
      text(font: mono, size: 9.963pt, authors.map(a => a.email).join(", "))
      v(12pt)
      institutions.map(a => [#mark(a)#a]).join(linebreak())
    }
    v(41pt)
    align(center, text(size: 11.955pt, weight: "bold")[Abstract])
  })
  set par.line(
    numbering: n => text(font: sans, size: 8.966pt, fill: rgb("#7f7f7f"), weight: "regular", str(n)),
    number-margin: left, number-align: right, number-clearance: 10.96pt,
  ) if review
  pad(bottom: 22.5pt, x: 24.9pt, abstract)
  // Keep first-page floats below the title and abstract. Within this single
  // column a column break has the effect of a physical page break.
  show pagebreak: it => colbreak(weak: it.weak)
  // Allow for the wider sentence spaces in TeX prose.
  set text(spacing: 110%, tracking: .0035em) if font == "Times New Roman" or font == font-order.serif
  columns(1, body)
}
