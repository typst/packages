// Typst markup in, citation shorthand out. The only module that knows how the
// shorthands arrive as content.

#import "@preview/smooth-pandoc:0.1.0" as core
#import core: csl, syntax
#import "../rules/forms.typ": interpret, prefixes, removed
#import "../csl/fields.typ": field-style, names as field-names

#let parts-of(supplement) = {
  let parts = if supplement.has("children") { supplement.children } else { (supplement,) }
  parts.filter(p => not (p.has("text") and p.text == ""))
}

#let is-option(node) = (
  node.func() == metadata
    and type(node.value) == dictionary
    and node.value.at("kind", default: none) == "smooth-pandoc-option"
)

#let is-space(node) = repr(node.func()) == "space"

// Carries a comma or period from after a citation into it; see punctuation.typ.
#let punctuation-mark(mark) = metadata((kind: "citeforge:punctuation", mark: mark))

#let is-punctuation(node) = (
  node.func() == metadata
    and type(node.value) == dictionary
    and node.value.at("kind", default: none) == "citeforge:punctuation"
)

// Returns the mark, or "", and the supplement without it.
#let split-punctuation(supplement) = {
  let parts = parts-of(supplement)
  let marks = parts.filter(is-punctuation)
  if marks.len() == 0 { return ("", supplement) }
  (marks.first().value.mark, parts.filter(p => not is-punctuation(p)).join())
}

// `#tune(..)` may come before a shorthand. It is set aside while the shorthand
// is read and put back afterwards.
#let split-options(supplement) = {
  let parts = parts-of(supplement)
  // `#tune(..);` leaves no `;` behind: Typst reads it as the end of the code,
  // and the next work would be left as a stray reference.
  let after-option = false
  for part in parts {
    assert(
      not (after-option and part.func() == ref),
      message: "citeforge: put a space before `;` after #tune(..): Typst reads `);` as the end of the code",
    )
    if not is-space(part) { after-option = is-option(part) }
  }
  let options = parts.filter(is-option)
  let rest = parts.filter(p => not is-option(p))
  if options.len() > 0 {
    while rest.len() > 0 and is-space(rest.first()) { rest = rest.slice(1) }
  }
  (options, rest.join())
}

// The bracket as it was typed, as far as it starts with plain text. Typst turns
// a leading `'` into a smartquote and a lone `-` into an empty list item.
#let typed-start(supplement) = {
  let out = ""
  for part in if supplement == none { () } else { parts-of(supplement) } {
    if part.func() == smartquote and not part.at("double", default: true) {
      out += "'"
    } else if part.func() == list.item and part.body in ([], [ ]) {
      out += "-"
    } else if is-space(part) {
      out += " "
    } else if part.has("text") {
      out += part.text
    } else {
      // Anything else ends what can be a form.
      return out + "\u{0}"
    }
  }
  out
}

// The form written before quoted text: "" for none, or none when what is
// there is not a form.
#let form-before(before, own) = {
  let (text, _) = syntax.flatten(before, ())
  let text = text.trim()
  if text == "" { return "" }
  let found = text.match(regex("^(\\^?)\\s*([\\p{L}-]+)\\s*[:,]$"))
  if found != none {
    let (cap, name) = found.captures
    if name in own and cap == "" { return name }
    if name in prefixes and name != "only" { return if cap == "" { name } else { "cap-" + name } }
  }
  let meant = interpret(text, own: own)
  if meant != none and meant.kind != "field" and meant.rest == "" { meant.name }
}

// `@a["p. 3, but not 5"]`, or `@a[p: "..."]`: quoted text prints as typed.
// Returns the form and the quoted content, or none.
#let quoted(supplement, own) = {
  if supplement == none { return none }
  let parts = parts-of(supplement)
  let marks = parts.enumerate().filter(p => (
    p.last().func() == smartquote and p.last().at("double", default: true)
  )).map(p => p.first())
  if marks.len() != 2 or marks.last() != parts.len() - 1 { return none }
  let before = parts.slice(0, marks.first()).join()
  let form = if before == none { "" } else { form-before(before, own) }
  if form == none { return none }
  let inside = parts.slice(marks.first() + 1, marks.last()).join()
  // `context` keeps the text whole: the citation reader cannot look inside it,
  // so `;` and `@` in it stay as typed.
  (form: form, inside: [#context inside])
}

// One value of an entry, printed in the running text.
#let field-citation(it, name, titles, mark, punctuation) = context {
  let source = it.at("style", default: auto)
  if source == auto { source = csl.active-style() }
  let inside = if punctuation == auto { auto } else { punctuation == "inside" }
  let style = field-style(source, name, titles: titles, mark: mark, inside: inside, lang: (text.lang, text.region))
  [#h(0pt)#cite(it.key, style: style)#h(0pt)]
}

/// `show cite:` rule for the shorthands. `forms` are the writer's own
/// prefixes: `forms.name(key, text)`, where `text` is what follows.
#let shorthand(it, forms: (:), titles: auto, punctuation: auto) = {
  let supplement = it.at("supplement", default: none)
  if supplement in (none, auto) { return it }
  let (mark, supplement) = split-punctuation(supplement)
  let (options, bare) = split-options(supplement)
  let opts = options.join()
  let again(body) = cite(it.key, form: it.form, style: it.at("style", default: auto), supplement: body)

  let gone = removed(typed-start(bare), own: forms.keys())
  if gone != none {
    panic("citeforge: `[" + gone.old + "]` was removed; write `[" + gone.new + "]` instead")
  }

  let verbatim = quoted(bare, forms.keys())
  if verbatim != none {
    let (form, inside) = verbatim
    if form in forms { return (forms.at(form))(it.key, [#opts#inside]) }
    // `{}` ends the locator before it starts, so the rest is free text.
    let prefix = if form != "" { form + ":" }
    return again([#opts#prefix#"{}, "#inside])
  }
  let (text, atoms) = syntax.flatten(if bare == none { [] } else { bare }, ())
  let meant = interpret(text, own: forms.keys(), fields: field-names)
  if meant == none { return it }
  if meant.kind == "field" { return field-citation(it, meant.name, titles, mark, punctuation) }

  let rest = syntax.restore(meant.rest.trim(), atoms)
  if type(rest) == str { rest = [#rest] }
  if meant.kind == "own" { return (forms.at(meant.name))(it.key, [#opts#rest]) }
  // Rewrite to the colon spelling, which the citation rule reads.
  again([#opts#(meant.name):#rest])
}
