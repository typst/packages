#import "article.typ": (
  affiliation-lines, author-line, below-baseline, caption-label,
  closing, header-rule-tables, in-language, prepare,
)
#import "labels.typ"

#let journal = [Jurnal Sistem Informasi Bisnis]
#let issn = [p-ISSN: 2502-2377, e-ISSN: 2088-3587]

/// Lay out an article for JSINBIS, a journal of Universitas Diponegoro.
///
/// This layout is unofficial. Apply it with a show rule.
///
/// -> content
#let jsinbis(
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
  /// Editorial dates: `received` and `accepted`. -> dictionary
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
    labels: labels.jsinbis,
    lang: lang,
    authors: authors,
    issue: issue,
    dates: dates,
    fonts: fonts,
    default-fonts: (body: "Times New Roman", header: "Cambria"),
  )
  let (words, authors, issue, dates, fonts, contact) = article
  // an English abstract comes first when both languages are given.
  let languages = if type(abstract) == dictionary {
    ("en", "id").filter(key => key in abstract)
  } else { (lang,) }

  set document(title: title, author: authors.map(a => a.name))
  set text(font: fonts.body, size: 10pt, lang: lang)
  set par(
    justify: true,
    leading: below-baseline(11.5pt, 10pt),
    spacing: below-baseline(11.5pt, 10pt),
    first-line-indent: (amount: 0.5cm, all: true),
  )
  set columns(gutter: 0.8cm)
  set page(
    paper: "a4",
    margin: (top: 3cm, bottom: 2.5cm, x: 2.5cm),
    columns: 2,
    header-ascent: 0pt,
    footer-descent: 0pt,
    header: {
      place(top + right, dy: 1.31cm, {
        set text(font: fonts.header, size: 9pt)
        set par(leading: below-baseline(9.5pt, 9pt))
        set align(right)
        (
          (
            journal,
            if issue.volume != none [Vol. #issue.volume],
            if issue.number != none [No. #issue.number],
            if issue.date != none [(#issue.date)],
          )
            .filter(part => part != none)
            .join[ ],
          issn,
          if issue.doi != none [DOI: #issue.doi],
        )
          .filter(line => line != none)
          .join(linebreak())
      })
      place(top + right, dy: 2.24cm, line(
        length: 9.32cm,
        stroke: 0.5pt,
      ))
    },
    footer: context place(top + center, dy: 1.08cm)[
      #(here().page() - 1 + issue.first-page)
    ],
  )

  set heading(numbering: (..nums) => if nums.pos().len() == 1 {
    numbering("1.", ..nums)
  } else { numbering("1.1.", ..nums) })
  show heading: set text(size: 10pt)
  show heading: it => block(
    above: below-baseline(23pt, 10pt),
    below: below-baseline(
      if it.level == 1 { 23pt } else { 11.5pt },
      10pt,
    ),
    sticky: true,
    {
      set par(justify: false, first-line-indent: 0pt)
      set text(
        weight: if it.level == 1 { "bold" } else { "regular" },
        style: if it.level == 1 { "normal" } else { "italic" },
      )
      if it.numbering != none [#counter(heading).display(it.numbering) ]
      it.body
    },
  )

  set figure(placement: auto, gap: below-baseline(12pt, 9pt))
  set place(clearance: 1.2em)
  show figure.where(kind: table): set figure(supplement: words.table)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: words.figure)
  show figure.caption: it => context {
    set text(size: 9pt)
    set par(first-line-indent: 0pt, justify: false)
    align(if it.kind == table { left } else { center })[
      #caption-label(it)[. ]#it.body
    ]
  }
  show: header-rule-tables
  show table: set text(size: 8pt)
  show table: set par(justify: false)
  set math.equation(numbering: "(1)")

  place(top, scope: "parent", float: true, clearance: 0.61cm, {
    set par(first-line-indent: 0pt, justify: false)
    v(0.17cm)
    align(center, {
      par(leading: below-baseline(20.7pt, 18pt), text(
        size: 18pt,
        title,
      ))
      v(below-baseline(35.8pt, 11pt), weak: true)
      text(size: 11pt, author-line(
        article,
        numbering-style: "a",
        star: ",*",
      ))
      v(below-baseline(23.6pt, 9pt), weak: true)
      set par(leading: below-baseline(10.3pt, 9pt))
      text(size: 9pt, affiliation-lines(article, numbering-style: "a"))
      v(below-baseline(19.8pt, 8pt), weak: true)
      set text(size: 8pt, style: "italic")
      set par(leading: below-baseline(9.2pt, 8pt))
      dates.map(((key, date)) => [#words.at(key): #date]).join[; ]
      if issue.doi != none [\ DOI: #issue.doi]
    })
    v(0.43cm, weak: true)
    line(length: 100%, stroke: 0.5pt)
    v(0.52cm, weak: true)
    set par(justify: true, leading: below-baseline(10.3pt, 9pt))
    set text(size: 9pt)
    for (i, key) in languages.enumerate() {
      let words = labels.jsinbis.at(key)
      if i > 0 { v(below-baseline(22.8pt, 10pt), weak: true) }
      set text(lang: key)
      text(size: 10pt, weight: "bold", words.abstract)
      v(below-baseline(10.6pt, 9pt), weak: true)
      in-language(abstract, key)
      // a plain list belongs to an article's own language.
      let terms = if type(keywords) == dictionary {
        keywords.at(key, default: ())
      } else if key == lang { keywords } else { () }
      if terms.len() > 0 {
        v(below-baseline(21.8pt, 9pt), weak: true)
        [_*#words.keywords*_: #terms.join[; ]]
      }
    }
    v(0.32cm, weak: true)
    line(length: 100%, stroke: 0.5pt)
  })
  if contact != none {
    place(bottom, float: true, clearance: 0.4cm, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt)
      line(length: 40%, stroke: 0.5pt)
      v(0.15cm, weak: true)
      [\*) Corresponding author: #authors.at(contact).email]
    })
  }

  set std.bibliography(title: none, style: "jsinbis.csl")
  show std.bibliography: set par(first-line-indent: 0pt)
  // `jsinbis.csl` ends some parts with two periods in Typst 0.15.
  show std.bibliography: it => {
    show regex("\.\. "): ". "
    it
  }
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
