#import "@preview/touying-deck-fau:0.1.0": fau-theme, slide
#import "@preview/touying:0.8.1": config-info

#show: fau-theme.with(
  config-info(
    title: [Minimal example],
    short-title: [Minimal],
    author: [fau-beamer],
    institution: [FAU],
    date: datetime.today().display("[day] [month repr:long] [year]"),
  ),
  total-foot: true,
)

= First section

== Hello

Minimal working example of the `fau` theme: title bar with separation line,
left sidebar margin, and footline with `institute · author · title` on the left
and `date  n / total` on the right (`total-foot: true`).

#slide(title: [Explicit slide title])[
  A slide created with an explicit `#slide(title: ...)` call instead of a heading.
]
