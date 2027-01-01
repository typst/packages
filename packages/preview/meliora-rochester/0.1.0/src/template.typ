// The `dissertation` template function and its public helpers.

#import "metrics.typ": par-indent, tpt
#import "logos.typ": LaTeX, TeX
#import "compat.typ": resolve as resolve-compat
#import "state.typ": compat-switches, font-families, in-appendix
#import "page.typ": page-settings
#import "typography.typ": typography
#import "headings.typ": numbering-appendix, numbering-main, show-heading, unnumbered-deep
#import "title-page.typ": title-page
#import "front-matter.typ": dedication as dedication-page, front-matter-section
#import "outlines.typ": list-of, table-of-contents
#import "body.typ": show-quote-block, show-raw-block, show-raw-ot1
#import "bibliography.typ": plainnat-style, show-bibliography, show-cite
#import "footnotes.typ": footnote-clearance, footnotes
#import "lists.typ": lists
#import "math.typ": equation-numbering, show-display
#import "floats.typ": float-numbering, show-caption, show-figure, tables
#import "page-shrink.typ": page-shrink

/// Fonts matching pdfTeX's `times` package: URW Nimbus Roman and Nimbus Mono
/// (metric clones of Times and Courier), with TeX Gyre fallbacks; math stays
/// Computer Modern as in the LaTeX template.
#let default-fonts = (
  serif: ("Nimbus Roman", "TeX Gyre Termes"),
  mono: ("Nimbus Mono PS", "TeX Gyre Cursor"),
  math: ("New Computer Modern Math",),
)

/// The default fonts with "Nimbus Roman TeX" first: Nimbus Roman with the
/// kerning of TeX's Times metrics, built by `tools/make_tex_fonts.py`. Pass
/// as `fonts: tex-fonts` once it is installed.
#let tex-fonts = default-fonts + (serif: ("Nimbus Roman TeX",) + default-fonts.serif)

/// Merge font settings over the defaults; a single family may be a string.
#let resolve-fonts(fonts) = {
  let fonts = default-fonts + fonts
  fonts.keys().map(key => {
    let families = fonts.at(key)
    (key, if type(families) == str { (families,) } else { families })
  }).to-dict()
}

/// hyperref's link color in the LaTeX template, `rgb(0, 0, 0.5)`.
#let dark-blue = rgb(0%, 0%, 50%)

