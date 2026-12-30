#let draw-frame(f) = [
  #place(top + left, dx: f.x * 1pt, dy: f.y * 1pt, box(
    width: f.w * 1pt,
    height: f.h * 1pt,
    stroke: (dash: "dashed", paint: luma(150), thickness: 0.8pt),
    radius: 4pt,
  ))
  #if f.at("title", default: "") != "" {
    place(top + left, dx: f.x * 1pt, dy: f.y * 1pt, box(
      width: f.w * 1pt,
      inset: 4pt,
      clip: true,
    )[#box(fill: white, inset: 2pt)[#text(size: 9pt, fill: luma(150))[#f.title]]])
  }
]
