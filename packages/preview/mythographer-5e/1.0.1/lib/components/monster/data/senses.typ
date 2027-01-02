// 14/02/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// Possible `senses` data entries are as follows:
//
// array: string
// none

#import "../../../external.typ": get, transl
#import "enum.typ"
#import "../utils.typ"
#import "../utils.typ": tl, tls

// - array: str, e.g. "darkvision 60 ft." (may contain {@sense ..} tags)
// - null
// `passive`: int | null
//
// As in the 2014 Monster Manual: the senses as written, then
// "passive Perception N". The leading sense name is translated when known.
// Requires context.
#let process-senses(body, style: 2014) = {
  let processed = ()

  let senses = body.at("senses", default: none)
  if senses != none {
    if type(senses) != array { panic("Senses have an unsupported data structure: " + str(type(senses))) }
    for sense in senses {
      if type(sense) != str { panic("Senses have an unsupported data structure: " + repr(sense)) }
      let (name, ..rest) = sense.split(" ")
      let was-capital = name != "" and name.first() != lower(name.first())
      if lower(name) in enum.senses {
        name = tls("senses", t: lower(name), mode: str)
        if style == 2024 or was-capital { name = upper(name.first()) + name.slice(name.first().len()) }
      }
      processed.push((name, ..rest).join(" "))
    }
  }

  // like 5etools: when missing, passive Perception is 10 + the Wisdom modifier
  let passive = body.at("passive", default: none)
  if passive == none and "passive" not in body and type(body.at("wis", default: none)) == int {
    passive = 10 + calc.floor((body.wis - 10) / 2)
  }
  if passive != none {
    let label = tls("senses", t: "passive")
    if style == 2024 { label = upper(label.first()) + label.slice(label.first().len()) }
    processed.push(label + " " + str(passive))
  }

  if processed.len() == 0 { return }
  if style == 2024 and passive != none and processed.len() > 1 {
    // 2024: "Darkvision 60 ft.; Passive Perception 9"
    return (proc: processed.slice(0, -1).join(", ") + "; " + processed.last(), amount: processed.len())
  }
  return (proc: processed.join(", "), amount: processed.len())
}
