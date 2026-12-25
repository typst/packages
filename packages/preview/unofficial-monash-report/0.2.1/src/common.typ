#import "design.typ": *
#import "page.typ": config, page-style
#import "headings.typ": heading-style
#import "figures.typ": figure-style
#import "code.typ": code-style
#let document-style(o, body) = {
  set text(
    font: o.font, size: o.font-size, fill: monash-black, lang: o.lang, hyphenate: true,
    top-edge: body-top-edge, bottom-edge: body-bottom-edge,
  )
  set par(justify: true, first-line-indent: zero, leading: body-leading, spacing: paragraph-gap)
  // Each marker is an inline box shifted onto the x-height. A bare `rect` would sit at the
  // top of the line box, which `body-top-edge` makes a full em above the baseline.
  set list(marker: (
    box(
      width: square-bullet-size, height: square-bullet-size, fill: monash-black,
      baseline: square-bullet-baseline,
    ),
    box(
      width: square-bullet-size, height: square-bullet-size,
      stroke: hollow-bullet-stroke + monash-black,
      baseline: square-bullet-baseline,
    ),
    box(
      width: dash-bullet-width, height: dash-bullet-height, fill: monash-black,
      baseline: dash-bullet-baseline,
    ),
  ))
  set enum(full: true, numbering: (..numbers) => {
    let styles = ("(a)", "(i)", "(1)")
    text(
      font: o.heading-font, size: scaled(o, label-size), weight: "bold", fill: o.accent,
      numbering(
        styles.at(calc.rem(numbers.pos().len() - 1, styles.len())),
        numbers.pos().last(),
      ),
    )
  }, indent: zero, body-indent: part-body-indent)
  show math.equation: set text(font: o.math-font)
  show footnote.entry: set text(size: scaled(o, footnote-size))
  set footnote.entry(separator: line(stroke: hairline + monash-black, length: footnote-rule-width))
  show link: set text(fill: o.accent)
  show ref: set text(fill: o.accent)
  show cite: set text(fill: o.accent)
  show: page-style.with(o)
  show: heading-style.with(o)
  show: figure-style.with(o)
  show: code-style.with(o)
  config.update(o)
  body
  config.update(none)
}
