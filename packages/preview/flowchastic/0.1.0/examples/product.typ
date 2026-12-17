#import "@preview/flowchastic:0.1.0": *

#set page(width: auto, height: auto, margin: (0.5cm))

#flowchart((
  "S",
  "input a",
  "input b",
  (
    "if": "b < 0",
    "then": (
      "a <- -a",
      "b <- -b",
    )
  ),
  "p <- 0",
  (
    "while": "b > 0",
    "loop": (
      "p <- p + a",
      "b <- b - 1"
    )
  ),
  "output p",
  "E"
))