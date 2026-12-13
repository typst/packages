// smooth-pandoc: Pandoc-style citations that follow the document's CSL style.

#import "src/parse.typ": parse
#import "src/render.typ": render, in-footnote, barrier, native
#import "src/locator.typ": default-labels
// For packages that build on this one.
#import "src/style.typ" as csl
#import "src/parse.typ" as syntax

#let labels-state = state("smooth-pandoc:labels", (:))

/// Setup: `#show: smooth-pandoc`.
///
/// - Extends native `@key[...]` and `#cite` with Pandoc's citation syntax.
/// - Lets citations inside your own footnotes behave as Pandoc does with note
///   styles (parenthesized, no nested footnote).
/// - `labels` adds locator spellings, e.g. `(labels: ("S.": "page"))`.
/// - `bare: "in-text"` makes a bare `@key` read as in Pandoc, "Doe (1999)";
///   `@key[]` is then the parenthetical form.
#let smooth-pandoc(labels: (:), extension: none, bare: "parenthetical", body) = {
  assert(
    bare in ("parenthetical", "in-text"),
    message: "smooth-pandoc: bare takes \"parenthetical\" or \"in-text\"",
  )
  // `@key` arrives as a reference to no element; `#cite` does not, so this
  // leaves explicit calls and figure or heading references alone.
  show ref: it => {
    if bare != "in-text" or it.element != none { it }
    else if it.supplement in (auto, none) { cite(it.target, supplement: [p:]) }
    else if it.supplement == [] { cite(it.target) }
    else { it }
  }
  show footnote.entry: it => {
    in-footnote.update(true)
    it
    in-footnote.update(false)
  }
  labels-state.update(labels)
  show cite: native.with(extra: labels, extension: extension)
  body
}

/// `pc` and `pct` with an extension applied. Used by superset packages.
#let run(input, in-text: auto, form: auto, extension: none) = context {
  let parsed = parse(input, in-text: in-text, extra: labels-state.get())
  let form = if form != auto { form } else if parsed.in-text { "in-text" } else { "normal" }
  render(parsed.items, form: form, extension: extension)
}

/// A bracketed Pandoc citation.
///
/// `#pc[see @doe99, p. 33; also @smith04, chap. 1]` or, with a string in full
/// Pandoc syntax, `#pc("[-@{key}, p. 3]")` / `#pc("@doe99 [p. 3]")`.
#let pc(input) = run(input)

/// An author-in-text citation: `#pct[@doe99 [p. 33]]` → Doe (1999, 33).
#let pct(input) = run(input, in-text: true)

/// One work for `pc-items`.
#let item(
  key,
  prefix: none,
  locator: none,
  label: "page",
  suffix: none,
  suppress-author: false,
) = {
  assert(
    label == none or label in default-labels,
    message: "smooth-pandoc: unknown locator label " + repr(label),
  )
  let locator = if type(locator) == int { str(locator) } else { locator }
  (
    key: if type(key) == std.label { str(key) } else { key },
    prefix: prefix,
    locator: locator,
    label: label,
    raw: locator,
    plural: type(locator) == str and locator.contains(regex("[-–—,&]")),
    suffix: suffix,
    suppress-author: suppress-author,
    locator-only: false,
    options: (:),
  )
}

/// The function form of `pc` and `pct`, for citations built in code.
/// Plain strings or labels are accepted in place of `item(..)`.
#let pc-items(..items, in-text: false, extension: none) = {
  let list = items.pos().map(i => if type(i) == dictionary { i } else { item(i) })
  assert(list.len() > 0, message: "smooth-pandoc: pc-items needs at least one work")
  render(list, form: if in-text { "in-text" } else { "normal" }, extension: extension)
}

#let keys-of(args) = {
  let keys = ()
  for arg in args {
    if type(arg) == str {
      keys.push(arg.trim("@", at: start))
    } else if type(arg) == std.label {
      keys.push(str(arg))
    } else {
      // Content such as `[@a @b]`.
      let found = if repr(arg.func()) == "sequence" { arg.children } else { (arg,) }
      for piece in found {
        if repr(piece.func()) == "ref" { keys.push(str(piece.target)) }
      }
    }
  }
  keys
}

/// List works in the bibliography without citing them: `#nocite[@a @b]`.
/// For Pandoc's `nocite: '@*'` use `#set bibliography(full: true)`.
#let nocite(..args) = {
  let keys = keys-of(args.pos())
  assert("*" not in keys, message: "smooth-pandoc: for @* use `#set bibliography(full: true)`")
  // No spacing around these: it would start a paragraph of its own.
  for key in keys {
    cite(std.label(key), form: none)
  }
}
