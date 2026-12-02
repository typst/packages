#import "@preview/cades:0.3.1": qr-code
#show link: set text(fill: blue)
#show link: underline

// Youtube lecture header. How to use:
// #show: youtube.with("Lecture 1", "MIT", "https://www.youtube.com/watch?v=f7oXhDatwtY&list=PLUl4u3cNGP62UTc77mJoubhDELSC8lfR0")
#let youtube(
  title,
  channel_name,
  url,
  url_lable: "Youtube",
  title_size: 2.8em,
  subtitle: "",
  subtitle_size: 1.8em,
  body,
)={
  show link: set text(fill: blue)
  show link: underline
  set page(numbering: "1 of 1")
  set math.equation(numbering: "1. ")

  set document(
    title: title,
    author: channel_name,
    date: datetime.today(),
  )
  align(center)[
    #table(
      columns: (70%, auto),
      inset: 0pt,
      align: horizon,
      stroke: none,
      [
        #channel_name \ 
        #text(size: title_size, weight: "bold")[#title]
        #if subtitle != "" [
          \ \
          #text(size: subtitle_size)[#subtitle]
        ]
      ], [
        #align(center)[
          #qr-code(url, width: 30mm)
          #link(url)[#url_lable]
        ]
      ]
    )
  ]

  body

}