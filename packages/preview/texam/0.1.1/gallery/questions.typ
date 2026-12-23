#import "@preview/texam:0.1.1": *
#import "@preview/taskize:0.2.13": tasks

#exam-setup(
  school-name: "Lycée des Sciences",
  course-code: "3M-OS",
  title: "Évaluation de mathématiques",
  date: "15 janvier 2026",
  teacher: "M. Dupont",
  duration: "90 minutes",
  allowed-materials: "Calculatrice non programmable",
  extras: ((label: "PNF", points: 2),),
)

#set page(
  margin: (top: 2.1cm, bottom: 2.3cm, left: 2.3cm, right: 2.3cm),
  header: exam-header(),
  footer: exam-footer(),
)

#exam-question(1, 4, [
  Factoriser les expressions suivantes.

  #tasks[
    + $x^2 - 5x + 6$
    + $4x^2 - 9$
  ]
])

#exam-question(2, 6, [
  Résoudre dans $RR$ les équations suivantes.

  #tasks[
    + $2x^2 - 7x + 3 = 0$
    + $|3x - 1| = 5$
  ]
])

#exam-question(3, 5, [
  Soit $f(x) = x^3 - 3x$.

  #tasks(columns: 3)[
    + Calculer $f'(x)$.
    + Déterminer les intervalles sur lesquels $f$ est croissante.
    + Donner les coordonnées des extrema locaux de $f$.
  ]
])
