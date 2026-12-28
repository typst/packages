#import "@preview/touying-deck-fau:0.1.0": *
#import "@preview/touying:0.8.1": config-info

#show: fau-theme.with(
  config-info(
    title: [Phil institute theme],
    short-title: [Phil],
    author: [fau-beamer],
    institution: [Philosophische Fakultät],
  ),
  institute: "Phil",
  total-foot: true,
)

#title-slide()

= Phil

== Normal slide

With `institute: "Phil"` the accents use the Phil palette and the
separation line uses its dark variant. Links are colored too:
#link("https://www.fau.de")[fau.de].

#title-frame[
  A `title` frame in the Phil palette (white wordmark + Phil KennungWhite).
]
