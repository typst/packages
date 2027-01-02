// 14/02/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// Possible `cr` data entries are as follows:
//
// string
// dict:
//    > `cr`: string - required
//    > `lair`: string
//    > `coven`: string
//    > `xp`: int
//    > `xpLair`: int

#import "../../../external.typ": get, transl

#import "enum.typ"
#import "pb.typ": process-proficiency
#import "../utils.typ"
#import "../utils.typ": tl, tls

// XP with the language's thousands separator: 10000 -> "10,000" (en),
// "10.000" (it, pt). Requires context.
#let format-xp(n) = {
  let digits = str(n)
  let sep = tls("thousands-sep", mode: str)
  let groups = ()
  while digits.len() > 3 {
    groups.insert(0, digits.slice(digits.len() - 3))
    digits = digits.slice(0, digits.len() - 3)
  }
  groups.insert(0, digits)
  groups.join(sep)
}

#let challenge-to-xp(body) = {
  assert(enum.level-to-xp.keys().contains(body), message: "Invalid challenge rating: " + str(body))
  return enum.level-to-xp.at(body)
}

// CHALLENGE RATING
// required: cr
//
// str: "13"                          -> 13 (10,000 XP)
// dict:
//   cr: str, xp: int                 -> the given XP instead of the table's
//   lair: str / xpLair: int          -> 13 (10,000 XP, or 11,500 XP when encountered in its lair)
//   coven: str                       -> 5 (1,800 XP), or 7 (2,900 XP) when part of a coven
// Requires context.
#let process-cr(body) = {
  if not body.keys().contains("cr") { return }
  if body.cr == none { return }

  let xp-word = tl("xp")

  if type(body.cr) == str {
    return (proc: [#body.cr (#format-xp(challenge-to-xp(body.cr)) #xp-word)], amount: 1)
  }

  if type(body.cr) == dictionary {
    let cr = body.cr
    let xp = cr.at("xp", default: none)
    if xp == none { xp = challenge-to-xp(cr.cr) }

    let parts = ([#format-xp(xp) #xp-word],)
    let lair-xp = cr.at("xpLair", default: none)
    if lair-xp == none and "lair" in cr { lair-xp = challenge-to-xp(cr.lair) }
    if lair-xp != none {
      parts.push(tl("in-lair", experience: format-xp(lair-xp)))
    }

    let out = [#cr.cr (#parts.join(", "))]
    if "coven" in cr {
      out = [#out, #tl("coven", cr: cr.coven, exp: format-xp(challenge-to-xp(cr.coven)))]
    }
    return (proc: out, amount: 1)
  }

  panic("unsupported `cr`: " + repr(body.cr))
}

/// The 2024 CR line: "21 (XP 33,000, or 41,000 in lair; PB +7)", or
/// "— (PB equals your Proficiency Bonus)" without `cr`.
#let process-cr-2024(body) = {
  let cr = body.at("cr", default: none)
  let pb = process-proficiency(body)
  let pb = if pb == none { none } else { pb.proc }
  if cr == none { return [— #if pb != none [(#tls("proficiency-bonus") #pb)]] }
  let c = if type(cr) == dictionary { cr } else { (cr: cr) }
  let xp = c.at("xp", default: none)
  if xp == none and c.cr in enum.level-to-xp { xp = challenge-to-xp(c.cr) }
  let lair-xp = c.at("xpLair", default: none)
  if lair-xp == none and "lair" in c { lair-xp = challenge-to-xp(c.lair) }
  let xp-part = if xp == none { "" } else { tls("xp") + " " + format-xp(xp) }
  if lair-xp != none { xp-part += ", " + tls("in-lair-2024", xp: format-xp(lair-xp)) }
  let parts = (xp-part, if pb != none [#tls("proficiency-bonus") #pb]).filter(p => p != "" and p != none)
  [#c.cr #if parts.len() > 0 [(#parts.join("; "))]]
}
