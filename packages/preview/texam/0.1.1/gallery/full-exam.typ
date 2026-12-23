#import "@preview/texam:0.1.1": texam, exam-question
#import "@preview/taskize:0.2.13": tasks

#show: texam.with(
  school: "Lycée des Sciences",
  course-code: "3M-OS",
  title: "Évaluation de mathématiques",
  date: "15 janvier 2026",
  teacher: "M. Dupont",
  duration: "90 minutes",
  allowed-materials: "Calculatrice non programmable",
  pnf-points: 2,
  brouillon: true,
)

#exam-question(1, 4, [
  Factoriser les expressions suivantes.

  #tasks[
    + $x^2 - 5x + 6$
    + $4x^2 - 9$
  ]
])

#pagebreak()

#exam-question(2, 6, [
  Résoudre dans $RR$ les équations suivantes.

  #tasks[
    + $2x^2 - 7x + 3 = 0$
    + $|3x - 1| = 5$
  ]
])

#pagebreak()

#exam-question(3, 5, [
  Soit $f(x) = x^3 - 3x$.

  #tasks(columns: 3)[
    + Calculer $f'(x)$.
    + Déterminer les intervalles sur lesquels $f$ est croissante.
    + Donner les coordonnées des extrema locaux de $f$.
  ]
])
