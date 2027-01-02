// 30/12/2026
// "Dragons as Innate Spellcasters": a variant sidebar that 5etools generates
// for dragons with `dragonCastingColor` and no `spellcasting`
// (Renderer.monster.dragonCasterVariant, 5etools-src js/render.js, MIT; see
// THIRD-PARTY.md).
//
// Shipped here: the generated rule sentence and the community-created (legacy)
// example spell list from 5etools. NOT shipped: the 2014 Monster Manual rule
// text and the Fizban's Treasury of Dragons list and text (copyrighted, not in
// the SRD): users who own the books pass them in a `non-srd` file, see
// docs/non-srd.example.json:
//   #dnd-monster(m, non-srd: json("non-srd.json"))

#import "../../../external.typ": get, transl
#import "enum.typ"
#import "../utils.typ": tl, tls

#let spells-unofficial = (
  "2": (
    black: ("darkness", "Melf's acid arrow", "fog cloud", "scorching ray"),
    green: ("ray of sickness", "charm person", "detect thoughts", "invisibility", "suggestion"),
    white: ("ice knife|XGE", "Snilloc's snowball swarm|XGE"),
    brass: ("see invisibility", "magic mouth", "blindness/deafness", "sleep", "detect thoughts"),
    bronze: ("gust of wind", "misty step", "locate object", "blur", "witch bolt", "thunderwave", "shield"),
    copper: ("knock", "sleep", "detect thoughts", "blindness/deafness", "tasha's hideous laughter"),
  ),
  "3": (
    blue: ("wall of sand|XGE", "thunder step|XGE", "lightning bolt", "blink", "magic missile", "slow"),
    red: ("fireball", "scorching ray", "haste", "erupting earth|XGE", "Aganazzar's scorcher|XGE"),
    gold: ("slow", "fireball", "dispel magic", "counterspell", "Aganazzar's scorcher|XGE", "shield"),
    silver: ("sleet storm", "protection from energy", "catnap|XGE", "locate object", "identify", "Leomund's tiny hut"),
  ),
  "4": (
    black: ("vitriolic sphere|XGE", "sickening radiance|XGE", "Evard's black tentacles", "blight", "hunger of Hadar"),
    white: ("fire shield", "ice storm", "sleet storm"),
    brass: ("charm monster|XGE", "sending", "wall of sand|XGE", "hypnotic pattern", "tongues"),
    copper: ("polymorph", "greater invisibility", "confusion", "stinking cloud", "major image", "charm monster|XGE"),
  ),
  "5": (
    blue: ("telekinesis", "hold monster", "dimension door", "wall of stone", "wall of force"),
    green: ("cloudkill", "charm monster|XGE", "modify memory", "mislead", "hallucinatory terrain", "dimension door"),
    bronze: ("steel wind strike|XGE", "control winds|XGE", "watery sphere|XGE", "storm sphere|XGE", "tidal wave|XGE"),
    gold: ("hold monster", "immolation|XGE", "wall of fire", "greater invisibility", "dimension door"),
    silver: ("cone of cold", "ice storm", "teleportation circle", "skill empowerment|XGE", "creation", "Mordenkainen's private sanctum"),
  ),
  "6": (
    white: ("cone of cold", "wall of ice"),
    brass: ("scrying", "Rary's telepathic bond", "Otto's irresistible dance", "legend lore", "hold monster", "dream"),
  ),
  "7": (
    black: ("power word pain|XGE", "finger of death", "disintegrate", "hold monster"),
    blue: ("chain lightning", "forcecage", "teleport", "etherealness"),
    green: ("project image", "mirage arcane", "prismatic spray", "teleport"),
    bronze: ("whirlwind|XGE", "chain lightning", "scatter|XGE", "teleport", "disintegrate", "lightning bolt"),
    copper: ("symbol", "simulacrum", "reverse gravity", "project image", "Bigby's hand", "mental prison|XGE", "seeming"),
    silver: ("Otiluke's freezing sphere", "prismatic spray", "wall of ice", "contingency", "arcane gate"),
  ),
  "8": (
    gold: ("sunburst", "delayed blast fireball", "antimagic field", "teleport", "globe of invulnerability", "maze"),
  ),
)


/// CR as a number: "1/2" -> 0.5. none when unknown.
#let cr-number(cr) = {
  let c = if type(cr) == dictionary { cr.cr } else { cr }
  if type(c) != str { return none }
  if c.contains("/") {
    let (a, b) = c.split("/")
    return int(a) / int(b)
  }
  float(c)
}

/// Spells for the highest level that has a list for this color, at or
/// below `max-level` (same fallback as 5etools).
#let example-spells(lookup, color, max-level) = {
  let lvl = max-level
  while lvl >= 0 {
    let group = lookup.at(str(lvl), default: (:))
    if color in group { return group.at(color) }
    lvl -= 1
  }
  ()
}

/// The variant entries for `body`, or () when it doesn't apply. With
/// `non-srd` (see docs/non-srd.example.json) the book texts and the Fizban's
/// spell list are added. Requires context.
#let dragon-casting-variants(body, non-srd: none) = {
  let color = body.at("dragonCastingColor", default: none)
  if color == none or body.at("spellcasting", default: none) != none { return () }
  let cr = cr-number(body.at("cr", default: none))
  if cr == none or type(body.at("cha", default: none)) != int { return () }

  let cr-key = if type(body.cr) == dictionary { body.cr.cr } else { body.cr }
  let cha-mod = calc.floor((body.cha - 10) / 2)
  let pb = int(enum.xp-proficiency.at(cr-key).trim("+"))
  let max-level = calc.floor(cr / 3)
  // without Fluent's bidi marks: they would break the {@dc}/{@hit} tags in the text
  let tr(key, ..args) = tls(key, ..args, mode: str).replace(regex("[\u{2068}\u{2069}]"), "")

  let details = tr(
    "dragon-casting-details",
    count: cha-mod,
    level: if max-level == 0 { 0 } else { max-level },
    ordinal: if max-level == 0 { "" } else { tr("ordinal", n: max-level) },
    dc: pb + cha-mod + 8,
    hit: pb + cha-mod,
  )

  let extra = if type(non-srd) == dictionary { non-srd.at("dragonCasting", default: (:)) } else { (:) }
  let out = ()

  // Fizban's variant: only with the user's non-SRD data
  let ftd = extra.at("ftd", default: none)
  if ftd != none {
    let spells = example-spells(ftd.at("spells", default: (:)), color, max-level)
    if spells.len() > 0 {
      out.push((type: "variant", name: ftd.at("name", default: tr("dragon-casting-name")), entries: (
        details,
        ..if "intro" in ftd { (ftd.intro,) },
        (type: "list", items: spells.map(s => "{@spell " + s + "}")),
      )))
    }
  }

  // the basic variant: the book's rule text when given, then the generated
  // sentence and the community examples
  let basic = extra.at("basic", default: (:))
  let unofficial = example-spells(spells-unofficial, color, max-level)
  out.push((type: "variant", name: basic.at("name", default: tr("dragon-casting-name")), entries: (
    ..basic.at("entries", default: ()),
    details + if unofficial.len() > 0 { " " + tr("dragon-casting-examples") } else { "" },
    ..if unofficial.len() > 0 { ((type: "list", items: unofficial.map(s => "{@spell " + s + "}")),) },
  )))
  out
}
