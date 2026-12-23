// KR 2026, based on the published KR author kit.
// Typesetting dimensions use PDF points (1/72 in). TeX's 10 pt is 9.963 pt.
#let bib-style = read("references.csl", encoding: none)

#let byline(authors, review, keywords) = {
  let affiliations = authors.map(a => a.at("affiliation", default: "")).filter(a => a != "").dedup()
  let mark(value) = if affiliations.len() > 1 and value != "" {
    text(weight: "regular", super(str(affiliations.position(a => a == value) + 1)))
  }
  set text(size: 11.955pt)
  set par(leading: 5.815pt, spacing: 0pt)
  if review {
    strong(keywords.join(", "))
  } else {
    strong(authors.map(a => [#a.name#mark(a.at("affiliation", default: ""))]).join([, ]))
    let institutions = affiliations.map(a => [#mark(a)#a])
    let emails = authors.map(a => a.at("email", default: "")).filter(e => e != "")
    if institutions.len() > 0 {
      v(9.4pt)
      institutions.join(linebreak())
    }
    if emails.len() > 0 {
      v(6.4pt)
      emails.join(", ")
    }
  }
}

#let theorem(kind: "Theorem", title: none, body) = {
  let sequence = counter("kr-" + kind)
  sequence.step()
  block(spacing: 7.2pt)[
    *#kind #context sequence.display()*#if title != none [ (#title)]. #emph(body)
  ]
}

#let proof(body) = block(spacing: 7.2pt)[
  _Proof._ #body #h(1fr)#box(square(size: 0.75em, stroke: 0.4pt))
]

// Use this for a third-level heading that shares a line with its paragraph.
#let run-in(title, body) = block(above: 10.2pt, below: 4.185pt)[
  #strong(title)#h(1em)#body
]

// Match LaTeX's reduced gap for consecutive headings and indentation after
// displays. Descend only through plain sequences, leaving custom blocks intact.
#let manuscript(body) = {
  if body.func() != [].func() { return body }
  let previous = none
  let new-par = false
  for node in body.children {
    let kind = node.func()
    if kind == parbreak or kind == [ ].func() {
      if previous != "run-in" { node }
      if kind == parbreak { new-par = true }
      continue
    }
    if previous == "display" and new-par and kind in (text, strong, emph, cite, ref) {
      h(9.963pt)
    }
    new-par = false
    if kind == heading {
      if previous == "heading" {
        show heading: set block(above: 7.35pt)
        node
      } else {
        node
      }
      previous = if node.at("level", default: auto) == 3 or node.at("depth", default: 1) == 3 {
        "run-in"
      } else { "heading" }
    } else {
      if kind == [].func() { manuscript(node) }
      else if kind == figure and node.body.func() != table and not node.has("placement") {
        // Avoid floating an early illustration above the abstract.
        context {
          let pos = here().position()
          set figure(placement: if pos.page == 1 and pos.x < 306pt { none } else { top })
          node
        }
      } else { node }
      let table-block = kind == figure and node.body.func() == table and node.at("placement", default: none) == none
      let equation = kind == math.equation and node.at("block", default: false)
      previous = if table-block or equation { "display" }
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

// Use once before the first appendix. Keep figure, table and equation counters.
#let appendix(body) = {
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  manuscript(body)
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  font: families("serif", system: "Times New Roman"),
  body,
) = {
  set bibliography(style: bib-style)
  set document(title: title, author: if review { () } else { authors.map(a => a.name) })
  // A 7 × 9 in area, with the first baseline 9.963 pt from its top.
  set page(paper: "us-letter", columns: 2, margin: (x: 54pt, top: 57.188pt, bottom: 90pt))
  set columns(gutter: 0.375in)
  set text(font: font, lang: "en", size: 9.963pt, top-edge: 0.68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Undo Typst's 0.8 scale for inline code, including code inside footnotes.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: 4.185pt, spacing: 4.185pt, first-line-indent: 9.963pt)
  set list(indent: 4pt, body-indent: 5pt, spacing: 4pt)
  set enum(body-indent: 5pt, spacing: 4pt)
  set math.equation(numbering: "(1)")
  // Keep equation tags in the body face and preserve reference numbering.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  show math.equation.where(block: true): set block(spacing: 10pt)
  set footnote.entry(separator: line(length: 59.78pt, stroke: 0.4pt), clearance: 8pt, indent: 11.1pt, gap: 3.86pt)
  show footnote.entry: set text(size: 8.966pt)
  show footnote.entry: set par(leading: 3.866pt)
  set figure(gap: 11.1pt)
  show table: set text(top-edge: 0.52em)
  show table: set par(leading: 5.78pt)
  show figure.where(kind: image): set figure(gap: 7pt)
  show figure.where(kind: image): set place(clearance: 20pt)
  show figure: set block(above: 13pt, below: 20pt)
  show figure: set par(spacing: 0pt)
  show figure: it => {
    show grid: set block(spacing: 2.05pt)
    it
  }
  show figure.caption: set align(left)
  show figure.caption: set par(justify: true)
  show figure.caption: set figure.caption(position: bottom, separator: [: ])
  show figure.caption: set text(size: 8.966pt)
  show figure.caption: set par(leading: 3.866pt)
  set heading(numbering: "1.1")
  show heading.where(level: 3): set heading(numbering: none)
  show bibliography: set par(spacing: 6.8pt)
  show heading: set block(above: 14.6pt, below: 7.1pt)
  show heading.where(level: 2): set block(above: 13.2pt)
  show heading.where(level: 1): set par(justify: false)
  show heading.where(level: 2): set par(justify: false)
  show heading: it => if it.level <= 2 and it.numbering != none {
    block(sticky: true, width: 100%)[
      #text(weight: "bold")[#context counter(heading).display(it.numbering)#h(1em)#it.body]
    ]
  } else { it }
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(size: 10.909pt)
  show heading.where(level: 3): it => {
    block(height: 0pt, sticky: true, above: 10.2pt, below: 0pt)[]
    text(size: 9.963pt, weight: "bold", it.body)
    h(1em)
  }

  // Reserve the minimum title area, allowing long author lists to expand it.
  place(top + center, scope: "parent", float: true, clearance: 0pt, context {
    set par(justify: false, first-line-indent: 0pt)
    let headline = block(width: 7in, spacing: 0pt)[
      #set text(size: 14.346pt, weight: "bold")
      #set par(leading: 6.185pt)
      #title
    ]
    let names = block(width: 7in, spacing: 0pt, byline(authors, review, keywords))
    let free = 162pt - 32.94pt - measure(headline).height - measure(names).height
    let gap = 15.2pt + calc.max(0pt, free - 36pt) / 3
    block(width: 7in, height: 162pt + calc.max(0pt, 36pt - free), breakable: false)[
      #v(32.94pt)
      #headline
      #v(gap)
      #names
    ]
  })

  if abstract != [] and abstract != none {
    block(width: 100%, above: 0pt, below: 19.42pt, inset: (x: 9.963pt))[
      #align(center)[*Abstract*]
      #v(6.55pt)
      #set text(size: 8.966pt)
      #set par(leading: 3.866pt, first-line-indent: 0pt)
      #abstract
    ]
  }
  manuscript(body)
}
