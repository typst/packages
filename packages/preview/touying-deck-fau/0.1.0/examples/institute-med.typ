#import "@preview/touying-deck-fau:0.1.0": *
#import "@preview/touying:0.8.1": config-info

#show: fau-theme.with(
  config-info(
    title: [Med institute theme],
    short-title: [Med],
    author: [fau-beamer],
    institution: [Medizinische Fakultät],
  ),
  institute: "Med",
  total-foot: true,
)

#title-slide()

= Med

== Normal slide

With `institute: "Med"` the accents use the Med palette and the
separation line uses its dark variant. Links are colored too:
#link("https://www.fau.de")[fau.de].

#title-frame[
  A `title` frame in the Med palette (white wordmark + Med KennungWhite).
]
