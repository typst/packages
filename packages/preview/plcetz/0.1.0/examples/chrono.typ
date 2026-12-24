#set page(width: 18cm, height: auto, margin: 1cm, fill: white)
#import "@preview/cetz:0.5.3": canvas
#import "@preview/plcetz:0.1.0": chrono

#set text(size: 14pt)

= Timing diagrams

== Conditional action

#canvas(length: 1cm, {
  chrono.chronogram((0, 0), (
    chrono.track([Step 7], (0, 1, 1, 1, 1, 1, 1, 0)),
    chrono.track([Condition], (0, 0, 1, 1, 0, 1, 0, 0)),
    chrono.track([Action A], (0, 0, 1, 1, 0, 1, 0, 0), color: red),
  ), width: 8, guides: (2 / 8, 4 / 8, 5 / 8, 6 / 8))
})

== On-delay timer (TON)

#canvas(length: 1cm, {
  chrono.chronogram((0, 0), (
    chrono.ramp([IN], ((0, 0), (0.1, 0), (0.1, 1), (0.6, 1), (0.6, 0), (1, 0))),
    chrono.ramp([Q], ((0, 0), (0.4, 0), (0.4, 1), (0.6, 1), (0.6, 0), (1, 0)), color: red),
    chrono.ramp(
      [ET],
      ((0, 0), (0.1, 0), (0.4, 1), (0.6, 1), (0.6, 0), (1, 0)),
      color: blue,
      ref: (1, [PT]),
    ),
  ), width: 8, guides: (0.1, 0.4, 0.6))
})
