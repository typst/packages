// Numbers the cards so that each one can find its own start and end markers.
#let card-id = counter("easy-cheatsheet-card")

// Whether the current position is on the same page and in the same column as
// the marker. Borders and markers are both left-aligned, 4pt apart.
#let same-column(marker) = {
  let (a, b) = (here().position(), locate(marker).position())
  a.page == b.page and calc.abs(a.x - b.x) < 10pt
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
  let marker(name) = place(left)[#metadata(none)#name]
  // Top or bottom edge, as high as the corner radius and repeated for every
  // fragment. Solid, rounded and filled only at the real start or end of the
  // card, which is where the marker is.
  let edge(side, marker, fill: none) = grid.cell(stroke: none, context {
    let real = same-column(marker)
    block(
      width: 100%,
      height: radius,
      fill: if real { fill },
      stroke: (x: solid, (side): if real { solid } else { dashed }),
      radius: if real { ((side): radius) } else { 0pt },
    )
  })

  card-id.step()
  context {
    let id = card-id.display()
    let start = label("easy-cheatsheet-start-" + id)
    let end = label("easy-cheatsheet-end-" + id)

    block(width: 100%, spacing: 0.6em, breakable: breakable, grid(
      columns: 100%,
      align: left,
      stroke: (x: solid),
      grid.header(edge("top", start, fill: fill)),
      // Title bar. As a non-repeated header, it always stays with the start of the
      // body: the card moves to the next column if nothing fits below the title.
      grid.header(level: 2, repeat: false, grid.cell(
        fill: fill,
        inset: (x: inset, top: inset - radius, bottom: 2.5pt),
        marker(start) + strong(title),
      )),
      grid.cell(inset: (x: inset, top: 0.65em, bottom: inset - radius), body + marker(end)),
      grid.footer(edge("bottom", end)),
    ))
  }
}
