// 14/02/2026, updated 30/12/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// `save`: dict
//    > `str` .. `cha`: string ("+5")
//    > `special`: entry (homebrew)
// Shown in ability order, like 5etools (Renderer.monster.getSavesPart).

#import "../../../external.typ": get, transl
#import "enum.typ"
#import "../utils.typ"
#import "entries.typ": render-entry
#import "../utils.typ": tl, tls

#let process-save(body) = {
  if not body.keys().contains("save") { return }
  if body.save == none { return }
  if type(body.save) != dictionary { panic("`save` (throws) must be a dictionary, got " + str(type(body.save))) }

  let processed = enum.ability-modifier-names
    .filter(key => key in body.save)
    .map(key => [#utils.capitalize(tls(key, t: "short", mode: str)) #body.save.at(key)])
  if "special" in body.save { processed.push(render-entry(body.save.special)) }

  if processed.len() == 0 { return }
  return (proc: processed.join(", "), amount: processed.len())
}

/// The 2024 Saving Throws line: only a `special` one (the others are in the
/// ability table), or none.
#let process-save-special(body) = {
  let save = body.at("save", default: none)
  if save != none and "special" in save { render-entry(save.special) }
}
