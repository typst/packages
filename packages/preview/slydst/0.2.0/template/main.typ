#import "@preview/slydst:0.2.0": *

#let blossom = rgb("#fbd0db")
#let peach = rgb("#f3d9c4")

#show: slides.with(
  title: text(fill: blossom)[Slydst: Slides in Typst],
  subtitle: "A Simple Package",
  authors: "Gaspard Lambrechts",
  outline: true,
)

#[
  #set page(fill: default-color.lighten(20%))
  #set text(fill: white)
  #title()
]

#show raw: set block(fill: silver.lighten(65%), width: 100%, inset: 1em, radius: 0.2em)
#show raw.where(block: true): set text(size: 0.85em)
#show raw.where(block: false): set text(fill: gray.darken(40%))
#show ref: set text(fill: default-color)

== Outline

#outline()

= Basic Usage

== Setup

To start, just use the following preamble.

```typst
#import "@preview/slydst:0.2.0": *

#show: slides.with(
  title: "Insert your title here",
  subtitle: none,
  date: none,
  authors: none,
  layout: "medium",
  ratio: 4/3,
  color: default-color,
  numbering: "1/1",
  subnumbering: none,
  outline: false,
  handout: false,
  hidden: hide,
  counters: (),
)
```

== Content

- *Title* displays the title slide.
- *Level-one headings* create sections.
- *Level-two headings* create slides.

```typst
#title()

== Outline

#outline()

= Section

== Slide

#figure(
  image("figure.png", width: 100%),
  caption: "Caption",
)
```

...and longer slides continue on the next page.

=== Subsubtitles

Note that level-three headings do not break pages.

= Subslides Features

== Subslides

Any content can be paused with `#pause`.

```typst
- Write slides using standard Typst headings.
  - `= Section` makes a section and `== Title` makes a slide.
#pause
- Reveal them step by step.
  - `#pause` hides what follows.
  - `#reveal` and `#insert` show content on given subslides.
#pause
- Print them as handouts, with `handout: true`.
```

- Write slides using standard Typst headings.
  - `= Section` makes a section and `== Title` makes a slide.
#pause
- Reveal them step by step.
  - `#pause` hides what follows.
  - `#reveal` and `#insert` show content on given subslides.
#pause
- Print them as handouts, with `handout: true`.

= Additional Features

== Blocks

Many blocks can be added, labeled with `<label>` and referenced with `@label`.

#definition(title: "Conditional probability")[
  For events $A$ and $B$ with $P(B) > 0$, $P(A | B) = P(A inter B) \/ P(B)$.
] <conditional>

#v(1em)

#theorem(title: "Bayes", fill-header: peach)[
  For events $A$ and $B$ with $P(A) > 0$ and $P(B) > 0$,
  $ P(A | B) = (P(B | A) thin P(A)) / P(B). $
] <bayes>

_Proof._ By @conditional, $P(A | B) thin P(B) = P(A inter B) = P(B | A) thin P(A)$, and
dividing by $P(B)$ gives the result. #h(1fr) $square$

#v(1em)

#remark[
  @bayes turns the prior $P(A)$ into the posterior $P(A | B)$.
]

= Summary

== Summary

- *Slides* are made with `#title` and headings.
- *Subslides* reveal content with `#pause`, `#reveal` and `#insert`.
- *Blocks* such as `#theorem` are numbered and can be referenced.
- *Options* of `slides` set the layout, color, numbering and handouts.

#standout[#text(fill: blossom)[Questions?]]
