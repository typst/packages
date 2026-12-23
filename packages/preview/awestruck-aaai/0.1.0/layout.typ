// AAAI Press layout used by AAAI-27 and ICAPS-27.
// Typesetting dimensions use PDF points (1/72 in). TeX's 10 pt is 9.963 pt.
#let bib-style = read("references.csl", encoding: none)
#let review-notice = [
  This anonymous manuscript is intended exclusively for peer review.
  Do not distribute it, cite it, or share it publicly. If the paper is accepted,
  its final version will include the copyright notice and publication details.
]
#let publication-notice = [
  Named draft for layout review. Confirm the copyright holder and publication terms before inserting the authorized rights notice.
]

#let byline(authors, review) = {
  let affiliations = authors.map(a => a.at("affiliation", default: "")).filter(a => a != "").dedup()
  let mark(value) = if affiliations.len() > 1 and value != "" {
    text(weight: "regular", super(str(affiliations.position(a => a == value) + 1)))
  }
  set text(size: 11.955pt)
  set par(leading: 5.815pt, spacing: 0pt)
  if review {
    strong[Anonymous submission]
  } else {
    strong(authors.map(a => [#a.name#mark(a.at("affiliation", default: ""))]).join([, ]))
    let institutions = affiliations.map(a => [#mark(a)#a])
    let emails = authors.map(a => a.at("email", default: "")).filter(e => e != "")
    set text(size: 9.963pt)
    set par(leading: 4.185pt)
    if institutions.len() > 0 {
      v(9.6pt)
      institutions.join(linebreak())
    }
    if emails.len() > 0 {
      v(4.185pt)
      emails.join(", ")
    }
  }
}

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
        show heading: set block(above: 7.1pt)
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
  serif: ("TeXGyreTermesX", "TeX Gyre Termes", "Times New Roman", "Liberation Serif", "Libertinus Serif"),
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

// AAAI Press leaves headings unnumbered unless the author enables numbering.
#let appendix(body) = context {
  counter(heading).update(0)
  let numbered = heading.numbering != none
  set heading(numbering: if numbered { "A.1" }, supplement: [Appendix])
  manuscript(body)
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  font: families("serif", system: "Times New Roman"),
  notice: auto,
  body,
) = {
  set bibliography(style: bib-style)
  set document(
    title: title,
    author: if review { () } else { authors.map(a => a.name) },
    keywords: if review { () } else { keywords },
  )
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
  show math.equation.where(block: true): set block(above: 7.8pt, below: 5.68pt)
  set footnote.entry(separator: line(length: 59.78pt, stroke: 0.4pt), clearance: 8pt, indent: 11.1pt, gap: 3.86pt)
  show footnote.entry: set text(size: 8.966pt)
  show footnote.entry: set par(leading: 3.866pt)
  set figure(gap: 11.1pt)
  show table: set text(top-edge: 0.52em)
  show table: set par(leading: 5.78pt)
  show figure.where(kind: image): set figure(gap: 7pt)
  show figure.where(kind: image): set place(clearance: 20pt)
  show figure: set block(above: 10pt, below: 18pt)
  show figure.where(kind: table): set block(above: 8.8pt, below: 17.7pt)
  show figure: set par(spacing: 0pt)
  show figure: it => {
    show grid: set block(spacing: 2.05pt)
    it
  }
  show figure.caption: set align(left)
  show figure.caption: set par(justify: true)
  show figure.caption: set figure.caption(position: bottom, separator: [: ])
  show figure.caption: set text(size: 9.963pt)
  show figure.caption: set par(leading: 4.185pt)
  show link: it => it.body
  show bibliography: set par(spacing: 6.7pt)
  show heading: set block(above: 14.4pt, below: 6.72pt)
  show heading.where(level: 2): set block(above: 13.0pt)
  show heading.where(level: 1): set par(justify: false)
  show heading.where(level: 2): set par(justify: false)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(size: 10.909pt)
  show heading: it => if it.level <= 2 and it.numbering != none {
    block(sticky: true, width: 100%)[
      #text(weight: "bold")[#context counter(heading).display(it.numbering)#h(1em)#it.body]
    ]
  } else { it }
  show heading.where(level: 3): set heading(numbering: none)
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
    let names = block(width: 7in, spacing: 0pt, byline(authors, review))
    let free = 162pt - 41.94pt - measure(headline).height - measure(names).height
    let gap = (if review { 12.5pt } else { 13.62pt }) + calc.max(0pt, free - 28pt) * (0.5 / 2.75)
    block(width: 7in, height: 162pt + calc.max(0pt, 28pt - free), breakable: false)[
      #v(41.94pt)
      #headline
      #v(gap)
      #names
    ]
  })

  // A bottom float reserves space in column one, including around other floats.
  if notice != none {
    place(bottom + left, float: true, clearance: 5pt, block(width: 100%)[
      #set text(size: 8.966pt)
      #set par(leading: 3.866pt, first-line-indent: 0pt)
      #line(length: 59.78pt, stroke: 0.4pt)
      #v(1.4pt)
      #if notice != auto { notice } else if review { review-notice } else { publication-notice }
    ])
  }

  if abstract != [] and abstract != none {
    block(width: 100%, above: 0pt, below: 18.38pt, inset: (x: 9.963pt))[
      #align(center)[*Abstract*]
      #v(5.92pt)
      #set text(size: 8.966pt)
      #set par(leading: 3.866pt, first-line-indent: 0pt)
      #abstract
    ]
  }
  manuscript(body)
}
