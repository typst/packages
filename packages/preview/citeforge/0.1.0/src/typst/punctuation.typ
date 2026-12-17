// A comma or period typed after `@key[title]` is handed to that citation, so
// that the style can print it inside the closing quote. Typst shows a citation
// no text after it, so the document is read before it is rendered.

#import "@preview/smooth-pandoc:0.1.0" as core
#import core: syntax
#import "../rules/forms.typ": interpret
#import "../csl/fields.typ": names as field-names, titles
#import "markup.typ": split-options, punctuation-mark

#let styled = text(red)[].func()
#let sequence = [a #[b]].func()

// Containers whose one content field may hold a citation.
#let containers = (
  heading, emph, strong, quote, footnote, list.item, enum.item, par,
).map(f => (f, "body")) + ((terms.item, "description"),)

#let asks-title(node, own) = {
  if node.func() not in (ref, cite) { return false }
  let supplement = node.at("supplement", default: none)
  if supplement in (none, auto) { return false }
  let (_, bare) = split-options(supplement)
  if bare == none { return false }
  let (text, _) = syntax.flatten(bare, ())
  let meant = interpret(text, own: own, fields: field-names)
  meant != none and meant.kind == "field" and meant.name in titles
}

// The comma or period that starts `node`, or none. "..." is left alone.
#let leading(node) = {
  if node == none or not node.has("text") or type(node.text) != str { return none }
  let found = node.text.match(regex("^[,.]"))
  if found != none and not node.text.starts-with("..") { found.text }
}

#let marked(node, mark) = {
  let fields = node.fields()
  let supplement = [#fields.remove("supplement")#punctuation-mark(mark)]
  let _ = fields.remove("element", default: none)
  let _ = fields.remove("citation", default: none)
  let label = fields.remove("label", default: none)
  let target = if node.func() == ref { fields.remove("target") } else { fields.remove("key") }
  (node.func())(target, ..fields, supplement: supplement)
}

// Returns the new content, or none when nothing in it moves, so that anything
// untouched stays exactly the element that was written.
#let rewrite(body, own) = {
  if body.func() == sequence {
    let parts = body.children
    let changed = false
    let i = 0
    while i < parts.len() {
      let part = parts.at(i)
      let mark = if asks-title(part, own) { leading(parts.at(i + 1, default: none)) }
      if mark != none {
        parts.at(i) = marked(part, mark)
        parts.at(i + 1) = text(parts.at(i + 1).text.slice(mark.len()))
        changed = true
        i += 2
        continue
      }
      let new = rewrite(part, own)
      if new != none {
        parts.at(i) = new
        changed = true
      }
      i += 1
    }
    return if changed { parts.join() }
  }
  if body.func() == styled {
    let new = rewrite(body.child, own)
    return if new != none { styled(new, body.styles) }
  }
  let found = containers.find(c => c.first() == body.func())
  if found == none { return none }
  let name = found.last()
  let fields = body.fields()
  let new = rewrite(fields.remove(name), own)
  if new == none { return none }
  let label = fields.remove("label", default: none)
  let out = if body.func() == terms.item {
    terms.item(fields.term, new)
  } else {
    (body.func())(..fields, new)
  }
  if label == none { out } else { [#out#label] }
}

/// The document with that punctuation moved into the title citations. `own`
/// lists the writer's prefixes, which are not titles.
#let take-punctuation(body, own: ()) = {
  let new = rewrite(body, own)
  if new == none { body } else { new }
}
