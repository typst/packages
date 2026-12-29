// Contains only styling functions (like style.typ), but for specific `section`s
#import "@preview/sos-ugent-style:1.0.0": (
  i18n,
  utils,
  modules,
)
#import modules.styling.elements: (
  ugent-heading-numbering,
  ugent-heading-rules,
)

#let ugent-heading-rules-annex = ugent-heading-rules.with(
  prefix: i18n.ref-Annex + [ ],
  postfix: ": ",
  underline-all: true,
)

// These are the set/show-rules of the UGent preface
#let ugent-preface-rules(body) = {
  // Pages in the preface are numbered using roman numerals.
  set page(numbering: "I")

  // Titles in the preface are not numbered and are only outlined for level 1.
  set heading(numbering: none, outlined: false)
  show heading.where(level: 1): set heading(outlined: true)
  // TODO: by default don't outline the 'Table of Contents' itself...
  // Unsure how to revert for a thesis since there it _is_ useful,
  // thus solution only applied in sos-ugent-ingproject 

  body
}

// Sets up the styling of the main body of your document.
#let ugent-body-rules(body) = {
  // Reset page counter and overwrite preface page numbering
  set page(numbering: utils.i18n-page-numbering)
  context if state("section").get() == "body-activate" {
    counter(page).update(1)
  }

  // Titles in the body are numbered and outlined.
  set heading(numbering: ugent-heading-numbering.with("1.1.1"), outlined: true, supplement: `body-heading`)

  body
}

// Set up the styling of the appendix.
#let ugent-appendix-rules(body) = {
  // Reset the title numbering.
  context if state("section").get() == "annex-activate" {
    counter(heading).update(0)
  }

  // Number headings using letters.
  set heading(numbering: ugent-heading-numbering.with("A.1", cut-off: 2), outlined: true, supplement: `annex-heading`)

  // Show titled with numbering.
  show heading: ugent-heading-rules-annex

  // Set the numbering of the figures.
  set figure(numbering: (x) => numbering("A.1", counter(heading).get().first(), x))

  // Additional heading styling to update sub-counters.
  show heading.where(level: 1): it => {
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: math.equation)).update(0)
    counter(figure.where(kind: raw)).update(0)

    it
  }

  [#metadata("") <ugent-section-appendix>]
  body
}

#let ugent-section = utils.trapdoor-section.with(
  // These are idempotent!!
  preface: ugent-preface-rules,
  body: ugent-body-rules,
  annex: ugent-appendix-rules,
)