/// Typeset a dissertation. Use as `#show: dissertation.with(..)`.
///
/// The front matter is passed as arguments and printed in the order the
/// dissertation manual requires; the document body is the main matter and
/// starts with the first chapter (`= Introduction`).
///
/// - title (content): title, in upper and lower case.
/// - author (str, content): the candidate's name. Only a string is written to
///   the PDF metadata.
/// - supervisor (content): advisor(s), each preceded by "Professor".
/// - department (content): department (or program) and school; separate lines with `\`.
/// - degree (content): degree sought.
/// - university (content): university and its location.
/// - year (int): year of expected degree conferral.
/// - proposal (bool): typeset a thesis proposal instead of a dissertation.
/// - dedication (content, none): dedication text.
/// - list-of-tables (bool): print a list of tables.
/// - list-of-figures (bool): print a list of figures.
/// - figure-lists (array): further lists of figure kinds after the list of
///   figures, as `(title: [List of Algorithms], kind: "algorithm")`
///   dictionaries; listed in the table of contents like the others.
/// - extra-lists (content, none): further lists (symbols, abbreviations) after those.
/// - biographical-sketch (content): the biographical sketch.
/// - acknowledgments (content, none): acknowledgments.
/// - abstract (content): the abstract.
/// - contributors (content): contributors and funding sources.
/// - extra-front-matter (content, none): further front-matter sections, e.g. a disclaimer
///   made with `front-matter-section`.
/// - foreword (content, none): a foreword, which starts the arabic page numbering.
/// - fonts (dictionary): `serif`, `mono` and `math` font families; keys not
///   given keep their default.
/// - link-color (color): color of links, citations and table-of-contents entries.
/// - compat (bool, dictionary): TeX emulation switches, listed in the README
///   under "TeX emulation".
/// - body (content): the main matter.
/// -> content
#let dissertation(
  title: none,
  author: none,
  supervisor: none,
  department: none,
  degree: [Doctor of Philosophy],
  university: [University of Rochester \ Rochester, New York],
  year: datetime.today().year(),
  proposal: false,
  dedication: none,
  list-of-tables: true,
  list-of-figures: true,
  figure-lists: (),
  extra-lists: none,
  biographical-sketch: none,
  acknowledgments: none,
  abstract: none,
  contributors: none,
  extra-front-matter: none,
  foreword: none,
  fonts: default-fonts,
  link-color: dark-blue,
  compat: true,
  body,
) = {
  for (name, value) in (title: title, author: author, supervisor: supervisor, department: department) {
    assert(value != none, message: "dissertation: `" + name + "` is required")
  }
  let switches = resolve-compat(compat)
  let fonts = resolve-fonts(fonts)

  set document(title: title, author: if type(author) == str { author } else { () })
  set page(..page-settings, numbering: "i")
  compat-switches.update(switches)
  font-families.update(fonts)
  show: typography.with(fonts, switches)

  set heading(numbering: numbering-main)
  show: unnumbered-deep
  show heading: show-heading.with(page-shrink: switches.page-shrink)
  show: footnotes
  show: lists
  show: tables
  set math.equation(numbering: equation-numbering, supplement: none)
  show math.equation.where(block: true): show-display.with(
    short-skips: switches.display-skips,
    page-shrink: switches.page-shrink,
  )
  set figure(numbering: float-numbering, placement: none)
  set figure.caption(separator: [: ])
  show figure: show-figure
  show figure.caption: show-caption
  show raw.where(block: true): show-raw-block
  show raw: it => if switches.verbatim-glyphs { show-raw-ot1(it) } else { it }
  show quote.where(block: true): show-quote-block
  show link: set text(fill: link-color)
  show ref: set text(fill: link-color)
  show cite: show-cite(link-color, switches.citation-link-parens)
  set bibliography(style: plainnat-style, title: none)
  show bibliography: show-bibliography

  title-page(
    title: title,
    author: author,
    submission: if proposal {
      ([Thesis Proposal], [for the Degree])
    } else {
      ([Submitted in Partial Fulfillment of the], [Requirements for the Degree])
    },
    degree: degree,
    supervisor: supervisor,
    department: department,
    university: university,
    year: year,
  )
  if dedication != none { dedication-page(dedication) }
  table-of-contents(link-color, switches.page-shrink)
  if list-of-tables { list-of([List of Tables], table, link-color, switches.page-shrink) }
  if list-of-figures { list-of([List of Figures], image, link-color, switches.page-shrink) }
  for extra in figure-lists { list-of(extra.title, extra.kind, link-color, switches.page-shrink) }
  extra-lists
  if biographical-sketch != none { front-matter-section([Biographical Sketch], biographical-sketch) }
  if acknowledgments != none { front-matter-section([Acknowledgments], acknowledgments) }
  if abstract != none { front-matter-section([Abstract], abstract) }
  if contributors != none {
    front-matter-section([Contributors and Funding Sources], contributors)
  }
  extra-front-matter

  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  show: body => if switches.page-shrink { page-shrink(footnote-clearance, body) } else { body }
  if foreword != none { front-matter-section([Foreword], foreword) }
  body
}

/// A paragraph indent. LaTeX indents a paragraph that follows a list, quote
/// or verbatim block after a blank line; Typst never does, so start such a
/// paragraph with `#indent`.
#let indent = h(par-indent)

/// Start the appendices: chapters are lettered A, B, ... Use as
/// `#show: appendix`.
///
/// -> content
#let appendix(body) = {
  in-appendix.update(true)
  counter(heading).update(0)
  set heading(numbering: numbering-appendix)
  body
}

