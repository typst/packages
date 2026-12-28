#import "@preview/touying-deck-fau:0.1.0": *
#import "@preview/touying:0.8.1": config-info, pause, uncover, alert, speaker-note

#show: fau-theme.with(
  config-info(
    title: [Content elements],
    short-title: [Content],
    author: [fau-beamer],
    institution: [FAU],
    date: datetime.today().display("[day] [month repr:long] [year]"),
  ),
  total-foot: true,
)

= Content elements

== Blocks

#fau-block([Framework block])[A block with a base-dark title bar and a light body.]

#grid(columns: (1fr, 1fr), gutter: 1em)[
  #fau-block([Headline A])[Some text.]
][
  #fau-block([Headline B])[Some other text that spans multiple lines in this narrow column.]
]

#fau-block[][A block with an empty title.]

== Lists

- An item.
- Another one.
  - A subitem.
  - Another subitem.
- And another item.

+ The first one.
+ The second one.

== Overlays and alert

- First item.
#pause
- Second item appears later.

#alert[Alerted text] is shown in the base color, and #link("https://www.fau.de")[links] too.

== Math, symbols, figure

Pythagoras: $a^2 + b^2 = c^2$. With our symbols: $norm(x) = sqrt(x^2)$, $x in R$, $f: X -> Y$.

#figure(image("../fau/art/FAUWortmarkeBlau.svg", height: 12mm), caption: [The FAU wordmark.])

== Equations and speaker notes

#set math.equation(numbering: "(1)")
$ E = m c^2 $ <eq:emc2>
As shown in @eq:emc2, mass and energy are equivalent.

#speaker-note[Remember to mention the pause behavior on the previous slide.]
