
#let pink = rgb("#FFF0F6")
#let pink-light = rgb("#FFF8FB")
#let pink-border = rgb("#E8BDD2")
#let pink-accent = rgb("#C94F83")
#let pink-dark = rgb("#793653")

// Circular node for diagrams.
#let node(n) = box(
  width: 26pt,
  height: 26pt,
  radius: 50%,
  fill: pink,
  stroke: 1pt + pink-border,
  inset: 0pt,
)[
  #align(center + horizon)[
    #text(size: 9pt, weight: "bold")[#n]
  ]
]

// Horizontal sequence of nodes.
#let graph-row(..elements) = align(center)[
  #grid(
    columns: elements.pos().len(),
    gutter: 7pt,
    align: center + horizon,
    ..elements.pos(),
  )
]

// Highlighted note.
#let pink-note(body, title: "Note") = block(
  width: 100%,
  fill: pink-light,
  stroke: 0.8pt + pink-border,
  inset: 10pt,
  radius: 4pt,
  breakable: true,
)[
  #strong[#title.]
  #body
]

// Table with a pastel pink header.
#let pink-table(columns, ..cells) = table(
  columns: columns,
  inset: 6pt,
  stroke: 0.6pt + pink-border,
  fill: (x, y) => if y == 0 { pink } else { white },
  ..cells,
)

// Line chart for non-negative numerical values.
#let pink-chart(values) = {
  let w = 300pt
  let h = 105pt
  let highest = calc.max(1, ..values)
  let step = w / calc.max(1, values.len() - 1)

  align(center)[
    #box(width: 350pt, height: 145pt)[
      #place(top + left, dx: 30pt, dy: 8pt,
        rect(
          width: w,
          height: h,
          fill: pink-light,
          stroke: none,
        )
      )

      #for i in range(6) {
        let y = h - i * h / 5

        place(
          top + left,
          dx: 30pt,
          dy: y + 8pt,
          line(length: w, stroke: 0.5pt + pink-border),
        )

        place(
          top + left,
          dx: 2pt,
          dy: y + 4pt,
          text(size: 7pt)[#calc.round(i * highest / 5)],
        )
      }

      #for i in range(values.len() - 1) {
        let y1 = h - values.at(i) / highest * h
        let y2 = h - values.at(i + 1) / highest * h

        place(
          top + left,
          dx: 30pt + i * step,
          dy: 8pt + y1,
          line(
            end: (step, y2 - y1),
            stroke: 1.5pt + pink-accent,
          ),
        )
      }

      #for (i, value) in values.enumerate() {
        let x = 30pt + i * step
        let y = 8pt + h - value / highest * h

        place(
          top + left,
          dx: x - 2.5pt,
          dy: y - 2.5pt,
          circle(radius: 2.5pt, fill: pink-accent),
        )

        place(
          top + left,
          dx: x - 2pt,
          dy: h + 15pt,
          text(size: 7pt)[#i],
        )
      }
    ]
  ]
}

// Horizontal bar chart.
#let pink-bars(labels, values) = {
  let highest = calc.max(1, ..values)

  grid(
    columns: (40pt, 1fr, 30pt),
    row-gutter: 6pt,
    column-gutter: 8pt,
    align: horizon,
    ..labels.enumerate().map(((i, label)) => (
      text(size: 8pt)[#label],

      box(width: 100%, height: 12pt)[
        #rect(
          width: values.at(i) / highest * 100%,
          height: 12pt,
          fill: pink,
          stroke: 0.8pt + pink-border,
          radius: 2pt,
        )
      ],

      text(size: 8pt)[#values.at(i)],
    )).flatten(),
  )
}

// Main academic report layout.
#let princess-report(
  body,
  title: "Untitled Report",
  subtitle: none,
  author: "Your Name",
  institution: "Your University",
  course: "Your Course",
  date: "2026",
  language: "en",
) = {
  set document(title: title, author: author)

  set page(
    paper: "a4",
    margin: (
      top: 2.3cm,
      bottom: 2.1cm,
      left: 2.5cm,
      right: 2.5cm,
    ),
    numbering: "1",
  )

  set text(
    font: "New Computer Modern",
    size: 10pt,
    lang: language,
  )

  set par(justify: true, leading: 0.54em)
  set heading(numbering: none)

  show heading.where(level: 1): set text(
    size: 12.4pt,
    weight: "bold",
  )

  show heading.where(level: 2): set text(
    size: 11pt,
    weight: "bold",
  )

  show raw: set text(size: 8.2pt)

  show raw.where(block: true): it => block(
    width: 100%,
    fill: pink,
    stroke: pink-border,
    inset: 10pt,
    radius: 4pt,
    breakable: true,
  )[#it]

  [
    #align(center)[
      #text(size: 17pt, weight: "bold")[#title]
      #if subtitle != none {
        v(0.25em)
        text(size: 9.5pt)[#subtitle]
      }
      #v(0.25em)
      #course · #institution
      #v(0.15em)
      #text(size: 9.4pt)[#date]
      #v(0.15em)
      #text(size: 9pt)[#author]
    ]

    #v(0.6em)
    #body
  ]

  // Catppuccin Latte syntax highlighting.
  set raw(theme: "themes/catppuccin-latte.tmTheme")

  show raw: set text(
    size: 8.2pt,
    fill: rgb("#4C4F69"),
  )

  show raw.where(block: true): it => block(
    width: 100%,
    fill: pink,
    stroke: pink-border,
    inset: 10pt,
    radius: 4pt,
    breakable: true,
  )[#it]
}
