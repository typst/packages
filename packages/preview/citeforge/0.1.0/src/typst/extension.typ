// citeforge's plug into smooth-pandoc: applies the rules to the parsed works and
// hands the renderer styles and name decorations.

#import "@preview/smooth-pandoc:0.1.0" as core
#import core: csl
#import "../rules/forms.typ": prefixes, form-names
#import "../rules/names.typ": endings, capitalized
#import "../rules/works.typ": settle, pick, item-settings, citation-settings
#import "../csl/tune.typ": transform

// A name may be several pieces of text (small caps, a plain "and"), so each
// piece is counted to find the first and the last one.
#let pieces = counter("citeforge:name")
#let name-end = <citeforge:name-end>

#let each-piece(name, change) = {
  pieces.update(0)
  {
    show regex("(?s).*\\S"): it => {
      pieces.step()
      context change(it, pieces.get().first())
    }
    name
  }
  [#metadata(none)#name-end]
}

// The name rules work on text, so match it inside the rendered citation.
#let suffixing(ending) = name => each-piece(name, (it, at) => {
  let end = query(selector(name-end).after(here())).first().location()
  let added = if at == pieces.at(end).first() { ending(it.text.trim()) }
  if added == none { it } else { [#it#added] }
})

#let capital(name) = each-piece(name, (it, at) => {
  let word = if at == 1 { it.text.match(regex("^\\p{Ll}[\\p{L}’'-]*")) }
  if word == none { it } else { [#capitalized(word.text)#it.text.slice(word.end)] }
})

// The possessive for the document's language. Must be called in context.
#let possessive-of(genitives) = {
  let all = endings.pairs().map(p => (p.first(), suffixing(p.last()))).to-dict() + genitives
  all.at(text.lang, default: all.at("en"))
}

#let style-kind(source) = {
  let root = csl.load-style(source)
  assert(root != none, message: "citeforge: locator only needs the CSL file")
  csl.style-info(root)
}

// Called by the core with the parsed works before it renders them.
#let resolve(items, form, source, genitives: (:)) = {
  let items = items
  let wants-capital = type(form) == str and form.starts-with("cap-")
  if wants-capital { form = form.slice(4) }
  let form = prefixes.at(form, default: form)
  if form == "only" {
    items = items.map(item => item + (locator-only: true))
    form = "normal"
  }
  if form == "p" { form = "in-text" }
  let first = items.first()
  let text-after = (first.locator, first.prefix, first.suffix, first.at("tail", default: none))
  if form in ("a", "y", "as") {
    // These print one name or year, so anything else would be lost.
    assert(
      items.len() == 1 and text-after.all(v => v == none),
      message: "citeforge: this form prints only the name or year; drop the other text, or use `p:`",
    )
  }
  let hides-year = "year" in first.options.at("hide", default: ())
  if form == "a" or form == "y" or (
    // Author-date prose with the year hidden would leave empty parentheses.
    form in ("in-text", "ps") and items.len() == 1 and text-after.all(v => v == none) and hides-year
      and style-kind(source).by-author
  ) {
    let possessed = form == "ps"
    if form != "y" { form = "a" }
    let kind = if form == "a" { "author" } else { "year" }
    let alone = cite(label(items.first().key), form: kind)
    if wants-capital { alone = capital(alone) }
    if possessed { alone = possessive-of(genitives)(alone) }
    return (content: [#h(0pt)#alone#h(0pt)])
  }

  let items = items.map(item => settle(item, () => style-kind(source)))
  let changes = (:)
  for item in items { changes += pick(item.options, citation-settings) }
  let source = if changes.len() > 0 { transform(source, changes) } else { source }
  let items = items.map(item => {
    let own = pick(item.options, item-settings)
    if own.len() > 0 {
      item.insert("style", transform(source, own))
    } else if changes.len() > 0 {
      item.insert("style", source)
    }
    item.options = (:)
    item
  })

  let forms = (b: "bare", ps: "possessive", "as": "possessive-author")
  (
    items: items,
    source: source,
    form: forms.at(form, default: form),
    possessive: possessive-of(genitives),
    name: if wants-capital { capital },
  )
}

#let extension-with(genitives) = (forms: form-names, resolve: resolve.with(genitives: genitives))

#let extension = extension-with((:))
