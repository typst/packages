// Switches for emulating TeX behavior that Typst does not share.
//
// Each switch is on by default, so the output matches the LaTeX template as
// closely as possible. Turning one off gives Typst's native behavior, which is
// simpler and occasionally better looking but no longer matches LaTeX.

/// Default value of every switch.
#let defaults = (
  // TeX's `\nonfrenchspacing`: a wider, more stretchable space after `.`, `?`,
  // `!` and `:` unless an uppercase letter precedes the punctuation. Affects
  // where lines break.
  sentence-spacing: true,
  // Line-breaking parameters that make Typst break lines where TeX does as
  // often as possible: interword glue limits near TeX's (a 0.25em space
  // stretches by 0.15em, shrinks by 0.06em) and no penalty for a short last
  // line, which TeX does not have. Typst's algorithm differs from TeX's, so
  // breaks still differ in some paragraphs.
  line-breaking: true,
  // TeX's widow and club penalties (500) discourage but allow a paragraph's
  // first or last line alone on a page; Typst avoids them by default, which
  // moves page breaks.
  page-breaking: true,
  // Typst lets punctuation at a line's edge hang into the margin; LaTeX
  // (without microtype) keeps lines flush.
  flush-margins: true,
  // TeX uses smaller skips around an unnumbered display when the line before
  // it is short. The line's width is estimated for paragraphs of several
  // lines.
  display-skips: true,
  // LaTeX's default OT1 encoding prints the typewriter characters ' ` ^ ~
  // as ’ ‘ ˆ ˜ in `\verb` and `verbatim`.
  verbatim-glyphs: true,
  // TeX's page builder shrinks the vertical gaps on a page (`\parskip` by up
  // to 1.5pt, section and display skips; between table-of-contents entries)
  // to fit material that would not fit at natural spacing. Off: Typst's pages often end a line earlier, which
  // moves page breaks. On: compiles take about 2.5 times as long.
  page-shrink: true,
  // hyperref colors the author and year of a citation but not the
  // parentheses around the year.
  citation-link-parens: true,
)

/// Resolve the user's `compat` argument into a full dictionary of switches.
///
/// - value (bool, dictionary): `true` or `false` sets every switch;
///   a dictionary overrides individual switches.
/// -> dictionary
#let resolve(value) = {
  if type(value) == bool {
    return defaults.keys().map(key => (key, value)).to-dict()
  }
  let unknown = value.keys().filter(key => key not in defaults)
  assert(unknown.len() == 0, message: "unknown compat switches: " + unknown.join(", "))
  defaults + value
}
