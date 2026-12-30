// Two rings (joined, struck through or apart), for a couple's line.
#let couple-sign(kind) = {
  let apart = if kind == "partners" { 12 } else { 6 }
  box(width: (10 + apart) * 1pt, height: 10pt, {
    place(top + left, circle(radius: 5pt, stroke: 0.8pt))
    place(top + left, dx: apart * 1pt, circle(radius: 5pt, stroke: 0.8pt))
    if kind == "divorced" {
      place(top + left, line(start: (3pt, 11pt), end: (13pt, -1pt), stroke: 0.8pt))
    }
  })
}

// Square (male), circle (female), diamond (not given).
#let sex-mark(sex) = box(width: 8pt, height: 7pt, {
  if sex == "male" {
    place(top + left, square(size: 7pt, stroke: 0.8pt))
  } else if sex == "female" {
    place(top + left, circle(radius: 3.5pt, stroke: 0.8pt))
  } else {
    place(top + left, polygon(stroke: 0.8pt, (3.5pt, 0pt), (7pt, 3.5pt), (3.5pt, 7pt), (0pt, 3.5pt)))
  }
})

#let person-shape(n) = {
  let sex = n.at("sex", default: none)
  let lines = n.at("lines", default: ())
  let card = box(
    width: n.w * 1pt,
    height: n.h * 1pt,
    fill: if n.at("color", default: none) == none { white } else { rgb(n.color).lighten(70%) },
    stroke: (paint: rgb("#888888"), thickness: 0.8pt),
    radius: 8pt,
    inset: 6pt,
    clip: true,
  )[
    #block(width: 100%, height: 100%)[
      #align(center + horizon)[
        #if sex != none [#sex-mark(sex) ]#text(weight: "bold")[#n.at("title", default: "")]\
        #text(size: 9pt, fill: rgb("#777777"))[#if lines.len() > 0 { lines.join(linebreak()) } else { n.at("body", default: "") }]
      ]
    ]
  ]
  if not n.at("adopted", default: false) {
    card
  } else {
    // Square brackets left and right of an adopted person's card.
    box(width: n.w * 1pt, height: n.h * 1pt, {
      place(top + left, card)
      for (x, tick) in ((-3, 5), (n.w + 3, -5)) {
        for (a, b) in (
          ((x + tick, 0), (x, 0)),
          ((x, 0), (x, n.h)),
          ((x, n.h), (x + tick, n.h)),
        ) {
          place(top + left, line(
            start: (a.at(0) * 1pt, a.at(1) * 1pt),
            end: (b.at(0) * 1pt, b.at(1) * 1pt),
            stroke: 1.2pt + rgb("#7b5a86"),
          ))
        }
      }
    })
  }
}
