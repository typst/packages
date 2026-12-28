#import "@preview/touying-deck-fau:0.1.0": fau-theme, slide, colors
#import "@preview/touying:0.8.1": config-info

#show: fau-theme.with(
  config-info(
    title: [Institute palettes],
    short-title: [Palettes],
    author: [fau-beamer],
    institution: [FAU],
  ),
)

#let swatch(c, name) = [#block(width: 100%, height: 1.4em, fill: c) #text(size: 7pt, name)]

= Palettes

#for inst in ("FAU", "Med", "Nat", "Phil", "RW", "Tech") {
  let p = colors.palette(inst)
  slide(title: [Palette: #inst])[
    #grid(
      columns: 5,
      column-gutter: 5pt,
      row-gutter: 7pt,
      swatch(p.base-color, "base-color"),
      swatch(p.base-color-a, "base-a"),
      swatch(p.base-color-b, "base-b"),
      swatch(p.base-color-c, "base-c"),
      swatch(p.base-color-d, "base-d"),
      swatch(p.base-dark-color, "base-dark"),
      swatch(p.base-dark-color-a, "dark-a"),
      swatch(p.base-dark-color-b, "dark-b"),
      swatch(p.base-dark-color-c, "dark-c"),
      swatch(p.base-dark-color-d, "dark-d"),
    )
    Separation line: #rect(width: 4em, height: 2mm, fill: p.separation-line)
    #h(1em) Title font on base: #block(fill: p.base-color, inset: 2pt, text(fill: p.title-font, [TitleFont]))
  ]
}
