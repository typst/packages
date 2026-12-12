#import "@preview/pocket8zines:0.1.0": panel-size, template

#set document(
  title: lorem(2).trim(".", at: end),
)

// Set up combined page.
#set page(margin: 10mm, flipped: true)

// Invoke the template.
#show: template(
  pdf: path("template.pdf"), // Comment this line to compile the initial PDF file.
  start-at: -1,
)

// Set up individual pages.
#set page(
  margin: (bottom: 1em + 5mm, rest: 5mm),
  background: box(width: 100%, height: 100%, stroke: 5mm + black),
)

// Zine content follows:

#let lorem2(count, skip: 0) = {
  lorem(skip + count)
    .slice(lorem(skip).len())
    .trim(at: start)
    .replace(regex("^\w"), match => upper(match.text))
}

#context page(width: panel-size().width * 2)[
  #grid(
    columns: (1fr,) * 2,
    rows: (1fr,),
    gutter: 10mm,

    [
      #set align(center + bottom)
      #set text(style: "italic")

      #lorem2(3, skip: 290).trim(".", at: end)…
    ],

    align(center + horizon, title()),
  )
]


#set page(numbering: "– 1 –")
#context counter(page).update(1)

#set heading(numbering: "1", hanging-indent: 0pt)

#pagebreak()
= #lorem2(2).trim(".", at: end)
#lorem2(120)

#context page(width: panel-size().width * 2, number-align: bottom + right)[
  = #lorem2(1, skip: 120).trim(".", at: end)
  #lorem2(100, skip: 120)
]

#pagebreak()
= #lorem2(2, skip: 220).trim(".", at: end)
#lorem2(40, skip: 220)

#pagebreak()
= #lorem2(5, skip: 260).trim(".", at: end)
#lorem2(30, skip: 260)
