#import "@preview/docdes:1.0.0": docdes, cover, contents, game-loop, node, table-des

#let serif = "Libertinus Serif"
#show: docdes.with(
  title: "Game Design",
  author: "Design Team",
  lang: "en",
  font-en: serif,
  font-zh: serif,
  font-date: serif,
  font-page: serif,
  font-chapter: serif,
)

#cover(subtitle: [Expedition System])
#contents()

= Core gameplay

== Expedition loop

Each expedition supplies materials for the next departure. The route determines
the travel time and the amount of ore available at the destination.

#game-loop(
  orbit: (53mm, 33mm),
  node("route", [Choose route], kind: ":goal"),
  node("travel", [Travel]),
  node("mine", [Collect ore], kind: ":reward"),
  node("return", [Return to base]),
  node("craft", [Upgrade tools], kind: ":reward"),
  node("pack", [Pack supplies]),
  caption: [Expedition cycle.],
)

== Route balance

The sample values in @tab:routes assume a single trip with basic tools.

#table-des(
  ([Route], [Travel time (min)], [Ore yield]),
  (([Valley], 4, 10), ([Ridge], 7, 21), ([Summit], 10, 35)),
  widths: (1fr, 1fr, 1fr),
  column-fill: (none, auto, auto),
  caption: [Illustrative route parameters.],
) <tab:routes>
