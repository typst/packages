#import "@preview/syllogize:0.0.1": forms, proposition, syllogism

#set page(paper: "a4", margin: 2cm)
#set text(size: 10.5pt)
#set heading(numbering: "1.")

#let syl = syllogism.with(
  length: 0.88cm,
  shade: luma(215),
  mark-style: (fill: red.darken(15%)),
  venn-style: (stroke: 0.85pt + luma(40), padding: 0.65),
)

#let prop = proposition.with(
  length: 0.72cm,
  shade: luma(215),
  mark-style: (fill: red.darken(15%)),
  venn-style: (stroke: 0.85pt + luma(40), padding: 0.65),
)

#let verdict(valid) = text(size: 0.9em, fill: luma(90))[#if valid [Valid] else [Invalid]]

#let pair(res) = grid(
  columns: (1fr, 1fr),
  align: center + horizon,
  stack(dir: ttb, spacing: 0.5em, res.formula, verdict(res.valid)), res.diagram,
)

= Categorical Propositions and Syllogisms

== Categorical propositions

#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  column-gutter: 1em,
  align: center,
  ..("SAP", "SEP", "SIP", "SOP").map(code => {
    let (diagram, formula) = prop(code)
    stack(dir: ttb, spacing: 0.5em, diagram, formula)
  }),
)

== Syllogisms and validity

#pair(syl(..forms.darii))

#v(0.8em)

#pair(syl("MIP", "MAS", "SAP"))

== Existential import and star test (Darapti)

#grid(
  columns: (1fr, 1fr),
  column-gutter: 2em,
  align: center + horizon,
  ..((false, [Boolean (default)]), (true, [Aristotelian (`existential-import: true`)])).map(((ei, title)) => {
    let (diagram, formula, valid) = syl(..forms.darapti, stars: true, existential-import: ei, length: 0.82cm)
    stack(dir: ttb, spacing: 0.55em, strong(title), formula, verdict(valid), diagram)
  }),
)

#pagebreak()

== Labels and languages

#pair(syl(
  ..forms.ferio,
  labels: (M: [mammals], P: [insects], S: [marine animals]),
))

#v(0.8em)

#pair(syl(
  ..forms.baroco,
  lang: "zh",
  stars: true,
))

== Custom styling

#let hatch = tiling(size: (6pt, 6pt))[
  #place(line(start: (0%, 100%), end: (100%, 0%), stroke: 0.6pt + luma(80)))
]

#let hatched-syl = syllogism.with(
  length: 0.9cm,
  shade: hatch,
  mark-style: (fill: red.darken(15%)),
  label-style: (weight: "bold"),
  venn-style: (stroke: 0.9pt + luma(40), padding: 0.65),
)

#pair(hatched-syl(..forms.barbara))

== Step-by-step reveals (Disamis)

#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  column-gutter: 0.8em,
  align: center,
  ..range(4).map(s => {
    let (diagram, ..) = syl(..forms.disamis, step: s, length: 0.6cm)
    stack(dir: ttb, spacing: 0.4em, raw("step: " + str(s)), diagram)
  }),
)
