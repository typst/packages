// Flows: arrows from the Persian Gulf to Asia and Europe
#import "@preview/notosaurus-atlas:0.25.1": map
#set page(width: auto, height: auto, margin: 6pt)

#map(flows: (
  (from: "Saudi Arabia", to: "China", legend: "Crude oil"),
  (from: "Saudi Arabia", to: "Japan", legend: "Crude oil"),
  (from: "Saudi Arabia", to: "India", legend: "Crude oil"),
  (from: "Qatar", to: "United Kingdom", legend: "Liquefied gas"),
))
