#import "@preview/cetz:0.5.3"
#import "@preview/cetz-feynman-lite:0.2.0": feynman

#cetz.canvas(length: 10mm, {
  feynman(
    ("i", "v", (particle: "fermion")),
    ("v", "o", (particle: "fermion")),
    ("v", "g", (particle: "photon")),
    incoming: ("i",),
    outgoing: ("o", "g"),
  )
})
