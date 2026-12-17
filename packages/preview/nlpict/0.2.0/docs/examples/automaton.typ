#diagram((
  state("q0", body: $q_0$, initial: true),
  state("q1", body: $q_1$, at: (3.6, 0), accepting: true),
), edges: (
  transition("q0", "q0", body: $0$),
  transition("q0", "q1", body: $1$, bend: 0.8),
  transition("q1", "q0", body: $0$, bend: 0.8,
    label-offset: (0, -0.3)),
  transition("q1", "q1", body: $1$),
), highlight: "q1")
