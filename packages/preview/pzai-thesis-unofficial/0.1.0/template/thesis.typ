#import "@preview/pzai-thesis-unofficial:0.1.0": appendix, pzai-thesis-unofficial, universities
#import "glossary.typ": entry-list
#import "content/00-acks.typ": acks

#show: pzai-thesis-unofficial.with(
  main-title: [A fancy and very good title],
  translated-title: [A fancy and very good translated title],
  degree: "Doktor der Ingenieurwissenschaften (Dr.-Ing.)",
  author: [Mulmus Autorus],
  birth-info: "geboren am 01.01.2000 in Mulmburg",
  exam-date: datetime.today().display(),
  evaluators: (
    "Prof. Dr. Vorname Nachname",
    "Prof. Dr. Vorname Nachname",
  ),
  published: false, // Flip to `true` when publishing to include official approval note
  glossary: entry-list,
  bibliography: bibliography("references.bib"),
  acknowledgements: acks,
  university: universities.HM,
)

#include "content/01-intro.typ"
#include "content/02-theory.typ"

#show: appendix

#include "content/a1-supplemental.typ"
