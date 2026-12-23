#import "@preview/wasla:0.1.0": idn-url
#set page(width: 15cm, height: auto, margin: (x: 0.9cm, y: 0.8cm), fill: white)
#set text(font: ("Noto Sans", "Noto Sans Arabic"), size: 11pt, fill: rgb("#17322b"))
#let row(typed, note) = (
  text(size: 15pt, weight: 600, link(idn-url(typed), typed)),
  text(size: 8.5pt, fill: rgb("#4c655e"), note + linebreak() + text(font: "DejaVu Sans Mono", size: 7.8pt, fill: rgb("#0b6b50"), idn-url(typed))),
)
#grid(
  columns: (auto, 1fr),
  column-gutter: 1cm,
  inset: (x, y) => (top: if y == 0 { 0pt } else { 0.42cm }, bottom: if y == 2 { 0pt } else { 0.42cm }),
  align: (right + horizon, left + horizon),
  ..row("موقع.مصر", [Arabic]),
  grid.hline(stroke: 0.4pt + rgb("#c9d8d3")),
  ..row("bücher.example", [German]),
  grid.hline(stroke: 0.4pt + rgb("#c9d8d3")),
  ..row("info@почта.рф", [Russian, an email address]),
)
