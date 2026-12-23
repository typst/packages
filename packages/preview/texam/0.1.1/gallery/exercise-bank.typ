#import "@preview/texam:0.1.1": texam, exam-question, exam-correction-box
#import "@preview/exercise-bank:0.9.0": exo-define, exo-registry
#import "@preview/taskize:0.2.13": tasks

// ─── Exercise bank ───────────────────────────────────────────────────────────
// Define exercises once; reference them by ID in the exam below.

#exo-define(
  id: "fact-1",
  points: 4,
  exercise: [
    Factoriser les expressions suivantes.
    #tasks[
      + $x^2 - 5x + 6$
      + $4x^2 - 9$
    ]
  ],
  correction: [
    *a)* $x^2 - 5x + 6 = (x - 2)(x - 3)$

    *b)* $4x^2 - 9 = (2x - 3)(2x + 3)$
  ],
)

#exo-define(
  id: "eq-1",
  points: 6,
  exercise: [
    Résoudre dans $RR$ les équations suivantes.
    #tasks[
      + $2x^2 - 7x + 3 = 0$
      + $|3x - 1| = 5$
    ]
  ],
  correction: [
    *a)* $Delta = 49 - 24 = 25$, donc $x_1 = 3$, $x_2 = 1/2$. $quad S = {1/2 ; 3}$

    *b)* $3x - 1 = 5 => x = 2$ ou $3x - 1 = -5 => x = -4/3$. $quad S = {-4/3 ; 2}$
  ],
)

#exo-define(
  id: "deriv-1",
  points: 5,
  exercise: [
    Soit $f(x) = x^3 - 3x$.
    #tasks(columns: 3)[
      + Calculer $f'(x)$.
      + Déterminer les intervalles de croissance.
      + Donner les coordonnées des extrema locaux.
    ]
  ],
  correction: [
    *a)* $f'(x) = 3x^2 - 3 = 3(x-1)(x+1)$

    *b)* $f$ croissante sur $]-oo ; -1]$ et $[1 ; +oo[$

    *c)* Maximum local : $(-1, 2)$ — Minimum local : $(1, -2)$
  ],
)

// ─── Helpers ─────────────────────────────────────────────────────────────────
// Pull exercise body or correction out of the registry by ID.

#let exo-body(id) = context {
  let found = exo-registry.get().find(e => e.id == id)
  if found != none { found.exercise } else { [] }
}

#let exo-corr(id) = context {
  let found = exo-registry.get().find(e => e.id == id)
  if found != none { found.at("correction", default: []) } else { [] }
}

// ─── Exam ─────────────────────────────────────────────────────────────────────

#show: texam.with(
  school: "Lycée des Sciences",
  course-code: "3M-OS",
  title: "Évaluation de mathématiques",
  date: "15 janvier 2026",
  teacher: "M. Dupont",
  duration: "90 minutes",
  allowed-materials: "Calculatrice non programmable",
  // Set show-corrections: true to produce the correction version.
  show-corrections: false,
  brouillon: true,
)

#exam-question(1, 4, exo-body("fact-1"))
#exam-correction-box(exo-corr("fact-1"))

#pagebreak()

#exam-question(2, 6, exo-body("eq-1"))
#exam-correction-box(exo-corr("eq-1"))

#pagebreak()

#exam-question(3, 5, exo-body("deriv-1"))
#exam-correction-box(exo-corr("deriv-1"))
