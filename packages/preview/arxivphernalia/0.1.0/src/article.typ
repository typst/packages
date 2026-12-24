// The document function. Lengths follow arxiv.sty: 10pt type on an 11pt
// baseline, no paragraph indent, and 5.5pt between paragraphs.

#import "checks.typ": expect
#import "front-matter.typ": as-array, front-matter, normalize-authors

/// The identifier that arXiv prints up the left margin of the first page.
#let stamp-content(stamp) = {
  assert(
    type(stamp) == dictionary and "id" in stamp,
    message: "arxiv: `stamp` must be a dictionary with an `id`, such as (id: \"2401.01234v1\")",
  )
  for key in stamp.keys() {
    assert(
      key in ("id", "category", "date"),
      message: "arxiv: unknown key `"
        + key
        + "` in `stamp`, expected id, category, date",
    )
  }
  expect("stamp.id", stamp.id, str)
  let parts = ("arXiv:" + stamp.id,)
  if "category" in stamp { parts.push("[" + stamp.category + "]") }
  if "date" in stamp {
    let date = stamp.date
    parts.push(
      if type(date) == datetime {
        date.display("[day padding:none] [month repr:short] [year]")
      } else {
        date
      },
    )
  }
  place(
    left + horizon,
    dx: 18pt,
    rotate(-90deg, reflow: true, text(20pt, luma(50%), parts.join(h(0.5em)))),
  )
}

/// Remove footnotes from `it`, for the running head and the PDF metadata. A show
/// rule that hides them is not enough: they would still advance the counter.
#let without-footnotes(it) = {
  if type(it) != content { return it }
  if it.func() == footnote { return none }
  let fields = it.fields()
  if "children" in fields {
    // A sequence, such as a sentence with emphasis in it.
    return fields.children.map(without-footnotes).join()
  }
  if "child" in fields {
    // Content after a `set` rule.
    return (it.func())(without-footnotes(fields.child), fields.styles)
  }
  if "body" not in fields { return it }
  let body = without-footnotes(fields.body)
  if body == fields.body { return it }
  if it.func() == link { return link(it.dest, body) }
  let (body: _, ..named) = fields
  if "label" in named { _ = named.remove("label") }
  (it.func())(..named, body)
}

