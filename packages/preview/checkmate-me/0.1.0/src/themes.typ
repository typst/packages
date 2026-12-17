// Board styles.

#let _ink = rgb("#151816")
#let _red = rgb("#e5484d")

// Chess-book style: white light squares, hatched dark squares.
#let _hatch = tiling(size: (3.2pt, 3.2pt))[
  #place(rect(width: 100%, height: 100%, fill: white, stroke: none))
  #place(line(start: (0%, 100%), end: (100%, 0%), stroke: 0.45pt + _ink))
]

#let _common = (border: _ink, highlight: _red.transparentize(62%), check: _red.transparentize(35%))

#let themes = (
  print: (light: white, dark: _hatch) + _common,
  walnut: (light: rgb("#ecd3a8"), dark: rgb("#9b6a3c")) + _common,
  tournament: (light: rgb("#eceed4"), dark: rgb("#6f8f5a")) + _common,
  ice: (light: rgb("#e3edf3"), dark: rgb("#7e9cb4")) + _common,
)

/// A theme by name, or a dictionary of colours completed from "print".
#let theme(style) = {
  if type(style) == dictionary { return themes.print + style }
  if type(style) == str and style in themes { return themes.at(style) }
  panic("unknown board style: " + repr(style) + " (use \"print\", \"walnut\", \"tournament\", \"ice\" or a dictionary)")
}
