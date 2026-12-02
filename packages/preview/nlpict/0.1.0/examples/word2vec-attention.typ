#import "@preview/nlpict:0.1.0": *
#set page(width: auto, height: auto, margin: 0.8cm)
#set text(font: "Helvetica", size: 11pt)

= CBOW: context words predict the center
#cbow(("the", "sleeps"), "cat", highlight: ("context/0", "pool", "hidden"))
#v(1cm)
= Skip-gram: the center predicts context words
#skip-gram("cat", ("the", "sleeps"), highlight: ("center", "hidden", "pair/0"))

#let vocabulary = ("the", "cat", "sleeps")
#let output-weights = ((1, 0, -1), (0, 1, 1))

#pagebreak()
= CBOW with numerical pooling and a shared output matrix
The two context embeddings are averaged. The highlighted word is the training target.

#cbow(("the", "sleeps"), "cat", embeddings: ((1, 0), (0, 2)),
  vocabulary: vocabulary, output-weights: output-weights, highlight: ("pool", "hidden", "target"))

#pagebreak()
= Skip-gram reuses one output distribution
Both context targets use the same center embedding and output matrix.

#skip-gram("cat", ("the", "sleeps"), embedding: (1, 2),
  vocabulary: vocabulary, output-weights: output-weights, highlight: ("hidden", "probabilities", "pair/1"))

#let inputs = ((1, 0), (0, 1), (1, 1))
#let wq = ((1, 1), (0, 1))
#let wk = ((1, 0), (1, 1))
#let wv = ((1, 0), (0, 2))
#let tokens = ("the", "cat", "sleeps")

#pagebreak()
= Project the same inputs into queries, keys, and values
The selected output cell is a row-by-column dot product. All indices are zero-based.

#qkv-projection(inputs, wq, wk, wv, tokens: tokens, cell: ("Q", 2, 1))

#pagebreak()
= Calculate Q, K, and V by hand
Fill in the projected matrices and the selected cell calculation.

#qkv-projection(inputs, wq, wk, wv, tokens: tokens, cell: ("Q", 2, 1),
  blank: ("Q/row", "K/row", "V/row", "calculation"))

#pagebreak()
= From projected Q/K/V to attention
Follow query 2 and key 1: dot product, scaling, normalization, and weighted value.

#attention-calculation(inputs, wq, wk, wv, tokens: tokens, query-index: 2, key-index: 1)

#pagebreak()
= Attention calculation exercise
The query, keys, and values come from the same projections as the previous page.

#attention-calculation(inputs, wq, wk, wv, tokens: tokens, query-index: 2, key-index: 1,
  blank: ("scores/entry", "weights/entry", "contributions/row", "result/entry", "calculation"))

#pagebreak()
= Mask a projected key
Key 2 is excluded after projection and before softmax.

#attention-calculation(inputs, wq, wk, wv, tokens: tokens, query-index: 2, key-index: 2, mask: (2,))
