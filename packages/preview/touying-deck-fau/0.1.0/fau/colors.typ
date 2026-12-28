#let fau-blue = rgb(0, 47, 108)
#let fau-dark-blue = rgb(4, 30, 66)
#let phil-yellow = rgb(255, 184, 28)
#let phil-orange = rgb(232, 119, 34)
#let rw-red = rgb(200, 16, 46)
#let rw-dark-red = rgb(151, 27, 47)
#let med-blue = rgb(0, 163, 224)
#let med-dark-blue = rgb(0, 97, 160)
#let nat-green = rgb(67, 176, 42)
#let nat-dark-green = rgb(34, 136, 72)
#let tech-metallic = rgb(119, 159, 181)
#let tech-dark-metallic = rgb(65, 116, 141)

#let mix-white = (c, p) => color.mix((c, p), (white, 100% - p), space: rgb)

#let shades = c => (
  a: mix-white(c, 62.5%),
  b: mix-white(c, 37.5%),
  c: mix-white(c, 25%),
  d: mix-white(c, 12.5%),
)

#let institutes = (
  FAU: (base: fau-blue, dark: fau-dark-blue, title-font: white),
  Med: (base: med-blue, dark: med-dark-blue, title-font: white),
  Nat: (base: nat-green, dark: nat-dark-green, title-font: white),
  Phil: (base: phil-yellow, dark: phil-orange, title-font: black),
  RW: (base: rw-red, dark: rw-dark-red, title-font: white),
  Tech: (base: tech-metallic, dark: tech-dark-metallic, title-font: white),
)

#let palette(institute) = {
  let inst = institutes.at(institute)
  let sep = if institute == "FAU" { mix-white(inst.base, 62.5%) } else { inst.dark }
  let sb = shades(inst.base)
  let sd = shades(inst.dark)
  (
    base-color: inst.base,
    base-dark-color: inst.dark,
    base-color-a: sb.a,
    base-color-b: sb.b,
    base-color-c: sb.c,
    base-color-d: sb.d,
    base-dark-color-a: sd.a,
    base-dark-color-b: sd.b,
    base-dark-color-c: sd.c,
    base-dark-color-d: sd.d,
    separation-line: sep,
    title-font: inst.title-font,
  )
}

#let element-colors(p) = (
  headline: (fg: p.base-color, bg: white),
  headline-title: (fg: p.title-font, bg: p.base-color),
  separation-line: (bg: p.separation-line),
  sidebar-title: (fg: p.base-color, bg: p.base-color),
  frametitle-title: (fg: p.title-font, bg: p.base-color),
  footline-title: (fg: p.title-font, bg: p.base-color),
  title-page: (fg: p.title-font, bg: p.base-color),
  section-page: (fg: p.title-font, bg: p.base-color),
  block-title: (fg: p.title-font, bg: p.base-dark-color),
  block-body: (fg: black, bg: p.base-color-d),
  structure: (fg: p.base-color),
  section-in-toc: (fg: p.base-color),
  subsection-in-toc: (fg: p.base-color),
  default: (fg: black),
)
