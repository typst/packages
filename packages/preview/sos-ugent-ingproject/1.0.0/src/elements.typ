#import "@preview/sos-ugent-style:1.0.0": (
  // TODO: create stable API
  modules,
)
#import modules.styling.cover: (  
  ugent-cover-layout-page,
  ugent-thesis-box,
)

#let titlepage(
  title: none,
  author: none,
  faculty: none,
  afstudeerrichting: none,
  groepsnummer: none,
  coaches: (),
  academic-year: none,
) = ugent-cover-layout-page(
  faculty: faculty,
  background-color: none,
  logos-left-margin: 2,
  (gridunit: none) => box(inset: (x: gridunit))[
    // Visually same as newline separated list, but accessible!
    #let lijst = list.with(marker: none, body-indent: 0pt)
    #set align(center)
    #set par(spacing: 1.8em, leading: 1em)
    #show std.title: set text(size: 1.5em)
    #show std.title: set block(below: 1.6em)

    #v(10%)
    #block(text(size: 2.5em)[Ingenieursproject])
    #block(text(size: 2em, afstudeerrichting))

    #divider()

    #std.title()


    // TODO: accessibility note: Since Typst doesn't allow to differentiate
    // between spacing between list items and the preceding paragraph and list,
    // this is split in distinct paragraphs. (I didn't want to introduce extra
    // packages like itemize or parize)
    *Team #groepsnummer*

    #lijst(..author)

    #v(1fr)

    #strong(if coaches.len() == 1 { "Coach" } else { "Coaches" })

    #lijst(..coaches)


    #v(2fr)

    Universiteit Gent \
    Faculteit Ingenieurswetenschappen en Architectuur \
    Opleiding Industriële Wetenschappen \
    Academiejaar #academic-year
  ]
)
