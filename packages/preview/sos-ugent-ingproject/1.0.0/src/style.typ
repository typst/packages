#import "@preview/sos-ugent-style:1.0.0": utils
#import utils.todo(): todo-outline
#import "@preview/sos-ugent-doc:1.0.0" as doc

#let ugent-ingproject-style = doc.style2.with(
  faculty: "ea",
  language: "nl",
)

#let ingproject-preface-rules(body) = {
  show: doc.section.with("preface", trapdoor: false)

  // Don't outline the 'table of contents' itself
  show outline.where(target: selector(heading)): it => {
    show heading.where(level: 1): set heading(outlined: false)
    it
  }

  body
}

#let ingproject-appendix-rules(body) = {
  show: doc.section.with("annex", trapdoor: false)

  show heading.where(level: 2): set heading(numbering: none)

  body
}


#let ugent-section = doc.section.with( // Extend doc.section rules
  preface: ingproject-preface-rules,
  annex: ingproject-appendix-rules,
)

// Subfiles
#let subfile-default-template(
  configured-api: (:),
  ..args
) = {
  show: configured-api.style
  (configured-api.titlepage)()
  utils.subfile-default-template(..args)
  todo-outline()
}
#let subfile = utils.subfile.with(template: subfile-default-template)
