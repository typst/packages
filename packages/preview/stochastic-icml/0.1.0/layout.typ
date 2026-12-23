// ICML 2027. The template PDF uses a 0.77 in left margin and a 6.75 in block.
#let bib-style = read("icml.csl", encoding: none)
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

#let appendix(columns: 1, body) = {
  assert(columns in (1, 2), message: "Choose one or two appendix columns.")
  pagebreak(weak: true)
  set page(columns: columns)
  // Use the natural skips of the full-width example on an unstretched page.
  show heading.where(level: 1): set block(above: 20.35pt, below: 12.6pt)
  show heading.where(level: 2): set block(above: 18.35pt, below: 11.9pt)
  v(1.83pt)
  counter(heading).update(0)
  set heading(numbering: "A.1.", supplement: [Appendix])
  body
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  stretch-abstract: auto, volume: none, font: families("serif", system: "Times New Roman"), corresponding: 0,
  body,
) = {
  set document(title: title, keywords: keywords, author: if review { () } else { authors.map(a => a.name) })
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Undo Typst's 0.8 scale for inline code, including code inside footnotes.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: 5.18pt, spacing: 11.16pt)
  let short = if running-title == none { title } else { running-title }
  set columns(gutter: .25in)
  set page(
    paper: "us-letter", columns: 2,
    margin: (left: .77in, right: .98in, top: 67.05pt, bottom: 76.95pt),
    header-ascent: 0pt, footer-descent: 0pt,
    header: context if counter(page).get().first() > 1 {
      let head = text(size: 8.966pt, weight: "bold", short)
      assert(measure(head).width <= 6.75in, message: "Supply a shorter running-title.")
      place(top + center, dy: 48pt, head)
      place(top + left, dy: 57.6pt, line(length: 100%, stroke: 1pt))
    },
    footer: context place(top + center, dy: 18.15pt, counter(page).display()),
    background: if review { context {
      let start = 55 * (counter(page).get().first() - 1)
      // The review ruler uses normal Times at a pitch of 12 TeX points.
      set text(size: 9.963pt, weight: "regular", fill: rgb("#b3b3b3"))
      for i in range(55) {
        let n = str(start + i)
        place(top + left, dx: 25.55pt, dy: 69.95pt + (12pt * 72 / 72.27) * i, "0" * calc.max(0, 3 - n.len()) + n)
      }
    } },
  )
  set math.equation(numbering: "(1)")
  // The kit's equation tags use Times. Preserve string numbering for refs.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  show math.equation.where(block: true): set block(above: 15.9pt, below: 14pt)
  set heading(numbering: "1.1.")
  show heading: set text(size: 9.963pt, weight: "bold", hyphenate: false)
  show heading: set par(justify: false)
  show heading: set block(above: 12.6pt, below: 11.9pt, sticky: true)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set block(above: 19.7pt, below: 12.6pt)
  // The Times small capitals in the kit use half a TeX point of tracking.
  show heading.where(level: 3): set text(weight: "regular", tracking: .498pt)
  show heading.where(level: 3): it => {
    show regex("[a-z]+"): w => text(size: .8em, upper(w.text))
    it
  }
  set footnote.entry(separator: line(length: 57.6pt, stroke: .4pt))
  show footnote: set super(typographic: false, size: 6.974pt, baseline: -3.615pt)
  show footnote.entry: set super(typographic: false, size: 5.978pt, baseline: -3.81pt)
  show footnote.entry: set text(size: 8.966pt)
  show footnote.entry: set par(leading: 3.87pt)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 8.966pt)
  show figure.caption: it => {
    if it.numbering == none or it.supplement == none {
      it
    } else {
      [#emph[#it.supplement #counter(figure.where(kind: it.kind)).display(it.numbering).] #it.body]
    }
  }
  set figure(gap: 9pt)
  show figure: set par(spacing: 2.6pt)
  show figure.where(kind: image): set figure(gap: 2.5pt)
  show figure.where(kind: image): it => {
    if it.placement == none { block(above: 40pt, below: 38pt, it) } else { it }
  }
  show figure.where(kind: table): set figure.caption(position: top)
  show ref: set text(fill: rgb("#001473"))
  show cite: set text(fill: rgb("#001473"))
  show link: set text(fill: rgb("#001473"))

  let affiliations = authors.map(a => a.affiliation).dedup()
  let marker(aff) = super(str(1 + affiliations.position(a => a == aff)))
  place(top + center, scope: "parent", float: true, clearance: 26.45pt, block(width: 100%, {
    set align(center)
    set par(justify: false, leading: 8.17pt, spacing: 0pt)
    v(5pt)
    rect(width: 100%, height: 1pt, fill: black, stroke: none)
    v(18.12pt)
    text(size: 14.346pt, weight: "bold", hyphenate: false, title)
    v(18.75pt)
    rect(width: 100%, height: 1pt, fill: black, stroke: none)
    v(23.2pt)
    set super(typographic: false, size: 6.974pt, baseline: -3.615pt)
    if review {
      [*Anonymous Authors*#super[1]]
    } else {
      authors.map(a => [*#a.name*#h(1em / 6)#marker(a.affiliation)]).join(h(10pt))
    }
  }))
  // A float reserves space in column one and grows with the list of affiliations.
  place(bottom + left, float: true, clearance: 8.3pt, block(width: 100%, {
    set text(size: 8.966pt)
    set super(typographic: false, size: 5.978pt, baseline: -3.81pt)
    set par(leading: 3.87pt, spacing: 4.5pt)
    line(length: 57.6pt, stroke: .4pt)
    parbreak()
    h(11.4pt)
    if review {
      [#super[1]Anonymous Institution, Anonymous City, Anonymous Region, Anonymous Country.
        Correspondence to: Anonymous Author \<anon.email\@domain.com>.]
    } else if authors.len() > 0 {
      let contact = authors.at(corresponding)
      affiliations.map(a => [#marker(a)#a]).join([. ])
      [. Correspondence to: #contact.name \<#contact.email>.]
    }
    v(9.35pt)
    if review {
      [Preliminary work. Under review by the International Conference on Machine Learning (ICML). Do not distribute.]
    } else {
      [_Proceedings of the 44th International Conference on Machine Learning_, Rio de Janeiro, Brazil.
        #if volume != none [PMLR #volume, ]2027. Copyright 2027 by the author(s).]
    }
  }))
  // LaTeX can stretch the two skips around the abstract to fill column one.
  // On a short draft there may be no second column to balance against.
  align(center, text(size: 11.955pt, weight: "bold")[#metadata(true) <icml-abstract-head>Abstract])
  context {
    let stretch = stretch-abstract
    if stretch == auto {
      // A forced break or a large float can leave most of the column empty.
      // In that case keep the compact layout through the next layout pass.
      let heads = query(<icml-abstract-head>)
      let marks = query(<icml-abstract-body>)
      let compact = query(<icml-compact-abstract>).len() > 0
      if marks.len() > 0 and heads.len() > 0 {
        let start = heads.first().location().position()
        let end = marks.first().location().position()
        compact = compact or end.page != start.page or end.y - start.y > 54pt
      }
      if compact { [#metadata(none) <icml-compact-abstract>] }
      stretch = not compact and counter(page).final().first() > 1
    }
    v(if stretch { 11.81pt } else { .65pt })
    if stretch { v(1fr) }
    pad(x: 19.93pt)[#metadata(none) <icml-abstract-body>#abstract]
    v(if stretch { 29.75pt } else { 10.05pt })
    if stretch { v(1fr) }
  }
  // Approximate the kit’s word spacing in justified Times text.
  set text(spacing: 94%) if font == "Times New Roman" or font == font-order.serif
  body
}
