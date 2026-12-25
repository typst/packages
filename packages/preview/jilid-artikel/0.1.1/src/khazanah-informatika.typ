#import "article.typ": (
  affiliation-lines, author-line, below-baseline, caption-label,
  closing, header-rule-tables, in-language, prepare,
)
#import "labels.typ"

#let navy = rgb(0, 32, 96)
#let shade = rgb(222, 235, 246)
#let field = [Jurnal Ilmu Komputer dan Informatika]
#let journal = [KHAZANAH INFORMATIKA]
#let issn = [ISSN: 2621-038X, Online ISSN: 2477-698X]

/// Lay out an article for Khazanah Informatika, a journal of Universitas
/// Muhammadiyah Surakarta.
///
/// This layout is unofficial. Apply it with a show rule.
///
/// -> content
#let khazanah-informatika(
  /// Article title. -> content
  title: [],
  /// Title in each page header. `auto` repeats `title`.
  /// -> auto | content
  short-title: auto,
  /// Authors in order, each with `name`, `affiliation` and an optional
  /// `email`. For several affiliations, pass a list. Equal affiliations
  /// share one mark. An article's contact is its first author with an
  /// email. -> array | dictionary
  authors: (),
  /// Abstract as one paragraph, or one for each language as
  /// `(id: [...], en: [...])`. -> content | dictionary
  abstract: [],
  /// Keywords, or a list for each language. -> array | dictionary
  keywords: (),
  /// Issue details: `volume`, `number`, `date`, `first-page` and `doi`.
  /// -> dictionary
  issue: (:),
  /// Editorial dates: `received`, `revised` and `accepted`. -> dictionary
  dates: (:),
  /// Conflict of interest statement. -> none | content
  conflicts: none,
  /// Role of each author. -> none | content
  contributions: none,
  /// Thanks to funders and helpers. -> none | content
  acknowledgments: none,
  /// References, as `bibliography("refs.bib")`. -> none | content
  bibliography: none,
  /// Content after all references. -> none | content
  appendix: none,
  /// Fonts for `body` and `header`. -> dictionary
  fonts: (:),
  /// Article language, `"id"` or `"en"`. -> str
  lang: "id",
  /// Article text. -> content
  body,
) = {
  let article = prepare(
    labels: labels.khazanah-informatika,
    lang: lang,
    authors: authors,
    issue: issue,
    dates: dates,
    fonts: fonts,
    default-fonts: (body: "Garamond", header: "Times New Roman"),
  )
  let (words, authors, issue, dates, fonts, contact) = article

  set document(title: title, author: authors.map(a => a.name))
  set text(font: fonts.body, size: 10pt, lang: lang)
  set par(
    justify: true,
    leading: below-baseline(10.75pt, 10pt),
    spacing: below-baseline(16.75pt, 10pt),
    first-line-indent: (amount: 0.5cm, all: true),
  )
  set columns(gutter: 0.64cm)
  set page(
    paper: "a4",
    margin: (top: 2.8cm, bottom: 3.17cm, x: 1.29cm),
    columns: 2,
    header-ascent: 0pt,
    footer-descent: 0pt,
    header: context if here().page() > 1 {
      let number = here().page() - 1 + issue.first-page
      set text(font: fonts.header, size: 9pt, weight: "bold")
      let cells = (
        [#number],
        align(center, if short-title == auto {
          title
        } else { short-title }),
      )
      place(top, dy: 1.85cm, grid(
        columns: if calc.odd(number) { (1fr, 1cm) } else { (1cm, 1fr) },
        ..if calc.odd(number) { cells.rev() } else { cells },
      ))
    },
    footer: place(top, dy: 1.66cm, {
      set text(font: fonts.header, size: 8pt)
      let volume = (
        if issue.volume != none [Vol. #issue.volume],
        if issue.number != none [No. #issue.number],
      )
        .filter(part => part != none)
        .join[ ]
      pad(x: 0.63cm)[
        #(volume, issue.date).filter(part => part != none).join[ | ]
        #h(1fr) #journal | #issn
      ]
    }),
  )

  set heading(numbering: "1.")
  show heading: set text(size: 10pt)
  show heading: it => block(
    above: below-baseline(19.5pt, 10pt),
    below: below-baseline(
      if it.level == 1 { 13.6pt } else { 13.9pt },
      10pt,
    ),
    sticky: true,
    width: 100%,
    inset: if it.level == 1 { (bottom: 3pt) } else { (left: 0.2cm) },
    outset: if it.level == 1 { (bottom: 0.5pt) } else { 0pt },
    stroke: if it.level == 1 { (bottom: 0.5pt) },
    {
      set par(justify: false, first-line-indent: 0pt)
      set text(
        weight: if it.level == 1 { "bold" } else { "regular" },
        style: if it.level == 1 { "normal" } else { "italic" },
      )
      if it.numbering != none [
        #numbering("1.", counter(heading).get().last())
      ]
      it.body
    },
  )

  set figure(placement: auto, gap: below-baseline(12pt, 8pt))
  set place(clearance: 1.2em)
  show figure.where(kind: table): set figure(supplement: words.table)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: words.figure)
  show figure.caption: it => context {
    set text(
      size: 8pt,
      weight: if it.kind == table { "regular" } else { "bold" },
    )
    set par(first-line-indent: 0pt, justify: false)
    align(center)[
      #caption-label(it)[. ]#it.body
    ]
  }
  show: header-rule-tables
  show table: set text(size: 8pt)
  show table: set par(justify: false)
  set math.equation(numbering: "(1)")

  place(top, scope: "parent", float: true, clearance: 1.09cm, {
    set par(first-line-indent: 0pt, justify: false, spacing: 0pt)
    let rule = line(length: 100%, stroke: 0.5pt)
    v(0.19cm)
    align(right, block(
      fill: navy,
      width: 12cm,
      inset: (x: 0.25cm, y: 0.2cm),
      text(
        font: fonts.header,
        size: 11pt,
        weight: "bold",
        fill: white,
        field,
      ),
    ))
    v(1cm)
    rule
    v(0.38cm)
    align(right, {
      set par(leading: below-baseline(24.7pt, 22pt))
      text(size: 22pt, weight: "bold", title)
      v(below-baseline(21.4pt, 11pt))
      text(size: 11pt, weight: "bold", author-line(article, star: "*"))
      set par(leading: below-baseline(11.3pt, 10pt))
      if contact != none {
        v(below-baseline(13.4pt, 10pt))
        [\*#words.contact: #authors.at(contact).email]
      }
      v(below-baseline(11.3pt, 10pt))
      affiliation-lines(article)
    })
    v(0.14cm)
    rule
    v(0.42cm)
    set text(size: 9pt)
    set par(justify: true, leading: below-baseline(10.15pt, 9pt))
    block(
      fill: shade,
      width: 100%,
      outset: (x: 0.05cm),
      inset: (
        y: 0.08cm,
      ),
    )[
      #strong[Abstract]–#in-language(abstract, lang)
      #let terms = in-language(keywords, lang)
      #if terms.len() > 0 {
        v(below-baseline(20.2pt, 9pt))
        [*#words.keywords:* #terms.join[, ]]
      }
    ]
    if dates.len() > 0 {
      v(below-baseline(13.9pt, 9pt))
      align(right)[
        *Article info:*
        #dates.map(((key, date)) => [#words.at(key) #date]).join[, ]
      ]
    }
  })

  set std.bibliography(title: none, style: "ieee")
  show std.bibliography: set text(size: 9pt)
  show std.bibliography: set par(
    first-line-indent: 0pt,
    leading: below-baseline(9.1pt, 9pt),
    spacing: below-baseline(11.4pt, 9pt),
  )
  body

  closing(
    words,
    (
      conflicts: conflicts,
      contributions: contributions,
      acknowledgments: acknowledgments,
    ),
    bibliography,
    appendix,
  )
}
