// Simulated weekly sales differences. Each column is a pair of stores.
#let weeks = (
  (3, -2, 1, 5, -2, 4, -3, 2),
  (6, -1, 4, -6, 3, -2, -5, 1),
  (-2, -7, 3, 4, -5, 7, -3, 3),
  (14, 33, 22, 19, 36, 17, 26, 25),
  (-18, -12, -5, -8, -20, -9, -13, -11),
  (-7, -13, -4, 2, -1, -12, -5, -8),
  (1, 5, -5, -3, -4, 3, 7, -4),
)

#let estimate(values) = {
  let n = values.len()
  let mean = values.sum() / n
  let se = calc.sqrt(values.map(v => (v - mean) * (v - mean)).sum() / (n * (n - 1)))
  let half = 2.364624 * se // 97.5th percentile of t with 7 degrees of freedom.
  (mean: mean, se: se, low: mean - half, high: mean + half)
}

#let windows = range(4).map(end => {
  let pairs = array.zip(..weeks.slice(3, 4 + end))
  estimate(pairs.map(pair => pair.sum()))
})

#let two-decimals(value) = {
  let cents = calc.round(calc.abs(value) * 100)
  let sign = if value < 0 { "−" } else { "" }
  sign + str(calc.floor(cents / 100)) + "." + str(100 + calc.rem(cents, 100)).slice(1)
}

#let sales-plot = layout(area => {
  let w = area.width
  let h = w * 0.4
  let x(i) = (i + 0.5) * w / weeks.len()
  let y(value) = (35 - value) * h / 55
  let light = 0.5pt + luma(210)
  let dark = 0.9pt + black
  set text(size: 9.5pt)
  set par(first-line-indent: 0pt, justify: false)
  block(width: w, height: h + 3.2em, {
    for tick in range(-20, 31, step: 10) {
      let stroke = if tick == 0 { 0.65pt } else { light }
      place(top + left, dy: y(tick), line(length: w, stroke: stroke))
      place(top + right, dx: -w - 0.6em, dy: y(tick) - 0.32em, [#tick])
    }
    for (i, values) in weeks.enumerate() {
      let e = estimate(values)
      let at(level, mark) = place(top + center, dx: x(i) - w / 2, dy: y(level), mark)
      at(e.high, line(angle: 90deg, length: y(e.low) - y(e.high), stroke: dark))
      for bound in (e.low, e.high) { at(bound, line(length: 0.9em, stroke: dark)) }
      at(e.mean, move(dy: -2.7pt, circle(radius: 2.7pt, fill: black)))
      at(-20, move(dy: 0.8em, if i == 3 { strong[Sale] } else { [#(i - 3)] }))
    }
    place(bottom + center, [Weeks relative to the sale])
  })
})
