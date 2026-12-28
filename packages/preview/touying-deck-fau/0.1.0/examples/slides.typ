#import "@preview/touying-deck-fau:0.1.0": *
#import "@preview/touying:0.8.1": config-info

#show: fau-theme.with(
  config-info(
    title: [Slide variants],
    short-title: [Variants],
    author: [fau-beamer],
    institution: [FAU],
    date: datetime.today().display("[day] [month repr:long] [year]"),
  ),
  total-foot: true,
)

#title-slide()

= First section

== Normal slide

Title bar + separation line + footline. The next slide is an automatic
section page.

= Second section

== Another slide

An ordinary slide between the section page and the outline.

#outline-slide(on-title: true)

#title-frame[
  `title-frame`: base-color background, Kennung/wordmark title bar, no footline.
]

#titleimage-frame[
  `titleimage-frame`: like `title-frame`, plus the institute title art.
]

#plain-slide[
  `plain-slide`: no header/footer.
]

#blank-slide[
  `blank-slide`: full-bleed.
]
