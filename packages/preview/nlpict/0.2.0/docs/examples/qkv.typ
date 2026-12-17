#let X = ((1, 0), (0, 1), (1, 1))
#let WQ = ((1, 1), (0, 1))
#let WK = ((1, 0), (1, 1))
#let WV = ((1, 0), (0, 2))
#qkv-projection(X, WQ, WK, WV,
  tokens: ("the", "cat", "sleeps"), cell: ("Q", 2, 1))
