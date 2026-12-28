#import "@preview/touying-deck-fau:0.1.0": fau-theme
#import "@preview/touying:0.8.1": config-info

#show: fau-theme.with(
  config-info(
    title: [4:3 aspect ratio],
    short-title: [4:3],
    author: [fau-beamer],
    institution: [FAU],
  ),
  aspect-ratio: "4-3",
)

= Geometry

== 4:3 slide

With `aspect-ratio: "4-3"` the paper is 254×190.5mm, the sidebar margin 10.8mm and
the title bar 30mm (see `fau/dims.typ`).
