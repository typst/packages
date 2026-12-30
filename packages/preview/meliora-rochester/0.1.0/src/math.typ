// Display equations: numbered at the left margin (`leqno`), spaced like
// TeX's displays.

#import "metrics.typ": *
#import "state.typ": chapter-number, font-families
#import "page-shrink.typ": body-stream, end-marker, gap-marker, shrunk

/// `\abovedisplayskip` and `\belowdisplayskip` at 12pt.
#let display-skip = 12 * tpt
/// `\abovedisplayshortskip` and `\belowdisplayshortskip` at 12pt.
#let short-skip = (above: 0pt, below: 6.5 * tpt)
/// How far TeX may shrink the full and the short display skips (above, below).
#let display-shrink = (full: (7 * tpt, 7 * tpt), short: (0pt, 3 * tpt))
/// How far a justified line's natural width typically falls short of the
/// text width; used to estimate where a paragraph's last line ends.
#let line-slack = 5 * tpt
/// Blocks that separate a display from the paragraph before it.
#let separating-blocks = selector.or(
  heading,
  figure,
  raw.where(block: true),
  list,
  enum,
  terms,
  table,
  quote.where(block: true),
  math.equation.where(block: true),
)

/// Equation numbers by chapter: (1.1), (1.2), ... and (A.1) in appendices.
#let equation-numbering(n) = "(" + chapter-number() + "." + str(n) + ")"

/// Height of an equation above its baseline.
#let ascent(equation) = {
  let probe = 100pt
  let height = measure(text(top-edge: "baseline", bottom-edge: -probe, box(equation))).height
  height - probe
}

/// Natural width of the last line of the paragraph directly before the
/// display at `location`, or `none` if no paragraph directly precedes it.
/// Exact for a one-line paragraph; estimated for longer ones, since Typst
/// does not report line widths.
#let preceding-line-width(location) = {
  let pars = query(selector(par).before(location))
  if pars.len() == 0 { return none }
  let previous = pars.last()
  let between = query(separating-blocks.after(previous.location()).before(location))
  if between.filter(e => e.location() != location).len() > 0 { return none }
  let width = measure(previous.body).width
  let lines = calc.round(measure(block(width: text-width, previous.body)).height / line-top)
  calc.max(width - (lines - 1) * (text-width - line-slack), 0pt)
}

/// Whether TeX would use the short skips around a display: the line before
/// it, plus 2em, ends left of the display, and no number sits on the left.
#let uses-short-skips(it, equation) = {
  if it.numbering != none { return false }
  let previous = preceding-line-width(it.location())
  if previous == none { return false }
  previous + 2 * text.size < (text-width - measure(equation).width) / 2
}

/// Show rule for display equations. The equation is set as one line of text,
/// so it sits one `\baselineskip` below the previous line like a TeX display;
/// its depth does not push the next line down (TeX keeps the baseline
/// distance as long as the boxes do not touch). The number sits flush left.
///
/// - short-skips (bool): use TeX's short skips after a short line.
/// - page-shrink (bool): whether the skips take part in TeX's page shrinking.
#let show-display(it, short-skips: true, page-shrink: false) = context {
  let equation = math.equation(block: false, math.display(it.body))
  // The number is text, not math.
  let number = if it.numbering != none {
    context text(
      font: font-families.get().serif,
      numbering(it.numbering, ..counter(math.equation).at(it.location())),
    )
  }
  let stream = if page-shrink { body-stream }
  let short = short-skips and uses-short-skips(it, equation)
  let (above, below) = if short { (short-skip.above, short-skip.below) } else { (display-skip, display-skip) }
  let (shrink-above, shrink-below) = if short { display-shrink.short } else { display-shrink.full }
  block(
    width: 100%,
    above: shrunk(above, shrink-above, stream),
    below: shrunk(below, shrink-below, stream),
    breakable: false,
    context {
    gap-marker(shrink-above + shrink-below, stream)
    set par(first-line-indent: 0pt, justify: false)
    // A zero-width number leaves the equation centered on the full line.
    box(width: 0pt, place(bottom + left, number))
    h(1fr)
    box(height: ascent(equation), equation)
    h(1fr)
  })
} + end-marker(body-stream)
