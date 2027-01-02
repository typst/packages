#import "../external.typ"

#let supported-langs = ("en", "it", "pt")

/// The Fluent source of every supported language, read once.
#let ftl-sources = supported-langs.map(lang => (lang, read("../l10n/" + lang + ".ftl"))).to-dict()

#let unsupported(lang) = panic(
  "Unsupported language: "
    + repr(lang)
    + ". Supported languages are: "
    + supported-langs.map(repr).join(", "),
)

/// Registers the language in transl's state (used by `transl` without data,
/// e.g. in the monster renderer).
#let setup-transl-lang(lang) = {
  if lang in supported-langs {
    external.transl(data: ftl-sources.at(lang), lang: lang)
  } else {
    unsupported(lang)
  }
}

/// Translates `key` into the current `text.lang`, as a string. Requires
/// context (show rules and components already have it).
///
/// Faster than `transl(key)`: the Fluent source is passed directly instead of
/// being fetched from transl's state on every call, and the plugin call is
/// memoized, so each message is parsed once per language.
///
/// Example: `tr("component", t: "plur")`
#let tr(key, ..args) = {
  let lang = text.lang
  if lang not in ftl-sources { unsupported(lang) }
  // without Fluent's invisible bidi marks around placeables (no font has them)
  external.transl(key, data: ftl-sources.at(lang), to: lang, ..args.named()).replace(regex("[\u{2068}\u{2069}]"), "")
}
