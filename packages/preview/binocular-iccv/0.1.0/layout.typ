// ICCV 2025. Dimensions in PDF points unless an inch unit is explicit.
#let bib-style = read("cvf.csl", encoding: none)
#let link-color = rgb("#367dbd")
#let review-color = rgb("#8080ff")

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

// Natural heading skips in the kit, before two-column page stretching.
#let backmatter(body) = {
  show heading.where(level: 1): set block(above: 15.54pt, below: 11.95pt)
  show heading.where(level: 2): set block(above: 12.26pt, below: 9.96pt)
  body
}

#let appendix(body) = {
  counter(heading).update(0)
  set heading(numbering: "A.1.", supplement: [Appendix])
  backmatter(body)
}

// The kit's supplementary title spans both columns without a byline.
#let supplementary(body) = {
  pagebreak(weak: true)
  place(top + center, scope: "parent", float: true, clearance: 19.05pt, block(width: 100%)[
    #set align(center)
    #set par(justify: false, first-line-indent: 0pt, leading: 7.89pt)
    #set par.line(numbering: none)
    #set text(size: 14.346pt, spacing: 100%, tracking: 0pt, kerning: true)
    #v(-3.16pt)
    #context text(weight: "bold", document.title)
    #v(7.89pt)
    Supplementary Material
  ])
  backmatter(body)
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  serif: families("serif", system: "Times New Roman"),
  sans: families("sans", system: "Arial"),
  mono: families("mono", system: "Courier New"),
  backrefs: true,
  body,
) = {
  set document(
    title: title,
    author: if review { () } else { authors.map(a => a.name) },
    keywords: if review { () } else { keywords },
  )
  set text(font: serif, size: 9.963pt, lang: "en", top-edge: .7em, bottom-edge: 0pt)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: mono)
  // Undo Typst's 0.8 scale for inline code, including code inside footnotes.
  show raw.where(block: false): set text(size: 1.25em)
  set text(overhang: false)
  set par(leading: .5em, spacing: .5em, justify: true, first-line-indent: 12pt)
  set columns(gutter: .3125in)
  let marks = {
    set text(font: sans, fill: review-color, size: 8.966pt)
    set par(justify: false)
    for x in (29.75pt, 577.5pt) {
      place(top + left, dx: x - 27pt, dy: 16pt, block(width: 54pt, align(center)[ICCV\ \##paper-id]))
    }
    place(top + center, dy: 38.4pt, text(size: 7.970pt, weight: "bold")[
      ICCV 2025 Submission \##paper-id. CONFIDENTIAL REVIEW COPY. DO NOT DISTRIBUTE.
    ])
  }
  set page(
    paper: "us-letter", columns: 2,
    margin: (x: .8125in, top: 75pt, bottom: 1.125in),
    background: if review { marks },
    footer-descent: 23pt,
    footer: if review { context align(center, counter(page).display()) },
  )
  set heading(numbering: "1.1.")
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading: set text(weight: "bold", hyphenate: false)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 2): set text(size: 10.959pt)
  show heading.where(level: 3): set text(size: 9.963pt)
  show heading.where(level: 1): set block(above: 15.75pt, below: 12.05pt)
  show heading.where(level: 2): set block(above: 13pt, below: 10pt)
  show heading.where(level: 3): set block(above: 11pt, below: 8pt)
  show heading: it => block(sticky: true)[
    #if it.numbering != none { counter(heading).display(it.numbering) + h(.25em) }#it.body
  ]
  show link: set text(fill: link-color)
  show ref: set text(fill: link-color)
  show cite: set text(fill: link-color)
  // Keep the outer margins out of charts, legends and other nested blocks.
  show figure.where(placement: none): it => {
    v(if it.kind == table { 20.8pt } else { 12pt }, weak: true)
    it
    v(if it.kind == image { 19pt } else { 12pt }, weak: true)
  }
  show figure: set par.line(numbering: none)
  show figure.caption: set text(size: 8.966pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.7pt)
  set figure.caption(separator: [. ])
  // Center single-line captions and justify longer ones.
  show figure.caption: it => layout(size => {
    let caption = it
    if measure(caption).width > size.width {
      set par(justify: true, first-line-indent: 0pt)
      align(left, caption)
    } else {
      align(center, caption)
    }
  })
  set figure(gap: 10pt)
  show table: set text(top-edge: 0.6em)
  show figure.where(kind: table): set figure(gap: 13pt)
  show figure.where(kind: table): set figure.caption(position: top)
  // The local CSL appends a key marker to each entry. Both @key and
  // explicit #cite calls produce cite locations. Link once per printed page.
  show bibliography: it => {
    show regex("⋮[^⋮]+⋮"): token => context {
      let key = label(token.text.trim("⋮"))
      let citations = query(cite.where(key: key)).filter(c => c.form != none)
      let pages = (:)
      for c in citations {
        let location = c.location()
        let number = str(counter(page).at(location).first())
        if number not in pages { pages.insert(number, location) }
      }
      if backrefs and pages.len() > 0 {
        h(.3em)
        text(fill: link-color, pages.pairs().map(((n, dest)) => link(dest, n)).join([, ]))
      }
    }
    it
  }
  show bibliography: set text(size: 8.966pt)
  show bibliography: set par(leading: 4.7pt, spacing: 5.7pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 7.970pt)
  set math.equation(numbering: "(1)")
  // Keep equation tags in the body face and preserve reference numbering.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: serif)
    it
  }
  show math.equation.where(block: true): set block(above: 12pt, below: 13pt)
  show figure.where(kind: image): set figure(gap: 6pt)
  show figure.where(kind: image): set par(spacing: 2.1pt)

  place(top + center, scope: "parent", float: true, clearance: 32.78pt, block(width: 100%)[
    #set align(center)
    #set par(justify: false, first-line-indent: 0pt, leading: 6.9pt)
    #v(31.85pt)
    #text(size: 14.346pt, weight: "bold", title)
    #v(22.3pt)
    #set text(size: 11.955pt)
    #if review {
      [Anonymous ICCV submission]
      v(14.5pt)
      [Paper ID #paper-id]
    } else if authors.len() > 0 {
      set par(leading: 5.6pt)
      for row in authors.chunks(2) {
        grid(
          columns: (1fr,) * row.len(), gutter: 10pt,
          ..row.map(a => [
            #a.name
            #if a.affiliation != "" { linebreak() + a.affiliation }
            #if a.email != "" { linebreak() + text(font: mono, size: 8.966pt, a.email) }
          ]),
        )
      }
    }
  ])

  if abstract != none and abstract != [] {
    align(center, text(size: 11.955pt, weight: "bold")[Abstract])
    v(11.04pt)
  }
  set par.line(
    // The two outer margins in the kit have slightly different offsets.
    numbering: n => move(dx: -1.64pt,
      text(font: sans, size: 7.970pt, weight: "bold", fill: review-color,
        "0" * calc.max(0, 3 - str(n).len()) + str(n))),
    number-clearance: 19.56pt,
  ) if review
  if abstract != none and abstract != [] {
    block(below: 27.85pt, text(style: "italic", abstract))
  }
  // Approximate the kit’s word spacing in justified Times text.
  set text(spacing: 110%, kerning: false, tracking: .0015em) if (
    serif == "Times New Roman" or serif == font-order.serif
  )
  body
}
