// TMLR uses Latin Modern with bold sans-serif display type.
#let bib-style = read("tmlr.csl", encoding: none)
// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Latin Modern Roman", "New Computer Modern"),
  sans: ("Latin Modern Sans", "Arial", "Liberation Sans", "DejaVu Sans Mono"),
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
  show heading.where(level: 1, numbering: "A.1"): set block(above: 20.36pt, below: 17.60pt)
  show heading.where(level: 2, numbering: "A.1"): set block(above: 18.87pt, below: 14.59pt)
  show heading.where(level: 3, numbering: "A.1"): set block(above: 17.59pt, below: 13.31pt)
  show heading.where(numbering: "A.1"): it => context {
    let prefix = counter(heading).display(it.numbering) + h(1.1em)
    block(sticky: true, par(hanging-indent: measure(prefix).width, prefix + it.body))
  }
  body
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  publication-date: none, openreview: none, preprint: false,
  font: families("serif"),
  sans: families("sans"),
  body,
) = {
  let anonymous = review and not preprint
  // A named proof alone does not establish publication.
  let date = if type(publication-date) == str { publication-date.trim() } else { publication-date }
  let published = not review and not preprint and date not in (none, "", [])
  set document(title: title, keywords: keywords, author: if anonymous { () } else { authors.map(a => a.name) })
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Match inline \texttt at the surrounding size, undoing Typst's 80% scaling.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: 5.18pt, spacing: 11.16pt)
  let status = if anonymous { [Under review as submission to TMLR] } else if published {
    [Published in Transactions on Machine Learning Research (#date)]
  }
  set page(
    paper: "us-letter", margin: (x: 1in, top: 81.9pt, bottom: 62.1pt),
    header-ascent: 0pt, footer-descent: 0pt,
    header: {
      place(top + left, dy: 28.6pt, status)
      place(top + left, dy: 39.15pt, line(length: 100%, stroke: .4pt))
    },
    footer: context place(top + center, dy: 23.1pt, counter(page).display()),
  )
  set math.equation(numbering: "(1)")
  // TeX uses the surrounding text face for the equation tag.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  show math.equation.where(block: true): set block(above: 4.3pt, below: 12.6pt)
  show cite: set text(hyphenate: false)
  set heading(numbering: "1.1")
  show heading: set text(font: sans, size: 9.963pt, weight: "bold", hyphenate: false)
  show heading: set par(justify: false)
  show heading: set block(above: 17.6pt, below: 14.7pt, sticky: true)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set block(above: 20.5pt, below: 17.6pt)
  show heading: it => block(sticky: true, {
    if it.numbering != none {
      counter(heading).display(it.numbering)
      h(1em)
    }
    it.body
  })
  set footnote.entry(separator: line(length: 144pt, stroke: .4pt))
  show footnote.entry: set text(size: 8pt)
  show figure: set par(spacing: 2pt)
  set figure.caption(separator: [: ])
  set figure(gap: 10pt)
  // Give caption descenders room above the first horizontal rule.
  show figure.where(kind: table): set figure(gap: 4.5pt)
  show figure.where(kind: table): set block(above: 20.7pt, below: 11.6pt)
  show figure.where(kind: table): set figure.caption(position: top)

  block(width: 100%, below: 22.32pt, {
    set par(justify: false, leading: 10.2pt, spacing: 0pt)
    text(font: sans, weight: "bold", size: 17.215pt, top-edge: .692em, hyphenate: false, title)
    v(32.76pt)
    set par(leading: 5.18pt)
    if anonymous {
      [*Anonymous authors \ Paper under double-blind review*]
    } else {
      for (i, a) in authors.enumerate() {
        if i > 0 { v(13.2pt) }
        [*#a.name*#h(1fr)#text(size: 9pt, style: "italic", a.email)\
          #text(size: 9pt, style: "italic", a.affiliation)]
      }
      if published and openreview != none {
        v(18pt)
        [*Reviewed on OpenReview:* #link(openreview)]
      }
    }
    v(32.76pt)
    align(center, text(font: sans, size: 11.955pt, weight: "bold")[Abstract])
  })
  pad(bottom: 18.4pt, x: 36pt, abstract)
  // Keep first-page floats below the title and abstract. Within this single
  // column a column break has the effect of a physical page break.
  show pagebreak: it => colbreak(weak: it.weak)
  columns(1, body)
}
