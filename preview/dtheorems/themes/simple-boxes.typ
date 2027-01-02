#import "../src/core.typ": thm

#let colors = (
    theorem: rgb("#eeffee"),
    definition: rgb("#eeeeff"),
    lemma: rgb("#ffffee"),
    note: rgb("#eeeeee"),
  )

#let thm = thm.with(numbering: none, body-fmt: it => it, radius: 5pt)

#let thminline = thm.with(
  inset: (x: 0.7em, bottom: 0.7em, top: 0.5em),
  separator: [ ],
)
#let thm = thm.with(
  spacing: 0.5em,
  inset: 0.6em,
  separator: [\ ],
)

#let claim = thm.with(supplement: "Claim", fill: colors.theorem)
#let theorem = thm.with(supplement: "Theorem", fill: colors.theorem)
#let corollary = thm.with(supplement: "Corollary", fill: colors.theorem)
#let proposition = thm.with(
  supplement: "Proposition",
  fill: colors.theorem,
)

#let definition = thm.with(
  supplement: "Definition",
  fill: colors.definition,
)

#let lemma = thm.with(supplement: "Lemma", fill: colors.lemma)

#let remark = thm.with(supplement: "Remark", fill: colors.note)
#let notation = thm.with(supplement: "Notation", fill: colors.note)
#let example = thm.with(supplement: "Example", fill: colors.note)
#let exampleinline = thminline.with(
  supplement: "Example",
  fill: colors.note,
)
