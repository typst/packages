// 14/02/2026, updated 30/12/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// `skill`: dict
//    > `<skill>`: string ("+5"); keys may contain spaces ("sleight of hand")
//    > `<name>|<source>`: string (homebrew skills)
//    > `other`: array of {oneOf: {<skill>: string}} -> "plus one of the following: A +5 or B +6"
//    > `special`: entry
// Sorted by name, like 5etools (Renderer.monster.getSkillsString).

#import "../../../external.typ": get, transl

#import "enum.typ"
#import "../utils.typ"
#import "entries.typ": render-entry
#import "../utils.typ": tl, tls

/// Translated, capitalized skill name; unknown (homebrew) skills keep their
/// name, title-cased. Requires context.
#let skill-name(key) = {
  let name = key.split("|").first()
  let id = lower(name).replace(" ", "")
  if id == "animalhandling" { id = "animal" }
  if id in enum.skill-names {
    utils.capitalize(tls("skill", t: id, mode: str))
  } else {
    name.split(" ").map(w => utils.capitalize(w)).join(" ")
  }
}

#let skill-list(skills, last: none) = {
  let keys = skills.keys().sorted(key: k => lower(k))
  let items = keys.map(k => [#skill-name(k) #skills.at(k)])
  if last == none { items.join(", ") } else { items.join(", ", last: last) }
}

#let process-skills(body) = {
  if not body.keys().contains("skill") { return }
  if body.skill == none { return }

  let standard = (:)
  for (k, v) in body.skill {
    if k not in ("other", "special") { standard.insert(k, v) }
  }

  let parts = ()
  if standard.len() > 0 { parts.push(skill-list(standard)) }
  for other in body.skill.at("other", default: ()) {
    if "oneOf" in other {
      let or-word = " " + tls("or", mode: str) + " "
      parts.push([#tl("skill-one-of") #skill-list(other.oneOf, last: or-word)])
    }
  }
  if "special" in body.skill { parts.push(render-entry(body.skill.special)) }

  if parts.len() == 0 { return }
  return (proc: parts.join(", "), amount: standard.len() + parts.len() - (if standard.len() > 0 { 1 } else { 0 }))
}
