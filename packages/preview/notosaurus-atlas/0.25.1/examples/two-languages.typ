// Names in the document's language: one map, by codes, written in French and in German
#import "@preview/notosaurus-atlas:0.25.1": map
#set page(width: auto, height: auto, margin: 6pt)

// Countries by their ISO codes, cities by their Wikidata items: the labels follow text.lang
#let europe = (
  countries: ("FRA", "DEU", "ITA"),
  cities: ("Q90", "Q1726", "Q220", "Q1055"),
  rivers: ("Rhine", "Danube"),
  width: 6.5cm,
)
#grid(columns: 2, column-gutter: 10pt,
  { set text(lang: "fr"); map(..europe) },
  { set text(lang: "de"); map(..europe) },
)
