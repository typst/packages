// jais.typ — Journal of the Association for Information Systems (JAIS)
// submission template.
//
// Follows the JAIS author information page
// (https://aisel.aisnet.org/jais/authorinfo.html) and the JAIS Style Guide
// (https://aisel.aisnet.org/jais/style_for_authors.pdf, March 2021):
//   - Times New Roman 12 pt, double-spaced
//   - numbered headings ("1", "1.1", "1.1.1"), at most three levels, 14/12/11
//     pt as in the style guide
//   - title 18 pt bold, centered and single-spaced, as in the style guide
//   - title, headings and captions in the style guide's dark blue
//   - tables: caption above, 1/4 pt borders between cells, bold header row
//   - figures: caption below
//   - footnotes (no endnotes), left-justified, no space between them
//   - indented quotations (over 40 words) in italics, citation upright
//   - no en dashes: ranges and everything else take a hyphen (§5.4)
//   - APA 7th edition references, without DOIs (§6)
//   - double-blind review: anonymous by default, author names only in the
//     named build
// Anything the guidelines leave open (page size, margins, paragraph style)
// follows the style guide's own layout: US Letter, 1-inch margins, justified
// block paragraphs.

// Times New Roman, which Windows and macOS include. (A fallback list would
// make Typst warn about every family that is not installed.)
#let _fonts = "Times New Roman"

// Double spacing. Calibrated against Word/LaTeX double-spaced 12pt output.
// The dark blue of the style guide's title, headings and captions (Word's
// "Text 2" theme color).
#let _blue = rgb("#1f497d")

#let _double = 1.85em
#let _single = 0.65em

// Set by `jais` and read by `anon`, `acknowledgments` and `note`.
#let _anonymous = state("jaunty-jais-anonymous", true)
#let _show-notes = state("jaunty-jais-notes", false)

// Plain text of a name, for the PDF metadata.
#let _plain(it) = {
  if type(it) == str { it }
  else if it.has("text") { it.text }
  else if it.has("children") { it.children.map(_plain).join() }
  else if it.has("body") { _plain(it.body) }
  else if it == [ ] { " " }
  else { "" }
}

// `anonymous: auto` reads `--input anonymous=...` and defaults to true.
#let _resolve-anonymous(anonymous) = {
  if anonymous != auto { return anonymous }
  let v = lower(sys.inputs.at("anonymous", default: "true"))
  not (v in ("false", "no", "0"))
}

#let _author-block(authors) = {
  let n = authors.len()
  set par(justify: false, leading: _single, spacing: _single, first-line-indent: 0pt)
  block(width: 100%, above: _double, below: _double, grid(
    columns: (1fr,) * calc.min(n, 3),
    row-gutter: 1.5em,
    column-gutter: 1em,
    ..authors.map(a => align(center, {
      a.name
      for key in ("affiliation", "email") {
        let v = a.at(key, default: none)
        if v != none {
          linebreak()
          if key == "email" and type(v) == str { link("mailto:" + v, v) } else { v }
        }
      }
    })),
  ))
}

