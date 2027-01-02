// 14/02/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// Possible `dex`, `con`, `int,` `wis`, `cha` data entries are as follows:
//
// dex/... : abilityScore

// Possible `abilityScore` data entries are as follows:
// int | none
// dict:
//    > special: string - required 

#let mod-value-plus(point) = {
  if point == none { return }

  if type(point) == dictionary {
    assert(point.keys().contains("special"))
    return point.special
  }

  // floor, not truncation: 9 -> -1, 7 -> -2
  let val = calc.floor((point - 10) / 2)
  let signed = if val >= 0 { "+" + str(val) } else { str(val) }

  // non-breaking space: "14 (+2)" never wraps in narrow columns
  let desc = str(point) + "\u{a0}(" + signed + ")"
  return desc
}

#let process-modifiers(body) = {
  return (
    mod-value-plus(body.str),
    mod-value-plus(body.dex),
    mod-value-plus(body.con),
    mod-value-plus(body.int),
    mod-value-plus(body.wis),
    mod-value-plus(body.cha),
  )
}
