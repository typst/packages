#import "@preview/mm-aufgaben:0.5.0": *
#set page(width: 12cm, height: auto, margin: 8pt, fill: white)

#set-options(solutions: "at-end", points: "tasks")

#aufgabe(title: [Prozentrechnung])[
  Ein Fahrrad kostet 240 €. Es wird um 15 % reduziert. Wie viel kostet es jetzt?
  #loesung[$240 dot "0,85" = 204$ €]
  #erwartung(3)[Rechnung und Ergebnis]
]

#aufgabe(title: [Gleichungen])[
  Löse die Gleichungen.
  #teilaufgaben(
    items: ([$2x + 3 = 11$], [$5x - 4 = 3x + 6$]),
    item-solutions: ([$x = 4$], [$x = 5$]),
  )
]

#show-solutions()
