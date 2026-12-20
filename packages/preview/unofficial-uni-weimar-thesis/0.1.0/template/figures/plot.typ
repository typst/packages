// A plot that is drawn with Typst itself: a sine curve with measured values.
#let x-pos(x) = 162pt + x * 26.38pt
#let y-pos(y) = 55pt - y * 50.9pt
#let label(x, y, anchor, body) = place(dx: x, dy: y, place(anchor, body))
#let measured = (
  (-4.5, 0.977), (-3.5, 0.36), (-2.5, -0.59), (-1.5, -0.997), (-0.5, -0.487),
  (0.5, 0.47), (1.5, 0.995), (2.5, 0.6), (3.5, -0.34), (4.5, -0.973),
)

#let plot = box(width: 299pt, height: 133pt, {
  set text(size: 8pt)
  set par(leading: 0pt)
  let (x-min, x-max) = (x-pos(-5), x-pos(5))
  let (top-edge, bottom-edge) = (y-pos(1.05), y-pos(-1.05))
  let dotted = (thickness: 0.5pt, dash: (0.5pt, 2.2pt))

  // Grid lines and tick labels
  for x in (-5.0, -2.5, 0.0, 2.5, 5.0) {
    place(line(start: (x-pos(x), top-edge), end: (x-pos(x), bottom-edge), stroke: dotted))
    let number = if x == 0 { "0.0" } else if calc.fract(x) == 0 { str(x) + ".0" } else { str(x) }
    label(x-pos(x), 112.7pt, center + top, number.replace("−", "-"))
  }
  for y in (-1.0, -0.5, 0.0, 0.5, 1.0) {
    place(line(start: (x-min, y-pos(y)), end: (x-max, y-pos(y)), stroke: dotted))
    let number = if calc.fract(y) == 0 { str(y) + ".0" } else { str(y) }
    label(x-min - 3.2pt, y-pos(y), right + horizon, number.replace("−", "-"))
  }

  // Curve, measured values and frame
  let points = range(0, 201).map(i => {
    let x = -5 + i / 20
    (x-pos(x), y-pos(calc.sin(x)))
  })
  place(curve(
    stroke: 0.5pt + rgb("#c81e1e"),
    curve.move(points.first()),
    ..points.slice(1).map(p => curve.line(p)),
  ))
  for (x, y) in measured {
    place(dx: x-pos(x) - 2.8pt, dy: y-pos(y) - 2.8pt, circle(radius: 2.8pt, fill: rgb("#3c69b1")))
  }
  place(dx: x-min, dy: top-edge, rect(
    width: x-max - x-min,
    height: bottom-edge - top-edge,
    stroke: 0.5pt,
  ))

  // Axis titles and legend
  label(x-pos(0), 122.9pt, center + top, text(size: 9pt, $t U \/ B$ + " [-]"))
  label(5.2pt, y-pos(0), center + horizon, text(
    size: 9pt,
    rotate(-90deg, reflow: true, $C_L$ + " [-]"),
  ))
  place(dx: 175.5pt, dy: 7.5pt, rect(width: 110.2pt, height: 22.6pt, fill: white, stroke: 0.5pt))
  place(line(start: (178.6pt, 14pt), end: (208.5pt, 14pt), stroke: 0.5pt + rgb("#c81e1e")))
  place(dx: 190.6pt, dy: 21pt, circle(radius: 2.8pt, fill: rgb("#3c69b1")))
  label(210.8pt, 13.6pt, left + horizon, [Analytical result])
  label(210.8pt, 23.6pt, left + horizon, [Experimental results])
})
