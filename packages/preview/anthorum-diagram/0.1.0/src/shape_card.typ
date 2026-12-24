// `outline` (optional): box (default), round, stadium, circle, diamond.
// Flowchart decisions are diamonds, start and end are stadiums.
#let card-shape(n) = {
  let outline = n.at("outline", default: "box")
  let fill = if n.at("color", default: none) == none { white } else { rgb(n.color).lighten(70%) }
  let stroke = (paint: rgb("#888888"), thickness: 0.8pt)
  let w = n.w * 1pt
  let h = n.h * 1pt
  if outline == "diamond" {
    box(width: w, height: h)[
      #place(top + left, polygon(fill: fill, stroke: stroke, (w / 2, 0pt), (w, h / 2), (w / 2, h), (0pt, h / 2)))
      #place(center + horizon, box(width: w / 2, align(center, text(weight: "bold")[#n.at("title", default: "")])))
    ]
  } else if outline in ("stadium", "circle") {
    box(width: w, height: h, fill: fill, stroke: stroke, radius: h / 2, inset: (x: h / 4, y: 4pt), clip: true,
      align(center + horizon, text(weight: "bold")[#n.at("title", default: "")]))
  } else {
    box(
      width: w,
      height: h,
      fill: fill,
      stroke: stroke,
      radius: if outline == "round" { 12pt } else { 6pt },
      inset: 6pt,
      clip: true,
    )[
      #text(weight: "bold")[#n.at("title", default: "")]\
      #text(size: 9pt, fill: rgb("#777777"))[#n.at("body", default: "")]
    ]
  }
}
