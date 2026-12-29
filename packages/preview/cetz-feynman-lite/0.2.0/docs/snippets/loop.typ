#import "@preview/cetz:0.5.3"
#import "@preview/cetz-feynman-lite:0.2.0": feynman

#cetz.canvas(length: 10mm, {
  feynman(
    ("i", "a", (particle: "fermion")),
    ("a", "b", (particle: "fermion")),
    ("b", "o", (particle: "fermion")),
    ("a", "b", (particle: "photon",
      label: $gamma$,
      route: (side: "above", level: 1))),
    incoming: ("i",), outgoing: ("o",),
    layout: (main-lines: (("i", "a", "b",
      "o"),)),
  )
})