/// Format a document in the classic arXiv preprint style.
///
/// - title (content, str): Title of the paper.
/// - short-title (auto, content, str, none): Title for the running head. `auto`
///   repeats `title` if it fits on two lines there, and is empty otherwise.
/// - authors (array): Dictionaries with a `name` and, optionally, `affiliation`,
///   `email`, `orcid` and `note`. Equal notes share one footnote mark.
/// - affiliations (dictionary): Maps short keys to affiliations. When it is
///   given, authors name their affiliations by key and are printed as one list
///   with numbers, instead of as one block each.
/// - date (auto, datetime, content, str, none): `auto` is the current date.
/// - abstract (content, none): The abstract.
/// - keywords (array): Keywords, also written to the PDF metadata.
/// - classification (dictionary): Subject codes by scheme, for example
///   `("MSC 2020": ("62F15", "65C05"))`.
/// - notice (content, str, none): Printed under the title and in the running
///   head.
/// - paper (str): Paper size.
/// - font (str, array): Text font.
/// - math-font (str, array): Math font.
/// - link-color (color, none): Color of links, references and citations.
/// - stamp (dictionary, none): `id`, `category` and `date` of a paper that is
///   already on arXiv, printed up the left margin. arXiv adds its own stamp, so
///   leave this out of the PDF you submit.
#let arxiv(
  title: none,
  short-title: auto,
  authors: (),
  affiliations: (:),
  date: auto,
  abstract: none,
  keywords: (),
  classification: (:),
  notice: [A Preprint],
  paper: "us-letter",
  font: "New Computer Modern",
  math-font: "New Computer Modern Math",
  link-color: rgb("#00007f"),
  stamp: none,
  body,
) = {
  expect("title", title, content, str, none)
  expect("affiliations", affiliations, dictionary)
  expect("date", date, auto, datetime, content, str, none)
  expect("abstract", abstract, content, str, none)
  expect("keywords", keywords, array, content, str)
  expect("classification", classification, dictionary)
  expect("notice", notice, content, str, none)
  expect("link-color", link-color, color, none)

  let authors = normalize-authors(authors)
  let keywords = as-array(keywords)
  let running-title = without-footnotes(
    if short-title == auto { title } else { short-title },
  )

  set document(
    title: without-footnotes(title),
    author: authors.map(a => a.name),
    keywords: keywords.filter(k => type(k) == str),
  )
  set document(date: date) if date == auto or type(date) == datetime

  // A line is 0.7em tall whatever the font, so the leading and all other
  // distances below are baseline distances minus 0.7em.
  set text(font: font, size: 10pt, top-edge: 0.7em, bottom-edge: "baseline")
  set par(justify: true, leading: 0.4em, spacing: 9.5pt)
  show math.equation: set text(font: math-font, weight: 400)

  set page(
    paper: paper,
    margin: 1in,
    numbering: "1",
    header-ascent: 25pt,
    footer-descent: 23pt,
    header: context if here().page() > 1 {
      let label = if notice != none { text(9pt, smallcaps(notice)) }
      let side = measure(label).width
      set par(justify: false)
      layout(size => {
        let width = size.width - 2 * (side + 1em.to-absolute())
        let height = measure(block(width: width, running-title)).height
        let fits = short-title != auto or height < 2.5em.to-absolute()
        grid(
          columns: (side, 1fr, side),
          column-gutter: 1em,
          align: (left + bottom, center + bottom, right + bottom),
          none, if fits { running-title }, label,
        )
      })
      block(above: 5pt, line(length: 100%, stroke: 0.4pt))
    },
    footer: context if here().page() > 1 {
      let numbering = here().page-numbering()
      if numbering != none {
        align(center, counter(page).display(numbering))
      }
    },
    background: if stamp != none {
      context if here().page() == 1 { stamp-content(stamp) }
    },
  )

  set footnote.entry(
    separator: line(length: 144pt, stroke: 0.4pt),
    indent: 1em,
    gap: 3.7pt,
  )
  show footnote.entry: set text(9pt)

  let color-links(it) = {
    if link-color == none { return it }
    show link: set text(fill: link-color)
    show ref: set text(fill: link-color)
    show cite: set text(fill: link-color)
    it
  }

  front-matter(
    title: title,
    notice: notice,
    authors: authors,
    affiliations: affiliations,
    date: date,
    abstract: abstract,
    keywords: keywords,
    classification: classification,
    body-style: color-links,
  )

  // Headings. Levels 4 and 5 run into the paragraph and have no number, like
  // `\paragraph` and `\subparagraph`.
  set heading(numbering: "1.1")
  //
  // Sizes multiply with the ones built into Typst, 1.4em and 1.2em. The result
  // is 1.2em and 1em, relative to the text size that the user sets.
  show heading: set text(weight: "bold", hyphenate: false)
  show heading: set block(above: 16pt, below: 11.7pt)
  show heading.where(level: 1): set text(1em * 1.2 / 1.4)
  show heading.where(level: 1): set block(above: 19.7pt, below: 16.1pt)
  show heading.where(level: 2): set text(1em / 1.2)
  show heading.where(level: 2): set block(above: 17.2pt, below: 13pt)
  show heading: it => {
    if it.level > 3 {
      // The extra space above is an invisible box that makes the line taller. A
      // `v` would split the paragraph, which PDF/UA does not allow.
      box(width: 0pt, height: 13.5pt)
      strong(it.body)
      h(1em, weak: true)
    } else {
      // Not a show-set rule: that would break the run-in headings above.
      set par(justify: false)
      if it.numbering == none {
        it
      } else {
        block(grid(
          columns: (auto, 1fr),
          column-gutter: 1em,
          counter(heading).display(it.numbering), it.body,
        ))
      }
    }
  }
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 5): set heading(numbering: none)

  // Lists. The text starts 36pt from the margin, then 20pt further per level.
  set list(indent: 26pt, body-indent: 5pt, spacing: 8pt)
  set enum(indent: 23.5pt, body-indent: 5pt, spacing: 8pt)
  let nested(it) = {
    set list(indent: 10pt)
    set enum(indent: 7.5pt)
    it
  }
  show list: nested
  show enum: nested
  show quote.where(block: true): set pad(x: 36pt)

  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 14pt, below: 11pt)
  show math.equation.where(block: true): set par(leading: 0.65em)

  // Figures. A caption is centered if it fits on one line, justified if not.
  set figure(gap: 7pt)
  show figure.where(kind: table): set figure(gap: 10pt)
  show figure.where(kind: table): set figure.caption(position: top)
  // Not a show-set rule: that would also space out blocks inside the figure.
  show figure: it => if it.placement == none {
    align(center, block(above: 19pt, below: 19pt, it))
  } else {
    it
  }
  show figure.caption: it => align(center, block(align(start, it)))
  set table(stroke: none, inset: (x: 6pt, y: 4pt))

  set bibliography(
    title: [References],
    style: bytes(read("../assets/plainnat.csl")),
  )
  show bibliography: set par(spacing: 11pt)

  color-links(body)
}

/// Switch to appendix numbering: `#show: appendix`. Sections after it are
/// numbered A, A.1, and so on.
#let appendix(body) = {
  set heading(numbering: "A.1", supplement: [Appendix])
  counter(heading).update(0)
  body
}
