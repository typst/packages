#import "@preview/kestrel-madrid:0.1.0": *
#set document(title: "Pipeline latency and throughput")
#show: deck.with(
  font: "Libertinus Serif",
  title: [Pipeline latency and throughput],
  subtitle: [How long does a burst of four samples take?],
  institute: [Digital design seminar],
  author: [Worked example],
  short: [Pipeline timing],
)

#agenda()

#frame([What does a 12-cycle latency tell us?], section: [Timing assumptions])[
  #panel[Latency][The first sample takes 12 clock cycles to reach the output.]
  #v(5pt)
  #exampleblock[Initiation interval][The pipeline accepts another sample every two cycles, even while earlier samples are still in flight.]
  #v(4pt)
  Assume a 200 MHz clock, a continuous supply of inputs and no stalls.
]

#frame([The fourth sample leaves at cycle 18], section: [Four samples])[
  #split(widths: (1.18fr, 1fr), [
    #table(columns: (1fr, 1fr, 1fr), align: (left, right, right),
      stroke: (x: none, y: 0.3pt + rgb("#becada")), inset: 4.5pt,
      fill: (_, y) => if y == 4 {rgb("#e2f4ef")},
      table.header([*Input*], [*Start*], [*Finish*]),
      [A], [0], [12], [B], [2], [14], [C], [4], [16], [*D*], [*6*], [*18*])
  ], [
    *Clock cycles*

    Sample D enters after three intervals of two cycles each.

    $ 3 times 2 + 12 = 18 $

    Each clock cycle lasts 5 ns.
  ])
]

// The second step adds the answer without moving the equation.
#frame([How long does the burst take?], steps: 2, step => [
  For $N$ samples, the first result takes $L$ cycles. Each remaining result takes another $I$ cycles at clock frequency $f$.
  #text(size: 13pt)[
    $ T = (L + (N - 1) I) / f $
  ]
  #uncover(step, 2)[
    #exampleblock[Four samples at 200 MHz][
      $ T = (12 + 3 times 2) times 5 " ns" = 90 " ns" $
    ]
  ]
])

#frame([The average rate depends on burst length], section: [Design choices])[
  #split[
    #panel[Four samples][
      $ 4 / (90 " ns") approx 44.4 " MS/s" $
      The first result takes 60 ns, two thirds of the entire burst.
    ]
  ][
    #exampleblock[Continuous stream][
      $ f / I = 100 " MS/s" $
      After the first result, the pipeline delivers a sample every 10 ns.
    ]
  ]
  #v(7pt)
  MS/s means millions of samples per second.
]

#frame([Which change saves more time?])[
  Keep the 200 MHz clock and change one parameter at a time.

  #table(columns: (2fr, 1fr, 1fr), align: (left, right, right), inset: 4.5pt,
    stroke: (x: none, y: 0.3pt + rgb("#becada")),
    table.header([*Design*], [*4 samples*], [*16 samples*]),
    [Original pipeline], [90 ns], [210 ns],
    [Latency of 6 cycles], [*60 ns*], [180 ns],
    [Interval of 1 cycle], [75 ns], [*135 ns*])

  Shorter latency saves 30 ns per burst. A shorter interval saves 5 ns for every sample after the first.
]

#frame([The two designs tie at seven samples])[
  #align(center)[
    #text(size: 13pt, fill: ocean)[$ 30 " ns" = (N - 1) times 5 " ns" $]
  ]
  #alertblock[Design decision][
    For up to six samples, choose lower latency. For eight or more, choose the shorter initiation interval.
  ]
  #v(5.5pt)
  *Discussion.* How often does your workload send a burst longer than seven samples?
]
