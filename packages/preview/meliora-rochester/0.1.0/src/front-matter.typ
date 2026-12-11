// Front-matter pages: dedication and the `\chapter*` sections that
// `ur_thesis.sty` defines as environments.

#import "metrics.typ": *

/// The dedication page: centered italic text, with the free space above and
/// below in a 1:3 ratio (`\vspace*{\stretch{1}}` ... `\vspace*{\stretch{3}}`).
///
/// -> content
#let dedication(body) = {
  pagebreak(weak: true)
  // `\topskip` (12pt) before the first stretch; `center` adds 13pt plus
  // `\parskip` above its line and 13pt below it.
  v(top-overhang + 12 * tpt)
  // Block spacing next to fractional spacing is discarded, so all space
  // here is explicit.
  v(1fr)
  v(13 * tpt + par-skip)
  block(width: 100%, above: 0pt, below: 0pt, {
    set par(first-line-indent: 0pt)
    align(center, emph(body))
  })
  v(13 * tpt)
  v(3fr)
}

/// A front-matter section such as the abstract: an unnumbered chapter that
/// appears in the table of contents. Its first paragraph is indented, as in
/// LaTeX, where `\addcontentsline` follows the heading.
///
/// - title (content): the heading.
/// - body (content): the text.
/// -> content
#let front-matter-section(title, body) = {
  heading(level: 1, numbering: none, outlined: true, title)
  set par(first-line-indent: (amount: par-indent, all: true))
  body
}
