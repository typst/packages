#import "@preview/touying-deck-fau:0.1.0": fau-theme
#import "@preview/touying:0.8.1": config-info

#show: fau-theme.with(
  config-info(
    title: [Scaled canvas],
    short-title: [Scale],
    author: [fau-beamer],
    institution: [FAU],
  ),
  scale: 1.2,
)

= Geometry

== Scaled slide

With `scale: 1.2` the whole canvas is enlarged (paper 406.4×228.6mm), and all
theme dimensions and the base text size are multiplied by 1.2, like the `scale`
option of the LaTeX template.
