#import "@preview/flowchastic:0.1.0": *

#set page(width: auto, height: auto, margin: (0.5cm))

#flowchart((
  "S",
  "input x",
  (
    "if": "x < 0",
    "then": (
      "x <- -x",
    )
  ),
  "output x",
  "E"
))