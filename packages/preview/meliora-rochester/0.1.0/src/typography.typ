// Body text: fonts, spacing, paragraphs and TeX spacing emulation.

#import "metrics.typ": *
#import "state.typ": font-families

/// Matches a sentence end followed by a space, the way TeX's
/// `\nonfrenchspacing` finds one: `.`, `?`, `!` or `:` not preceded by an
/// uppercase letter, optionally followed by closing quotes or brackets.
#let sentence-end = regex("[^\p{Lu}\s][.?!:][\"'’”)\]]* ")

/// TeX's `EXTRASPACE` of Times (`ptmr7t.tfm`), added after a sentence end.
#let sentence-extra-space = 0.06em

/// Widen the space after a sentence end, except in monospaced text (where
/// LaTeX uses `\frenchspacing`).
#let widen-sentence-space(it) = context {
  let mono = font-families.get().mono
  let current = text.font
  let current = if type(current) == array { current } else { (current,) }
  if lower(mono.first()) in current.map(lower) { return it.text }
  it.text.slice(0, -1)
  text(spacing: 100% + sentence-extra-space, " ")
}

/// Typst justification limits for TeX-like line breaks. TeX's glue for Times
/// gives 76% to 160% of a normal space; 78% to 160% reproduced TeX's line
/// breaks best on a 980-line test corpus (86% of lines identical, against 70%
/// with Typst's defaults); see `tests/corpus`.
#let tex-justification = (
  spacing: (min: 78%, max: 160%),
  tracking: (min: 0pt, max: 0pt),
)

/// Apply the body-text settings.
///
/// - fonts (dictionary): `serif`, `mono` and `math` font family lists.
/// - switches (dictionary): resolved `compat` switches.
/// - body (content): the document.
/// -> content
#let typography(fonts, switches, body) = {
  set text(font: fonts.serif, lang: "en", region: "us", ..text-size("normal"))
  set par(
    justify: true,
    leading: 0pt,
    spacing: par-skip,
    first-line-indent: (amount: par-indent, all: false),
  )
  set par(justification-limits: tex-justification) if switches.line-breaking
  set text(costs: (runt: 0%)) if switches.line-breaking
  set text(costs: (widow: 0%, orphan: 0%)) if switches.page-breaking
  set text(overhang: false) if switches.flush-margins
  // Typst sets raw text at 0.8em; LaTeX's `\verb` and `verbatim` use the
  // surrounding size.
  show raw: set text(font: fonts.mono, size: 1em / 0.8)
  show math.equation: set text(font: fonts.math)
  // An early `return` would drop the set rules above, so branch instead.
  if switches.sentence-spacing {
    show sentence-end: widen-sentence-space
    body
  } else {
    body
  }
}
