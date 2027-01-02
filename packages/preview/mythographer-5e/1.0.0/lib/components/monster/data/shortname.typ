// The short name used in generated text, e.g. "The mummy lord can take 3
// legendary actions". It is never in the 5etools data: 5etools computes it in
// its renderer (Renderer.monster.getShortName / getShortNameFromName in
// 5etools-src js/render.js); same rules here:
// - `shortName: true`  -> the full name
// - `shortName: "str"` -> that string (lowercased, unless a named creature)
// - otherwise: the name before the first comma, "adult red dragon" ->
//   "dragon", lowercased; a named creature (`isNamedCreature`) keeps only its
//   first word.
// The article ("the") is added by the translation, not here.

#let shortname-of(body) = {
  let name = body.name
  let short = body.at("shortName", default: none)
  let named = body.at("isNamedCreature", default: false)

  if short == true { return name }
  if type(short) == str { return if named { short } else { lower(short) } }

  let base = name.split(",").first().trim()
  base = base.replace(regex("(?i)\b(?:adult|ancient|young)\s+\w+\s+(dragon|dracolich)\b"), m => m.captures.first())
  if named { base.split(" ").first() } else { lower(base) }
}

#let compute-shortname(body) = {
  body.insert("shortName", shortname-of(body))
  body
}
