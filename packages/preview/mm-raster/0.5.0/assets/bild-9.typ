#set page(width: auto, height: auto, margin: 8pt, fill: white)
#set text(size: 11pt)
#import "@preview/mm-raster:0.5.0": koordinatensystem
#import "@preview/cetz:0.4.2": draw

#block(width: 9cm)[
  Zeichne den Graphen von $f(x) = 0,5 x^2 - 1,5$:
  #koordinatensystem(
    x-range: (-3, 3),
    y-range: (-3, 4),
    unit-size: 0.8cm,
    x-label: $x$,
    y-label: $f(x)$,
    annotations: {
      let punkte = range(-24, 25).map(i => (i / 8, 0.5 * calc.pow(i / 8, 2) - 1.5))
      draw.line(..punkte, stroke: rgb("#2060C0") + 1.2pt)
    },
  )
]
