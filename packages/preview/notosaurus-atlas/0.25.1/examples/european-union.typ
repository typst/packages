// Groups with a legend: the European Union's founders and its other members
#import "@preview/notosaurus-atlas:0.25.1": map
#set page(width: auto, height: auto, margin: 6pt)

#map(
  groups: (
    (legend: "Founders (1957)", countries: ("France", "Germany", "Italy", "Belgium", "Netherlands", "Luxembourg")),
    (legend: "Joined later", countries: ("Spain", "Portugal", "Ireland", "Denmark", "Greece", "Austria",
      "Sweden", "Finland", "Poland", "Czechia", "Slovakia", "Hungary", "Slovenia", "Croatia",
      "Romania", "Bulgaria", "Estonia", "Latvia", "Lithuania", "Cyprus", "Malta")),
  ),
  cities: ("Brussels", "Strasbourg"),
)
