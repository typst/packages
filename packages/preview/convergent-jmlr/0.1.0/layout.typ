// Journal of Machine Learning Research. Journal metadata is supplied by the editor.
#let bib-style = read("references.csl", encoding: none)
// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Latin Modern Roman", "New Computer Modern"),
  display: ("Latin Modern Roman 12", "Latin Modern Roman", "New Computer Modern"),
  caps: ("Latin Modern Roman Caps", "Latin Modern Roman", "New Computer Modern"),
  mono: ("Latin Modern Mono", "Courier New", "DejaVu Sans Mono"),
  equation: ("Latin Modern Math", "New Computer Modern Math"),
)
#let font-mode = sys.inputs.at("fonts", default: "auto")
#let builtin = font-mode == "builtin"
#let lm = not builtin and sys.inputs.at("lm-fonts", default: "") == "tex"
#let families(role) = {
  let names = font-order.at(role)
  if builtin { return names.last() }
  if lm {
    if role in ("equation", "mono") { return names.last() }
    return names.first()
  }
  names
}

#let appendix(body) = {
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  // The natural section skips in the LaTeX sample, without page stretching.
  show heading.where(level: 1, numbering: "A.1"): set block(above: 23.10pt, below: 13.33pt)
  show heading.where(level: 2, numbering: "A.1"): set block(above: 20.54pt, below: 11.89pt)
  show heading.where(level: 3, numbering: "A.1"): set block(above: 19.09pt, below: 11.89pt)
  show heading.where(numbering: "A.1"): it => context {
    // Only top-level titles carry the prefix. Keep it out of the reference number.
    let number = counter(heading).display(it.numbering)
    let prefix = if it.level == 1 {
      [Appendix~#number.#h(.488em)]
    } else {
      number + h(if it.level == 3 { .552em } else { .575em })
    }
    block(sticky: true, par(hanging-indent: measure(prefix).width, prefix + it.body))
  }
  body
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  editor: auto, volume: none, year: none, history: none, article-url: none,
  short-authors: none, anonymous: false,
  font: families("serif"),
  body,
) = {
  assert(volume == none or year != none, message: "Supply year together with volume.")
  let names = authors.map(a => a.name)
  let short = if running-title == none { title } else { running-title }
  let byline = if anonymous { [Anonymous] } else if short-authors != none { short-authors } else {
    names.map(n => n.split().last()).join(", ", last: " and ")
  }
  set document(title: title, keywords: keywords, author: if anonymous { () } else { names })
  // The class selects CMBX12 for the title, abstract and main headings.
  // Keep an explicitly supplied typeface in all three places.
  let display = if font == families("serif") { families("display") } else { font }
  let caps = if font == families("serif") { families("caps") } else { font }
  set text(font: font, size: 10.91pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Cancel the default 0.8em scaling for inline code.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: 6.13pt, spacing: 9.13pt, first-line-indent: 16.9pt)
  set page(
    paper: "us-letter", margin: (x: 1.25in, top: 90.8pt, bottom: 89pt),
    header-ascent: 0pt, footer-descent: 0pt,
    header: context {
      let p = counter(page).get().first()
      if p == 1 {
        place(top + left, dy: 42.6pt, block(width: 100%)[
          #set text(size: 7.97pt)
          Journal of Machine Learning Research#h(.5em)
          #if not review and volume != none [#volume (#year) 1–#counter(page).final().first()]
          #h(1fr)#if not review [#history]
        ])
      } else {
        place(top + center, dy: 41.2pt, text(font: caps, size: 9.963pt, features: ("smcp",),
          if calc.even(p) { byline } else { short }))
      }
    },
    footer: context {
      if counter(page).get().first() == 1 {
        if not review and not anonymous and year != none {
          place(top + left, dy: 24.5pt, block(width: 100%)[
            #set text(size: 7.97pt)
            #set par(leading: 4pt)
            © #year #names.join(", ", last: " and ").\
            License: #link("https://creativecommons.org/licenses/by/4.0/")[CC BY 4.0]
            #if article-url != none [ · #link(article-url)]
          ])
        }
      } else {
        place(top + center, dy: 22.5pt, counter(page).display())
      }
    },
  )
  set math.equation(numbering: "(1)")
  // Keep the default equation tag in the text face, with math glyphs unchanged.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  show math.equation.where(block: true): set block(above: 19.2pt, below: 18pt)
  show figure.where(kind: table): set block(above: 27pt, below: 36pt)
  show figure.where(kind: image): set figure(placement: top)
  set heading(numbering: "1.1")
  show heading: set text(size: 10.91pt, weight: "bold", hyphenate: false)
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading: set block(above: 16.4pt, below: 14.9pt, sticky: true)
  show heading.where(level: 1): set text(font: display, size: 11.955pt)
  show heading.where(level: 1): set block(above: 26.2pt, below: 16.4pt)
  show heading.where(level: 3): set text(font: caps, weight: "regular", features: ("smcp",))
  show footnote.entry: set text(size: 8.966pt)
  show figure: set par(spacing: 2pt)
  set figure.caption(separator: [: ])
  set figure(gap: 16pt)
  show bibliography: set par(first-line-indent: 0pt, spacing: 11pt)

  block(width: 100%, inset: (top: 12.2pt), below: 11.5pt, {
    set par(justify: false, first-line-indent: 0pt, leading: 8.2pt, spacing: 0pt)
    align(center, text(font: display, size: 14.346pt, weight: "bold", hyphenate: false, title))
    v(23.7pt)
    set par(leading: 5.18pt)
    if anonymous {
      strong[Anonymous authors]
    } else {
      for (i, a) in authors.enumerate() {
        if i > 0 { v(12pt) }
        [*#a.name*#h(1fr)#text(font: caps, size: 9.963pt, features: ("smcp",), a.email)\
          #text(size: 9.963pt, style: "italic", a.affiliation)]
      }
    }
    if not anonymous and editor != none {
      v(29.9pt)
      text(size: 9.963pt)[*Editor:* #if review or editor == auto [Unassigned] else [#editor]]
    }
    v(28.9pt)
    align(center, text(font: display, size: 11.955pt, weight: "bold")[Abstract])
  })
  pad(bottom: 17pt, x: 19.93pt, {
    set text(size: 9.963pt)
    set par(leading: 5.18pt, first-line-indent: 0pt)
    abstract
    if keywords.len() > 0 {
      v(.3pt)
      [*Keywords:* #keywords.join(", ")]
    }
  })
  // Keep first-page floats below the title and abstract. Within this single
  // column a column break has the effect of a physical page break.
  show pagebreak: it => colbreak(weak: it.weak)
  columns(1, body)
}
