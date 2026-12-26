#set page(width: auto, height: auto, margin: 8pt, fill: white)
#set text(size: 11pt)
#import "@preview/mm-raster:0.5.0": kariert
#import "@preview/cetz:0.4.2": draw

#block(width: 8cm)[
  #kariert(
    5,
    columns: 16,
    overlay: [Verbinde A und B.],
    annotations: {
      draw.line((2, 1), (10, 3), stroke: black)
      draw.content((2, 1), [A], anchor: "north-east", padding: 0.1)
      draw.content((10, 3), [B], anchor: "south-west", padding: 0.1)
    },
  )
]
