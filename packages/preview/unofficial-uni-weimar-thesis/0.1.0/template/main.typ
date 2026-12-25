#import "@preview/unofficial-uni-weimar-thesis:0.1.0": *

#let thesis-title = [Title of the Thesis, Which May Run over Two Lines]
#let thesis-author = "First Name Last Name"

#show: weimar-thesis.with(
  // "en" or "de". Sets the hyphenation and all texts printed by the template.
  lang: "en",

  // Title page
  title: thesis-title,
  author: thesis-author,
  date: "Month Year",
  // For the code font of the LaTeX template, see "Fonts" in the README:
  // code-font: "Latin Modern Mono",

  // Use `logo: none` to print the name of the university as text, or
  // `logo: image("logo.svg")` for another logo.
  chair: [Name of the Chair],
  // Replace the preset texts if you need others:
  // thesis-type: [Special Project],
  // faculty: [Civil and Environmental Engineering],

  // The official form. These are placeholders. Replace the form with the signed
  // original as soon as you have it: cover-letter: image("cover-letter.pdf"),
  cover-letter: assignment-form(
    header: (
      [Bauhaus – Universität Weimar],
      [Fakultät Bauingenieurwesen],
      [Name des Instituts],
      [Name des Lehrstuhls],
    ),
    title: thesis-title,
    author: [XXX, XXX],
    student-number: [XXX],
    registration-number: [NHRE/20XX/XX],
    examiners: (
      ([Prof. Dr. X. Nachname], [Erstprüfer]),
      ([M.Sc. X. Nachname], [Zweitprüfer]),
    ),
    issued: [XX. Monat 20XX],
    due: [XX. Monat 20XX],
    signatory: [Prof. Dr. Nachname],
  ),

  // The description of the task. Replace it with the official sheet, one image per
  // PDF page: task-sheet: (image("task.pdf", page: 1), image("task.pdf", page: 2)),
  task-sheet: task-description(include "chapters/00-task.typ"),

  abstract: include "chapters/00-abstract.typ",
  keywords: ("Keyword 1", "keyword 2", "keyword 3"),
  acknowledgements: include "chapters/00-acknowledgements.typ",

  // Only acronyms that are used in the text appear in the list.
  acronyms: (
    ANN: [artificial neural network],
    VIV: (
      long: [vortex-induced vibration],
    ),
    UAS: (
      long: [unmanned aircraft system],
      short-plural: [UAS],
      long-plural: [unmanned aircraft systems],
    ),
  ),

  // Set to `true` to print the lists of figures, tables and listings.
  show-lists: false,

  bibliography: bibliography("references.bib"),
  appendix: include "chapters/appendix-a.typ",
)

#include "chapters/01-introduction.typ"
#include "chapters/02-using-this-template.typ"
