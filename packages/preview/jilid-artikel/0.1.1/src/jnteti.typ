#import "article.typ": (
  affiliation-lines, author-line, caption-label, closing, in-language,
  prepare,
)
#import "labels.typ"

#let blue = rgb(0, 112, 192)
#let gray = luma(25%)
#let journal = "Jurnal Nasional Teknik Elektro dan Teknologi Informasi"
#let issn = [p-ISSN 2301–4156 | e-ISSN 2460–5719]

/// Lay out an article for JNTETI, a journal of Universitas Gadjah Mada.
///
/// This layout is unofficial. Apply it with a show rule.
///
/// -> content
#let jnteti(
  /// Article title. -> content
  title: [],
  /// Title in each footer. `auto` repeats `title`. -> auto | content
  short-title: auto,
  /// Authors in order, each with `name`, `affiliation` and an optional
  /// `email`. For several affiliations, pass a list. Equal affiliations
  /// share one number. An article's contact is its first author with an
  /// email.
  /// -> array | dictionary
  authors: (),
  /// Abstract as one paragraph, or one for each language as
  /// `(id: [...], en: [...])`. -> content | dictionary
  abstract: [],
  /// Four to eight keywords, or a list for each language.
  /// -> array | dictionary
  keywords: (),
  /// Issue details: `volume`, `number`, `date`, `first-page` and `doi`.
  /// -> dictionary
  issue: (:),
  /// Editorial dates: `received`, `revised` and `accepted`. -> dictionary
  dates: (:),
  /// Small text above `title`, such as a licence. -> none | content
  notice: none,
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
  /// Fonts for `body` and `heading`. -> dictionary
  fonts: (:),
  /// Article language, `"id"` or `"en"`. -> str
  lang: "id",
  /// Article text. -> content
  body,
) = {
  let article = prepare(
    labels: labels.jnteti,
    lang: lang,
    authors: authors,
    issue: issue,
    dates: dates,
    fonts: fonts,
    default-fonts: (body: "Times New Roman", heading: "Arial"),
  )
  let (words, authors, issue, dates, fonts, contact) = article
  let notice = (
    notice,
    if issue.doi != none [DOI: #issue.doi],
  ).filter(part => part != none)

  let page-number() = here().page() - 1 + issue.first-page
  let outer-row(inner, outer) = context {
    let cells = (inner, outer)
    grid(
      columns: (1fr, auto),
      align: (left, right),
      ..if calc.odd(page-number()) { cells } else { cells.rev() },
    )
  }

  set document(title: title, author: authors.map(a => a.name))
  set text(font: fonts.body, size: 10pt, lang: lang)
  set par(
    justify: true,
    leading: 0.495em,
    spacing: 0.495em,
    first-line-indent: 0.51cm,
  )
  set columns(gutter: 0.71cm)
  set page(
    paper: "a4",
    margin: (top: 2.3cm, bottom: 1.8cm, x: 1.3cm),
    columns: 2,
    header-ascent: 0pt,
    footer-descent: 0pt,
    header: {
      set text(font: fonts.heading)
      set par(leading: 0.4em)
      place(top, dy: 0.78cm, {
        set text(size: 9pt, weight: "bold")
        outer-row(
          text(fill: blue, journal),
          [#words.page\-#context page-number()],
        )
        v(0.17cm, weak: true)
        set text(size: 7pt, weight: "regular")
        outer-row(
          (
            if issue.volume != none [#words.volume #issue.volume],
            if issue.number != none [#words.number #issue.number],
            issue.date,
          )
            .filter(part => part != none)
            .join[ ],
          [],
        )
      })
      place(top, dy: 1.7cm, line(length: 100%, stroke: 0.5pt))
    },
    footer: place(top, dy: 0.76cm, {
      set text(font: fonts.heading, size: 8pt)
      outer-row(
        [#authors.first().name: #if short-title == auto {
            title
          } else { short-title }],
        issn,
      )
    }),
  )

  set heading(numbering: (..nums) => numbering(
    ("I.", "A.", "1)").at(calc.min(nums.pos().len(), 3) - 1),
    nums.pos().last(),
  ))
  show heading: it => block(
    above: (13.2pt, 11.7pt, 10.2pt).at(calc.min(it.level, 3) - 1),
    below: 4.65pt,
    sticky: true,
    {
      set par(justify: false, first-line-indent: 0pt)
      set text(
        font: fonts.heading,
        size: 9pt,
        weight: if it.level < 3 { "bold" } else { "regular" },
        style: if it.level == 2 { "italic" } else { "normal" },
        fill: if it.level == 1 { blue } else { gray },
      )
      if it.numbering != none [#counter(heading).display(it.numbering) ]
      upper(it.body)
    },
  )

  set figure(placement: top, gap: 0.6em)
  set place(clearance: 1.2em)
  show figure.where(kind: table): set figure(
    numbering: "I",
    supplement: words.table,
  )
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: words.figure)
  show figure.caption: it => context {
    set par(first-line-indent: 0pt)
    if it.kind == table {
      set text(size: 8pt)
      set par(justify: false)
      align(center, smallcaps[#caption-label(it, linebreak())#it.body])
    } else {
      set text(font: fonts.heading, size: 7pt)
      let caption = [#strong(caption-label(it)[. ])#it.body]
      layout(area => align(
        if measure(caption).width <= area.width { center } else {
          left
        },
        caption,
      ))
    }
  }
  set table(stroke: 0.5pt, inset: 4pt)
  show table: set text(size: 9pt)
  show table: set par(justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(spacing: 0.9em)

  place(top, scope: "parent", float: true, clearance: 0.82cm, {
    set par(first-line-indent: 0pt, justify: false)
    if notice.len() > 0 {
      pad(left: 0.09cm, text(size: 6pt, notice.join(linebreak())))
      v(0.46cm, weak: true)
    }
    {
      set par(leading: 0.44em)
      set text(font: fonts.heading, size: 20pt, weight: "bold")
      text(fill: blue, title)
    }
    v(0.46cm, weak: true)

    {
      set text(font: fonts.heading, size: 9pt, weight: "bold")
      author-line(article)
    }
    v(0.33cm, weak: true)
    set text(size: 7pt)
    affiliation-lines(article)
    v(0.28cm, weak: true)
    if dates.len() > 0 [
      \[#(
        dates.map(((key, date)) => [#words.at(key): #date]).join[, ]
      )\] \
    ]
    if contact != none [
      #words.contact: #authors.at(contact).name
      (email: #authors.at(contact).email)
    ]
    v(0.64cm, weak: true)

    set text(size: 10pt)
    set par(justify: true)
    let label = text.with(
      font: fonts.heading,
      size: 9pt,
      weight: "bold",
      fill: blue,
    )
    pad(x: 0.5cm, {
      [#label(words.abstract) — #in-language(abstract, lang)]
      let keywords = in-language(keywords, lang)
      if keywords.len() > 0 {
        v(0.52cm, weak: true)
        [#label(words.keywords) — #keywords.join[, ].]
      }
    })
  })

  body

  set std.bibliography(title: none, style: "jnteti.csl")
  show std.bibliography: set text(size: 8pt)
  show std.bibliography: set par(first-line-indent: 0pt)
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
