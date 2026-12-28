#import "@preview/touying-deck-fau:0.1.0": *
#import "@preview/touying:0.8.1": config-info

#show: fau-theme.with(
  config-info(
    title: [FAU institute theme],
    short-title: [FAU],
    author: [fau-beamer],
    institution: [Friedrich-Alexander-Universität Erlangen-Nürnberg],
  ),
  institute: "FAU",
  total-foot: true,
)

#title-slide()

= FAU

== Normal slide

With `institute: "FAU"` the accents use the FAU palette and the
separation line uses its dark variant. Links are colored too:
#link("https://www.fau.de")[fau.de].

#title-frame[
  A `title` frame in the FAU palette (white wordmark + FAU KennungWhite).
]
