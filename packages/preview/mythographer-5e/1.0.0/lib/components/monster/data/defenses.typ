// 30/10/26
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// Possible 'immune', 'resist', 'vulnerable' data entries are as follows:
//
// immune -> conditionImmunityArray
// immune -> damageImmunityArray
// resist -> damageResistArray
// vulnerable -> damageVulnerabilityArray
//
// conditionImmunityArray | damageResistArray | damageVulnerabilityArray <array>
//    > array
//       > dataCondition
//       > dict
//           > `special`: string - required
//       > dict
//           > `preNote`: string
//           > `immune` | `resist` | `vulnerable` : <array> - required
//           > `note`: string

#import "../utils.typ"
#import "enum.typ"
#import "../../../external.typ": get, transl
#import "../utils.typ": tl, tls

#let switch(call) = {
  // assert(call in ("con", "imm", "res", "vul"), "call must be either 'imm', 'res', or 'vul'")

  if call == "con" {
    return (
      bodyKey: "conditionImmune",
      internalKey: "immune",
      _enum: enum.data-condition,
      tKey: "data-condition",
    )
  }

  if call == "res" {
    return (
      bodyKey: "resist",
      internalKey: "resist",
      _enum: enum.data-damage-type,
      tKey: "damage-type",
    )
  }

  if call == "vul" {
    return (
      bodyKey: "vulnerable",
      internalKey: "vulnerable",
      _enum: enum.data-damage-type,
      tKey: "damage-type",
    )
  }

  if call == "imm" {
    return (
      bodyKey: "immune",
      internalKey: "immune",
      _enum: enum.data-damage-type,
      tKey: "damage-type",
    )
  }
}

/// Translates a damage type / condition when known (lowercase, as in the
/// 2014 Monster Manual); anything else is kept as written. Requires context.
#let word(tKey, w, _enum) = {
  if lower(w) in _enum { tls(tKey, t: lower(w), mode: str) } else { w }
}

/// - call (con, imm, res, vul): either "immune", "resist", or "vulnerable"
///
/// Plain entries are comma-separated ("cold, fire"); groups such as
/// `{resist: (..), note: "from nonmagical attacks"}` read as a sentence
/// ("bludgeoning, piercing, and slashing from nonmagical attacks") and are
/// separated from the rest by "; ". Requires context.
#let process(call, body, title: false) = {
  let (bodyKey, internalKey, _enum, tKey) = switch(call)

  if not body.keys().contains(bodyKey) { return }
  if body.at(bodyKey) == none { return }

  assert(type(body.at(bodyKey)) == array, message: "`" + bodyKey + "` must be an array")

  let plain = ()
  let groups = ()
  let amount = 0

  for _case in body.at(bodyKey) {
    if type(_case) == str {
      plain.push(word(tKey, _case, _enum))
      amount += 1
    } else if type(_case) == dictionary and "special" in _case {
      groups.push(_case.special)
      amount += 1
    } else if type(_case) == dictionary and (internalKey in _case or bodyKey in _case) {
      // the group's list is under `immune`/`resist`/`vulnerable`, or (condition
      // immunities) under `conditionImmune`
      let words = _case.at(internalKey, default: _case.at(bodyKey, default: ())).map(w => if type(w) == str { word(tKey, w, _enum) } else { w })
      if title { words = words.map(w => if type(w) == str and w != "" { upper(w.first()) + w.slice(w.first().len()) } else { w }) }
      let group = utils.join-and(words)
      if "preNote" in _case { group = _case.preNote + " " + group }
      if "note" in _case { group = group + " " + _case.note }
      groups.push(group)
      amount += words.len()
    } else {
      panic("unsupported `" + bodyKey + "` entry: " + repr(_case))
    }
  }

  if title {
    // 2024: "Poison; Poisoned", "Bludgeoning, Piercing, and Slashing"
    plain = plain.map(w => if type(w) == str and w != "" { upper(w.first()) + w.slice(w.first().len()) } else { w })
  }
  let parts = ()
  if plain.len() > 0 { parts.push(plain.join(", ")) }
  parts += groups
  if parts.len() == 0 { return }
  return (proc: parts.join("; "), amount: amount)
}

/// The 2024 Immunities line: damage immunities, then condition immunities
/// ("Poison; Poisoned, Charmed"), or none.
#let process-immunities-2024(body) = {
  let proc(x) = if x == none { none } else { x.proc }
  let dmg = proc(process("imm", body, title: true))
  let con = proc(process("con", body, title: true))
  if dmg != none and con != none [#dmg#"; "#con] else if dmg != none { dmg } else { con }
}
