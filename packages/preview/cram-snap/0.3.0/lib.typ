// Accent colors cycled through by tables in the "modern" theme
#let modern-palette = (
  rgb("5B7CFA"),
  rgb("F0506E"),
  rgb("F5832A"),
  rgb("4ADE80"),
  rgb("A78BFA"),
)
#let modern-bg = rgb("1F2330")
#let table-counter = counter("cram-snap-table")
#let current-accent() = modern-palette.at(calc.rem(
  table-counter.get().first() - 1,
  modern-palette.len(),
))

#let cram-snap(
  title: none,
  icon: none,
  column-number: 2,
  subtitle: none,
  fill-color: auto,
  stroke-color: auto,
  theme: "classic",
  doc,
) = {
  assert(
    theme in ("classic", "modern"),
    message: "theme must be \"classic\" or \"modern\"",
  )
  let modern = theme == "modern"
  if fill-color == auto {
    fill-color = if modern { "272C3B" } else { "F2F2F2" }
  }
  if stroke-color == auto {
    stroke-color = if modern { "3A3F4F" } else { "21222C" }
  }

  let table-stroke(color) = (
    (x, y) => (
      left: none,
      right: none,
      top: none,
      bottom: if y == 0 {
        color
      } else {
        0pt
      },
    )
  )

  let table-fill(color) = (
    (x, y) => {
      if calc.odd(y) {
        rgb(color)
      } else {
        none
      }
    }
  )

  set table(
    align: left + horizon,
    columns: (2fr, 3fr),
    fill: table-fill(rgb(fill-color)),
    stroke: table-stroke(rgb(stroke-color)),
  )

  set page(fill: modern-bg) if modern
  set text(fill: white) if modern
  set table(
    inset: (x, y) => if y == 0 { 0pt } else { 5pt },
    // Separators between body rows only; the outer box is drawn by the show rule below
    stroke: (x, y) => (
      rest: none,
      top: if y > 1 { 0.5pt + rgb(stroke-color) },
    ),
  ) if modern

  set table.header(repeat: false)

  show table.cell.where(y: 0): set text(weight: "bold", size: 1.2em)

  show table: it => {
    if not modern { return it }
    table-counter.step()
    context block(
      stroke: 1pt + current-accent(),
      radius: 3pt,
      width: 100%,
      // Keep striped row fills inside the rounded corners
      clip: true,
      it,
    )
  }

  show table.cell: it => {
    if not modern { return it }
    if it.y == 0 {
      context align(right, box(
        fill: current-accent(),
        inset: (x: 0.4em, y: 0.1em),
        radius: (top-right: 2pt, bottom-left: 3pt),
        text(
          fill: modern-bg,
          weight: "bold",
          // Measure the full glyph height so descenders don't eat the bottom padding
          top-edge: "ascender",
          bottom-edge: "descender",
          it,
        ),
      ))
    } else if it.x == 0 {
      strong(it)
    } else {
      it
    }
  }

  let heading = if modern {
    block(below: 1.2em)[
      #box(
        rect(width: 0.18em, height: 1.6em, fill: modern-palette.first()),
        baseline: 0.3em,
      )
      #h(0.1em)
      #if icon != none {
        set image(height: 1.6em)
        box(icon, baseline: 0.3em)
      }
      #text(2.1em, weight: "bold", title)
      #if subtitle != none {
        h(0.6em)
        text(0.9em, fill: white.transparentize(40%), subtitle)
      }
    ]
  }

  heading

  columns(column-number)[
    #if not modern {
      align(center)[
        #box(height: 1.8em)[
          #if icon != none {
            set image(height: 100%)
            box(icon, baseline: 20%)
          }
          #text(1.6em, title)
        ]

        #text(0.9em, subtitle)
      ]
    }

    #doc
  ]
}

#let theader(..cells, colspan: 2) = table.header(
  ..cells.pos().map(x => if type(x) == content and x.func() == table.cell {
    x
  } else {
    table.cell(colspan: colspan, x)
  }),
  ..cells.named(),
)
