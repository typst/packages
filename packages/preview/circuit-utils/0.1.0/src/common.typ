
#show link: set text(fill: blue)
#show link: underline

// How to use:
// #show: mydocument.with("Bambulabs H2D TPU printing guidelines")
#let circuit-docment(
  title,
  author,
  subtitle: "",
  title_size: 2.8em,
  subtitle_size: 1.8em,
  body,
) = {
  show link: set text(fill: blue)
  show link: underline
  set page(numbering: "1 of 1")
  set math.equation(numbering: "1. ")

  set document(
    title: title,
    author: author,
    date: datetime.today(),
  )

  align(center)[
    #text(size: title_size, weight: "bold")[#title]
    #if subtitle != "" [
      \ \
      #text(size: subtitle_size)[#subtitle]
    ]

    #v(0.5em)
    #author \
    #datetime.today().display("[month repr:long] [day], [year]")
  ]

  body
}


// The input is an array with dicts.
// Example ((image: "image.jpg", caption: "Text"), (image: "image2.jpg", caption: "Text2"))
#let columnfigure(data, caption: []) = {
  figure(
    grid(
      columns: data.len(),
      gutter: 1em,
      align: bottom,
      ..data
        .enumerate()
        .map(((i, item)) => {
          figure(
            // image(item.image, width: 90%),
            item.image,
            caption: [*#numbering("a", i + 1):* #item.caption],
            numbering: none,
          )
        }),
    ),
    gap: 1.5em,
    caption: caption,
  )
}
#let round(x, digits: 2) = calc.round(x, digits: digits)

