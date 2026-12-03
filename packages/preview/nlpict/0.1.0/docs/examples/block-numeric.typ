#let a = (wq: ((1,), (0,)), wk: ((1,), (0,)), wv: ((1,), (0,)))
#let b = (wq: ((0,), (1,)), wk: ((0,), (1,)), wv: ((0,), (1,)))
#let id = ((1, 0), (0, 1))
#transformer-block-calculation(((1, 3), (3, 1)), (a, b),
  id, id, id, configuration: (norm: "pre", causal: true),
  highlight: "attention")
