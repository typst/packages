#import "@preview/lagom-eit-lth:0.1.1": goal-document, project-plan
#import "metadata.typ": *
#import "@preview/gantty:0.5.1": gantt

#let lang = "en"

#goal-document(
  tentative-title: title,
  authors: authors,
  start-date: start-date,
  end-date: end-date,
  course-code: "ETIM01",
  academic-supervisor: supervisors.at("academic"),
  examiner: examiner,
  lang: lang,
)[

#let amount = 50
  
= Introduction
#lorem(amount)

= Background and Motivation
#lorem(amount)

= Project Aims and Main Challenges
#lorem(amount)

= Approach and Methodology
#lorem(amount)

= Previous work
#lorem(amount)

= Advancements and Outcome
#lorem(amount)

= Resources
#lorem(amount)

]

#project-plan(
  academic-supervisor: supervisors.at("academic"),
  examiner: examiner,
  lang: lang
)[


= Project plan
  
#let project-plan = (
  tasks: (
    (
      name: "Task 1",
      start: "2026-01-18",
      end: "2026-02-20"
    ),
    (
      name: "Task 2",
      subtasks: (
        (
          name: "Task 2.1",
          start: "2026-02-21",
          end: "2026-03-20",
        ),
      ),
    ),
        (
      name: "Task 3",
      subtasks: (
        (
          name: "Task 3.1",
          start: "2026-03-21",
          end: "2026-04-20",
        ),
      ),
    ),
    (
      name: "Task 4",
      start: "2026-04-21",
      end: "2026-05-20",
    ), (
      name: "Task 5",
      start: "2026-05-21",
      end: "2026-06-05",
    )
  ),
)

#figure(gantt(project-plan), caption: [A Gantt chart over the project plan.])
  
]
