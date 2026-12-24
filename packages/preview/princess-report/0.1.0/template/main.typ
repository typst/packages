#import "@preview/princess-report:0.1.0": *


#show: princess-report.with(
  title: "Exploring the Fibonacci Sequence",
  author: "Beatriz Morais Laranjinha",
  institution: "Academic Report",
  course: "Computer Science",
  date: "December 2026",
)

// Disclaimer

#pink-note(title: "Disclaimer")[
  This document is intended solely to showcase the report
  template and its layout. The Fibonacci-related content
  is a small illustrative example and should not be used
  as an academic reference.
]

= Introduction
<introduction>

The Fibonacci sequence provides a simple example of
mathematical recurrence, recursive structures and
computational complexity.

This report explores its mathematical definition
and compares two functional programming approaches.

= Mathematical Definition
<mathematical-definition>

The sequence is defined by the following recurrence:

$ F_n = cases(
  0 & "if" n = 0,
  1 & "if" n = 1,
  F_(n-1) + F_(n-2) & "if" n >= 2,
) $

Each term is obtained by adding the two preceding terms.

#align(center)[
  #graph-row(
    node(0), [→],
    node(1), [→],
    node(1), [→],
    node(2), [→],
    node(3), [→],
    node(5), [→],
    node(8),
  )

  #v(4pt)
  #text(size: 7.5pt)[
    The first seven Fibonacci numbers.
  ]
]

= Recursive Implementation
<recursive-implementation>

The recursive implementation directly follows the
mathematical definition of the sequence.

```ocaml
let rec fibonacci n =
  match n with
  | 0 -> 0
  | 1 -> 1
  | _ -> fibonacci (n - 1) + fibonacci (n - 2)
```

#strong[Base case.] When `n` is zero or one, the
function returns the corresponding value without
making additional recursive calls.

#strong[Recursive step.] Otherwise, the problem is
decomposed into two smaller subproblems.

// Compact recursive call tree.

#align(center)[
  #box(width: 220pt, height: 110pt)[

    // Node positions: (x, y, label).
    #let nodes = (
      (110pt, 13pt, [F(4)]),

      (66pt, 53pt, [F(3)]),
      (154pt, 53pt, [F(2)]),

      (44pt, 93pt, [F(2)]),
      (88pt, 93pt, [F(1)]),
      (132pt, 93pt, [F(1)]),
      (176pt, 93pt, [F(0)]),
    )

    // Parent-child connections.
    #let edges = (
      (0, 1),
      (0, 2),
      (1, 3),
      (1, 4),
      (2, 5),
      (2, 6),
    )

    // Draw connections behind the nodes.
    #for (parent, child) in edges {
      let p = nodes.at(parent)
      let c = nodes.at(child)

      place(
        top + left,
        dx: p.at(0),
        dy: p.at(1),
        line(
          end: (
            c.at(0) - p.at(0),
            c.at(1) - p.at(1),
          ),
          stroke: 0.7pt + rgb("#745E6A"),
        ),
      )
    }

    // Draw the circular nodes.
    #for (x, y, label) in nodes {
      place(
        top + left,
        dx: x - 13pt,
        dy: y - 13pt,
        node(label),
      )
    }
  ]

  #v(3pt)
  #text(size: 7.5pt)[
    First three levels of the recursive call tree.
  ]
]

#strong[Repeated computation.] Some subproblems
appear multiple times in the recursion tree,
resulting in exponential time complexity.


= Tail-Recursive Implementation
<tail-recursive-implementation>

An alternative functional approach uses accumulators
to maintain the two most recent Fibonacci numbers.

```ocaml
let fibonacci n =
  let rec aux i a b =
    if i = 0 then a
    else aux (i - 1) b (a + b)
  in
  aux n 0 1
```

#strong[Invariant.] After $k$ recursive steps,
the accumulators satisfy $a = F_k$ and
$b = F_(k+1)$.

#strong[Termination.] The remaining number of
steps decreases by one with every recursive call.

Since the recursive call is in tail position,
the implementation can reuse the same stack frame.

// Accumulator evolution diagram.

#let accumulator(a, b, k) = stack(
  dir: ttb,
  spacing: 4pt,

  box(
    width: 38pt,
    height: 28pt,
    radius: 5pt,
    fill: pink,
    stroke: 0.8pt + pink-border,
  )[
    #align(center + horizon)[
      #text(size: 9pt, weight: "bold")[
        (#a, #b)
      ]
    ]
  ],

  align(center)[
    #text(size: 7pt)[$k = #k$]
  ],
)

#align(center)[
  #grid(
    columns: (auto, auto, auto, auto, auto, auto, auto),
    gutter: 9pt,
    align: center + horizon,

    accumulator(0, 1, 0),
    [→],
    accumulator(1, 1, 1),
    [→],
    accumulator(1, 2, 2),
    [→],
    accumulator(2, 3, 3),
  )

  #v(4pt)
  #text(size: 7.5pt)[
    Evolution of the accumulators $(a, b)$.
  ]
]

= Growth of the Sequence
<growth>

Although the tail-recursive implementation requires
a linear number of steps, the sequence itself
grows exponentially.

#align(center)[
  #pink-chart(
    (0, 1, 1, 2, 3, 5, 8, 13, 21, 34, 55)
  )

  #text(size: 7.5pt)[
    Growth of the Fibonacci sequence for $0 <= n <= 10$.
  ]
]

= Complexity Analysis
<complexity>

The following table compares the computational
costs under the unit-cost arithmetic model.

#pink-table(
  (1.4fr, 1fr, 1fr),

  [*Algorithm*], [*Time*], [*Space*],

  [Recursive],
  [$O(phi^n)$],
  [$O(n)$],

  [Tail-recursive],
  [$O(n)$],
  [$O(1)$],

  [Memoisation],
  [$O(n)$],
  [$O(n)$],
)

#v(6pt)

#pagebreak()
The number of calls performed by the naïve recursive
implementation increases rapidly with the input size.



#pink-bars(
  ([n = 4], [n = 6], [n = 8], [n = 10]),
  (9, 25, 67, 177),
)

#align(center)[
  #text(size: 7.5pt)[
    Number of calls in the naïve recursive implementation.
  ]
]

= Conclusion
<conclusion>

The Fibonacci sequence illustrates how different
implementations of the same mathematical recurrence
can have significantly different computational costs.

Tail recursion avoids redundant computations while
preserving a functional programming approach.
