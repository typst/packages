// mules: slides in the manner of a well-made journal. A quiet page, the type of a
// paper, and a palette of four colours, one for each part of the talk in turn; and the
// script of the talk compiled from the same file. See README.md and docs/.

#import "src/colors.typ": amber, coral, deep, indigo, on, sage, schemes, wash
#import "src/core.typ": slide-number
#import "src/elements.typ": (
  aside, claim, cols, hl, keep, marked, panel, plate, slides-of, stat, stats,
)
#import "src/script.typ": say
#import "src/slides.typ": (
  appendix, deck, outline-slide, part, part-slide, slide, standout, title-slide,
)

// The default scheme's colours, for a deck's own marks: `deck.with(emphasis: ink)`.
#let (ground, ink, muted, track, ..) = schemes.parchment
