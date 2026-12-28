#import "../fau/lib.typ": *
#import "../fau/symbols.typ": *
#import "../fau/elements.typ": fau-palette
#import "@preview/touying:0.6.3": item-by-item, pause

// Port of sections/01_Intro_Landscape.tex (landscape demo of the fau-beamer
// template). The \switchinstitute demo frames are replaced by a note slide:
// mid-deck institute switching is a follow-up (see README parity checklist).

= Example Section

#slide(title: [An Example Slide], subtitle: [With a subtitle])[
  This is how a normal slide looks like, where plain text is put within a frame.
]

== Blocks

You can use blocks with this template.

#fau-block([Block headline])[
  This block spans all the way from the left to the right margin.
]

Using minipages one can use blocks of certain fixed sizes.

#grid(columns: (0.45fr, 0.2fr, 0.2fr), column-gutter: 1em)[
  #fau-block([Headline A])[Some text.]
][
  #fau-block([Headline B])[Some other text that spans over multiple lines.]
][
  #fau-block([Headline C])[Even more text that spans over multiple lines.]
]

#fau-block[][
  A block with an empty title.
]

== A very very very very very very very long title

== Top aligned

In this frame everything is aligned on top.

#slide(title: [Bottom aligned], align: bottom)[
  In this frame everything is aligned on the bottom.
]

== Lists

You can use the itemize environment that looks as follows.

- An item.
- Another one.
  - A subitem.
  - Another subitem.
- And another item.

You can also use the enumerate environment.

+ The first item.
+ The second one.
+ The third one.

== Using Overlay Specifications

#item-by-item[
  - The first item.
  - The second one.
]

#pause

#fau-block([Framed Text])[
  This should be displayed after the list.
  #pause
  This should be displayed last.
]

== Subsection A

We can also have subsections, even though they don't really do anything right now.
They only appear in the toc.

== Subsection B

When there is one subsection, there probably should be another.

== Graphics

This slide demonstrates graphics and captions.

#figure(image("../fau/art/FAUWortmarkeBlau.svg", width: 70%), caption: [The FAUWortmarkeBlau file.])

= The Color Scheme

== Choosing the Institution

You can specify the institute template by passing it to the theme, i.e.,

#align(center)[`#show: fau-theme.with(institute: "<option>", ...)`]

where you have the following options:

- FAU
- RW
- Med
- Nat
- Tech
- Phil

== The Colors

For each institute the color scheme consists of two main colors, which are named
`BaseColor` and `BaseDarkColor`. They can be used throughout the document. For
each of these colors, adding a letter from A to D will create a lighter shade as
displayed below.

#context {
  let p = fau-palette.get()
  let swatch = (c, name) => {
    box(width: 1.2em, height: 1.2em, fill: c)
    h(0.5em)
    raw(name)
    linebreak()
  }
  let demo(c, dark, name, shades) = block(
    width: 100%,
    height: 8cm,
    fill: c,
    inset: 1em,
    text(fill: p.title-font, swatch(c, name) + shades.map(s => swatch(s.at(1), s.at(0))).join()),
  )
  grid(
    columns: (1fr, 1fr),
    column-gutter: 1em,
    demo(p.base-color, p.base-dark-color, "BaseColor", (
      ("BaseColorA", p.base-color-a),
      ("BaseColorB", p.base-color-b),
      ("BaseColorC", p.base-color-c),
      ("BaseColorD", p.base-color-d),
    )),
    demo(p.base-dark-color, p.base-dark-color, "BaseDarkColor", (
      ("BaseDarkColorA", p.base-dark-color-a),
      ("BaseDarkColorB", p.base-dark-color-b),
      ("BaseDarkColorC", p.base-dark-color-c),
      ("BaseDarkColorD", p.base-dark-color-d),
    )),
  )
}

= The Frame Dimensions

== Text Area

#context {
  let p = fau-palette.get()
  block(
    width: 100%,
    height: 70%,
    fill: p.base-dark-color-c,
    inset: 5em,
    align(center + horizon, text(fill: p.title-font)[This area can be filled on a normal frame.]),
  )
}

#plain-slide[
  #context {
    let p = fau-palette.get()
    block(
      width: 100%,
      height: 100%,
      fill: p.base-dark-color-c,
      inset: 5em,
      align(center + horizon, text(fill: p.title-font)[This area can be filled on a frame without a title.]),
    )
  }
]

#plain-slide[
  #context {
    let p = fau-palette.get()
    block(
      width: 100%,
      height: 100%,
      fill: p.base-dark-color-c,
      inset: 5em,
      align(center + horizon, text(fill: p.title-font)[
        This area can be filled on a plain frame.

        In order to achieve this one has to use the `plain` slide variant.
      ]),
    )
  }
]

#blank-slide[
  #context {
    let p = fau-palette.get()
    block(
      width: 100%,
      height: 100%,
      fill: p.base-dark-color-c,
      inset: 5em,
      align(center + horizon, text(fill: p.title-font)[
        This area can be filled on a blank frame with removed margins.

        In order to achieve this one has to use the `blank-slide` variant. This
        variant is specifically defined in the fau-beamer template and doesn't
        exist in the standard beamer class.
      ]),
    )
  }
]

= Equations and blocks

== Equations

The beamer class has some problems with the alignment of equation labels; the
labels below should sit exactly on the right margin (see @eq:pythagoras and
@eq:euler).

#pause

#set math.equation(numbering: "(1)")

$ a^2 + b^2 = c^2 $ <eq:pythagoras>

$ e^(i pi) + 1 = 0 $ <eq:euler>

In a block:

#fau-block([Gauss's Theorem])[
  $ integral_Omega div F dif lambda^n = integral_(dif partial Omega) F dot nu dif H^(n-1) $ <eq:gauss>
]

= Citing and bibliography

== Citing

Since we use a Hayagriva bibliography we can easily cite our favourite articles,
like @bungert2021bregman and @bungert2021neural. For presentations the footnote
command is useful to have the citation at the bottom:#footnote[@bungert2021bregman]

== References

To show the references used within this presentation we can use the
`bibliography` function. For beamer documents it was important to give the
additional option `heading=none`, which ports to `title: none`.

#fau-block([References])[
  #bibliography("../bibliography.bib", style: "ieee", title: none)
]

== Switching the institute theme

Mid-deck switching via `\switchinstitute{<inst>}` is not ported yet (follow-up,
see the parity checklist in README.md). For now, compile one of the
per-institute example decks in `typst/examples/` (`institute-fau.typ`,
`institute-med.typ`, `institute-nat.typ`, `institute-phil.typ`,
`institute-rw.typ`, `institute-tech.typ`).

== fau-beamer

End of the demo deck.
