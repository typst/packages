// Fixed form coordinates are measured from the top-left of the A4 page.
#let form-at(x, y, width, body) = place(
  top + left,
  dx: x - 30mm,
  dy: y - 30mm,
  block(width: width, body),
)

#let form-rule(x, y, width) = form-at(
  x,
  y,
  width,
  line(length: width, stroke: 0.5pt),
)

#let form-text(
  x,
  y,
  width,
  body,
  size: 12pt,
  weight: "regular",
  bold-stroke: 0.15pt,
  alignment: left,
) = {
  set text(size: size, weight: weight, top-edge: 0pt, bottom-edge: 0pt)
  // SimSun and STZhongsong have no bold face; match Word's synthetic bold.
  show regex("\\p{Han}+"): set text(
    stroke: if weight == "bold" { bold-stroke } else { none },
  )
  form-at(x, y, width, align(alignment, body))
}

// Break at spaces for English fields and at character boundaries for Chinese.
#let wrap-lines(value, width, font, size: 16pt, weight: "bold") = {
  let rows = ()
  for paragraph in value.split("\n") {
    let spaced = (
      paragraph.contains(" ") and not paragraph.contains(regex("\\p{Han}"))
    )
    let parts = if spaced { paragraph.split(" ") } else { paragraph.clusters() }
    let row = ""
    for part in parts {
      let next = row + if spaced and row != "" { " " } else { "" } + part
      if (
        row != ""
          and measure(text(font: font, size: size, weight: weight, next)).width
            > width
      ) {
        rows.push(row)
        row = part
      } else { row = next }
    }
    rows.push(row)
  }
  rows
}
