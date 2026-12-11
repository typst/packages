#import "@preview/u3tudo:0.3.0": thesis, mainmatter, appendix, backmatter

#show: thesis.with(
  title: "Title of the PhD Thesis",
  author: "Your Name",
  birthdate: "01.01.1990",
  birthplace: "Hometown",
  date: "August 2025",
  faculty: "Fakultät Physik",
  university: "Technische Universität Dortmund",
  city: "Dortmund",
  degree: "Dr. rer. nat.",
  first-corrector: "Prof. Dr. First Reviewer",
  second-corrector: "Prof. Dr. Second Reviewer",
  examination-committee-chair: "Prof. Dr. Committee Chair",
  phd-representative: "Dr. PhD Representative",
  submission-date: "1. August 2025",
  defense-date: "1. October 2025",
  tucolor: true,
  binding-correction: 12mm,
  left-margin: 25mm,
  right-margin: 25mm,
  top-margin: 30mm,
  bottom-margin: 35mm,
  two-sided: false,
  line-numbers: true,
  logo: none, // read("logos/tu-logo.svg", encoding: none)
)

// ── Front matter (Roman numeral pages) ─────────────────────────
#include "content/00_abstract.typ"

#pagebreak()
#outline(title: [Contents])

// ── Main matter (Arabic numeral pages) ─────────────────────────
#mainmatter[
#include "content/01_introduction.typ"
#include "content/02_chapter.typ"
]

// ── Appendix (lettered chapters) ───────────────────────────────
#appendix()

#include "content/appendix.typ"

// ── Back matter ────────────────────────────────────────────────
#backmatter()

#bibliography("references.bib", title: [References], style: "ieee")

#include "content/acknowledgements.typ"
