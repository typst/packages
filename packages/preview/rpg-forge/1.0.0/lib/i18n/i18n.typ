#import "translations.typ": translations

#let language-state = state("rpg-forge-lang", "en")

// Uses `lang` when given, otherwise the current `text.lang`.
#let set-language(lang) = context {
  language-state.update(if lang != none { lang } else { text.lang })
}

// Merges custom labels into the translations, e.g.
//   update-translation((fr: (npc: "Personnage non joueur")))
// Several languages can be given at once; a new language code adds a language.
#let update-translation(custom) = context {
  let merged = translations.get()
  for (lang, words) in custom {
    merged.insert(lang, merged.at(lang, default: (:)) + words)
  }
  translations.update(merged)
}

// Returns the label of `key` in the current language, falling back to English,
// then to the key itself. Must be called inside a `context`.
#let translate(key) = {
  let all = translations.get()
  let dict = all.at(language-state.get(), default: all.at("en"))
  str(dict.at(key, default: all.at("en").at(key, default: key)))
}

// Formats the number `n` with a numbering template of the translations.
// - `{name}` is replaced by the number in Western Arabic digits: "p. {page}" -> "p. 12"
// - `{name:pattern}` uses a Typst numbering pattern: "{page:i}" -> "xii", "{page:١}" -> "١٢"
// Everything else is displayed as is.
#let numbering-placeholder(name) = regex("\\{" + name + "(?::([^}]+))?\\}")

#let format-numbering(template, name, n) = template.replace(
  numbering-placeholder(name),
  m => {
    let pattern = m.captures.at(0)
    if pattern == none { str(n) } else { numbering(pattern, n) }
  },
)
