// Before 0.2.1 is published, build with a local package path, e.g.
//   typst compile manual.typ --package-path ../typst-packages/packages
#import "@preview/pillole:0.2.1": pill
#import "@preview/tidy:0.4.3"

#show link: underline

#align(center)[
  #text(size: 24pt, weight: "bold")[Pillole] \
  #v(0.5em)
  _A Typst package for creating compact, breakable, multi-line bi-colored pills._
]

= Inspiration

The idea for this package came from the #link("https://docs.gitlab.com/user/project/labels/#scoped-labels")[scoped labels in GitLab's UI],
which are a common pattern in software development and project management tools.
I wanted to create a similar style of label in Typst
that could be easily customized and would flow well with text.

= Usage

Import the package and call `pill`, the only exported function:

#[
  #show raw.where(block: true): it => block(
    fill: rgb("#f6f8fa"),
    stroke: 0.5pt + luma(220),
    inset: 10pt,
    radius: 3pt,
    width: 100%,
    it,
  )

  ```typ
  #import "@preview/pillole:0.2.1": pill

  A #pill("priority")[critical] item should be done first.

  You can also pass the value as a trailing block: #pill("env")[prod].

  Change the colors via the `primary` and `secondary` arguments:
  #pill("status", primary: rgb("#386641"))[ready].
  Pick a fully-rounded shape: #pill("tag", radius: 100%)[round].
  ```
]

Renders as:

#block(stroke: 0.5pt + silver, inset: 10pt, radius: 3pt)[
  A #pill("priority")[critical] item should be done first.

  You can also pass the value as a trailing block: #pill("env")[prod].

  Change the colors via the `primary` and `secondary` arguments:
  #pill("status", primary: rgb("#386641"))[ready].
  Pick a fully-rounded shape: #pill("tag", radius: 100%)[round].
]

Also works with mixed scripts and scales correctly with text size: \
#text(8pt)[#pill("env")[text текст テキスト]] \
#text(13pt)[#pill("env")[text текст テキスト]] \
#text(20pt)[#pill("env")[text текст テキスト]].

#pill("Pills are breakable")[
  This is a long pill that will break across lines if needed, with the
  middle section breaking naturally and the caps staying with their text.
  Cool, right?
]

= Known issues

1. If you copy text from the PDF you may get a few invisible extra characters
  around each pill (`U+2800` for the caps). They're needed
  to keep the caps on the same line as the text,
  otherwise unexpected behavior happens near line breaks.
2. #pill("math", $x^2$) Inline math doesn't work properly.
  Equations are laid out as boxes, not text, so the highlight behind the pill skips them.
  Fixing this would require some additional `measure` and I feel like it's not worth the complexity for a rare use case.
3. Right-to-left text is not supported: the caps and the two halves end up on the wrong side.
4. #pill("emoji", "✅") Colour emoji are a different size to text, so they
  can cover the outline a little at the top (and sometimes also bottom).

#pagebreak()

= API Reference

#let module-docs = tidy.parse-module(
  read("lib.typ"),
  name: "pillole",
  scope: (pill: pill),
)
#tidy.show-module(
  module-docs,
  style: tidy.styles.default,
  show-module-name: false,
)
