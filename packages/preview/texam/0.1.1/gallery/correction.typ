#import "@preview/texam:0.1.1": *
#import "@preview/taskize:0.2.13": tasks

#exam-setup(
  school-name: "Lycée des Sciences",
  course-code: "3M-OS",
  title: "Évaluation de mathématiques",
  date: "15 janvier 2026",
  teacher: "M. Dupont",
  extras: ((label: "PNF", points: 2),),
  show-corrections: true,
)

#set page(
  margin: (top: 2.1cm, bottom: 2.3cm, left: 2.3cm, right: 2.3cm),
  header: exam-header(),
  footer: exam-footer(),
)

#exam-correction-cover()

#exam-question(1, 4, [
  Factoriser les expressions suivantes.

  #tasks[
    + $x^2 - 5x + 6$
    + $4x^2 - 9$
  ]
])
#exam-correction-box[
  *1.* $x^2 - 5x + 6 = (x - 2)(x - 3)$

  *2.* $4x^2 - 9 = (2x - 3)(2x + 3)$
]

#pagebreak()

#exam-question(2, 6, [
  Résoudre dans $RR$ les équations suivantes.

  #tasks[
    + $2x^2 - 7x + 3 = 0$
    + $|3x - 1| = 5$
  ]
])
#exam-correction-box[
  *1.* $Delta = 49 - 24 = 25$, donc $x_1 = 3$, $x_2 = 1/2$. $quad S = {1/2 ; 3}$

  *2.* $3x - 1 = 5 => x = 2$ ou $3x - 1 = -5 => x = -4/3$. $quad S = {-4/3 ; 2}$
]

#pagebreak()

#exam-question(3, 5, [
  Soit $f(x) = x^3 - 3x$.

  #tasks(columns: 3)[
    + Calculer $f'(x)$.
    + Déterminer les intervalles sur lesquels $f$ est croissante.
    + Donner les coordonnées des extrema locaux de $f$.
  ]
])
#exam-correction-box[
  *1.* $f'(x) = 3x^2 - 3 = 3(x-1)(x+1)$

  *2.* $f$ croissante sur $]-oo ; -1]$ et $[1 ; +oo[$

  *3.* Maximum local : $(-1, 2)$ — Minimum local : $(1, -2)$
]
