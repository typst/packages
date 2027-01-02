// Traits, actions, bonus actions, reactions, legendary and mythic actions:
// see entries.typ for the structure.
#import "entries.typ": render-entry, render-named-entries
#import "spellcasting.typ": process-spells
#import "../utils.typ": tl, tls

/// The entries under `key` ("trait", "action", ...), `sep` between them.
#let process-entries(key, body, sep: linebreak()) = {
  if not body.keys().contains(key) { return }
  if body.at(key) == none { return }
  render-named-entries(body.at(key), sep: sep)
}

/// A section's entries, plus the spellcasting blocks shown in it (`displayAs`).
#let process-section(key, body, style: 2014, sep: linebreak()) = {
  let entries = process-entries(key, body, sep: sep)
  let spells = process-spells(body, section: key, style: style)
  if entries == none { spells } else if spells == none { entries } else [#entries#sep#spells]
}

// The text under "Legendary Actions": `legendaryHeader` (entries) when
// given, else the 2014 default as 5etools writes it (Renderer.monster.
// getLegendaryActionIntroEntry, "classic" style): `legendaryActions` uses (3
// when missing), and "(or N when in its lair)" when `legendaryActionsLair`
// differs; `legendaryActionsLairCondition` replaces "in its lair".
#let process-legendary-intro(body, style: 2014) = {
  let header = body.at("legendaryHeader", default: none)
  if header != none {
    return [#header.map(render-entry).join(" ")#linebreak()]
  }

  let short = body.shortName
  let args = (
    amount: body.at("legendaryActions", default: 3),
    shortName: short,
    // for languages that start the sentence with the bare name
    shortNameCap: if short == "" { short } else { upper(short.first()) + short.slice(short.first().len()) },
    named: if body.at("isNamedCreature", default: false) { "yes" } else { "no" },
  )
  // "the + short name" in the language: its article depends on the noun's
  // gender (`dnd-monster(m, gender: ..)`, else the language's guess from the
  // creature type) and on how the name starts (it: il / lo / la / l')
  let mtype = if type(body.type) == dictionary { body.type.type } else { body.type }
  if type(mtype) == dictionary { mtype = mtype.at("choose", default: ("",)).first() }
  let gender = body.at("_gender", default: none)
  if gender == none { gender = tls("gender", mtype: mtype) }
  let low = lower(short)
  let start = if low.match(regex("^[aeiouhàèéìòù]")) != none { "vowel" } else if low.match(regex("^(s[^aeiou]|z|gn|ps|x|y)")) != none { "simpure" } else { "other" }
  let the-name = tls("short-name-the", shortName: short, gender: gender, start: start, named: args.named)
  args.insert("theName", the-name)
  // mid-sentence: "the mummy lord" (named creatures keep their capital)
  args.insert("theNameMid", if args.named == "yes" or the-name == "" { the-name } else { lower(the-name.first()) + the-name.slice(the-name.first().len()) })
  let lair = body.at("legendaryActionsLair", default: none)
  if style == 2024 {
    let key = if lair != none and lair != args.amount { "legendary-header-lair-2024" } else { "legendary-header-2024" }
    return [#tl(key, lairAmount: if lair == none { 0 } else { lair }, ..args)#linebreak()]
  }
  if lair != none and lair != args.amount {
    let condition = body.at("legendaryActionsLairCondition", default: none)
    if condition == none { condition = tls("lair-condition", named: args.named, mode: str) }
    [#tl("legendary-header-lair-2014", lairAmount: lair, lairCondition: condition, ..args)#linebreak()]
  } else {
    [#tl("legendary-header-2014", ..args)#linebreak()]
  }
}
