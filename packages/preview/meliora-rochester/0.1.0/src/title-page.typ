// Title page (`\maketitle` in `ur_thesis.sty`). Single-spaced; `\large`
// except the `\huge` title.

#import "metrics.typ": *
#import "headings.typ": drop-to

/// `ex` of `\large` Times (x-height 0.45em at 14.4pt).
#let large-ex = 0.45 * 14.4 * tpt
/// `\baselineskip` of `\large` at single spacing.
#let large-skip = baseline-skip("large", stretch: 1)
#let huge-skip = baseline-skip("huge", stretch: 1)

/// First baseline: `\topskip` + `\vspace{0.25in}` + top space of `center`
/// (13pt) + `\parskip` + `\baselineskip` of `\huge`.
#let title-baseline = 12 * tpt + 0.25in + 13 * tpt + par-skip + huge-skip

/// One centered paragraph of the title page whose first baseline sits `gap`
/// below the previous baseline.
#let title-block(gap, skip, body) = block(above: gap - line-top, below: 0pt, {
  set par(leading: skip - line-top)
  body
})

/// A block of `\large` text after `vskip` of explicit space.
#let large-block(vskip, body) = title-block(vskip + par-skip + large-skip, large-skip, body)

/// Lines separated by an empty line, as `ur_thesis.sty` writes `A\\~\\B`.
#let spaced-lines(first, second) = [#first \ #h(0pt) \ #second]

/// The title page. It carries page number i but shows no number.
///
/// -> content
#let title-page(
  title: none,
  author: none,
  submission: none,
  degree: none,
  supervisor: none,
  department: none,
  university: none,
  year: none,
) = page(header: none, {
  set align(center)
  set par(justify: false, first-line-indent: 0pt, spacing: 0pt)
  drop-to(title-baseline)
  block(below: 0pt, {
    set text(..text-size("huge"))
    set par(leading: leading-for("huge", stretch: 1))
    title
  })
  set text(..text-size("large"))
  large-block(2 * large-ex, [by])
  large-block(2 * large-ex, author)
  large-block(6 * large-ex, spaced-lines(..submission))
  large-block(2 * large-ex, degree)
  large-block(6 * large-ex, spaced-lines([Supervised by], supervisor))
  large-block(2 * large-ex, department)
  large-block(3 * large-ex, university)
  // The date's paragraph ends after the `\large` group closes, so its line
  // is placed with the body `\baselineskip`.
  title-block(1.5 * 14.4 * tpt + par-skip + line-top, large-skip, str(year))
})
