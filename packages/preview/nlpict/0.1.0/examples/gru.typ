#import "@preview/nlpict:0.1.0": *
#set page(width: auto, height: auto, margin: 0.8cm)
#set text(font: "Helvetica", size: 11pt)

= Inside a GRU cell
Reset-after convention: reset the recurrent candidate contribution, then blend old and new states.

#gru-cell()

#pagebreak()
= Follow the reset gate
The reset gate scales the recurrent affine term before the candidate activation.

#gru-cell(highlight: "reset-path", dim: true)

#pagebreak()
= Follow the update gate
The old state receives z; the candidate receives 1 − z.

#gru-cell(highlight: "update-path", dim: true)

#let x = (1,)
#let previous = (0.5,)
#let wi = ((1, -1, 2),)
#let wh = ((0.5, 1, -1),)
#let bi = (0, 0, 0.1)
#let bh = (0, 0, 0.2)

#pagebreak()
= One numerical GRU step
Packed columns are reset, update, candidate. The parameter tables use row-vector weights.

#gru-calculation(x, previous, wi, wh, input-bias: bi, hidden-bias: bh,
  highlight: ("reset", "update", "candidate", "result"))

#pagebreak()
= GRU calculation exercise
Calculate the affine terms, both gates, the candidate, and the next hidden state.

#gru-calculation(x, previous, wi, wh, input-bias: bi, hidden-bias: bh, blank: "answers")

#for stage in ("gates", "candidate", "result") [
  #pagebreak()
  = GRU step: #stage
  Revealed parts retain their positions across all three steps.

  #gru-cell(stage: stage)
]

#pagebreak()
= Compare the recurrent state channels
The LSTM carries a cell state and a hidden state. The GRU carries one hidden state.

#diagram((
  node("lstm", [LSTM], at: (0, 0), shape: "rect", size: (2.5, 2.5)),
  node("lstm/h-prev", $h_(t-1)$, at: (-3.8, -0.5), shape: "none"),
  node("lstm/c-prev", $c_(t-1)$, at: (-3.8, 1), shape: "none", tags: ("cell-state",)),
  node("lstm/x", $x_t$, at: (0, -2.8), shape: "none"),
  node("lstm/h", $h_t$, at: (3.8, -0.5), shape: "none"),
  node("lstm/c", $c_t$, at: (3.8, 1), shape: "none", tags: ("cell-state",)),
  node("gru", [GRU], at: (0, -5.5), shape: "rect", size: (2.5, 2.5)),
  node("gru/h-prev", $h_(t-1)$, at: (-3.8, -5.5), shape: "none"),
  node("gru/x", $x_t$, at: (0, -8.3), shape: "none"),
  node("gru/h", $h_t$, at: (3.8, -5.5), shape: "none"),
), edges: (
  transition("lstm/h-prev", "lstm"), transition("lstm/c-prev", "lstm", tags: ("cell-state",)),
  transition("lstm/x", "lstm"), transition("lstm", "lstm/h"), transition("lstm", "lstm/c", tags: ("cell-state",)),
  transition("gru/h-prev", "gru"), transition("gru/x", "gru"), transition("gru", "gru/h"),
), highlight: "cell-state")
