#import "@preview/nlpict:0.1.0": *
#set page(width: 18cm, height: auto, margin: 1cm)
#set text(font: "Helvetica", size: 11pt)
#set par(justify: false)

= Finite automaton
Accepts binary strings ending in 1. Curved returns and loops use the same edge API as neural diagrams.

#align(center, diagram(
  (
    state("q0", body: $q_0$, at: (0, 0), initial: true),
    state("q1", body: $q_1$, at: (3.6, 0), accepting: true),
  ),
  edges: (
    transition("q0", "q0", body: $0$),
    transition("q0", "q1", body: $1$, bend: 0.8),
    transition("q1", "q0", body: $0$, bend: 0.8, label-offset: (0, -0.25)),
    transition("q1", "q1", body: $1$),
  ),
))

#pagebreak()
= Weighted network
Weights are indexed by target neuron, then source neuron. Biases appear inside the neurons.

#align(center, network((2, 2, 1),
  weights: (((3, 1), (1, 2)), ((2, 1),)),
  biases: ((1, -2), (-0.5,)),
  layer-labels: ([Input], [Hidden], [Output]),
))

#pagebreak()
= Unrolled LSTM
Separate hidden-state and cell-state connections; outputs may be omitted for many-to-one models.

#align(center, recurrent((
  (input: $x_1$,),
  (input: $x_2$, hidden: $h_1$, memory: $c_1$),
  (input: $x_3$, hidden: $h_2$, memory: $c_2$, output: $y$),
), cell: [LSTM], memory: true))

#pagebreak()
= Inside an LSTM cell
#align(center, lstm-cell(unit: 1.1cm))

$ c_t = f_t dot.op c_(t-1) + i_t dot.op g_t quad h_t = o_t dot.op tanh(c_t) $

The expanded view shows the input gate and candidate separately. The compact view combines their product into one update block.

#pagebreak()
= Compact LSTM cell
#align(center, lstm-cell(detail: "compact", unit: 1.1cm))
