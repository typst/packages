// Exercise groups - exercise-bank
// exo-group titles in their three looks: "rule", "letter" and "range"

#import "@preview/exercise-bank:0.9.0": *

#set page(width: 14cm, height: auto, margin: 1cm)
#set text(font: "New Computer Modern", size: 11pt, lang: "fr")

#exo-setup(exercise-label: "Exercice", label-font-size: 10pt)

#let series(style) = {
  exo-setup(group-style: style)
  exo-reset-counter()
  text(size: 9pt, fill: luma(110), raw("group-style: \"" + style + "\""))
  exo-group[Résoudre une équation]
  exo(exercise: [Résoudre $2x + 5 = 13$.])
  exo(exercise: [Résoudre $3(x - 1) = 2x + 4$.])
  exo-group[Mettre en équation]
  exo(exercise: [Un nombre augmenté de son double vaut 27. Quel est ce nombre ?])
  v(0.6em)
}

#series("rule")
#series("letter")
#series("range")
