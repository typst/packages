#import "@preview/clearly-hm:0.2.0": *

#show: clearly-hm-theme.with(
  config-info(
    title: [Project Typst HM Presentation Theme],
    subtitle: [Getting Started with Touying],
    author: [Tobias Wölfel],
    date: datetime.today(),
  ),
)

#title-slide()

#outline-slide()

= Motivation

== Why

- Typst is great
- Touying for creating presentations
- HM theme, because logos and colors are nice

#speaker-note[
  Notes show on a second screen with
  `config-common(show-notes-on-second-screen: right)`.
]

= Project Status <touying:skip>

== Status

- Early stages
  - Title page and footer with HM logos
    - Section slides

=== Lists

+ Numbered
+ Lists

== No footer

#slide(config: config-store(footer: false))[
  - The footer can be switched off for a single slide.
]

// Later sections list all sections instead.
#show: touying-set-config.with(config-store(section-style: "outline"))

= Layouts

== Vertically centered

#slide(align: horizon)[
  - `align` places the content below the title.
]

== Centered

#slide(align: center + horizon)[
  #text(size: 24pt)[Make a nice statement]
]

== Columns

#slide[
  - Several bodies are set side by side.
][
  - Each one is a column of equal width.
]

== Uneven columns

#slide(composer: (1fr, 2fr), align: horizon)[
  - Short statements
  - Typst is powerful
][
  - Here we need more space for longer explanations
  - When creating documents with Typst, the content is much more in focus
    compared to LaTeX.
]

== Side panel

#slide(composer: (1fr, 2fr), align: horizon, panel: colors.light-gray)[
  - A panel sets the first column apart
  - Text and markers adapt to its color
][
  - The panel reaches to the left edge of the page
  - Any color works, e.g. `panel: colors.red`
]

== Picture panel

// The gradient stands in for a picture such as `image("lab.jpg")`.
#slide(
  composer: (1fr, 2fr),
  align: horizon,
  panel: rect(
    width: 100%,
    height: 100%,
    fill: gradient.linear(colors.red, colors.blue, angle: 30deg),
  ),
)[
  - Content as `panel` takes the first column
  - Images are cropped to cover it
]

#focus-slide[A focus slide makes one point]

= Features

#title-slide(
  title: [Title slide with overwritten values],
  subtitle: [Adding the BMFTR logo],
  author: none,
  institution: none,
  date: none,
)[
  #bmftr-note()
]

#ending-slide(contact: "vorname.nachname@hm.edu")
