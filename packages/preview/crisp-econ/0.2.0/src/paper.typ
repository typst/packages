#import "components.typ": theorem-kinds
#import "title-page.typ": present, items, normalize-authors, plain-name, front-matter

#let econ-paper(
  mode: "working-paper",
  title: none,
  title-footnote: none,
  authors: (),
  author-format: "horizontal",
  date: none,
  date-prefix: none,
  article-url: none,
  article-url-label: "Latest version",
  abstract: none,
  keywords: (),
  jel-codes: (),
  disclosures: none,
  blinded: false,
  indent: true,
  line-spacing: auto,
  paper: "us-letter",
  margin: auto,
  font: "Libertinus Serif",
  font-size: auto,
  math-font: "New Computer Modern Math",
  mono-font: "DejaVu Sans Mono",
  link-color: auto,
  cite-color: auto,
  url-color: auto,
  bibliography-style: auto,
  body,
) = {
  assert(
    mode in ("working-paper", "aer", "management-science", "jf", "title-page"),
    message: "Choose working-paper, aer, management-science, jf, or title-page for mode.",
  )
  assert(
    author-format in ("horizontal", "vertical"),
    message: "Use horizontal or vertical for author-format.",
  )

  let draft = mode == "working-paper"
  let anonymous = blinded or mode in ("aer", "management-science")
  let separate = mode in ("working-paper", "title-page", "jf")
  let authors = if anonymous { () } else { normalize-authors(authors) }
  let size = if font-size != auto { font-size } else if mode == "jf" { 12pt } else { 11pt }
  let margins = if margin != auto {
    margin
  } else if mode == "jf" {
    (x: 1in, y: 1.5in)
  } else {
    1in
  }
  let spacing = if line-spacing != auto { line-spacing } else if draft { 1.2 } else { 1.5 }
  assert(
    type(spacing) in (int, float) and spacing > 0,
    message: "line-spacing must be a positive number.",
  )
  // Typst leading is the gap between line boxes, not the baseline distance.
  let leading = calc.max((1.2 * spacing - 0.65) * 1em, 0.2em)
  let ink = if link-color != auto { link-color } else if draft { rgb("#1A365D") } else { black }
  let cite-ink = if cite-color == auto { ink } else { cite-color }
  let url-ink = if url-color == auto { ink } else { url-color }

  set document(
    title: if present(title) { title },
    author: authors.map(author => plain-name(author.name)).filter(present),
  )
  set page(paper: paper, margin: margins, numbering: "1", number-align: center + bottom)
  set text(font: font, size: size, fill: black, overhang: draft)
  show link: it => if type(it.dest) == str { text(fill: url-ink, it) } else { it }
  show cite: set text(fill: cite-ink)
  show ref: set text(fill: ink)
  show math.equation: set text(font: math-font, stylistic-set: 6)
  set math.equation(
    numbering: n => text(font: font, [(#n)]),
    number-align: if mode == "aer" { left } else { right },
    supplement: [Equation],
  )

  set footnote.entry(
    separator: line(length: 28%, stroke: 0.45pt),
    indent: 0pt,
    clearance: 1em,
    gap: 0.45em,
  )
  show footnote.entry: set par(
    first-line-indent: 0pt,
    leading: 0.48em,
    spacing: 0.48em,
    justify: false,
  )
  show raw: set text(font: mono-font, size: 0.9 * size)
  show raw.where(block: true): it => {
    set par(first-line-indent: 0pt, justify: false, leading: 0.5em, spacing: 0.5em)
    block(
      width: 100%,
      above: 1em,
      below: 1em,
      inset: if it.lang != none { 0.8em } else { 0pt },
      fill: if it.lang != none and draft { rgb("#F5F5F5") },
      it,
    )
  }

  // Omit identifying fields before typesetting, including the linked destinations.
  let has-front = (
    present(title)
      or authors.len() > 0
      or present(abstract)
      or (
        items(keywords).len() + items(jel-codes).len() > 0
      )
      or (draft and not anonymous and (present(date) or present(article-url)))
  )
  if has-front {
    set page(footer: none) if separate
    front-matter(
      title,
      if not anonymous { title-footnote },
      authors,
      author-format,
      if draft and not anonymous { date },
      date-prefix,
      if draft and not anonymous { article-url },
      article-url-label,
      abstract,
      keywords,
      jel-codes,
      separate: separate,
      abstract-leading: if draft { 0.81em } else { leading },
    )
  }
  if mode == "title-page" { return }
  if has-front {
    if separate {
      pagebreak(weak: true)
      if draft { counter(page).update(1) }
    } else {
      v(1.3em)
    }
    counter(footnote).update(0)
  }

  set par(
    justify: true,
    leading: leading,
    spacing: if indent { leading } else { leading + 0.45em },
    first-line-indent: if indent { 1.5em } else { 0pt },
  )
  set footnote(numbering: "1")
  set heading(numbering: if mode == "aer" { "I.A.1." } else { "1.1" })
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 0.5em)
  show heading: set block(above: 1.5em, below: 0.75em, sticky: true)
  show heading.where(level: 1): set text(size: 1.28 * size, weight: "bold")
  show heading.where(level: 2): set text(size: 1.1 * size, weight: "bold")
  show heading.where(level: 3): set text(size: 1em, style: "italic", weight: "regular")
  show math.equation.where(block: true): set block(above: 1.2em, below: 1.2em)

  set figure(gap: 0.85em)
  set figure.caption(separator: [. ])
  show figure: set block(above: 1.4em, below: 1.4em)
  show figure.caption: set par(first-line-indent: 0pt, leading: 0.5em, justify: false)
  show figure.where(kind: table): set figure.caption(position: top)
  show table: set par(first-line-indent: 0pt, justify: false, leading: 0.45em)
  show figure: it => {
    if it.kind in theorem-kinds {
      block(width: 100%, above: 1em, below: 1em, breakable: true, align(left, it.body))
    } else {
      it
    }
  }

  set list(indent: 1.4em, body-indent: 0.55em)
  set enum(indent: 1.4em, body-indent: 0.55em)
  show list: set par(first-line-indent: 0pt)
  show enum: set par(first-line-indent: 0pt)
  set bibliography(
    title: [References],
    style: if bibliography-style == auto { path("econ.csl") } else { bibliography-style },
  )
  show bibliography: set par(first-line-indent: 0pt, justify: false, spacing: leading + 0.4em)

  if not anonymous and present(disclosures) {
    set par(first-line-indent: 0pt, spacing: 1.5em, justify: false)
    heading(numbering: none, outlined: false)[Conflict of Interest Disclosures]
    disclosures
    pagebreak(weak: true)
  }
  body
}
