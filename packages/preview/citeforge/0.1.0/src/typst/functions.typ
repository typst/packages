// The same citations as functions.

#import "@preview/smooth-pandoc:0.1.0" as core
#import core: syntax
#import "../rules/forms.typ": form-names
#import "extension.typ": extension-with

// The `genitives:` given at setup, so that the functions follow it too.
#let setup-genitives = state("citeforge:genitives", (:))
#let current() = extension-with(setup-genitives.get())

// Function forms, under the names citesugar users know. They need no setup
// rule.
#let sugared(prefix, key, supplement, style, genitives: (:)) = context {
  let body = if supplement == none { [#prefix:] } else { [#prefix:#supplement] }
  let parsed = syntax.parse-supplement(str(key), body, forms: form-names + ("p",))
  core.render(parsed.items, form: parsed.form, source: style, extension: extension-with(setup-genitives.get() + genitives))
}

/// A citation without its brackets, as `@key[b:]` writes it: Doe 1999.
///
/// - `key`: a label, such as `<doe99>`.
/// - `supplement`: what you would write in the brackets, such as `[p. 3]`.
/// - `style`: a CSL style; `auto` uses the bibliography's.
#let cite-bare(key, supplement: none, style: auto) = sugared("b", key, supplement, style)
/// A possessive citation.
///
/// - `key`: a label, such as `<doe99>`.
/// - `supplement`: what you would write in the brackets, such as `[p. 3]`.
///   The "author" form prints only the name and rejects other text.
/// - `style`: a CSL style; `auto` uses the bibliography's.
/// - `form`: "prose" gives Doe’s (1999), "author" gives Doe’s.
/// - `genitives`: possessive rules by language, added to the ones from setup.
#let cite-genitive(key, supplement: none, style: auto, form: "prose", genitives: (:)) = {
  assert(form in ("prose", "author"), message: "citeforge: cite-genitive takes form \"prose\" or \"author\"")
  sugared(if form == "prose" { "ps" } else { "s" }, key, supplement, style, genitives: genitives)
}
/// `cite-genitive` with `form: "prose"`: Doe’s (1999).
#let cite-prose-genitive = cite-genitive.with(form: "prose")
/// `cite-genitive` with `form: "author"`: Doe’s.
#let cite-author-genitive = cite-genitive.with(form: "author")

/// A bracketed Pandoc citation, as markup or a string:
/// `#pc[see @doe99, p. 3; also @smith04]` or `#pc("[-@doe99]")`. A string that
/// starts with `@` is read as author-in-text.
#let pc(input) = context core.run(input, extension: current())
/// An author-in-text citation, `#pct[@doe99 [p. 3]]`: Doe (1999, 3).
#let pct(input) = context core.run(input, in-text: true, extension: current())
/// `pc` without the brackets: `#pc-bare[@doe99, p. 3]` gives Doe 1999, 3.
#let pc-bare(input) = context core.run(input, in-text: false, form: "b", extension: current())
/// `pct` with a possessive name: `#pc-possessive[@doe99]` gives Doe’s (1999).
#let pc-possessive(input) = context core.run(input, in-text: true, form: "ps", extension: current())

#let alone(key, form) = [#h(0pt)#cite(label(core.keys-of((key,)).first()), form: form)#h(0pt)]

/// The author name or names alone. Takes a label or "key".
#let pc-author(key) = alone(key, "author")
/// The year alone. Takes a label or "key".
#let pc-year(key) = alone(key, "year")

/// Like `core.item`, plus `tune: tune(..)`.
#let item(key, tune: none, ..args) = {
  let work = core.item(key, ..args)
  if tune != none { work.options = tune.value.options }
  work
}

/// Citations built in code: `#pc-items(item(<doe99>, locator: 3), "smith04")`.
/// Each work is an `item(..)`, a key or a label. With `in-text: true` the first
/// author is printed in the running text.
#let pc-items(..works, in-text: false) = context core.pc-items(
  ..works.pos().map(w => if type(w) == dictionary { w } else { item(w) }),
  in-text: in-text,
  extension: current(),
)
