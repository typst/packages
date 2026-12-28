#import "../fau/lib.typ": *
#import "@preview/touying:0.6.3": config-info

#show: fau-theme.with(
  config-info(
    title: [Tech institute theme],
    short-title: [Tech],
    author: [fau-beamer],
    institution: [Technische Fakultät],
  ),
  institute: "Tech",
  total-foot: true,
)

#title-slide()

= Tech

== Normal slide

With `institute: "Tech"` the accents use the Tech palette and the
separation line uses its dark variant. Links are colored too:
#link("https://www.fau.de")[fau.de].

#title-frame[
  A `title` frame in the Tech palette (white wordmark + Tech KennungWhite).
]
