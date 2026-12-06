// Italy: its mountains and the seas around it
#import "@preview/notosaurus-atlas:0.25.1": map
#set page(width: auto, height: auto, margin: 6pt)

#map(
  countries: "Italy",
  reliefs: ("Alps", "Apennines"),
  waters: ("Adriatic Sea", "Tyrrhenian Sea", "Ionian Sea", "Ligurian Sea"),
  cities: ("Rome", "Milan", "Naples"),
)
