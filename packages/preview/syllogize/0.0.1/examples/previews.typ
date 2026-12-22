#import "@preview/cetz:0.5.3"
#import "@preview/syllogize:0.0.1": draw-syllogism, forms, proposition, syllogism

#set page(width: auto, height: auto, margin: 4pt, fill: none)
#set text(size: 16pt, lang: "en")

#let previews = (
  quickstart: {
    let (diagram, formula, valid) = syllogism("MAP", "SIM", "SIP")
    grid(
      columns: 2,
      align: center + horizon,
      column-gutter: 1.5em,
      formula, diagram,
    )
  },
  propositions: grid(
    columns: 4,
    column-gutter: 1em,
    align: center,
    ..("SAP", "SEP", "SIP", "SOP").map(code => {
      let (diagram, formula) = proposition(code, length: 0.72cm)
      stack(spacing: 0.5em, formula, diagram)
    }),
  ),
  invalid: {
    let (diagram, formula, valid) = syllogism("MIP", "MAS", "SAP")
    grid(
      columns: 2,
      align: center + horizon,
      column-gutter: 1.5em,
      stack(spacing: 0.5em, formula, if valid [Valid] else [Invalid]),
      diagram,
    )
  },
  existential-import: {
    let show-darapti(title, existential-import: false) = {
      let (diagram, formula, valid) = syllogism(
        ..forms.darapti,
        existential-import: existential-import,
        length: 0.85cm,
      )
      stack(
        spacing: 0.5em,
        strong(title),
        formula,
        if valid [Valid] else [Invalid],
        diagram,
      )
    }
    grid(
      columns: 2,
      column-gutter: 2em,
      align: center + horizon,
      show-darapti([Boolean (default)]),
      show-darapti([Aristotelian (`existential-import: true`)], existential-import: true),
    )
  },
  stars: {
    let (formula, ..) = syllogism(..forms.baroco, stars: true)
    formula
  },
  styles: {
    let hatch = tiling(size: (6pt, 6pt))[
      #place(line(start: (0%, 100%), end: (100%, 0%), stroke: 0.6pt + luma(70)))
    ]
    let styled-syl = syllogism.with(
      length: 1.05cm,
      shade: hatch,
      mark-style: (fill: red.darken(15%)),
      label-style: (weight: "bold"),
      venn-style: (stroke: 0.9pt + luma(40), padding: 0.65),
    )
    let (diagram, formula, ..) = styled-syl(
      ..forms.ferio,
      labels: (M: [mammals], P: [insects], S: [marine animals]),
    )
    grid(
      columns: 2,
      align: center + horizon,
      column-gutter: 1.5em,
      formula, diagram,
    )
  },
  steps: grid(
    columns: 4,
    column-gutter: 0.8em,
    align: center,
    ..range(4).map(s => {
      let (diagram, formula, ..) = syllogism(..forms.disamis, step: s, length: 0.65cm)
      stack(spacing: 0.4em, raw("step: " + str(s)), diagram, text(size: 0.75em, formula))
    }),
  ),
  cetz: cetz.canvas({
    import cetz.draw: content, line
    draw-syllogism(..forms.darii, name: "s")
    line((3.0, 2.8), "s.abc", stroke: blue)
    content((3.0, 2.9), anchor: "south", [witness])
  }),
)

#metadata(previews.keys()) <previews>
#let preview = sys.inputs.at("preview", default: "quickstart")
#previews.at(preview)
