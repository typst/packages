// France: its largest cities, four rivers and its mountains
#import "@preview/notosaurus-atlas:0.25.1": map
#set page(width: auto, height: auto, margin: 6pt)

#map(
  countries: "France",
  cities: ("Paris", "Lyon", "Marseille", "Toulouse", "Bordeaux", "Nantes", "Strasbourg", "Lille"),
  rivers: ("Seine", "Loire", "Garonne", "Rhône"),
  reliefs: ("Alps", "Pyrenees", "Massif Central", "Jura", "Vosges"),
)
