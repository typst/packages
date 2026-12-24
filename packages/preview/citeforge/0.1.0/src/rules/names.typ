// How a printed name changes: possessive endings and a capital. Pure.

// `plain` is added to a name, `sibilant` to one ending in a letter of
// `sibilants`. With `skip-dotted`, "Smith et al." and the like stay unmarked.
#let ending(plain, sibilant, sibilants, skip-dotted: false) = word => {
  if word == "" or (skip-dotted and word.ends-with(".")) { return none }
  if lower(word.clusters().last()) in sibilants { sibilant } else { plain }
}

#let germanic = ending("s", "’", "szxß", skip-dotted: true)

#let endings = (
  en: ending("’s", "’", "s"),
  de: germanic,
  nl: germanic,
  no: germanic,
  nb: germanic,
  nn: germanic,
  da: germanic,
  fo: germanic,
  sv: ending("s", "", "szxß", skip-dotted: true),
)

// `word` with its first letter capitalized; "and" and "et" stay as they are.
#let capitalized(word) = {
  if word in ("and", "et", "") { return word }
  let letters = word.clusters()
  upper(letters.first()) + letters.slice(1).join("")
}
