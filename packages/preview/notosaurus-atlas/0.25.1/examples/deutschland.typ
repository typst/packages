// Names in another language: Germany, Austria and Switzerland in German
#import "@preview/notosaurus-atlas:0.25.1": map
#set page(width: auto, height: auto, margin: 6pt)

#set text(lang: "de")
#map(
  countries: ("Deutschland", "Österreich", "Schweiz"),
  cities: ("Berlin", "Hamburg", "München", "Köln", "Wien", "Zürich"),
  rivers: ("Rhein", "Donau", "Elbe"),
)
