#import "@preview/texam:0.1.1": *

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
  margin: (top: 2cm, bottom: 2cm, left: 2.3cm, right: 2.3cm),
  header: exam-header(),
  footer: exam-footer(),
)

#exam-cover-page(questions: (
  (label: "1", points: 4),
  (label: "2", points: 6),
  (label: "3", points: 5),
))
