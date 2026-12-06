// Dimensions of the LaTeX template (`report` class, `12pt`, `ur_thesis.sty`).
//
// TeX measures in TeX points (1/72.27 in); Typst's `pt` is the PostScript
// point (1/72 in). Every TeX dimension is therefore written as a multiple of
// `tpt`.

/// One TeX point.
#let tpt = 1in / 72.27

/// `\baselinestretch` of the body text (one and a half spacing).
#let body-stretch = 1.5

/// Font size and base `\baselineskip` of each LaTeX size command (`size12.clo`).
#let sizes = (
  footnotesize: (size: 10 * tpt, skip: 12 * tpt),
  small: (size: 10.95 * tpt, skip: 13.6 * tpt),
  normal: (size: 12 * tpt, skip: 14.5 * tpt),
  large: (size: 14.4 * tpt, skip: 18 * tpt),
  Large: (size: 17.28 * tpt, skip: 22 * tpt),
  huge: (size: 24.88 * tpt, skip: 30 * tpt),
)

/// The `\baselineskip` in effect for a size at a given stretch.
#let baseline-skip(size, stretch: body-stretch) = sizes.at(size).skip * stretch

/// Height every line box reaches above its baseline: one normal
/// `\baselineskip`, whatever the font size.
#let line-top = baseline-skip("normal")

/// Text settings for a LaTeX size command. All line boxes reach `line-top`
/// above their baseline and stop at the baseline, so consecutive baselines
/// are `line-top` + leading apart; see `leading-for`.
#let text-size(size) = (
  size: sizes.at(size).size,
  top-edge: line-top,
  bottom-edge: "baseline",
)

/// Paragraph leading that puts consecutive baselines one `\baselineskip` of
/// the given size apart.
#let leading-for(size, stretch: body-stretch) = baseline-skip(size, stretch: stretch) - line-top

/// `\topskip`: distance from the top of the text area to the first baseline.
#let top-skip = 12 * tpt

/// How far the Typst content area starts above LaTeX's text area. A body line
/// box is one `\baselineskip` tall, but TeX puts the first baseline of a page
/// only `\topskip` below the top of the text area.
#let top-overhang = baseline-skip("normal") - top-skip

/// `\parskip` (natural size; its stretch and shrink are not modelled).
#let par-skip = 4 * tpt

/// `\parindent`: 1.5em, evaluated by `size12.clo` while Computer Modern
/// (quad 11.74983pt) is still the current font.
#let par-indent = 17.625 * tpt

/// `\leftmargini` (2.5em of Computer Modern 12pt): indent of quotes and lists.
#let list-indent = 29.37457 * tpt

/// Page geometry.
#let paper = "us-letter"
#let margin-left = 1.5in
#let text-width = 5.75in
#let text-height = 8.5in
/// `1in + \topmargin + \headheight + \headsep`.
#let text-top = 0.5in + 12 * tpt + 42 * tpt
/// Baseline of the running head (page number): bottom of `\headheight`.
#let head-baseline = 0.5in + 12 * tpt
