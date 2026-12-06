// Icons: France's great ports and industrial cities, with a legend
#import "@preview/notosaurus-atlas:0.25.1": map
#set page(width: auto, height: auto, margin: 6pt)

#map(
  countries: "France",
  points: (
    (at: "Marseille", icon: "harbor", legend: "Port"),
    (at: "Le Havre", icon: "harbor", legend: "Port"),
    (at: "Bordeaux", icon: "harbor", legend: "Port"),
    (at: "Lyon", icon: "industry", legend: "Industry"),
    (at: "Lille", icon: "industry", legend: "Industry"),
    (at: "Toulouse", icon: "airport", legend: "Aircraft industry"),
  ),
  cities: "Paris",
)
