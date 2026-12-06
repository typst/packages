// A polar view: the Arctic, seen from above the North Pole
#import "@preview/notosaurus-atlas:0.25.1": map
#set page(width: auto, height: auto, margin: 6pt)

#map(
  pole: "north",
  countries: ("Canada", "Russia", "Greenland", "Iceland", "Norway"),
  waters: "Arctic Ocean",
)
