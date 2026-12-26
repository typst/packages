// Beispiel: ein kleiner A5-Bogen in einem der Themen.
//
//   typst compile --input theme=kacheln themen.typ
//
// Themen: classic (Vorgabe), kacheln, lehrbuch, heft.
#import "@preview/mm-spickzettel:0.5.0": *

#let thema = sys.inputs.at("theme", default: "classic")

#set text(lang: "de")

#show: summify.with(
  title: [Physik – Mechanik],
  paper: "a5",
  theme: thema,
  monochrome: "sw" in sys.inputs,
  spread: false,
)

#below(ratios: (3fr, 2fr))[
  #beside(ratios: (3fr, 2fr))[
    #topic(title: [Kinematik])[
      #cell-columns(ratios: (1fr, 1fr))[
        #cell(title: [Geschwindigkeit], align: center)[
          $ v = s / t $
          Weg pro Zeit, in $"m"/"s"$.
        ]
      ][
        #cell(title: [Beschleunigung], align: center)[
          $ a = (Delta v) / (Delta t) $
          Änderung der Geschwindigkeit.
        ]
      ]
    ]
  ][
    #topic(title: [Dynamik])[
      #cell-rows(ratios: (auto, 1fr))[
        #cell(title: [Grundgesetz], align: center)[$ F = m dot a $]
      ][
        #cell(title: [Gewichtskraft])[$F_G = m dot g$ mit $g approx 9","81 "m"/"s"^2$]
      ]
    ]
  ]
][
  #topic(title: [Energie])[
    #cell-columns(ratios: (1fr, 1fr, 1fr))[
      #cell(title: [Kinetisch], align: center)[$E_"kin" = 1/2 m v^2$]
    ][
      #cell(title: [Potenziell], align: center)[$E_"pot" = m g h$]
    ][
      #cell(title: [Erhaltung])[Ohne Reibung bleibt die Summe der Energien gleich.]
    ]
  ]
]
