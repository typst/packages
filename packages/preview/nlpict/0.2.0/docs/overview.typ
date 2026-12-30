#import "@preview/nlpict:0.2.0": *
#set page(width: auto, height: auto, margin: 18pt, fill: white)
#set text(font: "Helvetica", size: 11pt, fill: rgb("333333"))
#set par(leading: 0.4em)

#let fitted(body, height) = context {
  let m = measure(body)
  let factor = calc.min(1, 260pt / m.width, height / m.height)
  block(width: 260pt, height: height,
    align(center + horizon, scale(x: factor * 100%, y: factor * 100%, reflow: true, body)))
}
#let sample(title, body, height: 145pt) = [
  #text(size: 12pt, weight: "bold", title)
  #v(10pt)
  #fitted(body, height)
]

#grid(columns: (260pt, 260pt, 260pt), column-gutter: 24pt, row-gutter: 24pt,
  sample([Neural networks], network((3, 4, 2), unit: 5mm,
    layer-labels: ([Input], [Hidden], [Output]))),
  sample([LSTM gates and state], lstm-cell(unit: 5mm, highlight: "forget")),
  sample([Words, spans, and BIO tags], span-annotations(
    ("Ada", "Lovelace", "visited", "London"),
    (span(0, 2, "PER"), span(3, 4, "LOC")), unit: 6mm,
    highlight: "span/0")),
  sample([Quantitative attention], attention-map(
    ((1, 0, 0), (0.25, 0.75, 0), (0.1, 0.3, 0.6)),
    mask: ((false, true, true), (false, false, true), (false, false, false)),
    query-tokens: ("the", "cat", "sleeps"), key-tokens: ("the", "cat", "sleeps"),
    unit: 8mm), height: 170pt),
  sample([Transformer attention], multi-head-attention(heads: 2, kv-heads: 1,
    model-size: 4, unit: 5mm, highlight: "kv-group/0"), height: 170pt),
  sample([Dependency structure], dependencies(
    ("She", "enjoys", "natural", "language", "processing"),
    (1, none, 3, 4, 1), ("nsubj", "root", "amod", "compound", "obj"),
    unit: 6mm, highlight: "arc/4"), height: 170pt),
)
