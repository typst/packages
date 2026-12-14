// citeforge: everything in smooth-pandoc, plus control over each part of a
// citation. This file only wires the parts.
//
//   src/rules/  what citations mean; pure, imports nothing outward
//   src/typst/  markup, rendering and the plug into smooth-pandoc
//   src/csl/    building and changing CSL styles

#import "@preview/smooth-pandoc:0.1.0" as core
#import core: nocite
#import "src/rules/forms.typ": prefixes
#import "src/typst/markup.typ": shorthand
#import "src/typst/punctuation.typ": take-punctuation
#import "src/typst/extension.typ": extension-with
#import "src/typst/functions.typ": cite-bare, cite-genitive, cite-prose-genitive, cite-author-genitive, pc, pct, pc-bare, pc-possessive, pc-author, pc-year, item, pc-items, setup-genitives
#import "src/csl/tune.typ": tune

/// Setup: `#show: citeforge`. Use it instead of `smooth-pandoc`.
///
/// - `labels`: extra locator spellings.
/// - `forms`: your own prefixes, e.g. `(x: (key, text) => ..)`.
/// - `genitives`: possessive rules by language, `(lang: name => ..)`.
/// - `titles`: how `@a[title]` looks: auto (italic for whole works, quoted
///   otherwise), "italic", "quotes" or "plain".
/// - `punctuation`: where a comma or period typed after a quoted title goes:
///   auto (as the CSL file and language say; inside for American English),
///   "inside" or "outside".
/// - `empty`: what `@key[]` prints, as a form name: "a" for the author alone,
///   "y" for the year, "p" for author in text. Default: the plain citation.
/// - `bare`: "in-text" makes a bare `@key` read as in Pandoc; see smooth-pandoc.
#let citeforge(labels: (:), forms: (:), genitives: (:), titles: auto, punctuation: auto, bare: "parenthetical", empty: none, body) = {
  assert(
    empty == none or (empty in prefixes and empty != "only") or empty in forms,
    message: "citeforge: empty takes a form such as \"a\", \"y\" or \"p\", or one of your `forms:`",
  )
  assert(
    titles in (auto, "italic", "quotes", "plain"),
    message: "citeforge: titles takes auto, \"italic\", \"quotes\" or \"plain\"",
  )
  assert(
    punctuation in (auto, "inside", "outside"),
    message: "citeforge: punctuation takes auto, \"inside\" or \"outside\"",
  )
  let body = if punctuation == "outside" { body } else { take-punctuation(body, own: forms.keys()) }
  core.smooth-pandoc(labels: labels, extension: extension-with(genitives), bare: bare, {
    // Declared here so that it runs before the built-in syntax.
    show cite: it => shorthand(it, forms: forms, titles: titles, punctuation: punctuation)
    setup-genitives.update(genitives)
    // `@key[]` stands for `@key[<empty>:]`. Also runs before the built-in
    // syntax, where `@key[]` asks for the plain citation.
    show ref: it => if empty != none and it.element == none and it.supplement == [] {
      let supplement = if empty in forms { [#empty] } else { [#empty:] }
      cite(it.target, supplement: supplement)
    } else { it }
    body
  })
}
