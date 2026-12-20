// A technical drawing in Typst: a calculation grid with hatched edges.
#let grid-drawing = box(width: 303pt, height: 275.6pt, {
  let cell = 1.5cm
  let size = 6 * cell
  let hatch = 0.3cm
  let (x0, y0) = (24pt, 20.5pt)
  let stroke(thickness) = (thickness: thickness, cap: "butt")
  let segment(x1, y1, x2, y2, thickness) = place(dx: x0, dy: y0, line(
    start: (x1, y1),
    end: (x2, y2),
    stroke: stroke(thickness),
  ))

  // Cells
  for i in range(1, 6) {
    segment(i * cell, 0cm, i * cell, size, 0.4pt)
    segment(0cm, i * cell, size, i * cell, 0.4pt)
  }
  // Frame
  place(dx: x0, dy: y0, square(size: size, stroke: 1.2pt))
  // Hatching along the four edges
  for i in range(30) {
    let a = i * hatch
    segment(a, size, a + hatch, size - hatch, 0.8pt)
    segment(a + hatch, 0cm, a, hatch, 0.8pt)
    segment(0cm, a + hatch, hatch, a, 0.8pt)
    segment(size, a, size - hatch, a + hatch, 0.8pt)
  }
  // Labels of the nodes
  let label(i, anchor, body) = place(
    dx: x0 + i * cell,
    dy: y0 - 6.6pt,
    place(anchor + bottom, body),
  )
  label(0, right, box(inset: (right: 3.3pt), $theta.alt_(1,1)^k$))
  label(1, center, $dots.c$)
  label(2, center, $theta.alt_(i-1,1)^k$)
  label(3, center, $theta.alt_(i,1)^k$)
  label(4, center, $theta.alt_(i+1,1)^k$)
  label(5, center, $dots.c$)
  label(6, left, box(inset: (left: 3.3pt), $theta.alt_(m,1)^k$))
})
