// What the deck chose, and what is counted as the talk goes: the part the slides are
// in, the slides, the pages. Everything else reads from here.

#import "colors.typ": *

// The measures that do not depend on the deck.
#let head-gap = 0.6cm // between the progress line and the body
#let progress-weight = 1.4pt
#let rule-weight = 0.14cm // the short rules of the title slide and of a standout
#let caption-gap = 0.35em
#let default-margin = (x: 1.6cm, top: 2.95cm, bottom: 1.5cm)

// What `deck` was given. The defaults here are what a slide made without `deck` sees.
#let config = state("mules-config", (
  accent: indigo,
  emphasis: indigo,
  palette: default-palette,
  total: false,
  scheme: schemes.parchment,
  size: 21pt,
  margin: default-margin,
  footer: none,
  preview: none,
))

// The name of the part the slides are in, the names of all parts so far, the number of
// the part, and the slides counted: the title and every slide with a number, not the
// slides that open a part.
#let current-part = state("mules-part", none)
#let part-names = state("mules-part-names", ())
#let part-number = counter("mules-part-number")
#let slide-number = counter("mules-slide")
// The number of the talk's last slide, once `appendix` has ended the talk.
#let appendix-start = state("mules-appendix", none)

// Whether the script is being made rather than the slides.
#let scripting = sys.inputs.at("script", default: none) not in (none, "false", "0", "")
// For the script: the seconds said so far; the pages of the slides' PDF, which has a
// page for a slide that opens a part too; those slides counted; and the slide a #say
// is about, its title and its page.
#let clock = state("mules-clock", 0)
#let page-number = counter("mules-page")
#let openers = counter("mules-opener")
#let last-slide = state("mules-last-slide", none)

// The functions below read the state: they are called in a context.

// The scheme's colours.
#let scheme() = config.get().scheme
// A size of type as a multiple of the deck's.
#let sized(factor) = config.get().size * factor

// The colour of the `n`th part, and of the part the slides are in: the accent outside
// every part.
#let part-color(n) = {
  let palette = config.get().palette
  palette.at(calc.rem(calc.max(n, 1) - 1, palette.len()))
}
#let section-color() = if current-part.get() == none { config.get().accent } else {
  part-color(part-number.get().first())
}
// The colour asked for, or the deck's accent.
#let chosen(color) = if color == auto { config.get().accent } else { color }

// The three strengths of a colour, on this deck's page.
#let deep-here(c) = deep(c, ground: scheme().ground)
#let wash-here(c, strength: 15%) = wash(c, strength: strength, ground: scheme().ground)
// The fill behind a statement in `c`: a wash of it, or, where `c` has no hue of its
// own, as the ink has none, a shade of the page, which a wash of grey would cool.
#let behind(c) = if oklch(c).components().at(1) < 0.04 { scheme().shade } else {
  wash-here(c, strength: 13%)
}

// How many slides the talk has: all of them, or those before the appendix.
#let talk-slides() = {
  let start = appendix-start.final()
  if start == none { slide-number.final().first() } else { start }
}

// The number of the slide at `loc`, as it is printed at its foot: "7", or "A2" in the
// appendix.
#let slide-label-at(loc) = {
  let n = slide-number.at(loc).first()
  let start = appendix-start.at(loc)
  if start == none { str(n) } else { "A" + str(n - start) }
}
