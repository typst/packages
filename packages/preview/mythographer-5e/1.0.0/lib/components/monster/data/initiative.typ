// 30/12/2026
// Initiative (2024 statblocks), like 5etools Renderer.monster.getInitiativePart:
// `initiative`: int | {initiative: int} | {proficiency: 1|2, advantageMode: "adv"|"dis"}
// | missing (= Dexterity modifier). Shown as "+6 (16)": bonus and passive
// (10 + bonus, ±5 with advantage / disadvantage).

#import "enum.typ"

#let initiative-part(body) = {
  let ini = body.at("initiative", default: none)
  let dex = body.at("dex", default: none)
  let dex-mod = if type(dex) == int { calc.floor((dex - 10) / 2) } else { none }
  let bonus = if ini == none { dex-mod }
    else if type(ini) == int { ini }
    else if type(ini) == dictionary and type(ini.at("initiative", default: none)) == int { ini.initiative }
    else if type(ini) == dictionary and dex-mod != none {
      let cr = body.at("cr", default: none)
      let cr = if type(cr) == dictionary { cr.cr } else { cr }
      let pb = if cr != none and cr in enum.xp-proficiency { int(enum.xp-proficiency.at(cr).trim("+")) } else { 0 }
      dex-mod + ini.at("proficiency", default: 0) * pb
    } else { none }
  if bonus == none { return "—" }
  let mode = if type(ini) == dictionary { ini.at("advantageMode", default: none) } else { none }
  let passive = 10 + bonus + if mode == "adv" { 5 } else if mode == "dis" { -5 } else { 0 }
  (if bonus >= 0 { "+" } else { "" }) + str(bonus) + " (" + str(passive) + ")"
}
