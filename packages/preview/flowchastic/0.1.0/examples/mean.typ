#import "@preview/flowchastic:0.1.0": *

#set page(width: auto, height: auto, margin: (0.5cm))

#flowchart((
  "S",
  "s <- 0",
  "n <- 0",
  (
    "do": (
      "input x",
      (
        "if": "a == -1",
        "else": (
          "s <- s + x",
          "n <- n + 1"
        )
      ),
    ),
    "while": "x != -1"
  ),
  "output s/n",
  "E"
))