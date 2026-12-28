#import "../fau/lib.typ": *
#import "@preview/touying:0.6.3": config-info

#show: fau-theme.with(
  config-info(
    title: [RW institute theme],
    short-title: [RW],
    author: [fau-beamer],
    institution: [Rechts- und Wirtschaftswissenschaftliche Fakultät],
  ),
  institute: "RW",
  total-foot: true,
)

#title-slide()

= RW

== Normal slide

With `institute: "RW"` the accents use the RW palette and the
separation line uses its dark variant. Links are colored too:
#link("https://www.fau.de")[fau.de].

#title-frame[
  A `title` frame in the RW palette (white wordmark + RW KennungWhite).
]
