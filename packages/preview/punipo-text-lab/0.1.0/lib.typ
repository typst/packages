// SPDX-License-Identifier: MIT
// Copyright (c) 2026 PUNIPO

// Counts describe the supplied string, not its rendered glyphs.
#let inspect-string(value, prefix: "U+") = {
  assert(type(value) == str, message: "inspect-string expects a string")
  let points = value.codepoints().map(str.to-unicode)
  let labels = points.map(n => {
    let digits = upper(str(n, base: 16))
    prefix + "0" * calc.max(0, 4 - digits.len()) + digits
  })
  (
    codepoints: points.len(),
    utf16: points.map(n => if n > 65535 { 2 } else { 1 }).sum(default: 0),
    graphemes: value.clusters().len(),
    labels: labels,
  )
}

#let text-lab(
  body,
  title: "Unicode, side by side",
  subtitle: "Change a string. Rebuild the sheet. Inspect what changed.",
  credit: [PUNIPO · Text Lab],
  paper: "a4",
  font: "Libertinus Serif",
  font-size: 11pt,
  accent: rgb("176F77"),
) = {
  set document(title: title)
  set page(paper: paper, margin: (x: 17mm, y: 15mm),
    footer: context [
      #set text(size: 9pt, fill: rgb("52656C"))
      #credit #h(1fr) #counter(page).display("1")
    ])
  set text(font: font, size: font-size, fill: rgb("1B3039"), lang: "en")
  set par(leading: 0.55em, spacing: 0pt)
  text(size: 10pt, weight: "bold", fill: accent)[TEXT INSPECTION WORKSHEET]
  v(2mm)
  text(size: 25pt, weight: "bold")[#title]
  v(2mm)
  text(fill: rgb("52656C"))[#subtitle]
  v(5mm)
  body
}

#let compare(
  title,
  left,
  right,
  left-label: "A",
  right-label: "B",
  explanation: [],
  note: [],
  prefix: "U+",
  accent: rgb("176F77"),
) = {
  let sample(value, caption) = {
    let info = inspect-string(value, prefix: prefix)
    block(width: 100%, inset: 3mm, fill: rgb("F0F5F5"), radius: 2mm)[
      #text(size: 10pt, weight: "bold", fill: accent)[#caption]
      #v(1.5mm)
      #text(size: 20pt)[#value]
      #v(1.5mm)
      #text(font: "DejaVu Sans Mono", size: 8.5pt)[
        #if info.labels.len() == 0 { [(empty)] } else {
          info.labels.map(x => box(x)).join(h(0.5em))
        }
      ]
      #v(2mm)
      #text(size: 9.5pt)[
        UTF-16: *#info.utf16* · Code points: *#info.codepoints* · Clusters: *#info.graphemes*
      ]
    ]
  }
  block(width: 100%, breakable: false, below: 4.5mm)[
    #text(size: 15pt, weight: "bold")[#title]
    #v(2mm)
    #grid(columns: (1fr, 1fr), gutter: 3mm,
      sample(left, left-label), sample(right, right-label))
    #v(2mm)
    #explanation
    #if note != [] { v(1mm); text(size: 9.5pt, fill: rgb("52656C"))[#note] }
  ]
}
