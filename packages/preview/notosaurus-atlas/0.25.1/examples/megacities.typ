// Values: the largest cities of the Americas in 2018, sized by their population (UN figures)
#import "@preview/notosaurus-atlas:0.25.1": map
#set page(width: auto, height: auto, margin: 6pt)

// Urban agglomerations in 2018, in millions: UN DESA, World Urbanization Prospects: The 2018 Revision
#map(
  circles: (values: ("São Paulo": 21.7, "Mexico City": 21.6, "New York": 18.8, "Buenos Aires": 15.0,
    "Rio de Janeiro": 13.3, "Los Angeles": 12.5, "Bogotá": 10.6, "Lima": 10.4),
  unit: "million people"),
)
