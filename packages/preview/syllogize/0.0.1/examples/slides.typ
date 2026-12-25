#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/syllogize:0.0.1": forms, syllogism

#show: simple-theme.with(aspect-ratio: "16-9")

#let slide-syl = syllogism.with(
  length: 1.5cm,
  shade: luma(210),
  mark-style: (fill: red.darken(15%)),
  venn-style: (stroke: 1.1pt + luma(45), padding: 0.65),
)

#let verdict(valid) = text(size: 0.9em, fill: luma(90))[#if valid [Valid] else [Invalid]]

#title-slide[
  = Venn Diagrams for Syllogisms
  #v(0.4em)
  Step-by-step demos with `syllogize`
]

== Step-by-step: Disamis

#slide(repeat: 4, self => [
  #let (diagram, formula, valid) = slide-syl(
    ..forms.disamis,
    step: self.subslide - 1,
  )
  #grid(
    columns: (1fr, 1fr),
    align: center + horizon,
    stack(
      dir: ttb,
      spacing: 0.6em,
      formula,
      if self.subslide >= 4 { verdict(valid) } else { hide(verdict(valid)) },
    ),
    diagram,
  )
])

== Existential import: Darapti

#slide(repeat: 3, self => [
  #let diagram = slide-syl(..forms.darapti, step: self.subslide - 1).diagram
  #let (formula, valid, ..) = slide-syl(..forms.darapti, stars: true, existential-import: true)
  #grid(
    columns: (1fr, 1fr),
    align: center + horizon,
    stack(dir: ttb, spacing: 0.6em, formula, verdict(valid)), diagram,
  )
])

== Using `alternatives`: Darii

#slide[
  #let frames = range(4).map(s => slide-syl(..forms.darii, step: s))
  #grid(
    columns: (1fr, 1fr),
    align: center + horizon,
    alternatives(..frames.map(f => f.formula)), alternatives(..frames.map(f => f.diagram)),
  )
]
