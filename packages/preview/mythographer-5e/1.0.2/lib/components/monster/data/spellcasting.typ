// 14/02/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/entry.json
// Possible `spellcasting` data entries are as follows:
//
// array:
//   > dict:
//      > name: str -- required
//      > type: str -- required
//      > headerEntries: array: str
//      > constant: _arrayOfSpell
//      > will: _arrayOfSpell
//      > ritual: _arrayOfSpell
//      > rest: entrySpellcasting_frequency
//      > restLong: entrySpellcasting_frequency
//      > daily: entrySpellcasting_frequency
//      > weekly: entrySpellcasting_frequency
//      > monthly: entrySpellcasting_frequency
//      > yearly: entrySpellcasting_frequency
//      > charges: entrySpellcasting_frequency
//      > recharge: entrySpellcasting_recharge
//      > legendary: entrySpellcasting_frequency
//      > spells: dict:
//      >    > `0` (cantrips) array: str
//      >    > others: entrySpellcasting_level1to9
//      > footerEntries: array: str


// _arrayOfSpell
// array:
//    > str
//    > dict:
//        > `entry`: str -- required
//        > `hidden`: bool -- required


// entrySpellcasting_frequency
// dict:
//    "1", "2", ... "9", "1e", ..., "9e": _arrayOfSpell


// entrySpellcasting_recharge
// dict:
//    "1", ..., "6": _arrayOfSpell

// entrySpellcasting_level1to9
// dict:
//    > `lower`: int
//    > `slots`: int
//    > `spells`: array: string - required

////////////////////////////////////////////////////////////////////////////////////////////

#import "../../../external.typ": get, transl
#import "tags.typ" as regex
#import "../utils.typ": tl, tls