/// JAIS manuscript.
///
/// - title (content): Manuscript title.
/// - authors (array): Dictionaries with `name` and optional `affiliation`
///   and `email`. Printed only when `anonymous` is false.
/// - anonymous (auto, bool): Hide author names (block and PDF metadata),
///   acknowledgments and `anon[...]` text for double-blind review. `auto`
///   reads `--input anonymous=false` from the command line and is otherwise
///   true.
/// - notes (auto, bool): Show `note[...]` drafting notes. `auto` shows them
///   in the named build and hides them in the anonymous one.
/// - dois (bool): Print DOIs in the reference list. JAIS doesn't routinely
///   use them.
/// - abstract (content, none): Abstract.
/// - keywords (array): Keywords.
/// - paragraph-style (str): "block" (no indent, space between paragraphs, as
///   in JAIS's style guide) or "indent" (first-line indent).
#let jais(
  title: [Untitled],
  authors: (),
  anonymous: auto,
  notes: auto,
  dois: false,
  abstract: none,
  keywords: (),
  paragraph-style: "block",
  body,
) = {
  let anonymous = _resolve-anonymous(anonymous)
  let notes = if notes == auto { not anonymous } else { notes }

  // No author names in the PDF metadata of the anonymous build.
  set document(title: title, author: if anonymous { () } else { authors.map(a => _plain(a.name)) })
  _anonymous.update(anonymous)
  _show-notes.update(notes)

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

  // JAIS uses no en dashes (Style Guide §5.4): ranges take a hyphen.
  show "–": "-"

  // Headings: numbered 1 / 1.1 / 1.1.1, bold, blue, left-aligned and
  // single-spaced. As in the style guide, levels 1-3 are 14, 12 and 11 pt,
  // and their text starts 0.3, 0.4 and 0.5 in from the margin, with a
  // wrapped line aligned under the text.
  set heading(numbering: "1.1")
  show heading: set text(size: 11pt, weight: "bold", fill: _blue)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading: set block(above: _double, below: _double)
  show heading: set par(leading: _single, justify: false, first-line-indent: 0pt)
  show heading: it => {
    if it.numbering == none { return it }
    let indent = (0.3in, 0.4in, 0.5in).at(calc.min(it.level, 3) - 1)
    block(grid(
      columns: (indent, 1fr),
      counter(heading).display(it.numbering),
      it.body,
    ))
  }

  // References: APA 7th edition, single-spaced, with 6 pt between entries
  // as in the style guide's own reference list (keeps long lists short).
  set bibliography(style: "apa.csl")
  show bibliography: it => {
    set par(leading: _single, spacing: _single + 6pt, first-line-indent: 0pt)
    // Typst's CSL engine doesn't collapse a title's "?" or "!" with the
    // period that follows it (APA 9.19), and prints "(2024,)" for some
    // entries that have only a year.
    show "?.": "?"
    show "!.": "!"
    show regex("(\d{4}[a-z]?|n\.d\.),\)"): m => m.text.replace(",)", ")")
    // JAIS does not routinely use DOIs (Style Guide §6).
    show link: l => if not dois and type(l.dest) == str and l.dest.starts-with("https://doi.org/") { } else { l }
    it
  }

  // Narrative citations join authors with "and", parenthetical ones with
  // "&" (Style Guide §6.1). The APA style prints "&" in both.
  show cite: it => {
    if it.form in ("prose", "author") { show " & ": " and "; it } else { it }
  }

  // Footnotes: single-spaced, left-justified from the margin, one space
  // after the number, no space between them (Style Guide §5.5).
  set footnote.entry(indent: 0pt, gap: _single)
  show footnote.entry: set par(leading: _single, spacing: _single, justify: false, first-line-indent: 0pt)
  show footnote.entry: it => {
    let loc = it.note.location()
    let n = numbering(it.note.numbering, ..counter(footnote).at(loc))
    link(loc, super(n))
    [ ]
    it.note.body
  }

  // Long (block) quotations are indented and italic. The citation follows
  // the closing period and is not italicized (Style Guide §3.2).
  show quote.where(block: true): it => {
    let source = it.attribution
    if type(source) == label { source = cite(source) }
    pad(x: 0.5in, block({
      emph(it.body)
      if source != none { [ ] + source }
    }))
  }

  // Figures and tables: single-spaced, centered captions in bold blue
  // ("Table 1. Title"). Table captions go above the table, figure captions below.
  show figure: set block(above: _double, below: _double)
  show figure: set par(leading: _single, spacing: _single, first-line-indent: 0pt, justify: false)
  set figure.caption(separator: [. ])
  show figure.caption: it => context text(fill: _blue)[
    *#it.supplement #it.counter.display(it.numbering)#it.separator#it.body*
  ]
  show figure.where(kind: table): set figure.caption(position: top)

  // Tables: 1/4 pt borders between cells, bold header row, single-spaced
  // unjustified 10 pt text. The first column is left-aligned and the others
  // centered, as in the style guide's Table 1.
  set table(
    stroke: 0.25pt,
    inset: (x: 6pt, y: 4pt),
    align: (x, y) => (if x == 0 { left } else { center }) + horizon,
  )
  show table: set text(size: 10pt)
  show table: set par(leading: _single, spacing: _single, justify: false, first-line-indent: 0pt)
  show table.cell.where(y: 0): strong

  // Front matter. The title is set as in the style guide: 18 pt bold blue,
  // centered, single-spaced.
  block(width: 100%, below: _double, {
    set par(justify: false, leading: _single, first-line-indent: 0pt)
    align(center, text(size: 18pt, weight: "bold", fill: _blue, title))
  })

  if not anonymous and authors.len() > 0 {
    _author-block(authors)
  }

  if abstract != none {
    align(center, text(weight: "bold", fill: _blue)[Abstract])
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

/// Text that would identify the authors (institution, IRB number, funding,
/// self-citations in the first person). Prints `mask` in the anonymous build
/// and `body` otherwise.
#let anon(body, mask: [[masked for review]]) = context {
  if _anonymous.get() { mask } else { body }
}

/// An unnumbered "Acknowledgments" section, printed only in the named build.
/// JAIS wants acknowledgments in the cover letter during review. Put it
/// before the bibliography.
#let acknowledgments(body, title: [Acknowledgments]) = context {
  if not _anonymous.get() {
    heading(numbering: none, title)
    body
  }
}

/// A drafting note for the authors, shown only when `jais(notes: ...)`
/// allows it (by default, in the named build but not the anonymous one).
#let note(body, tag: [NOTE]) = context {
  if _show-notes.get() {
    text(fill: rgb("#b03000"), size: 9.5pt)[*#tag:* #body]
  }
}

/// Starts the appendices: a page break, then level-1 headings become
/// "Appendix A. Title", "Appendix B. Title", with subsections A.1, A.2, and
/// tables and figures numbered A1, A2, ... within each appendix.
/// `online: true` gives "Online Appendix S1. Title", subsections S1.1 and
/// tables S1.1, S1.2, ..., for a separate supplementary file.
/// Use as `#show: appendix` after the bibliography.
#let appendix(online: false, body) = {
  pagebreak(weak: true)
  let name = if online [Online Appendix] else [Appendix]
  // A function, not the pattern "S1.1": references drop a pattern's prefix.
  let pattern = if online { (..n) => "S" + numbering("1.1", ..n.pos()) } else { "A.1" }
  counter(heading).update(0)
  set heading(numbering: pattern, supplement: name)
  show heading.where(level: 1): it => {
    if it.numbering == none { return it }
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: raw)).update(0)
    block(sticky: true, [#name #counter(heading).display(pattern). #it.body])
  }
  set figure(numbering: n => {
    let a = numbering(if online { "S1" } else { "A" }, counter(heading).get().first())
    a + (if online { "." } else { "" }) + str(n)
  })
  body
}

/// A cross-reference that works across the article and a separate online
/// appendix: a normal reference when `target` is in this document, otherwise
/// a pointer such as "Online Appendix S4" (when `appendix` starts with "S")
/// or "Appendix A in the article".
#let xref(target, appendix) = context {
  if query(target).len() > 0 { ref(target) }
  else if appendix.starts-with("S") [Online Appendix #appendix]
  else [Appendix #appendix in the article]
}
