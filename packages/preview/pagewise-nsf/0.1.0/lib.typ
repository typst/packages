// pagewise-nsf: NSF Project Description with draft-time checks.
// Formatting follows the NSF Proposal & Award Policies & Procedures Guide (PAPPG, Chapter II.D.2):
// letter paper, margins >= 1 inch, <= 6 lines of text per vertical inch, no page numbers
// (Research.gov paginates), and one of the approved fonts at its minimum size.
// Always check your program solicitation: it can override the PAPPG.

// Approved fonts and their minimum sizes (PAPPG II.D.2.a).
#let nsf-fonts = (
  "Arial": 10pt,
  "Courier New": 10pt,
  "Palatino Linotype": 10pt,
  "Times New Roman": 11pt,
  "Computer Modern": 11pt,
  "New Computer Modern": 11pt,
)

#let warning-box(msg) = block(
  width: 100%,
  inset: 6pt,
  radius: 2pt,
  fill: rgb("#fdecea"),
  stroke: 0.6pt + rgb("#b3261e"),
  text(size: 9pt, fill: rgb("#b3261e"), font: "New Computer Modern", msg),
)

#let ok-box(msg) = block(
  width: 100%,
  inset: 6pt,
  radius: 2pt,
  fill: rgb("#e8f3ec"),
  stroke: 0.6pt + rgb("#1e6b3a"),
  text(size: 9pt, fill: rgb("#1e6b3a"), font: "New Computer Modern", msg),
)

#let heading-text(it) = {
  if type(it.body) == str { it.body } else if it.body.has("text") { it.body.text } else {
    // flatten sequences of text
    let parts = if it.body.has("children") { it.body.children } else { () }
    parts.filter(c => c.has("text")).map(c => c.text).join("")
  }
}

/// The NSF Project Description.
/// - title: proposal title (shown in draft mode only; NSF takes the title from the cover sheet)
/// - page-limit: 15 for most programs; set what your solicitation says
/// - font / size: must be one of `nsf-fonts` at or above its minimum
/// - draft: true shows the check panel on page 1; set false for the PDF you upload
#let project-description(
  title: none,
  page-limit: 15,
  font: "New Computer Modern",
  size: 11pt,
  draft: true,
  body,
) = {
  set document(title: if title != none { title } else { "Project Description" })
  set page(paper: "us-letter", margin: 1in, numbering: none, header: none, footer: none)
  set text(font: font, size: size, lang: "en")
  // baseline-to-baseline >= 12pt keeps it at <= 6 lines per inch
  set par(justify: true, leading: 0.62em, spacing: 0.9em)
  set heading(numbering: "1.1")
  show heading.where(level: 1): set text(size: size + 1pt, weight: "bold")
  show heading.where(level: 2): set text(size: size, weight: "bold")
  show heading: set block(above: 1.1em, below: 0.6em)
  show link: set text(fill: rgb("#1d4f91"))

  if draft {
    context {
      let pages = counter(page).final().first()
      let heads = query(heading).map(heading-text)
      let has-bi = heads.any(h => lower(h).contains("broader impacts"))
      let has-prior = heads.any(h => lower(h).contains("prior nsf support"))
      let urls = query(link).filter(l => type(l.dest) == str).len()
      let min = nsf-fonts.at(font, default: none)
      let issues = ()
      if pages > page-limit { issues.push[*#pages pages, limit #page-limit.* Cut #(pages - page-limit) page(s) before you upload.] }
      if min == none { issues.push[Font *#font* is not on the PAPPG list (Arial, Courier New, Palatino Linotype >= 10 pt; Times New Roman, Computer Modern >= 11 pt).] }
      else if size < min { issues.push[#font needs at least #min (you set #size).] }
      if not has-bi { issues.push[No heading contains *Broader Impacts*. The PAPPG requires a separate section with that label.] }
      if not has-prior { issues.push[No *Results from Prior NSF Support* heading. Required if any PI/co-PI had NSF funding in the past 5 years; ignore otherwise.] }
      if urls > 0 { issues.push[#urls URL(s) found. NSF asks that the Project Description be self-contained; reviewers need not follow links.] }
      let head = [*Pagewise draft check* (set `draft: false` before uploading): #pages of #page-limit pages.]
      if issues.len() == 0 { ok-box[#head All checks pass.] } else {
        warning-box[#head #list(..issues)]
      }
      v(4pt)
    }
  }
  body
}
