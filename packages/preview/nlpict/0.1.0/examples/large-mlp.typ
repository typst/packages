#import "@preview/nlpict:0.1.0": network
#set page(width: auto, height: auto, margin: 0.8cm)
#set text(font: "Helvetica", size: 11pt)

#let layers = (4, 5, 4, 2)
#let weights = range(layers.len() - 1).map(l =>
  range(layers.at(l + 1)).map(i =>
    range(layers.at(l)).map(j =>
      // Distinct signed values make collisions and missing labels easy to spot.
      calc.pow(-1, i + j) * ((l + 1) * 100 + (i + 1) * 10 + j + 1) / 100
    )
  )
)

= Larger MLP: 4 → 5 → 4 → 2
48 weights, including negative and decimal values; transparent labels.

#network(layers, weights: weights,
  layer-labels: ([Input], [Hidden 1], [Hidden 2], [Output]),
)
