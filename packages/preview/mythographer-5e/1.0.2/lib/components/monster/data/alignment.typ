// 14/02/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// Possible `alignment` data entries are as follows:
//
// array:
//    > alignmentEnum
//    > dict
//        > `alignment`: array: alignmentEnum - required
//        > `chance`: int
//        > `note`: string
//    > dict
//        > `special`: string - required

// Possible `alignmentEnum` data entries are:
// alignmentEnum

#import "../utils.typ": tl, tls

/// Translation is thought so that it looks up to the form of `Alignment` in the specified language.

#let law-order = ("L", "NX", "C")
#let moral-order = ("G", "NY", "E")

// Alignment from a list of codes, e.g. ("N", "E") -> "Neutral Evil".
#let alignment-of-codes(raw) = {
  let alignment = []

  if "U" in raw {
    alignment = tl("U")
  } else if "A" in raw {
    alignment = tl("A")
  } else {
    // split into the two axes
    let law = law-order.filter(t => t in raw)
    let moral = moral-order.filter(t => t in raw)

    // legacy "N": neutral on whichever axis is missing (or both)
    if "N" in raw {
      if law.len() == 0 and moral.len() > 0 { law = ("NX",) } else if moral.len() == 0 and law.len() > 0 {
        moral = ("NY",)
      } else if law.len() == 0 and moral.len() == 0 {
        law = ("NX",)
        moral = ("NY",)
      }
    }

    // an empty axis means "unrestricted"
    if law.len() == 0 { law = law-order }
    if moral.len() == 0 { moral = moral-order }

    let law-full = law.len() == 3
    let moral-full = moral.len() == 3

    if law-full and moral-full {
      alignment = tl("A")
    } else if law.len() == 1 and moral.len() == 1 {
      if law.at(0) == "NX" and moral.at(0) == "NY" {
        alignment = tl("N") // true neutral
      } else {
        alignment = [#tl(law.at(0)) #tl(moral.at(0))]
      }
    } else {
      // generic "any ..." case: key is the concatenated codes,
      // e.g. "CGNYE" = any chaotic, "LNXCNYE" = any non-good
      alignment = tl(law.join() + moral.join())
    }
  }
  alignment
}

// `alignment`: a list of codes, or a list of
//   {alignment: codes, chance: n} -> "Neutral Good (50%) or Neutral Evil (50%)"
//   {special: str}                -> the text as is
#let process-alignment(body) = {
  let raw = body.at("alignment", default: none)
  if raw == none { return }

  let alignment = if raw.any(a => type(a) == dictionary) {
    raw
      .map(a => {
        if type(a) == str {
          alignment-of-codes((a,))
        } else if "special" in a {
          a.special
        } else {
          let text = alignment-of-codes(a.alignment)
          if "chance" in a [#text (#a.chance%)] else { text }
        }
      })
      .join([ #tl("or") ])
  } else {
    alignment-of-codes(raw)
  }

  if "alignmentPrefix" in body {
    return [#body.alignmentPrefix #alignment]
  }
  return alignment
}
