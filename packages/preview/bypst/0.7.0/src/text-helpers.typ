// ===================================================================
// BYPST — TEXT HELPERS (opt-in)
// Short names that could clash with a deck's own, so they are not part of
// the main export: #import text-helpers: * (or: small, t, ...)
// ===================================================================

#import "config.typ": font-em-huge, font-em-large, font-em-small, font-em-tiny

// -------------------------------------------------------------------
// Text Sizes
// -------------------------------------------------------------------

/// Render content at a smaller size (em-relative, scales with surrounding text)
#let small(body) = text(size: font-em-small * 1em)[#body]

/// Render content at the smallest size (em-relative)
#let tiny(body) = text(size: font-em-tiny * 1em)[#body]

/// Render content at a larger size (em-relative)
#let large(body) = text(size: font-em-large * 1em)[#body]

/// Render content at the largest size (em-relative)
#let huge(body) = text(size: font-em-huge * 1em)[#body]

// -------------------------------------------------------------------
// Inline Text
// -------------------------------------------------------------------

/// Right arrow for menu paths and "leads to": `_File_ #to _Save_`.
/// Typst markup has no `->` shorthand outside math.
#let to = sym.arrow.r

/// Monospace text that, unlike backtick `raw`, still takes markup (links,
/// emphasis). Uses the theme's code font and inline code size, set by a show
/// rule in `bips-theme()`, so it also works inside `context` (e.g. `#t[..]`).
/// Example: #mono[README.md]   #link("https://example.org")[#mono[example.org]]
#let mono(body) = [#text(body)<bypst-mono>]

/// Bilingual text: English first, German second. A missing German text renders
/// the English one highlighted, so gaps show up in the PDF. Languages other
/// than "de" get English, like the theme's chrome.
///
/// With `--input lang=..` the text is picked before layout, so `#pause` and
/// `#callout` work inside it and it can be the PDF title. Without the input it
/// follows `text.lang` (`bips-theme(lang:)`, `#set text(lang:)`) in `context`,
/// where neither works and the PDF title stays empty.
///
/// Example: #t[Results][Ergebnisse]
#let t(en, ..de) = {
  let de = de.pos().at(0, default: none)
  let pick(lang) = if lang != "de" { en } else if de == none {
    highlight(fill: red.lighten(70%), en)
  } else { de }
  let input = sys.inputs.at("lang", default: none)
  if input != none { pick(input) } else { context pick(text.lang) }
}

