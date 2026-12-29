#import "@preview/sos-ugent-style:1.0.0": (
  // TODO: API will need to be cleaned up and divided between templates & sos-ugent-style
  i18n,
  utils,
  modules,
)
#import "@preview/sos-ugent-doc:1.0.0" as doc
#import modules.styling.elements: (
  ugent-heading-rules,
)


// Entry point of the ugent theme
#let ugent-thesis-style = doc.style2.with(
  faculty: "ea", // just to show something
)

// Sets up the styling of the main body of your thesis.
#let ugent-body-rules(body) = {
  show: doc.section.with("body", trapdoor: false)

  // Show titled with numbering
  show: ugent-heading-rules.with(big-chap-num: true)

  body
}

#let ugent-section = doc.section.with( // Extend doc.section rules
  // These are idempotent!!
  body: ugent-body-rules,
)

// Subfiles
#let subfile-default-template(
  configured-api: (:),
  ..args
) = {
  show: configured-api.style
  (configured-api.titlepage)()
  utils.subfile-default-template(..args)
}
#let subfile = utils.subfile.with(template: subfile-default-template)
