// The line under the name: size, type and alignment, e.g.
// "Small humanoid (goblinoid), neutral evil" (2014) or
// "Small Humanoid (Goblinoid), Neutral Evil" (2024, title case).
#import "../../../utils/utils.typ": to-string
#import "size-type.typ": process-size-type
#import "alignment.typ": process-alignment

/// Title case for the type line ("Small Fey (Goblinoid)"); short words stay lowercase.
#let title-words(s) = s.split(" ").map(w => if w in ("of", "or", "and", "di", "o", "e", "de", "ou", "da") or w == "" { w } else { upper(w.first()) + w.slice(w.first().len()) }).join(" ")

/// Size and type, then alignment ("; " between them when the first part has
/// a comma). Requires context.
#let process-type-line(body, style: 2014) = {
  let st = process-size-type(body)
  if style == 2024 { st = if st == none { none } else { title-words(to-string(st)) } }
  let al = process-alignment(body)
  let sep = if to-string(st) != none and to-string(st).contains(",") { "; " } else { ", " }
  if st != none and al != none [#st#sep#al] else [#st#al]
}
