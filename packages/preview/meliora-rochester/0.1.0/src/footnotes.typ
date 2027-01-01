// Footnotes (`report.cls` with the rule and spacing of `ur_thesis.sty`).

#import "metrics.typ": *

/// `\footnotesep` in `ur_thesis.sty`: height of the strut that starts each
/// footnote, so consecutive footnotes are this far apart plus the strut depth.
#let footnote-sep = 10 * tpt
/// Depth of the strut that ends each footnote: 0.3 of the footnote
/// `\baselineskip` (18pt at one and a half spacing).
#let footnote-strut-depth = 0.3 * baseline-skip("footnotesize")
/// The footnote rule: 0.4pt thick, 0.4 of the text width, 2.6pt above the
/// first footnote's strut (`\footnoterule` in `ur_thesis.sty`).
#let footnote-rule = {
  rect(width: 0.4 * text-width, height: 0.4 * tpt, fill: black, stroke: none)
  v(2.6 * tpt, weak: false)
}
/// `\skip\footins` (10.8pt) less the rule's 1pt upward kern, from the depth of
/// the last text line to the rule. Typst lines end at their baseline, so a
/// typical descender depth is added.
#let footnote-clearance = 10.8 * tpt - 1 * tpt + 2.5979 * tpt
/// Width of the box the footnote mark is right-aligned in (1.8em at 10pt).
#let footnote-mark-width = 18 * tpt

/// A superscript footnote mark as `\@makefnmark` sets it: script size,
/// raised by the math superscript shift, followed by `\scriptspace`.
#let footnote-mark(number, size) = box(move(
  dy: -0.363 * size,
  text(size: size * (if size >= 12 * tpt { 2 / 3 } else { 0.7 }), number),
)) + h(0.5 * tpt)

/// Show rule for footnote entries: footnote size at one and a half spacing,
/// the mark right-aligned in a 1.8em box, later lines flush left.
#let show-footnote-entry(it) = {
  let note = it.note
  let number = numbering(note.numbering, ..counter(footnote).at(note.location()))
  set text(size: sizes.footnotesize.size, top-edge: footnote-sep)
  set par(
    leading: baseline-skip("footnotesize") - footnote-sep,
    first-line-indent: 0pt,
    hanging-indent: 0pt,
  )
  box(width: footnote-mark-width, align(right, link(note.location(), footnote-mark(
    number,
    sizes.footnotesize.size,
  ))))
  note.body
}

/// Footnote settings, applied to the whole document.
#let footnotes(body) = {
  set footnote.entry(
    separator: footnote-rule,
    clearance: footnote-clearance,
    gap: footnote-strut-depth,
    indent: 0pt,
  )
  show footnote.entry: show-footnote-entry
  show footnote: it => context {
    let number = numbering(it.numbering, ..counter(footnote).at(it.location()))
    footnote-mark(number, text.size)
  }
  body
}
