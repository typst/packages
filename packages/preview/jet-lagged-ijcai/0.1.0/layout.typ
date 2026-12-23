// IJCAI 2027. See README.md for the official PDF metadata requirement.
#let bib-style = read("ijcai.csl", encoding: none)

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

// Use once before the first appendix. Keep figure, table and equation counters.
#let appendix(body) = {
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  body
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  anonymous: auto, serif: families("serif", system: "Times New Roman"),
  sans: families("sans", system: "Arial"),
  body,
) = {
  let blind = if anonymous == auto { review } else { anonymous }
  // IJCAI keeps the title and names out of PDF metadata in both modes.
  set document(
    title: none, author: (),
    keywords: if review or blind { () } else { keywords },
  )
  set text(font: serif, size: 9.963pt, lang: "en", top-edge: .7em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Undo Typst's 0.8 scale for inline code, including code inside footnotes.
  show raw.where(block: false): set text(size: 1.25em)
  set par(leading: .4em, spacing: .4em, justify: true, first-line-indent: 1em)
  set page(
    paper: "us-letter", columns: 2,
    margin: (x: .75in, top: 57pt, bottom: 1.25in),
  )
  set columns(gutter: .25in)
  set heading(numbering: "1.1")
  show heading.where(level: 1): set par(justify: false, first-line-indent: 0pt)
  show heading.where(level: 2): set par(justify: false, first-line-indent: 0pt)
  show heading: set text(weight: "bold", hyphenate: false)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 2): set text(size: 10.909pt)
  show heading.where(level: 3): set text(size: 9.963pt)
  show heading.where(level: 3): set heading(numbering: none)
  show heading.where(level: 1): set block(above: 14pt, below: 9.2pt)
  show heading.where(level: 2): set block(above: 12pt, below: 7pt)
  show heading.where(level: 3): set block(above: 10pt, below: 5pt)
  show heading: it => block(sticky: true)[
    #if it.numbering != none { counter(heading).display(it.numbering) + h(1em) }#it.body
  ]
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 4): set text(size: 9.963pt)
  show heading.where(level: 4): it => [#v(8pt)#it.body#h(1em)]
  // Keep the outer margins out of charts, legends and other nested blocks.
  show figure.where(placement: none): it => {
    v(13pt, weak: true)
    it
    v(13pt, weak: true)
  }
  show figure: set par.line(numbering: none)
  show figure.caption: set text(size: 8.966pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.7pt)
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
  set figure(gap: 5pt)
  show bibliography: set par(leading: 4pt, spacing: 8pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 8.966pt)
  set math.equation(numbering: "(1)")
  // Keep equation tags in the body face and preserve reference numbering.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: serif)
    it
  }

  let byline = {
    set text(size: 11.955pt)
    set par(leading: 5.6pt)
    if blind {
      if paper-id != none and paper-id != "" { [*Submission #paper-id*] }
    } else {
      let places = authors.map(a => a.affiliation).dedup()
      let label(i) = if places.len() > 1 { super(str(i + 1)) }
      let names = authors.map(a => strong(a.name) + label(places.position(p => p == a.affiliation)))
      names.join([, ], last: [ and ])
      for (i, institution) in places.enumerate() {
        if institution != "" {
          linebreak()
          label(i)
          institution
        }
      }
      let mail = authors.map(a => a.email).filter(e => e != "")
      if mail.len() > 0 {
        linebreak()
        mail.join([, ])
      }
    }
  }

  // Reserve the kit's 2.25-inch title box, expanding it for long lists.
  place(top + center, scope: "parent", float: true, clearance: 1.6pt, layout(size => {
    set align(center)
    set par(spacing: 0pt, first-line-indent: 0pt, justify: false)
    let name = block(width: 100%, text(size: 14.346pt, weight: "bold", title))
    let names = block(width: 100%, byline)
    let occupied = measure(name, width: size.width).height + measure(names, width: size.width).height
    let height = calc.max(159pt, occupied + 70pt)
    block(width: 100%, height: height)[
      #v(32.85pt)
      #name
      #v((height - occupied - 32.85pt) / 3 + if blind { 4.8pt } else { 0pt })
      #names
    ]
  }))

  if abstract != none and abstract != [] {
    align(center, text(size: 11.955pt, weight: "bold")[Abstract])
    v(7.46pt)
  }
  set par.line(
    numbering: n => move(dx: 1.65pt, text(font: sans, size: 5.978pt, str(n))),
    number-clearance: 11.65pt,
  ) if review
  if abstract != none and abstract != [] {
    block(inset: (x: 20pt), below: 22.8pt, abstract)
  }
  body
}
