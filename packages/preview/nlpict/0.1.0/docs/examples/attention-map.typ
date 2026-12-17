#let a = attention-matrix-data(((1, 0), (0, 1)),
  ((1, 0), (0, 1)), ((2, 0), (0, 2)), causal: true)
#attention-map(a.weights, mask: a.mask,
  query-tokens: ("the", "cat"), key-tokens: ("the", "cat"),
  highlight: "query/1")
