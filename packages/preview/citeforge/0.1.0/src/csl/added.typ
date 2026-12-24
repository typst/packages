// What `tune(add: ..)` puts into a citation: a plain author, year or title.

#import "@preview/smooth-pandoc:0.1.0": csl

#let element = csl.element

#let grouped(child) = element("group", children: (child,))

#let author() = grouped(element("names", attrs: (variable: "author"), children: (
  element("name", attrs: (
    form: "short",
    delimiter: ", ",
    et-al-min: "3",
    et-al-use-first: "1",
    "and": "text",
    initialize-with: ". ",
  )),
  element("substitute", children: (
    element("names", attrs: (variable: "editor")),
    element("text", attrs: (variable: "title", form: "short")),
  )),
)))

#let year() = grouped(element("choose", children: (
  element("if", attrs: (variable: "issued"), children: (
    element("date", attrs: (variable: "issued", date-parts: "year", form: "text")),
  )),
  element("else", children: (element("text", attrs: (term: "no date", form: "short")),)),
)))

#let title() = grouped(element("text", attrs: (variable: "title", form: "short")))
