#import "@preview/nlpict:0.1.0": *
#set page(width: auto, height: auto, margin: 0.8cm)
#set text(font: "Helvetica", size: 11pt)

= Reusable NLP components
Tokens, matrix cells, rows, columns, and vector entries can be highlighted independently.

#render(token-row(("The", "cat", "sleeps")), highlight: "tokens/1", dim: true)
#v(0.8cm)
#render(combine(
  matrix-grid(((1, 0, 2), (0, 3, 1), (2, 1, 0)), id: "K", label: $K$),
  vector((0.2, 0.3, 0.5), id: "alpha", at: (5, 0), label: $alpha$),
), highlight: ("K/row/1", "alpha/1"), dim: true)

#let vocabulary = ("the", "cat", "sleeps", "dog")
#let embeddings = ((0.1, 0.2, 0.0), (0.8, -0.3, 0.4), (0.2, 0.7, -0.1), (0.6, -0.2, 0.5))

#pagebreak()
= Embedding lookup: the selected row is the result
#embedding-lookup(vocabulary, embeddings, "cat")

#pagebreak()
= The same lookup as an exercise
Answer values are hidden; the geometry is unchanged.

#embedding-lookup(vocabulary, embeddings, "cat", blank: "result/entry")

#let q = (1, 0)
#let keys = ((1, 0), (0, 1), (1, 1))
#let values = ((2, 0), (0, 2), (2, 2))
#let words = ("the", "cat", "sleeps")

#pagebreak()
= Single-query attention: a complete numerical example
#attention(q, keys, values, tokens: words)

#pagebreak()
= Follow one token's contribution
Its key, score, probability, value, product, and connections share one highlight.

#attention(q, keys, values, tokens: words, highlight: ("query", "item/1"), dim: true)

#pagebreak()
= Masked attention
The masked position receives zero probability and contributes a zero vector.

#attention(q, keys, values, tokens: words, mask: (2,), highlight: "item/2")

#for stage in ("inputs", "scores", "weights", "result") [
  #pagebreak()
  = Attention, step: #stage
  The same scene is retained across steps; revealed parts stay in place.

  #attention(q, keys, values, tokens: words, stage: stage)
]

#pagebreak()
= Existing diagrams use the same highlight API
#lstm-cell(detail: "compact", highlight: "forget", dim: true)
#v(0.6cm)
#network((2, 2, 1), weights: (((3, 1), (1, 2)), ((2, 1),)),
  biases: ((1, -2), (-0.5,)), highlight: ("neuron/1/0", "weights/0/0/1"), dim: true)
