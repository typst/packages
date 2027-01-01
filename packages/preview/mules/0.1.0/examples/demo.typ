// A tour of the theme: every kind of slide and every element, with the script of the
// talk written after each slide.
//
//   typst compile demo.typ                                         the slides
//   typst compile --input script=true demo.typ demo-script.pdf     the script
//
// In the theme's repository, `make examples` compiles both against the checkout.

#import "@preview/mules:0.1.0": *

#show: deck.with(
  total: true,
  footer: [mules · a tour],
  // The script shows each slide beside its words.
  preview: path("demo.pdf"),
)

// A stand-in for a plot, drawn here as an SVG: a deck of its own has
// `image("plot.pdf", height: 5cm)` in its place.
#let plot(color, shift: 0) = {
  let points = range(0, 61).map(i => {
    let x = i / 60
    let y = 0.5 + 0.45 * calc.sin((x + shift) * 2.5 * calc.pi)
    str(calc.round(20 + x * 320, digits: 1)) + "," + str(calc.round(175 - y * 150, digits: 1))
  })
  image(
    bytes(
      "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 360 200'>"
        + "<rect width='360' height='200' fill='white'/>"
        + "<path d='M20 180H340' stroke='#444' fill='none'/>"
        + "<polyline fill='none' stroke-width='3' stroke='" + color.to-hex() + "' points='"
        + points.join(" ") + "'/></svg>",
    ),
    format: "svg",
    height: 5cm,
  )
}

#title-slide(
  title: [Quiet slides \ for a talk with parts],
  subtitle: [A tour of the mules theme],
  authors: [A. Author#super[1] and B. Author#super[2]],
  affiliations: [#super[1]An Institute of Somewhere #h(1em) #super[2]A University of Elsewhere],
  date: [A conference, 13 December 2026],
)
#say(10, shows: [The title, the authors, where they are from.])[
  Good morning. This is a tour of the theme: what a deck made with it looks like, and
  how little it takes to write one.
]

#outline-slide()
#say(10)[The talk has three parts: the slides, what goes on them, and the script.]

#part-slide[Slides]

#slide(title: [A slide])[
  - Each part of the talk takes #hl[one colour] of the palette in turn
  - The part's name, the progress line, the bullets and the tick beside the slide's
    number are in it
    - and the squares at the head show which part the talk is in
  - Nothing on a slide of content is filled: the page is the text's and the plots'

  #claim[The colour is in small things; it opens out only on the slides that give the
    talk its structure.]
]
#say(25, shows: [Three points and a statement.])[
  A slide has a head, a body and a number. The colour of the part is in the small
  things only.
]

#slide(title: [A slide of a few lines], big: true)[
  + `big: true` sets a slide of a few lines larger
  + Numbered lists take the part's colour too
  + A title too long for one line is set smaller before it is broken
]
#say(15)[A slide with little on it is set larger, so that it does not look empty.]

#standout[One statement, alone on its slide.]
#say(5, shows: [The statement.])[And when one thing matters, it gets a slide of its own.]

#part-slide[Elements]

#slide(title: [Numbers and columns])[
  #stats(
    ([42], [lorem ipsum dolor]),
    ([7], [sit amet consectetur]),
    ([$10^3$], [adipiscing elit sed]),
  )
  #v(1em)
  #cols(widths: (1.2fr, 1fr))[
    - `#stat` is a number over what it is
    - `#stats` sets several in a row
    - `#cols` sets anything side by side
  ][
    $ e^(i pi) + 1 = 0 $
    #align(center, aside[`#aside` is a small grey note])
  ]
]
#say(20, shows: [Three numbers; under them a list beside a formula.])[
  Key numbers are large, with a line under each saying what it is.
]

#slide(title: [Figures])[
  #cols(
    figure(plot(indigo), caption: [A `#figure`: a plate and a caption, no number]),
    panel(plot(coral, shift: 0.1), [A `#panel`: the same, in one call]),
  )
  #align(right, aside[More plots: appendix #slides-of("plots")])
]
#say(20, shows: [Two figures side by side, and where the others are.])[
  A plot lies on a white plate, so that a plot drawn on white is not a patch on the
  page. The other plots are in the appendix; the slide says where.
]

#slide(title: [Tables and marks])[
  #let lorem = marked(deep(sage))
  #let ipsum = marked(deep(coral))
  #align(center, table(
    columns: 3,
    align: (left, center, center),
    stroke: none,
    inset: (x: 1em, y: 0.5em),
    table.hline(stroke: 1pt + ink),
    table.header([], aside[LOREM], aside[IPSUM]),
    table.hline(stroke: 0.4pt + ink),
    [Dolor sit amet], lorem[12], ipsum[34],
    [Consectetur adipiscing], lorem[56], ipsum[78],
    table.hline(stroke: 1pt + ink),
  ))
  #v(0.5em)
  #align(center)[`marked` makes a mark of a deck's own: #lorem[lorem], #ipsum[ipsum].]
]
#say(15)[Where colours mean something, a deck makes its own marks.]

#part-slide[Script]

#slide(title: [The script is in the deck])[
  ```typ
  #slide(title: [A slide])[...]
  #say(25, shows: [Three points.])[
    What is said over the slide, in 25 seconds.
  ]
  ```
  - `#say` is nothing on the slides
  - `--input script=true` compiles the same file into the script: a section a slide,
    with the clock added up
]
#say(25, shows: [The source of a slide and its words; two points.])[
  What I am saying now is written in the deck, after this slide. The same file compiles
  into the script, with the time each slide begins and ends.
]

#part(none)

#standout[Thank you. \ Questions?]
#say(5)[Thank you.]

#appendix()

#slide(title: [Appendix · More plots])[
  #keep("plots")
  #cols(
    panel(plot(amber, shift: -0.1), [The slides after `#appendix()` are A1, A2, ...]),
    panel(plot(sage, shift: 0.2), [They are not in the total]),
  )
]

#slide(title: [Appendix · Still more])[
  #keep("plots")
  #panel(plot(indigo, shift: 0.05), [And the progress line stays full])
]
