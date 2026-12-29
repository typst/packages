// Typst libraries, functions and data used in multiple files. Instead of
// importing the same libraries and re-defining e.g. the date again in each
// file, do it once here and import the 'preamble' everywhere.
#import "@preview/sos-ugent-ingproject:1.0.0" as ingproject: utils.flex-caption
#import ingproject.utils.todo(): todo-change, todo-add, todo-unsure, todo-outline
#import "abbreviations.typ" as abbrev

// ************ Template ************
#let ingproject = ingproject.config(
  // Common data
  language: "nl",
  title: "Titel van ons werk",
  author: (
    "Inco Gnito",
    "Jan Jans",
    "Ne Mo",
    "Sans Nom",
    "An Oniem",
  ),
)
// Configure functions part of the 'ingproject' API individually
#{
  ingproject.style = ingproject.style.with(
    glossary-entries: abbrev.glossary-entries,
    default-capitalize-heading-refs: true,
    reference-unnumbered-subheadings: true,
    color-internal-links: auto,
    //font: , // Use show-set rules to change the font for specific elements, like headings
    //font-size: ,
  )
  ingproject.titlepage = ingproject.titlepage.with(
    coaches: (
      "Alex Advies",
      "Prof. dr. ing. Bea Geleider",
    ),
    afstudeerrichting: "Elektriciteit",
    groepsnummer: 999,
    academic-year: [20xx -- 20yy],
  )
}

// ************ Useful functions ************
// Only for a few occasional code blocks, else use a specialized package
#let code-background = silver.lighten(30%)
#let code-block = block.with(fill: code-background, radius: 5pt, inset: 4pt)
// See https://github.com/typst/typst/pull/3526 (rounding between words :/ )
#let code-inline = highlight.with(radius:1pt, extent: 0.5pt, fill:code-background)

// ************ Metadata ************
// EDIT
#let datum = datetime(year: 2026, month: 11, day: 22)
#let bib-file = path("assets/references.bib")

// ************ Subfiles ************
#let subfile = ingproject.subfile.with(
  configured-api: ingproject, // ensures that the configured functions are used
  bibliography: bib-file,
)
