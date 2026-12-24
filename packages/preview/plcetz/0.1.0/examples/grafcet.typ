#set page(width: 26cm, height: auto, margin: 1cm, fill: white)
#import "@preview/cetz:0.5.3": canvas, draw
#import "@preview/plcetz:0.1.0": grafcet as g

#set text(size: 14pt)

= GRAFCET charts

== Steps

#canvas(length: 1cm, {
  import draw: *
  // The short links are attached to the anchors of each step.
  g.place((0, 0), g.step(3), name: "e3")
  line("e3.north", (rel: (0, 0.6), to: "e3.north"))
  line("e3.south", (rel: (0, -0.6), to: "e3.south"))
  content((0, -1.3), [Step])

  g.place((4, 0), g.step(1, active: true), name: "e1")
  line("e1.north", (rel: (0, 0.6), to: "e1.north"))
  line("e1.south", (rel: (0, -0.6), to: "e1.south"))
  content((4, -1.3), [Active step])

  g.place((8, 0), g.step(0, initial: true), name: "e0")
  line("e0.north", (rel: (0, 0.6), to: "e0.north"))
  line("e0.south", (rel: (0, -0.6), to: "e0.south"))
  content((8, -1.3), [Initial step])
})

== Continuous actions

#canvas(length: 1cm, {
  g.place((0, 0), g.step(2), name: "e2")
  g.actions("e2", ([KM1], [KM2], [V+]))
})

== Transition

#canvas(length: 1cm, {
  import draw: *
  g.place((0, 0), g.transition[a · #overline[b]], name: "t")
  line("t.north", (rel: (0, 1), to: "t.north"))
  line("t.south", (rel: (0, -1), to: "t.south"))
})

== Sequence

#canvas(length: 1cm, {
  g.sequence((0, 0), (
    g.step(1, initial: true),
    g.transition[a],
    g.step(2),
    g.transition[b],
    g.step(3),
  ))
})

== Sequence selection (divergence en OU)

#canvas(length: 1cm, {
  g.divergence(
    (0, 0),
    (
      (g.transition[a (or a · #overline[d])], g.step(2), g.transition[b], g.step(3), g.transition[c]),
      (g.transition[d (or #overline[a] · d)], g.step(4), g.transition[e]),
    ),
    top: g.step(1, initial: true),
    bottom: g.step(5),
    dx: 4.5,
  )
})

== Action qualifiers

#canvas(length: 1cm, {
  g.place((0, 0), g.step(7), name: "s-cont")
  g.action("s-cont", [Action A])

  g.place((6, 0), g.step(7), name: "s-cond")
  g.action("s-cond", [Action A], qual: "C", above: [_condition_])

  g.place((12, 0), g.step(6), name: "s-del")
  g.action("s-del", [Action A], qual: "D", above: [5 s])
})

#canvas(length: 1cm, {
  g.place((0, 0), g.step(4), name: "s-lim")
  g.action("s-lim", [Action A], qual: "L", above: [2 s])

  g.place((6, 0), g.step(8), name: "s-set")
  g.action("s-set", [Start action A], qual: "S")

  g.place((13, 0), g.step(9), name: "s-rst")
  g.action("s-rst", [Stop action A], qual: "R")
})

== Jumps

#canvas(length: 1cm, {
  import draw: *
  g.sequence((0, 0), (
    g.step(2),
    g.transition[#overline[a] b],
    g.step(3),
    g.transition[c],
    g.step(4),
  ), name: "s")
  g.jump((rel: (0, -0.5), to: "s-0.south"), "s-4.west", label: [a b], dx: -1.8, enter: "west")
  content((0, -9.4), [Step skipping (saut d'étape)])

  g.sequence((8, 0), (
    g.step(20),
    g.transition[a],
    g.step(21),
    g.transition[#overline[b] c],
    g.step(22),
  ), name: "r")
  g.jump("r-3.north", "r-0.north", label: [b c], dx: -2.2)
  content((8, -9.4), [Sequence repetition\ (reprise de séquence)])
})

== Simultaneous sequences (divergence en ET)

#canvas(length: 1cm, {
  g.divergence(
    (0, 0),
    (
      (g.step(2), g.transition[b], g.step(3)),
      (g.step(4),),
    ),
    top: g.step(1, initial: true),
    bottom: g.step(5),
    enable: g.transition[a],
    sync: g.transition[c · d],
    double: true,
    dx: 4,
  )
})
