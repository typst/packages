#import "../fau/lib.typ": *
#import "@preview/touying:0.6.3": config-info

#show: fau-theme.with(
  config-info(
    title: [Nat institute theme],
    short-title: [Nat],
    author: [fau-beamer],
    institution: [Naturwissenschaftliche Fakultät],
  ),
  institute: "Nat",
  total-foot: true,
)

#title-slide()

= Nat

== Normal slide

With `institute: "Nat"` the accents use the Nat palette and the
separation line uses its dark variant. Links are colored too:
#link("https://www.fau.de")[fau.de].

#title-frame[
  A `title` frame in the Nat palette (white wordmark + Nat KennungWhite).
]
