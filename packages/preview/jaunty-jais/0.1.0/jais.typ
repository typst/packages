// jais.typ — Journal of the Association for Information Systems (JAIS)
// submission template.
//
// Follows the JAIS author information page
// (https://aisel.aisnet.org/jais/authorinfo.html) and the JAIS Style Guide
// (https://aisel.aisnet.org/jais/style_for_authors.pdf, March 2021):
//   - Times New Roman 12 pt, double-spaced
//   - numbered headings ("1", "1.1", "1.1.1"), at most three levels
//   - tables: caption above, 1/4 pt borders between cells, bold header row
//   - figures: caption below
//   - footnotes (no endnotes), left-justified, no space between them
//   - indented quotations (over 40 words) in italics
//   - APA 7th edition references
//   - double-blind review: no author names in the manuscript
// Anything the guidelines leave open (page size, margins, paragraph style)
// follows the style guide's own layout: US Letter, 1-inch margins, justified
// block paragraphs.

// Times New Roman, which Windows and macOS include. (A fallback list would
// make Typst warn about every family that is not installed.)
#let _fonts = "Times New Roman"

// Double spacing. Calibrated against Word/LaTeX double-spaced 12pt output.
#let _double = 1.85em
#let _single = 0.65em

/// Anonymized JAIS manuscript.
///
/// - title (content): Manuscript title.
/// - abstract (content, none): Abstract.
/// - keywords (array): Keywords.
/// - paragraph-style (str): "block" (no indent, space between paragraphs, as
///   in JAIS's style guide) or "indent" (first-line indent).
#let jais(
  title: [Untitled],
  abstract: none,
  keywords: (),
  paragraph-style: "block",
  body,
) = {
  set document(title: title)
  set page(
    paper: "us-letter",
    margin: 1in,
    numbering: "1",
    number-align: center + bottom,
  )
  set text(font: _fonts, size: 12pt, lang: "en")
  set par(
    justify: true,
    leading: _double,
    spacing: if paragraph-style == "block" { 2.5em } else { _double },
    first-line-indent: (amount: if paragraph-style == "indent" { 0.5in } else { 0pt }, all: true),
  )

  // Headings: numbered 1 / 1.1 / 1.1.1, bold, 12pt, left-aligned.
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: _double, below: _double)
  show heading: it => {
    if it.numbering == none { return it }
    block({
      counter(heading).display(it.numbering)
      h(0.75em)
      it.body
    })
  }

  // References: APA 7th edition, single-spaced within entries.
  set bibliography(style: "apa.csl")
  show bibliography: it => {
    set par(leading: _single, spacing: _double, first-line-indent: 0pt)
    it
  }

  // Footnotes: single-spaced, left-justified, no space between them.
  show footnote.entry: set par(leading: _single, spacing: _single, justify: false, first-line-indent: 0pt)

  // Long (block) quotations are indented and italic.
  show quote.where(block: true): set text(style: "italic")
  show quote.where(block: true): set pad(x: 0.5in)

  // Figures and tables: single-spaced, bold "Table 1." labels, centered
  // captions. Table captions go above the table, figure captions below.
  show figure: set block(above: _double, below: _double)
  show figure: set par(leading: _single, spacing: _single, first-line-indent: 0pt, justify: false)
  set figure.caption(separator: [. ])
  show figure.caption: it => context [
    *#it.supplement #it.counter.display(it.numbering)#it.separator#it.body*
  ]
  show figure.where(kind: table): set figure.caption(position: top)

  // Tables: 1/4 pt borders between cells, bold header row.
  set table(stroke: 0.25pt, inset: (x: 6pt, y: 4pt))
  show table.cell.where(y: 0): strong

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
      [*Keywords:* #keywords.join(", ")]
    })
  }

  pagebreak(weak: true)

  body
}

/// Starts the appendices: a page break, then level-1 headings become
/// "Appendix A. Title", "Appendix B. Title", with subsections A.1, A.2.
/// Use as `#show: appendix` after the bibliography.
#let appendix(body) = {
  pagebreak(weak: true)
  counter(heading).update(0)
  set heading(numbering: (..n) => {
    let n = n.pos()
    if n.len() == 1 { "Appendix " + numbering("A.", ..n) } else { numbering("A.1", ..n) }
  })
  body
}
