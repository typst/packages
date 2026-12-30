#let beaver-orange = color.cmyk(0%, 79%, 100%, 0%)
#let black = rgb(0, 0, 0)
#let white = rgb(255, 255, 255)

#let paper(
  title: "",
  title-size: 64pt,
  id-num: "",
  course-code: "",
  author: "",
  author-size: 20pt,
  cover-page: true,
  email: "",
  date: "",
  font: "Libertinus Serif",
  logo: [Oregon State\ University],
  cheap: false,
  document,
) = {
  set page("us-letter")
  set text(font: font)
  let text-color = white
  let background-color = black
  let invert = white
  if cheap {
    text-color = black
    background-color = white
    invert = black
  }
  if cover-page [ // header page
    #set page(fill: background-color)
    #place(top + left)[
      #set text(fill: text-color, size: 14pt, font: font)
      #if author != "" [#heading(level: 2, outlined: false, text(size: author-size, author))]
      #if id-num != "" [#heading(level: 2, outlined: false, id-num)]
      #if email != "" [#heading(level: 2, outlined: false, email)]
      #if course-code != "" [#heading(level: 2, outlined: false, course-code)]
      #if date != "" [#heading(level: 2, outlined: false, date)]
    ]
    #place(center, dy: 3.2in)[
      #text(
        font: font,
        weight: "bold",
        size: title-size,
        fill: beaver-orange,
        title,
      )
    ]
    #place(bottom + right, dy: 0.3in, dx: 0.3in)[
      #set text(size: 24pt, weight: "bold", fill: invert)
      #box(height: 0.8in)[
        #logo
      ]
    ]
  ]
  if cover-page { pagebreak() }
  counter(page).update(1)
  set text(font: font)
  set page(
    header: context [
      #set align(right)
      #set text(fill: black)
      #title -
      #counter(page).display("1")
    ],
    footer: [
      #place(left)[#author]
      #place(center)[
        //#counter(page).display("1")
      ]
    ],
    margin: 1in,
  )
  show heading.where(): it => {
    set text(fill: beaver-orange)
    it
  }
  document
}

