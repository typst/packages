#let a = (wq: ((1,), (0,)), wk: ((1,), (0,)), wv: ((1,), (0,)))
#let b = (wq: ((0,), (1,)), wk: ((0,), (1,)), wv: ((0,), (1,)))
#multi-head-calculation(((1, 0), (0, 1)), (a, b),
  ((1, 0), (0, 1)), highlight: "head/0")
