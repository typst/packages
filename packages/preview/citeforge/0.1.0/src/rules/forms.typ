// What the start of a bracket means. Pure: text in, decision out.

// Every prefix, short or spelled out, and what it stands for.
#let prefixes = (
  p: "p", prose: "p",
  ps: "ps", possessive: "ps",
  s: "as", "possessive-author": "as",
  a: "a", author: "a",
  y: "y", year: "y",
  b: "b", bare: "b",
  only: "only",
)

// The forms that print a name at the front, so `^` can capitalize it.
#let capitalizable = prefixes.pairs().filter(p => p.last() in ("p", "ps", "as", "a")).map(p => p.first())

// Every prefix the citation reader must accept, `^` ones as `cap-`.
#let form-names = prefixes.keys().filter(name => name != "p") + capitalizable.map(name => "cap-" + name)

#let named = regex("^\\s*([\\p{L}][\\p{L}\\p{N}-]*)\\s*(:|,|$)\\s*")

// Spellings that used to be forms. Left alone they would print as text inside
// the citation, so they are named instead.
#let removed-spelling = regex("^(\\^?)(-$|['’]s(?:$|[^\\p{L}\\p{N}])|as\\s*(?:$|[:,]))")

/// The removed form a bracket uses and what to write instead, or none.
/// `own` lists the writer's prefixes, which win.
#let removed(text, own: ()) = {
  let found = text.trim().match(removed-spelling)
  if found == none { return none }
  let (cap, word) = found.captures
  let (old, new) = if word == "-" { ("-", "a") } else if word.starts-with("as") { ("as", "s") } else { ("'s", "ps") }
  if old == "as" and "as" in own { return none }
  (old: cap + old, new: cap + new)
}

/// Reads a bracket's text. Returns none to leave the citation alone, or
/// - (kind: "spell", name, rest): a shorthand, to be read again as `name:rest`,
/// - (kind: "own", name, rest): one of the writer's own prefixes,
/// - (kind: "field", name): one value from the entry.
///
/// `own` and `fields` list the writer's prefixes and the printable fields.
#let interpret(text, own: (), fields: ()) = {
  let spell(name, rest) = (kind: "spell", name: name, rest: rest)
  let text = text.trim()

  if text.starts-with("^") {
    let after = text.slice(1).trim()
    let found = after.match(named)
    if found == none or found.captures.first() not in capitalizable { return none }
    return spell("cap-" + found.captures.first(), after.slice(found.end))
  }

  let found = text.match(named)
  if found == none { return none }
  let (name, mark) = found.captures
  let rest = text.slice(found.end)
  if name in own { return (kind: "own", name: name, rest: rest) }
  // A colon spelling is read by the citation rule itself.
  if mark == ":" { return none }
  // `only` means nothing without a locator, so bare it is no form.
  if name in prefixes and name != "only" { return spell(name, rest) }
  if mark == "" and name in fields { return (kind: "field", name: name) }
  none
}
