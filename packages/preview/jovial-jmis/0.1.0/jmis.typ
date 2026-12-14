// jmis.typ — Journal of Management Information Systems (JMIS) submission template.
//
// Follows the JMIS "Information for Contributors" page
// (https://www.jmis-web.org/info-for-contributors):
//   - 12-point type, double-spaced, left-justified, numbered pages
//   - anonymized manuscript: the title page (authors, affiliations, funding)
//     goes in the cover letter instead; see `jmis-title-page` below
//   - abstract of up to 150 words with no citations, followed by key words
//   - figures and tables collected at the end of the paper, with their
//     placement marked in the text
//   - references alphabetized and numbered, cited as [9]
// Anything the guidelines leave open (margins, typeface, headings) follows
// common manuscript conventions: US Letter, 1-inch margins, Times New Roman.

// Times New Roman, which Windows and macOS include. (A fallback list would
// make Typst warn about every family that is not installed.)
#let _fonts = "Times New Roman"

// Double spacing. Calibrated against Word/LaTeX double-spaced 12pt output.
#let _double = 1.85em
#let _single = 0.65em

// True while the end-of-paper figure section is being laid out.
#let _at-end = state("jovial-jmis-at-end", false)

// Shared page and text setup for the manuscript and the title page.
#let _base(title, body) = {
  set document(title: title)
  set page(
    paper: "us-letter",
    margin: 1in,
    numbering: "1",
    number-align: center + bottom,
  )
  set text(font: _fonts, size: 12pt, lang: "en")
  set par(justify: false, leading: _double, spacing: _double)

  // Headings: all 12pt and left-aligned. Level 1 bold, level 2 bold italic,
  // level 3 italic.
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: _double, below: _double)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  body
}

// Renders a figure's number, e.g. "Table 2", for the end-of-paper section.
#let _figure-label(f) = {
  let n = f.counter.at(f.location())
  [#f.supplement #numbering(f.numbering, ..n)]
}

// Re-renders every figure and table, one per page, after the body.
#let _figures-section() = context {
  let figures = query(figure).filter(f => f.numbering != none)
  for f in figures {
    pagebreak(weak: true)
    _at-end.update(true)
    block(width: 100%, breakable: false, {
      set par(leading: _single, spacing: _single, first-line-indent: 0pt)
      set align(center)
      let caption = if f.caption != none {
        block(width: 100%)[*#_figure-label(f).* #f.caption.body]
      } else {
        block(strong(_figure-label(f)))
      }
      if f.kind == table {
        caption
        v(0.5em)
        f.body
      } else {
        f.body
        v(0.5em)
        caption
      }
    })
  }
}

/// Anonymized JMIS manuscript.
///
/// - title (content): Manuscript title.
/// - abstract (content, none): Up to 150 words, no citations.
/// - keywords (array): Key words and phrases.
/// - figures-at-end (bool): Collect figures and tables at the end of the paper
///   (JMIS requirement) and leave an "[Insert Figure N about here]" marker in
///   the text. Set to false to keep them inline while drafting.
/// - heading-numbering (none, str): Numbering pattern for headings, e.g. "1.1".
///   JMIS doesn't number headings, so the default is none.
/// - paragraph-style (str): "indent" (first-line indent) or "block"
///   (no indent, space between paragraphs).
#let jmis(
  title: [Untitled],
  abstract: none,
  keywords: (),
  figures-at-end: true,
  heading-numbering: none,
  paragraph-style: "indent",
  body,
) = {
  show: _base.with(title)
  set par(
    first-line-indent: (amount: if paragraph-style == "indent" { 0.5in } else { 0pt }, all: true),
    spacing: if paragraph-style == "block" { 2.5em } else { _double },
  )

  // References: JMIS numbered style, single-spaced within entries.
  set bibliography(style: "journal-of-management-information-systems.csl")
  show bibliography: it => {
    set par(leading: _single, spacing: _double, first-line-indent: 0pt)
    it
  }

  // Footnotes, figures and tables are single-spaced.
  show footnote.entry: set par(leading: _single, spacing: _single, first-line-indent: 0pt)
  show figure: set par(leading: _single, spacing: _single, first-line-indent: 0pt)
  show figure: set block(above: _double, below: _double)
  set figure.caption(separator: [. ])
  show figure.caption: it => context [
    *#it.supplement #it.counter.display(it.numbering)#it.separator*#it.body
  ]
  show figure.where(kind: table): set figure.caption(position: top)

  set heading(numbering: heading-numbering)

  // Placement markers for figures and tables moved to the end.
  show figure: it => {
    if figures-at-end and it.numbering != none {
      context {
        if _at-end.get() {
          it
        } else {
          align(center, block(above: _double, below: _double)[
            \[Insert #_figure-label(it) about here\]
          ])
        }
      }
    } else {
      it
    }
  }

  // Front matter.
  align(center, text(weight: "bold", title))

  if abstract != none {
    align(center, text(weight: "bold")[Abstract])
    block(width: 100%, {
      set par(first-line-indent: 0pt)
      abstract
    })
  }

  if keywords.len() > 0 {
    block(width: 100%, {
      set par(first-line-indent: 0pt)
      [*Key words and phrases:* #keywords.join(", ")]
    })
  }

  pagebreak(weak: true)

  body

  if figures-at-end {
    _figures-section()
  }
}

/// Title page for the JMIS cover letter (submitted separately from the
/// anonymized manuscript). Use it with a show rule in its own file.
///
/// - title (content): Manuscript title.
/// - authors (array): Dictionaries with `name` and `affiliation`, plus
///   optional `address`, `email`, `phone`, and `bio`.
/// - corresponding (int): Index (from 0) of the corresponding author.
/// - funding (content, none): Funding sources to acknowledge.
/// - acknowledgments (content, none): Other acknowledgments.
#let jmis-title-page(
  title: [Untitled],
  authors: (),
  corresponding: 0,
  funding: none,
  acknowledgments: none,
  body,
) = {
  show: _base.with(title)

  align(center, text(weight: "bold", title))

  for (i, a) in authors.enumerate() {
    block(width: 100%, breakable: false, {
      set par(leading: _single, spacing: _single)
      align(center)[
        *#a.name*#if i == corresponding [\*] \
        #a.affiliation
        #if a.at("address", default: none) != none [\ #a.address]
        #if a.at("email", default: none) != none [\ #link("mailto:" + a.email, a.email)]
        #if a.at("phone", default: none) != none [\ #a.phone]
      ]
    })
  }

  if authors.len() > 0 {
    block(width: 100%)[\* Corresponding author]
  }

  if funding != none {
    heading(level: 1, numbering: none, outlined: false)[Funding]
    funding
  }

  if acknowledgments != none {
    heading(level: 1, numbering: none, outlined: false)[Acknowledgments]
    acknowledgments
  }

  let bios = authors.filter(a => a.at("bio", default: none) != none)
  if bios.len() > 0 {
    heading(level: 1, numbering: none, outlined: false)[About the Authors]
    for a in bios {
      [*#a.name* #a.bio]
      parbreak()
    }
  }

  body
}
