#import "@preview/pocket8zines:0.1.0": template

#set document(
  title: [Zine strokes example],
)

#let trim-color = red
#let fold-color = blue
#let centerline-color = green
#let cut-color = orange

#let stroke-of(color) = 2pt + color

#set page(
  paper: "a7",
  margin: 10pt,
  flipped: true,
)

#show: template(
  pdf: path("strokes.pdf"), // Comment this line to compile the initial PDF file.
  start-at: -1,
  stroke: (
    trim: stroke-of(trim-color),
    fold: stroke-of(fold-color),
    centerline: stroke-of(centerline-color),
    cut: stroke-of(cut-color),
  ),
)

#page[
  #text(fill: trim-color)[`trim`]
]
#page[
  #text(fill: fold-color)[`fold`]
]
#page[
  #text(fill: cut-color)[`cut`]
]
#page[
  #text(fill: centerline-color)[`centerline`]
]
