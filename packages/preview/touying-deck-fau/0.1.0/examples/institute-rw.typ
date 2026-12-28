#import "@preview/touying-deck-fau:0.1.0": *
#import "@preview/touying:0.8.1": config-info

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
