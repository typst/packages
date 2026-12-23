// COLT 2026. The published class loads the 11 pt PMLR body style,
// even though the sample passes a 12pt option to the outer COLT class.
#let bib-style = read("references.csl", encoding: none)

// Simulate small caps when the installed Times face lacks the OpenType feature.
#let capitals(body) = {
  // The PMLR small caps have wider letterspacing than scaled capitals.
  set text(tracking: .07em)
  show regex("[a-z]+"): it => text(size: 0.8em, upper(it.text))
  body
}

#let theorem(kind: "Theorem", title: none, body) = {
  let sequence = counter("colt-theorem")
  sequence.step()
  block(spacing: 12pt)[
    *#kind #context sequence.display()#if title != none [ (#title)]*
    #emph(body)
  ]
}

#let proof(body) = block(spacing: 12pt)[
  *Proof* #body #h(1fr)#box(square(size: 0.65em, fill: black))
]

// Initials for the copyright line. Supply a custom value for compound surnames.
#let credit(author) = {
  let words = author.name.split()
  if words.len() <= 1 { return author.name }
  words.slice(0, -1).map(word => word.first() + ".").join(" ") + " " + words.last()
}

// Use a short text fragment if an explicit running title was omitted.
#let title-fragment(value) = {
  if type(value) == str { value }
  else if type(value) != content { "" }
  else if value.has("text") { value.text }
  else if value.has("children") { value.children.map(title-fragment).join() }
  else if value.has("body") { title-fragment(value.body) }
  else { " " }
}

#let ordinal(n) = {
  let suffix = if (11, 12, 13).contains(calc.rem(n, 100)) { "th" }
    else { ("th", "st", "nd", "rd").at(calc.rem(n, 10), default: "th") }
  str(n) + suffix
}

// Match LaTeX's reduced gap for consecutive headings and indentation after
// displays. Descend only through plain sequences, leaving custom blocks intact.
#let manuscript(body) = {
  if body.func() != [].func() { return body }
  let previous = none
  let new-par = false
  for node in body.children {
    let kind = node.func()
    if kind == parbreak or kind == [ ].func() {
      node
      if kind == parbreak { new-par = true }
      continue
    }
    if previous == "display" and new-par and kind in (text, strong, emph, cite, ref) {
      h(16.94pt)
    }
    new-par = false
    if kind == heading {
      if previous == "heading" {
        show heading: set block(above: 13.33pt)
        node
      } else {
        node
      }
      previous = "heading"
    } else {
      if kind == [].func() { manuscript(node) } else { node }
      let figure-block = kind == figure and node.at("placement", default: none) == none
      let equation = kind == math.equation and node.at("block", default: false)
      previous = if figure-block or equation { "display" }
    }
  }
}

// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Nimbus Roman", "TeX Gyre Termes", "Times New Roman", "Liberation Serif", "Libertinus Serif"),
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
  set heading(numbering: "A.1.", supplement: [Appendix])
  // The natural section skips in the LaTeX sample, without page stretching.
  show heading.where(level: 1, numbering: "A.1."): set block(above: 23.10pt, below: 13.33pt)
  show heading.where(level: 2, numbering: "A.1."): set block(above: 20.54pt, below: 11.89pt)
  show heading.where(numbering: "A.1."): it => context {
    // Only top-level titles carry the prefix. Keep it out of the reference number.
    let number = counter(heading).display(it.numbering)
    let prefix = if it.level == 1 {
      [Appendix#h(.225em)#number#h(.5em)]
    } else if it.level == 3 {
      text(tracking: .05em, number) + h(.575em)
    } else { number + h(.5em) }
    let title = if it.level == 3 { capitals(it.body) } else { it.body }
    block(sticky: true, par(hanging-indent: measure(prefix).width, prefix + title))
  }
  body
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  font: families("serif", system: "Times New Roman"),
  year: 2026, volume: auto, editors: auto,
  running-authors: auto, copyright-authors: auto,
  body,
) = {
  let names = authors.map(a => a.name)
  let surnames = names.map(name => name.split().last())
  let short-authors = if running-authors == auto { surnames.join(" ") } else { running-authors }
  let credits = if copyright-authors == auto {
    authors.map(credit).join(", ", last: " & ")
  } else { copyright-authors }
  let short-title = if running-title == none { title } else { running-title }
  let vol = if volume != auto { volume } else if year == 2026 { 336 }
  let editors = if editors != auto { editors } else if year == 2026 {
    [Steve Hanneke and Tor Lattimore]
  }

  set bibliography(style: bib-style)
  set document(title: title, author: if review { () } else { names })
  set text(font: font, lang: "en", size: 10.909pt, top-edge: 0.68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Match inline \texttt at the surrounding size, undoing Typst's 80% scaling.
  show raw.where(block: false): set text(size: 1.25em)
  set page(
    paper: "us-letter",
    margin: (x: 1.25in, top: 94.4pt, bottom: 89.14pt),
    header-ascent: 46.44pt, footer-descent: 24.47pt,
    header: context {
      let n = counter(page).get().first()
      if n == 1 {
        set text(size: 7.97pt)
        let last = counter(page).final().first()
        let page-link(n) = link((page: n, x: 0pt, y: 0pt), text(fill: rgb("#0000ff"), str(n)))
        [Proceedings of Machine Learning Research#if vol != none [ vol #vol:] else [ ]#box[#page-link(1)–#page-link(last), #year]]
        h(1fr)
        [#ordinal(year - 1987) Annual Conference on Learning Theory]
      } else {
        set text(size: 9.963pt)
        let label = if calc.odd(n) { short-title } else if not review { short-authors }
        if label != none {
          let running = capitals(label)
          if measure(running).width <= 6in {
            align(center, running)
          } else if calc.odd(n) {
            let words = title-fragment(label).split()
            let phrase = ""
            for word in words {
              let next = (phrase + " " + word).trim()
              if measure(capitals(next + "…")).width > 6in { break }
              phrase = next
            }
            align(center, capitals(phrase + "…"))
          } else if surnames.len() > 0 {
            align(center, capitals[#surnames.first() et al.])
          }
        }
      }
    },
    footer: context {
      if counter(page).get().first() == 1 {
        set text(size: 7.97pt)
        [© #year]
        if not review and names.len() > 0 {
          let by = if measure([© #year #credits.]).width > 6in { [#credit(authors.first()) _et al._] } else { credits }
          [ #by.]
        }
      } else {
        align(center, text(size: 9.963pt, counter(page).display()))
      }
    },
  )
  set par(justify: true, first-line-indent: 16.94pt, leading: 6.13pt, spacing: 6.13pt)
  set math.equation(numbering: "(1)")
  // TeX uses the surrounding text face for the equation tag.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  show math.equation.where(block: true): set block(above: 5pt, below: 10pt)
  show ref: it => {
    show regex("\\b[A-Z](\\.[0-9]+)*\\b|[0-9]+"): set text(fill: rgb("#0000ff"))
    it
  }
  set footnote.entry(separator: line(length: 2.4in, stroke: 0.4pt), clearance: 9pt, gap: 5pt, indent: 0pt)
  show footnote.entry: it => {
    set text(size: 8.966pt)
    set par(leading: 4.86pt, first-line-indent: 0pt)
    let loc = it.note.location()
    grid(columns: (14.94pt, 1fr),
      link(loc, counter(footnote).display(at: loc, "1.")),
      it.note.body,
    )
  }
  show cite: it => {
    set text(fill: rgb("#0000ff"))
    show regex("[();,]"): set text(fill: black)
    it
  }
  show bibliography: set par(spacing: 15.1pt)
  set heading(numbering: "1.1.")
  show heading: set par(justify: false)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set block(above: 22.63pt, below: 13.33pt)
  show heading.where(level: 2): set text(size: 10.909pt)
  show heading.where(level: 2): set block(above: 19.98pt, below: 11.9pt)
  show heading.where(level: 3): set text(size: 10.909pt, weight: "regular")
  show heading.where(level: 3): set block(above: 19.1pt, below: 11.9pt)
  show heading.where(level: 3): it => capitals(it)
  set figure(gap: 10pt)
  show figure: set block(above: 16pt, below: 23pt)
  show figure: set par(spacing: 0pt)
  show figure: it => {
    show grid: set block(spacing: 2.05pt)
    it
  }
  // Give caption descenders room above the first horizontal rule.
  show figure.where(kind: table): set figure(gap: 4.9pt)
  show figure.where(kind: table): set block(above: 29.2pt, below: 18.4pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set figure.caption(separator: [: ])

  {
    set par(first-line-indent: 0pt, spacing: 0pt, justify: false)
    align(center)[
      #set text(size: 14.346pt, weight: "bold", top-edge: 7.42pt)
      #set par(leading: 8.175pt)
      #title
    ]
    v(if review { 14.35pt } else { 29pt })
    if review {
      strong[author names withheld]
    } else {
      for (i, author) in authors.enumerate() {
        if i > 0 { v(13pt) }
        strong(author.name)
        h(1fr)
        text(size: 9.963pt, capitals(author.at("email", default: "")))
        let affiliation = author.at("affiliation", default: "")
        if affiliation != "" {
          v(6.1pt)
          text(size: 9.963pt, style: "italic", affiliation)
        }
      }
    }
    if review or editors != none {
      v(if review { 24.48pt } else { 29.8pt })
      text(size: 9.963pt, if review {
        [*Editor:* Under Review for COLT #year]
      } else { [*Editors:* #editors] })
    }
    v(if review { 23.55pt } else { 29.7pt })
    if abstract != none and abstract != [] {
      align(center, text(size: 11.955pt, weight: "bold")[Abstract])
      v(8.65pt)
    }
    block(inset: (x: 19.93pt), spacing: 0pt)[
      #set text(size: 9.963pt)
      #set par(justify: true, leading: 5.18pt, spacing: 6.43pt)
      #abstract

      #if keywords.len() > 0 [*Keywords:* #keywords.join(", ")]
    ]
  }
  manuscript(body)
}
