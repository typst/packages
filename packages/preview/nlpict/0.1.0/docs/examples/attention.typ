#attention-calculation(
  ((1, 0), (0, 1), (1, 1)),  // inputs
  ((1, 1), (0, 1)),          // WQ
  ((1, 0), (1, 1)),          // WK
  ((1, 0), (0, 2)),          // WV
  tokens: ("the", "cat", "sleeps"),
  query-index: 2, key-index: 1,
)
