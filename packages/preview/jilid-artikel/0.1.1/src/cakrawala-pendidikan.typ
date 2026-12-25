#import "article.typ": (
  affiliation-lines, author-line, below-baseline, caption-label,
  closing, header-rule-tables, in-language, prepare,
)
#import "labels.typ"

#let journal = [Cakrawala Pendidikan]
#let field = [Jurnal Ilmiah Pendidikan]
#let issn = [e-ISSN 2442-8620, p-ISSN 0216-1370]

/// Lay out an article for Cakrawala Pendidikan, a journal of Universitas
/// Negeri Yogyakarta.
///
/// This layout is unofficial. Apply it with a show rule.
///
/// -> content
#let cakrawala-pendidikan(
  /// Article title. -> content
  title: [],
  /// Accepted for all journals. This one prints no short title.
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
  /// Editorial dates: `received`, `revised`, `accepted` and `published`. -> dictionary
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
  /// Fonts for `body`. -> dictionary
  fonts: (:),
  /// Article language, `"id"` or `"en"`. -> str
  lang: "en",
  /// Article text. -> content
  body,
) = {
  let article = prepare(
    labels: labels.cakrawala-pendidikan,
    lang: lang,
    authors: authors,
    issue: issue,
    dates: dates,
    fonts: fonts,
    default-fonts: (body: "Times New Roman"),
  )
  let (words, authors, issue, dates, fonts, contact) = article
  let issue-line() = {
    let last-page = counter(page).final().first() - 1 + issue.first-page
    let volume = (
      if issue.volume != none [Vol. #issue.volume],
      if issue.number != none [No. #issue.number],
    )
      .filter(part => part != none)
      .join[ ]
    (volume, issue.date, [pp. #issue.first-page–#last-page])
      .filter(part => part != none)
      .join[, ]
  }

  set document(title: title, author: authors.map(a => a.name))
  set text(font: fonts.body, size: 11pt, lang: lang)
  set par(
    justify: true,
    leading: below-baseline(12.65pt, 11pt),
    spacing: below-baseline(12.65pt, 11pt),
    first-line-indent: (amount: 1cm, all: true),
  )
  set page(
    paper: "a4",
    margin: (top: 3cm, bottom: 2.5cm, x: 3cm),
    header-ascent: 0pt,
    footer-descent: 0pt,
    header: context if here().page() > 1 {
      set text(size: 10pt, style: "italic")
      place(top + center, dy: 1.67cm)[
        #journal: #field, #issue-line()
      ]
    },
    footer: context place(top + center, dy: 0.52cm, {
      set text(size: 9pt)
      issn
      linebreak()
      text(size: 10pt)[#(here().page() - 1 + issue.first-page)]
    }),
  )

  show heading: set text(size: 11pt)
  show heading: it => block(
    above: below-baseline(
      if it.level == 1 { 25.8pt } else { 25.3pt },
      if it.level == 1 { 12pt } else { 11pt },
    ),
    below: below-baseline(
      if it.level == 1 { 18.8pt } else { 12.65pt },
      11pt,
    ),
    sticky: true,
    {
      set par(justify: false, first-line-indent: 0pt)
      set text(
        size: if it.level == 1 { 12pt } else { 11pt },
        weight: "bold",
        style: if it.level < 3 { "normal" } else { "italic" },
      )
      if it.level == 1 { upper(it.body) } else { it.body }
    },
  )

  set figure(gap: below-baseline(14pt, 11pt))
  show figure: set block(above: 1.4em, below: 1.4em)
  show figure.where(kind: table): set figure(supplement: words.table)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: words.figure)
  show figure.caption: it => context {
    set par(first-line-indent: 0pt, justify: false)
    align(
      if it.kind == table { left } else { center },
      strong[
        #caption-label(it)[. ]#it.body
      ],
    )
  }
  show: header-rule-tables
  show table: set text(size: 10pt)
  show table: set par(justify: false)
  set math.equation(numbering: "(1)")

  {
    set par(first-line-indent: 0pt, justify: false, spacing: 0pt)
    let rule = line(length: 100%, stroke: 0.5pt)
    align(center, {
      // this masthead starts above page text, inside its top margin.
      place(top, dy: -1.37cm, block(width: 100%, {
        text(size: 14pt, weight: "bold", journal)
        v(below-baseline(13.2pt, 11pt))
        strong(field)
        v(below-baseline(12.7pt, 11pt))
        context issue-line()
        if issue.doi != none {
          v(below-baseline(12.7pt, 10pt))
          text(size: 10pt)[DOI: #issue.doi]
        }
      }))
      v(0.8cm)
      rule
      v(0.08cm)
      rule
      v(0.48cm)
      {
        set par(leading: below-baseline(16.1pt, 14pt))
        text(size: 14pt, weight: "bold", title)
      }
      v(below-baseline(25.9pt, 11pt))
      strong(author-line(article, star: "*"))
      v(below-baseline(12.7pt, 11pt))
      affiliation-lines(article)
      if contact != none {
        v(below-baseline(12.7pt, 11pt))
        [\*#words.contact: #authors.at(contact).email]
      }
      v(0.46cm)
      rule
      set text(size: 10pt)
      v(0.34cm)
      strong(upper(words.abstract))
      v(0.3cm)
      rule
    })
    set text(size: 10pt)
    set par(leading: below-baseline(11.5pt, 10pt), justify: true)
    v(0.33cm)
    in-language(abstract, lang)
    let terms = in-language(keywords, lang)
    if terms.len() > 0 {
      v(below-baseline(17.5pt, 10pt))
      [*#words.keywords:* #terms.join[, ]]
    }
    v(0.3cm)
    rule
    if dates.len() > 0 {
      v(0.13cm)
      strong(words.history)
      v(below-baseline(14.3pt, 10pt))
      grid(
        columns: (1fr,) * dates.len(),
        row-gutter: below-baseline(11.5pt, 10pt),
        ..dates.map(((key, _)) => emph[#words.at(key):]),
        ..dates.map(((_, date)) => [#date]),
      )
      v(0.2cm)
      rule
    }
    v(0.3cm)
  }

  set std.bibliography(title: none, style: "apa")
  show std.bibliography: set par(first-line-indent: 0pt)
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
