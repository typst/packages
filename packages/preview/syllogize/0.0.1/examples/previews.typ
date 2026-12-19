#import "@preview/syllogize:0.0.1": forms, proposition, syllogism

#set page(width: auto, height: auto, margin: 4pt, fill: none)
#set text(size: 16pt, lang: "en")

#let verdict(valid) = text(size: 0.9em, fill: luma(80))[#if valid [Valid] else [Invalid]]

// The page width is `auto`, so every preview must size its columns from
// content rather than with `1fr`.
#let pair(res) = grid(
  columns: (auto, auto),
  align: center + horizon,
  column-gutter: 1.2em,
  stack(dir: ttb, spacing: 0.45em, res.formula, verdict(res.valid)),
  res.diagram,
)

#let darapti(existential-import: false) = {
  let (diagram, formula, valid) = syllogism(
    "MAP",
    "MAS",
    "SIP",
    stars: true,
    existential-import: existential-import,
    length: 0.85cm,
  )
  stack(dir: ttb, spacing: 0.5em, formula, verdict(valid), diagram)
}

#let previews = (
  propositions: grid(
    columns: (auto, auto),
    row-gutter: 1.2em,
    column-gutter: 1.6em,
    align: center,
    ..("AEB", "AAB", "AIB", "AOB").map(code => {
      let (diagram, formula) = proposition(code, length: 0.85cm)
      stack(dir: ttb, spacing: 0.5em, formula, diagram)
    }),
  ),
  invalid: pair(syllogism("MIP", "MAS", "SAP", length: 1.05cm)),
  existential-import: grid(
    columns: (auto, auto),
    column-gutter: 2em,
    align: center + horizon,
    stack(
      dir: ttb,
      spacing: 0.6em,
      text(weight: "bold", size: 13pt)[Default],
      darapti(),
    ),
    stack(
      dir: ttb,
      spacing: 0.6em,
      text(weight: "bold", size: 13pt)[With `existential-import: true`],
      darapti(existential-import: true),
    ),
  ),
  styles: {
    let hatch = tiling(size: (6pt, 6pt))[
      #place(line(start: (0%, 100%), end: (100%, 0%), stroke: 0.6pt + luma(70)))
    ]
    let styled-syllogism = syllogism.with(
      length: 1.05cm,
      shade: hatch,
      mark-style: (fill: red.darken(15%)),
      label-style: (weight: "bold"),
      venn-style: (stroke: 0.9pt + luma(40), padding: 0.65),
    )
    pair(styled-syllogism(
      ..forms.ferio,
      labels: (M: [mammals], P: [insects], S: [marine animals]),
    ))
  },
  steps: grid(
    columns: (auto, auto, auto, auto),
    column-gutter: 0.6em,
    align: center,
    ..range(4).map(s => {
      let (diagram, ..) = syllogism(
        "MIP",
        "MAS",
        "SIP",
        step: s,
        length: 0.62cm,
        shade: luma(190),
        mark-style: (fill: red.darken(15%)),
      )
      stack(dir: ttb, spacing: 0.3em, text(size: 11pt, raw("step: " + str(s))), diagram)
    }),
  ),
)

#metadata(previews.keys()) <previews>
#let preview = sys.inputs.at("preview", default: "propositions")
#previews.at(preview)
