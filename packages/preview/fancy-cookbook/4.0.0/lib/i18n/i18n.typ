#import "translations.typ": translations 

#let language-state = state("lang","en")

#let set-language(lang) = context {
  if lang != none {
    language-state.update(lang)
  } else {
    language-state.update(text.lang)
  }
}

// To merge the given dictionary with a custom one
#let update-translation(t) = context {
  let base = translations.get()
  let lang-key = t.keys().first()        
  let previous = base.at(lang-key, default: (:))  // find the language already given

  // Merge it with the custom values
  let merged-lang = previous + t.at(lang-key)

  // Merge the full dictionary and save it
  let merged = base
  merged.insert(lang-key, merged-lang)
  translations.update(merged)
}

// translate the labels with text.lang ("en" by default) must be called in a context function
#let translate(key) = {
  let lang = language-state.get()
  let dict = translations.get().at(lang, default: translations.get().at("en"))
  str(dict.at(key, default: key))
}

// Formats the number `n` with a numbering template of the translations, such as
// "p. {page}" or "{step}".
// - `{name}` is replaced by the number in Western Arabic digits: "p. {page}" -> "p. 12"
// - `{name:pattern}` formats the number with a Typst numbering pattern:
//   "{page:i}" -> "xii", "{page:١}" -> "١٢", "{page:一}" -> "十二"
// Everything else is displayed as is, so "page {page}" -> "page 12".
// `name` is "page" for page-numbering and page-ref-numbering, "step" for step-numbering.
#let numbering-placeholder(name) = regex("\\{" + name + "(?::([^}]+))?\\}")

#let format-numbering(template, name, n) = template.replace(
  numbering-placeholder(name),
  m => {
    let pattern = m.captures.at(0)
    if pattern == none { str(n) } else { numbering(pattern, n) }
  },
)