// _arrayOfSpell
#let array-of-spell(body) = {
  assert(type(body) == array, message: "`array-of-spell` - only `array` is supported.")

  // Map the array of "anything" to content. Comma separated.
  // `{entry, hidden: true}` spells are not listed in the statblock
  let body = body.filter(entry => not (type(entry) == dictionary and entry.at("hidden", default: false) == true))
  let mapped-spells = body.map(entry => {
    assert(
      type(entry) == str or type(entry) == dictionary,
      message: "`array-of-spell` - Spell entries can be either `str` or `dict`.",
    )

    if type(entry) == str {
      [#entry]
    } else if type(entry) == dictionary {
      assert(
        entry.keys().contains("entry") and entry.keys().contains("hidden"),
        message: "`array-of-spell` -Spell dict entries require both `entry` and `hidden` keys to be present. ",
      )

      [#entry.entry]
    }
  })

  return mapped-spells.join(", ")
}

/// 2024 labels are title case: "At Will", "1/Day Each".
#let title-case(s) = s.split(" ").map(w => if w == "" { w } else { upper(w.first()) + w.slice(w.first().len()) }).join(" ")

#let show-base-array-of-spell(key, body, title: false) = {
  let key = if title { title-case(tls("spell-type", t: key)) } else { tl("spell-type", t: key) }
  return [#strong(key): #array-of-spell(body)#linebreak()]
}

// entrySpellcasting_frequency
// Note: "x" means x/<frequency>, while "xe" means x/<frequency> each (e.g. "3e" under `daily` -> "3/day each")
// `frequency` is the parent key: rest, restLong, daily, weekly, monthly, yearly, charges, legendary
#let entry-spellcasting-frequency(frequency, body, title: false) = {
  assert(type(body) == dictionary, message: "`entry-spellcasting-frequency` - only `dict` is supported.")

  // `regex` is shadowed by the tags.typ module, imported as `regex`, so check against the key list
  let valid-keys = range(1, 10).map(str) + range(1, 10).map(n => str(n) + "e")

  let spells = ()
  for (key, value) in body.pairs() {
    // a group emptied by `_copy` (removeSpells) isn't shown
    if value.len() == 0 { continue }
    assert(
      key in valid-keys,
      message: "`entry-spellcasting-frequency` - invalid key `" + key + "`, expected 1-9 or 1e-9e.",
    )

    let each = key.ends-with("e")
    let n = int(key.trim("e"))
    let label = tls(if each { "spell-frequency-each" } else { "spell-frequency" }, t: frequency, n: n)
    if title { label = title-case(label) }
    spells.push([#label: #array-of-spell(value)#linebreak()])
  }

  return [#spells.join("")]
}


// entrySpellcasting_recharge
// "5" -> "Recharge 5-6", "6" -> "Recharge 6" (same format as `{@recharge}` in tags.typ)
#let entry-spellcasting-recharge(body) = {
  assert(type(body) == dictionary, message: "`entry-spellcasting-recharge` - only `dict` is supported.")

  let spells = ()
  for (key, value) in body.pairs() {
    assert(
      key in ("1", "2", "3", "4", "5", "6"),
      message: "`entry-spellcasting-recharge` - invalid key `" + key + "`, expected 1-6.",
    )

    let span = if key == "6" { "6" } else { key + "-6" }
    spells.push([#tl("recharge") #span: #array-of-spell(value)#linebreak()])
  }

  return [#spells.join("")]
}


// entrySpellcasting_level1to9
#let entry-spellcasting-level1to9(body) = {
  let spells = ()
  let keys = body.keys()

  for (name, value) in body {
    let iter-spells = emph(value.spells.join(", "))

    if name == "0" {
      // Cantrips
      spells.push([#strong[#tl("cantrips"):] #iter-spells])
    } else {
      // Spells
      let n = int(name)
      let slots = value.at("slots", default: none)
      let lower = value.at("lower", default: none)
      if lower != none and slots != none {
        // warlock-style: "1st–5th level (3 5th-level slots)"
        let ordinal(k) = tls("ordinal", n: k, mode: str)
        spells.push(
          [#strong[#tl("spell-level-range", lower: ordinal(lower), upper: ordinal(n), slots: slots)]: #iter-spells],
        )
      } else if slots != none {
        let t = if slots == 1 { "sing" } else { "plur" }
        spells.push(
          [#strong[#tl("level", n: n) (#slots #tl("slot", t: t))]: #iter-spells],
        )
      } else {
        spells.push([#tl("level", n: n): #iter-spells])
      }
    }
  }

  return spells.join([#linebreak()])
}


/// The spellcasting blocks shown in `section`: "trait" (also blocks without
/// `displayAs`), "action", "bonus", "reaction" or "legendary" (5etools
/// CHILD_PROPS__SPELLCASTING_DISPLAY_AS; 2024 monsters cast as actions).
#let process-spells(body, section: "trait", style: 2014) = {
  let title = style == 2024
  if not body.keys().contains("spellcasting") { return }
  if body.spellcasting == none { return }
  assert(type(body.spellcasting) == array, message: "Spellcasting can be only `array`.")

  let spellcasting = body.spellcasting.filter(b => b.at("displayAs", default: "trait") == section)
  if spellcasting.len() == 0 { return }

  let spells = ()
  for spell-block in spellcasting {
    let current-spell = ()
    let keys = spell-block.keys()

    // `type` ("spellcasting") is a marker only: blocks added by `_copy` mods or
    // templates often leave it out, and 5etools renders them anyway
    assert(keys.contains("name"), message: "spellcasting blocks need a `name`: " + repr(spell-block))

    // name, header
    current-spell.push([==== #spell-block.name ])
    if keys.contains("headerEntries") {
      current-spell.push([#spell-block.headerEntries.join(" ")#linebreak()#v(4pt)])
    } else { current-spell.push([#linebreak()]) }

    // groups listed in `hidden` are not shown (their spells are already named
    // in the header text, e.g. mephits)
    let hidden = spell-block.at("hidden", default: ())
    let keys = keys.filter(k => k not in hidden)

    // _arrayOfSpell
    if keys.contains("constant") { current-spell.push(show-base-array-of-spell("constant", spell-block.constant, title: title)) }
    if keys.contains("will") { current-spell.push(show-base-array-of-spell("will", spell-block.will, title: title)) }
    if keys.contains("ritual") { current-spell.push(show-base-array-of-spell("ritual", spell-block.ritual, title: title)) }

    // entrySpellcasting_frequency + recharge
    if keys.contains("rest") { current-spell.push(entry-spellcasting-frequency("rest", spell-block.rest, title: title)) }
    if keys.contains("restLong") { current-spell.push(entry-spellcasting-frequency("restLong", spell-block.restLong, title: title)) }
    if keys.contains("daily") { current-spell.push(entry-spellcasting-frequency("daily", spell-block.daily, title: title)) }
    if keys.contains("weekly") { current-spell.push(entry-spellcasting-frequency("weekly", spell-block.weekly, title: title)) }
    if keys.contains("monthly") { current-spell.push(entry-spellcasting-frequency("monthly", spell-block.monthly, title: title)) }
    if keys.contains("yearly") { current-spell.push(entry-spellcasting-frequency("yearly", spell-block.yearly, title: title)) }
    if keys.contains("charges") { current-spell.push(entry-spellcasting-frequency("charges", spell-block.charges, title: title)) }
    if keys.contains("recharge") { current-spell.push(entry-spellcasting-recharge(spell-block.recharge)) }
    if keys.contains("legendary") {
      current-spell.push(entry-spellcasting-frequency("legendary", spell-block.legendary, title: title))
    }

    // spells
    if keys.contains("spells") { current-spell.push(entry-spellcasting-level1to9(spell-block.spells)) }

    if keys.contains("footerEntries") {
      current-spell.push([#spell-block.footerEntries.join(" ")#linebreak()])
    }

    current-spell.push([#v(0pt)])
    current-spell = current-spell.join("")
    spells.push(current-spell)
  }

  return spells.join()
}
