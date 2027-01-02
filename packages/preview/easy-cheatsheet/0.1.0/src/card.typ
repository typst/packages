// Numbers the cards so that each one can find its own start and end markers.
#let card-id = counter("easy-cheatsheet-card")

// Whether the current position is on the same page and in the same column as
// the marker. Borders and markers are both left-aligned, 4pt apart.
#let same-column(marker) = {
  let here-pos = here().position()
  let marker-pos = locate(marker).position()
  here-pos.page == marker-pos.page and calc.abs(here-pos.x - marker-pos.x) < 10pt
}

/// A framed box with a title bar. It breaks across columns and pages, and the
/// edges at a break are dashed.
#let card(
  // Fill of the title bar.
  fill: luma(225),
  // Whether the card may break across columns and pages.
  breakable: true,
  title,
  body,
) = {
  let radius = 1.5pt
  let inset = 4pt
  let solid = 0.4pt + black
  let dashed = (paint: black, thickness: 0.4pt, dash: "dashed")
  let sides = (left: solid, right: solid)
  let marker(name) = place(left)[#metadata(none)#name]

  card-id.step()
  // Start the card only if the title and a formula below it fit; otherwise it
  // moves to the next column as a whole. Takes up no space.
  if breakable {
    block(above: 0.6em, below: 0pt, height: 6.5em)
    v(-6.5em)
  }
  context {
    let id = str(card-id.get().first())
    let start = label("easy-cheatsheet-start-" + id)
    let end = label("easy-cheatsheet-end-" + id)

    let above = if breakable { 0pt } else { 0.6em }
    block(width: 100%, above: above, below: 0.6em, breakable: breakable, grid(
      columns: 100%,
      align: left,
      // Top edge, repeated for every fragment: solid only at the real start.
      grid.header(grid.cell(inset: 0pt, context if same-column(start) {
        block(width: 100%, height: radius, stroke: (top: solid, ..sides), radius: (top: radius))
      } else {
        block(width: 100%, height: radius, stroke: (top: dashed, ..sides))
      })),
      grid.cell(stroke: sides, inset: (x: inset, y: inset - radius), {
        marker(start)
        // Title bar.
        block(
          width: 100%,
          fill: fill,
          radius: (top: radius - 0.2pt),
          inset: (bottom: 2.5pt),
          outset: (x: inset - 0.2pt, top: inset - 0.2pt),
          above: 0pt,
          below: 0.65em,
          strong(title),
        )
        body
        marker(end)
      }),
      // Bottom edge, repeated likewise: solid only at the real end.
      grid.footer(grid.cell(inset: 0pt, context if same-column(end) {
        block(width: 100%, height: radius, stroke: (bottom: solid, ..sides), radius: (bottom: radius))
      } else {
        block(width: 100%, height: radius, stroke: (bottom: dashed, ..sides))
      })),
    ))
  }
}
