// CV from data.yaml: the content is there, the look here.
#import "@preview/swiss:0.9.0": *

#let data = yaml("data.yaml")

#show: cv.with(
  data: data,
  // The photo named in data.yaml. path(..) is called here so the path
  // resolves relative to this file. Without a photo, delete the line.
  photo: path(data.photo),
  // sidebar-side: "right",    // with a `sidebar:` list in data.yaml (default "left")
  // sidebar-columns: 4,       // its width in grid columns
  // label-columns: 3,         // wider date column for long dates
  // profile-size: "body",     // for a longer profile
  // accent: rgb("#0055a4"),
  // tokens: (size: (body: 9.5pt), lang: "de", region: "ch"),
)

// Additional sections can follow directly in Typst:
// #cv-section("Interests")[
//   #cv-entry(label: "Sports", text: "Running, climbing")
// ]
