// France's régions, on a larger map
#import "@preview/notosaurus-atlas:0.25.1": map
#set page(width: auto, height: auto, margin: 6pt)
#set text(lang: "fr")

#map(
  countries: "France",
  regions: ("Bretagne", "Normandie", "Hauts-de-France", "Grand Est", "Île-de-France",
    "Pays de la Loire", "Centre-Val de Loire", "Bourgogne-Franche-Comté", "Nouvelle-Aquitaine",
    "Auvergne-Rhône-Alpes", "Occitanie", "Provence-Alpes-Côte d'Azur", "Corse"),
  cities: ("Paris", "Lyon", "Marseille", "Bordeaux"),
  width: 11cm,
  height: 10cm,
)
