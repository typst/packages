#let person-shape(n) = box(
  width: n.w * 1pt,
  height: n.h * 1pt,
  fill: if n.at("color", default: none) == none { white } else { rgb(n.color).lighten(70%) },
  stroke: (paint: rgb("#888888"), thickness: 0.8pt),
  radius: 8pt,
  inset: 6pt,
  clip: true,
)[
  #block(width: 100%, height: 100%)[
    #align(center + horizon)[
      #text(weight: "bold")[#n.at("title", default: "")]\
      #text(size: 9pt, fill: rgb("#777777"))[#n.at("body", default: "")]
    ]
  ]
]
