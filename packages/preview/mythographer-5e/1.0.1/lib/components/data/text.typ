// Small text helpers for the texts generated from 5etools data. Require context.
#import "../../utils/lang.typ"

/// "evocation" -> "Evocation" (a string, to pass to a message).
#let cap(s) = if type(s) == str and s != "" { upper(s.first()) + s.slice(s.first().len()) } else { s }

/// "Every Word Capitalized", for 2024 English lines ("Wondrous Item, Rare
/// (Requires Attunement)"): the first letter of each word, after any leading
/// punctuation; short words stay lower case.
#let title-case(s) = s.split(" ").map(w => {
  let m = w.match(regex("^([^\p{L}]*)(\p{L}.*)$"))
  if m == none or m.captures.at(1).trim(regex("[^\p{L}]+$")) in ("of", "and", "or", "the", "a", "an", "by", "with") { w } else {
    // "two-handed" -> "Two-Handed"
    m.captures.at(0) + m.captures.at(1).split("-").map(cap).join("-")
  }
}).join(" ")

/// "a or b", "a, b, or c" in the current language (strings).
#let join-or(items) = if items.len() < 2 { items.join() } else { items.join(", ", last: lang.tr("list-or", n: items.len())) }

/// "a and b", "a, b, and c" in the current language (strings).
#let join-and(items) = if items.len() < 2 { items.join() } else { items.join(", ", last: lang.tr("list-and", n: items.len())) }
