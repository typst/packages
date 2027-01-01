// A talk with the mules theme.
//
//   typst compile main.typ                                    the slides
//   typst compile --input script=true main.typ script.pdf     the script
//
// The second command makes the script of the talk from the #say after each slide.

#import "@preview/mules:0.1.0": *

#show: deck.with(
  // accent: indigo,           // indigo, amber, coral, sage, or any colour
  // scheme: schemes.paper,    // parchment (default), paper, night
  // total: true,              // the slide number as "3 / 12"
  // footer: [A short title],
  // preview: path("main.pdf"),  // the script shows each slide beside its words
)

#title-slide(
  title: [The title of the talk],
  subtitle: [A subtitle, if it has one],
  authors: [First Author#super[1] and Second Author#super[2]],
  affiliations: [#super[1]An Institute #h(1em) #super[2]A University],
  date: datetime.today().display("[day] [month repr:long] [year]"),
  // logos: (image("logo.svg", height: 1.2cm),),
)
#say(10)[What is said over the title.]

#part-slide[Introduction]

#slide(title: [The problem])[
  - A point, with #hl[what matters] in it
  - Another point
    - and a detail of it

  #claim[The one statement of this slide.]
]
#say(30, shows: [Two points and a statement.])[
  What is said over this slide, in thirty seconds.
]

#standout[The question the talk answers?]

#part-slide[Results]

#slide(title: [The numbers])[
  #stats(
    ([42], [of one thing]),
    ([7], [of another]),
    ([$10^3$], [of a third]),
  )
]

#slide(title: [Two columns])[
  #cols[
    - What the plot shows
    - What follows from it
  ][
    // #figure(image("plot.pdf", height: 7cm), caption: [What it is])
    #align(center, aside[a figure goes here])
  ]
]

#part(none)

#slide(title: [Summary], big: true)[
  + The first thing to take away
  + The second
  + The third
]

#standout[Thank you. \ Questions?]

// The slides after this are numbered A1, A2, ... and kept for the questions.
#appendix()

#slide(title: [Appendix · A detail])[
  What there was no time for.
]
