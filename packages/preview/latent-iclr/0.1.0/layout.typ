// ICLR 2027. The review ruler is a fixed page overlay in the official style.
#let bib-style = read("iclr.csl", encoding: none)
// The PostScript Times small caps use 80% capitals with 0.025em
// side bearings. Restore kerning where the size changes inside a word.
#let caps(body) = {
  set text(spacing: 100%)
  show regex("[A-Za-z]+"): word => context {
    let prior = ""
    for run in word.text.matches(regex("[A-Z]+|[a-z]+")) {
      let letters = upper(run.text)
      if prior != "" {
        let pair = prior + letters.first()
        let kern = measure(pair).width - measure(text(kerning: false, pair)).width
        // Termes uses tighter side bearings but smaller pair adjustments
        // than the Times small-cap virtual font. Limit negative spacing
        // for typefaces with stronger kerning.
        h(calc.max(-.1em.to-absolute(), kern * 1.8))
      }
      let small = letters != run.text
      h(.025em)
      text(size: if small { .8em } else { 1em },
        tracking: if small { .0625em } else { .05em }, letters)
      h(.025em)
      prior = letters.last()
    }
  }
  body
}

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

#let appendix(body) = {
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  // The natural section skips in the LaTeX sample, without page stretching.
  show heading.where(level: 1, numbering: "A.1"): set block(above: 20.76pt, below: 16.89pt)
  show heading.where(level: 2, numbering: "A.1"): set block(above: 18.22pt, below: 13.75pt)
  show heading.where(level: 3, numbering: "A.1"): set block(above: 16.9pt, below: 12.4pt)
  show heading.where(numbering: "A.1"): it => context {
    let number = counter(heading).display(it.numbering)
    let prefix = text(tracking: .05em, number) + h(1.05em)
    let title = caps(it.body)
    block(sticky: true, par(hanging-indent: measure(prefix).width, prefix + title))
  }
  body
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  font: families("serif", system: "Times New Roman"),
  sans: families("sans", system: "Arial"),
  mono: families("mono", system: "Courier New"),
  body,
) = {
  set document(title: title, keywords: keywords, author: if review { () } else { authors.map(a => a.name) })
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: mono)
  // Cancel the default 0.8em scaling for inline code.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: 4.18pt, spacing: 10.16pt)
  let status = if review [Under review] else [Published]
  set page(
    paper: "us-letter", margin: (x: 1.5in, top: 81.6pt, bottom: 62.4pt),
    header-ascent: 0pt, footer-descent: 0pt,
    header: {
      place(top + left, dy: 28.6pt)[#status as a conference paper at ICLR 2027]
      place(top + left, dy: 39.15pt, line(length: 100%, stroke: .4pt))
    },
    footer: context place(top + center, dy: 23.1pt, counter(page).display()),
    background: if review { context {
      let start = 54 * (counter(page).get().first() - 1)
      set text(font: sans, size: 7.97pt, weight: "bold", fill: rgb("#b3b3b3"))
      for i in range(54) {
        let n = str(start + i)
        place(top + left, dx: 73.13pt, dy: 81.78pt + 11.955pt * i, "0" * calc.max(0, 3 - n.len()) + n)
      }
    } },
  )
  set math.equation(numbering: "(1)")
  // Keep the default equation tag in the text face, with math glyphs unchanged.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  show math.equation.where(block: true): set block(above: 14.3pt, below: 15pt)
  show cite: set text(hyphenate: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 9.963pt, weight: "regular", hyphenate: false)
  show heading: set par(justify: false)
  show heading: set block(above: 18pt, below: 14.4pt, sticky: true)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set block(above: 22.1pt, below: 18pt)
  show heading: it => block(sticky: true, {
    if it.numbering != none {
      counter(heading).display(it.numbering)
      h(1.08em)
    }
    caps(it.body)
  })
  set footnote.entry(separator: line(length: 144pt, stroke: .4pt))
  show footnote.entry: set text(size: 8.966pt)
  show figure: set par(spacing: 2pt)
  set figure.caption(separator: [: ])
  set figure(gap: 9pt)
  show figure.where(kind: table): set block(above: 24pt, below: 12.2pt)
  show table: set text(top-edge: 0.5em)
  show figure.where(kind: table): set figure(gap: 3.5pt)
  show figure.where(kind: table): set figure.caption(position: top)

  block(width: 100%, below: 18.7pt, {
    set par(justify: false, leading: 8.2pt, spacing: 0pt)
    text(size: 17.215pt, hyphenate: false, caps(title))
    v(24.3pt)
    set par(leading: 4.18pt)
    pad(x: 6pt, if review {
      [*Anonymous authors* \ Paper under double-blind review]
    } else if authors.len() > 0 {
      grid(columns: (1fr,) * calc.min(2, authors.len()), gutter: 10pt,
        ..authors.map(a => [
          *#a.name* \ #a.affiliation
          #if a.email != "" { linebreak() + text(font: mono, size: 8.966pt, a.email) }
        ]))
    })
    v(33.1pt)
    align(center, text(size: 11.955pt, caps[Abstract]))
  })
  pad(bottom: 18.7pt, x: 36pt, abstract)
  // Keep first-page floats below the title and abstract. Within this single
  // column a column break has the effect of a physical page break.
  show pagebreak: it => colbreak(weak: it.weak)
  // Allow for the wider sentence spaces in TeX prose.
  set text(spacing: 110%) if font == "Times New Roman" or font == font-order.serif
  columns(1, body)
}
