#set page(width: auto, height: auto, margin: 8pt, fill: white)
#set text(size: 11pt)
#import "@preview/mm-raster:0.5.0": millimeter
#import "@preview/cetz:0.4.2": draw

#block(width: 9cm)[
  Zeichne die Strecke von A nach B und miss sie:
  #millimeter(
    4,
    annotations: {
      draw.line((1, 1), (6.4, 2.9), stroke: black)
      draw.content((1, 1), [A], anchor: "north-east", padding: 0.1)
      draw.content((6.4, 2.9), [B], anchor: "south-west", padding: 0.1)
    },
  )
]
