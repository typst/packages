#import "../../external.typ": transl
#import "../../external.typ": get

// Fluent wraps every interpolated value in invisible bidi isolation marks
// (U+2068 / U+2069). The fonts have no glyph for them, so they trigger a font
// fallback (and its line metrics) wherever they end up: strip them here.
#let no-bidi(s) = s.replace(regex("[\u{2068}\u{2069}]"), "")

/// `transl` as a string, without bidi marks. Requires context.
#let tls(key, ..args) = {
  let named = args.named()
  let _ = named.remove("mode", default: none)
  no-bidi(get.text(transl(key, ..args.pos(), ..named, mode: str)))
}

/// `transl` as content, without bidi marks. Usable anywhere.
#let tl(key, ..args) = context tls(key, ..args)
// #import "@preview/t4t:0.4.2": get // use get.text[stuff]

/// Uppercases the first character. Slices by grapheme, not by byte, so
/// translations starting with "á", "é", ... don't crash.
#let capitalize(body) = {
  if type(body) != str or body == "" { return body }
  let first = body.first()
  [#upper(first)#body.slice(first.len())]
}

/// Joins items with "or": "a or b", "a, b, or c" (en) / "a o b", "a, b o c"
/// (it). Requires context.
#let join-or(items) = {
  if items.len() < 2 { return items.join() }
  let last = get.text(transl("list-or", n: items.len(), mode: str))
  items.join(", ", last: last)
}

/// Joins items as a sentence list in the current language:
/// "a and b", "a, b, and c" (en) / "a e b", "a, b e c" (it, pt). Requires context.
#let join-and(items) = {
  if items.len() < 2 { return items.join() }
  let last = get.text(transl("list-and", n: items.len(), mode: str))
  items.join(", ", last: last)
}

#let tr-wrap(word, t, comparison-list) = {
  if lower(word) in comparison-list {
    return [#transl(word, t: t)]
  }
  return [#capitalize(word)]
}

#let translate-top-level-word-if-possible(word, comparison-list) = {
  if word in comparison-list {
    return capitalize(get.text(transl(word, mode: str)))
  }

  return capitalize(word)
}

