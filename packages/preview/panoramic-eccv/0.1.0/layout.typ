// ECCV 2026, LNCS manuscript with a cropped review edition.
#let bib-style = read("lncs.csl", encoding: none)
#let review-blue = rgb("#1f7dd9")

// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Latin Modern Roman", "New Computer Modern"),
  display: ("Latin Modern Roman 12", "Latin Modern Roman", "New Computer Modern"),
  sans: ("Latin Modern Sans 8", "Latin Modern Sans", "Arial", "Liberation Sans", "DejaVu Sans Mono"),
  mono: ("Latin Modern Mono 9", "Latin Modern Mono", "Courier New", "DejaVu Sans Mono"),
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
  // Natural LNCS skips before page stretching.
  show heading.where(level: 1): set block(above: 23.5pt, below: 16.94pt)
  show heading.where(level: 2): set block(above: 22.91pt, below: 12.95pt)
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  body
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  running-authors: none, serif: families("serif"), sans: families("sans", system: "Arial"),
  mono: families("mono"), backrefs: auto, orcid-icon: none,
  body,
) = {
  let backrefs = if backrefs == auto { review } else { backrefs }
  let display = if serif == font-order.serif { families("display") } else { serif }
  set document(title: title, author: if review { () } else { authors.map(a => a.name) })
  set text(font: serif, size: 9.963pt, lang: "en", top-edge: .7em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: mono)
  // Undo Typst's 0.8 scale for inline code, including code inside footnotes.
  show raw.where(block: false): set text(size: 1.25em)
  set par(leading: .5em, spacing: .5em, justify: true, first-line-indent: 15pt)
  let page-width = if review { 146mm } else { 8.5in }
  let page-height = if review { 217mm } else { 11in }
  let left-inset = if review { 12mm } else { 134.76pt }
  let top-inset = if review { 12mm } else { 115.8pt }
  let running-head = context {
    set text(size: 8.966pt)
    set par(justify: false, first-line-indent: 0pt)
    let n = counter(page).get().first()
    let short-name(a) = {
      let pieces = a.name.split(" ").filter(piece => piece != "")
      if pieces.len() < 2 { a.name } else { pieces.first().first() + ". " + pieces.last() }
    }
    let short-names = if running-authors != none {
      running-authors
    } else if authors.len() > 2 {
      [#short-name(authors.first()) et al.]
    } else {
      authors.map(short-name).join(" and ")
    }
    let head = if review {
      [ECCV 2026 Submission \##paper-id]
    } else if calc.even(n) {
      short-names
    } else if running-title != none {
      running-title
    } else {
      title
    }
    if n > 1 {
      if calc.even(n) {
        grid(columns: (11.66mm, 1fr), str(n), head)
      } else {
        align(right)[#head#h(10mm)#n]
      }
    }
  }
  set page(
    width: page-width, height: page-height,
    margin: (
      left: left-inset, top: top-inset + 3pt,
      right: page-width - 122mm - left-inset,
      bottom: page-height - 193mm - top-inset,
    ),
    header-ascent: 18.94pt, header: running-head,
  )
  set heading(numbering: "1.1")
  show heading: set text(weight: "bold", hyphenate: false)
  show heading.where(level: 1): set par(justify: false, first-line-indent: 0pt)
  show heading.where(level: 2): set par(justify: false, first-line-indent: 0pt)
  show heading.where(level: 1): set text(font: display, size: 11.955pt)
  show heading.where(level: 2): set text(size: 9.963pt)
  show heading.where(level: 3): set text(size: 9.963pt)
  show heading.where(level: 3): set heading(numbering: none)
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 4): set text(size: 9.963pt, weight: "regular", style: "italic")
  show heading.where(level: 1): set block(above: 24.2pt, below: 17.7pt)
  show heading.where(level: 2): set block(above: 18pt, below: 13pt)
  show heading: it => block(sticky: true)[
    #if it.numbering != none { counter(heading).display(it.numbering) + h(1.125em) }#it.body
  ]
  // Run-in headings should have the first sentence on the next source line.
  show heading.where(level: 3): it => [#v(23pt)#it.body#h(.5em)]
  show heading.where(level: 4): it => [#v(17pt)#it.body#h(.5em)]
  show cite: set text(fill: if review { review-blue } else { black })
  // Keep the outer margins out of charts, legends and other nested blocks.
  show figure.where(placement: none): it => {
    v(if it.kind == table { 17.4pt } else { 13pt }, weak: true)
    it
    v(13pt, weak: true)
  }
  show table: set text(size: 8.966pt)
  // As in LNCS, let a top float move beyond its callout when space runs out.
  show figure.where(kind: image): set figure(placement: auto)
  show figure: set par.line(numbering: none)
  show figure.caption: set text(size: 8.966pt)
  show figure.caption: set par(leading: 4.7pt)
  // Center single-line captions and justify longer ones.
  show figure.caption: it => layout(size => {
    let caption = if it.numbering == none { it.body } else {
      [*#it.supplement~#it.counter.display(it.numbering):* #it.body]
    }
    if measure(caption).width > size.width {
      set par(justify: true, first-line-indent: 0pt)
      align(left, caption)
    } else {
      align(center, caption)
    }
  })
  set figure(gap: 10pt)
  set figure.caption(separator: [: ])
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show table: set text(top-edge: 0.56em)
  show figure.where(kind: table): set figure(gap: 13.3pt)
  show figure.where(kind: table): set figure.caption(position: top)
  // The local CSL appends a key marker to each entry. Both @key and
  // explicit #cite calls produce cite locations. Link once per printed page.
  show bibliography: it => {
    // CSL emits the DOI prefix separately. Keep internal page links in Roman.
    show "https://doi.org/": set text(font: mono)
    show link: it => {
      set text(font: mono) if type(it.dest) == str
      it
    }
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
        text(fill: review-blue, pages.pairs().map(((n, dest)) => link(dest, n)).join([, ]))
      }
    }
    it
  }
  show bibliography: set text(size: 8.966pt)
  show bibliography: set par(leading: 4.7pt, spacing: 5.7pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 8.966pt)
  set math.equation(numbering: "(1)")
  // Keep equation tags in the body face and preserve reference numbering.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: serif)
    it
  }
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)

  // Both rulers follow the same line counter across the 122 mm type area.
  set par.line(numbering: n => {
    let mark = text(font: sans, size: 6.974pt, fill: review-blue,
      "0" * calc.max(0, 3 - str(n).len()) + str(n))
    box(width: 0pt, move(dx: 138.03mm, mark))
    mark
  }, number-clearance: 6.04mm) if review

  v(-3.05pt)
  block(width: 100%)[
    #set align(center)
    #set par(justify: false, first-line-indent: 0pt, spacing: 0pt)
    // Narrow a multi-line title only if it costs no additional line.
    #layout(size => {
      // Latin Modern's largest bold optical cut is 12. Its letters are
      // slightly wider than the 14.4-point CM-Super title in the LNCS kit.
      let display-title = text(
        font: display, size: 14.346pt, weight: "bold", hyphenate: false,
        tracking: if serif == font-order.serif { -.0125em } else { 0pt }, title,
      )
      let width = size.width
      let full = measure(display-title, width: width)
      if full.height > 14pt {
        for rate in (95%, 90%, 85%, 80%, 75%, 70%, 65%, 60%) {
          let new-width = rate * size.width
          if measure(display-title, width: new-width).height > full.height { break }
          width = new-width
        }
      }
      block(width: width, display-title)
    })
    #v(27.6pt)
    #if review {
      [Anonymous ECCV 2026 Submission]
      v(14.6pt)
      text(size: 8.966pt)[Paper ID \##paper-id]
    } else if authors.len() > 0 {
      let places = authors.map(a => a.affiliation).dedup()
      let label(i) = if places.len() > 1 { super(str(i + 1)) }
      let identifier(a) = {
        let id = a.at("orcid", default: none)
        if id != none and id != "" {
          let value = id.replace(regex("^https://orcid.org/"), "")
          assert(value.match(regex("^[0-9]{4}(-[0-9]{4}){2}-[0-9]{3}[0-9X]$")) != none,
            message: "Use the hyphenated ORCID iD or its https://orcid.org/ URL.")
          let badge = if orcid-icon != none { orcid-icon } else { super[ORCID] }
          h(.15em)
          link("https://orcid.org/" + value, badge)
        }
      }
      authors.map(a => a.name + label(places.position(p => p == a.affiliation)) + identifier(a)).join(
        [, ], last: if authors.len() > 2 { [, and ] } else { [ and ] },
      )
      v(14.6pt)
      set text(size: 8.966pt)
      set par(leading: 4.7pt)
      for (i, institution) in places.enumerate() {
        if i > 0 { linebreak() }
        label(i)
        institution
        let emails = authors.filter(a => a.affiliation == institution and a.email != "")
        if emails.len() > 0 {
          linebreak()
          text(font: mono, size: 8.966pt, emails.map(a => a.email).join(", "))
        }
      }
    }
  ]

  if abstract != none and abstract != [] {
    v(30.95pt)
    block(inset: (x: 10mm), below: 26.18pt)[
      #set text(size: 8.966pt)
      #set par(leading: 4.683pt, first-line-indent: 0pt)
      *Abstract.*#h(.5em)#abstract
      #if keywords.len() > 0 {
        v(11.2pt)
        [*Keywords:*#h(.5em)#keywords.join([ · ])]
      }
    ]
  }
  // Isolate floats so they cannot move ahead of the title or abstract.
  show pagebreak: it => colbreak(weak: it.weak)
  columns(1, body)
}
