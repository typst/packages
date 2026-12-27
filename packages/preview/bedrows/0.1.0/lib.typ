// Plans of vegetable beds: rows to scale, plant counts and the soil to buy.

/// Lay out the rows of a bed. Lengths are plain numbers in centimetres.
///
/// - length (int, float): length of the bed; the rows run along it.
/// - width (int, float): width of the bed.
/// - rows (dictionary): `(crop: "Carrot", spacing: 5, row: 20, quantity: 2)`: distance between the
///   plants, width of the strip one row takes and the number of such rows (1 by default).
/// -> array
#let plan-rows(length: 240, width: 120, ..rows) = {
  assert(length > 0 and width > 0, message: "the bed needs a positive length and width")
  let result = ()
  let top = 0
  for row in rows.pos() {
    assert(row.spacing > 0 and row.row > 0, message: "\"" + row.crop + "\" needs a positive spacing and row width")
    for _ in range(row.at("quantity", default: 1)) {
      // Half a spacing stays free at both ends. The small addition absorbs rounding errors.
      let plants = calc.floor(length / row.spacing + 1e-9)
      let margin = (length - (plants - 1) * row.spacing) / 2
      result.push((
        crop: row.crop, middle: top + row.row / 2, strip: row.row, spacing: row.spacing,
        plants: plants, margin: margin,
      ))
      top += row.row
    }
  }
  assert(
    top <= width + 1e-9,
    message: "the rows need " + str(top) + " cm, but the bed is " + str(width) + " cm wide",
  )
  result
}

/// Soil a rectangular bed takes, in litres. The three sizes are in centimetres.
///
/// - extra (int, float): percent added for settling.
/// -> float
#let soil-litres(length: 240, width: 120, depth: 30, extra: 0) = {
  length * width * depth / 1000 * (1 + extra / 100)
}

/// Whole bags needed for a number of litres.
/// -> int
#let bags(litres, size) = {
  assert(size > 0, message: "the bag size must be positive")
  calc.ceil(litres / size - 1e-9)
}

/// Colours given to the crops in the order in which they are listed.
#let palette = (
  rgb("#5b8c5a"), rgb("#d9822b"), rgb("#b5475a"), rgb("#6a7fb5"),
  rgb("#a98b2d"), rgb("#7d5a94"), rgb("#3f8f8f"), rgb("#8c6a4f"),
)

/// Draw the bed to scale, one dot for every plant.
/// Takes the arguments of `plan-rows` and these:
///
/// - colors (array): colours of the crops.
/// - soil (color): colour of the bed.
/// -> content
#let bed-plan(length: 240, width: 120, colors: palette, soil: rgb("#f4efe6"), ..rows) = {
  let crops = rows.pos().map(r => r.crop).dedup()
  let plan = plan-rows(length: length, width: width, ..rows)
  layout(size => {
    let unit = size.width / length
    block(
      width: 100%, height: width * unit, fill: soil, stroke: 1pt + rgb("#8a7a63"), radius: 2pt, clip: true,
      breakable: false,
      for row in plan {
        let color = colors.at(calc.rem(crops.position(c => c == row.crop), colors.len()))
        let radius = calc.min(row.spacing, row.strip) * 0.32 * unit
        for n in range(row.plants) {
          place(
            dx: (row.margin + n * row.spacing) * unit - radius,
            dy: row.middle * unit - radius,
            circle(radius: radius, fill: color.lighten(25%), stroke: 0.4pt + color.darken(20%)),
          )
        }
      },
    )
    v(0.4em, weak: true)
    set text(size: 0.8em)
    [#length × #width cm]
    h(1fr)
    crops.enumerate().map(((n, crop)) => box({
      box(baseline: 0.05em, circle(radius: 0.32em, fill: colors.at(calc.rem(n, colors.len())).lighten(25%)))
      h(0.35em)
      crop
    })).join(h(1.2em))
  })
}

/// Table of the crops with the plants that fit into the bed.
/// Takes the arguments of `plan-rows` and this:
///
/// - headings (array): headings of the four columns.
/// -> content
#let crop-table(
  length: 240, width: 120, headings: ("Crop", "Spacing, cm", "Rows", "Plants"), ..rows,
) = {
  let plan = plan-rows(length: length, width: width, ..rows)
  let crops = rows.pos().map(r => r.crop).dedup()
  table(
    columns: (1fr, auto, auto, auto),
    align: (left, right, right, right),
    stroke: (x, y) => (bottom: 0.5pt + luma(if y == 0 { 90 } else { 210 })),
    table.header(..headings.map(strong)),
    ..crops.map(crop => {
      let own = plan.filter(r => r.crop == crop)
      (
        [#crop],
        [#own.map(r => str(r.spacing)).dedup().join(" / ")],
        [#own.len()],
        [#own.map(r => r.plants).sum()],
      )
    }).flatten(),
  )
}
