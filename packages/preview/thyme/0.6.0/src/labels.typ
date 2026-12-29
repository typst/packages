// Every word and symbol that thyme writes itself: one dictionary per language, with
// `site(labels: ..., symbols: ..., dates: ...)` merged on top.

#import "text.typ": to-plain-text

/// The built-in labels per language. A language without an entry uses English.
/// -> dictionary
#let default-labels = (
  en: (
    home: "/..",
    author: "author",
    authors: "authors",
    monograph: "monograph",
    created: "created",
    modified: "modified",
    words: "words",
    reading: "reading",
    minutes: "min",
    tags: "tags",
    tags-title: "Tags",
    not-found-title: "404",
    not-found: "No such page.",
    backlinks: "Referenced by",
    older: "← older",
    newer: "newer →",
    note: "Note",
    tip: "Tip",
    warning: "Warning",
    important: "Important",
    definition: "Definition",
    theorem: "Theorem",
    lemma: "Lemma",
    proposition: "Proposition",
    corollary: "Corollary",
    example: "Example",
    recipe: "Recipe",
    remark: "Remark",
    proof: "Proof",
    untitled: "Untitled",
    source-title: "Typst source",
    aria-nav: "Site navigation",
    aria-post-nav: "Post navigation",
    aria-toc: "Table of contents",
    aria-language: "Language",
    aria-permalink: "Permalink to this section",
    aria-sidenote: "Toggle sidenote",
    aria-marginnote: "Toggle margin note",
  ),
  de: (
    author: "Autor",
    authors: "Autoren",
    monograph: "Monografie",
    created: "erstellt",
    modified: "geändert",
    words: "Wörter",
    reading: "Lesezeit",
    minutes: "Min.",
    tags: "Themen",
    tags-title: "Themen",
    not-found: "Diese Seite gibt es nicht.",
    backlinks: "Erwähnt in",
    older: "← älter",
    newer: "neuer →",
    note: "Hinweis",
    tip: "Tipp",
    warning: "Warnung",
    important: "Wichtig",
    definition: "Definition",
    theorem: "Satz",
    lemma: "Lemma",
    proposition: "Proposition",
    corollary: "Korollar",
    example: "Beispiel",
    recipe: "Rezept",
    remark: "Bemerkung",
    proof: "Beweis",
    untitled: "Ohne Titel",
    source-title: "Typst-Quelltext",
    aria-nav: "Seitennavigation",
    aria-post-nav: "Beitragsnavigation",
    aria-toc: "Inhaltsverzeichnis",
    aria-language: "Sprache",
    aria-permalink: "Link zu diesem Abschnitt",
    aria-sidenote: "Randnotiz ein- oder ausblenden:",
    aria-marginnote: "Randbemerkung ein- oder ausblenden:",
  ),
  fr: (
    author: "auteur",
    authors: "auteurs",
    monograph: "monographie",
    created: "créé",
    modified: "modifié",
    words: "mots",
    reading: "lecture",
    minutes: "min",
    tags: "thèmes",
    tags-title: "Thèmes",
    not-found: "Cette page n’existe pas.",
    backlinks: "Mentionné dans",
    older: "← précédent",
    newer: "suivant →",
    note: "Note",
    tip: "Astuce",
    warning: "Attention",
    important: "Important",
    definition: "Définition",
    theorem: "Théorème",
    lemma: "Lemme",
    proposition: "Proposition",
    corollary: "Corollaire",
    example: "Exemple",
    recipe: "Recette",
    remark: "Remarque",
    proof: "Démonstration",
    untitled: "Sans titre",
    source-title: "Source Typst",
    aria-nav: "Navigation du site",
    aria-post-nav: "Navigation entre articles",
    aria-toc: "Table des matières",
    aria-language: "Langue",
    aria-permalink: "Lien vers cette section",
    aria-sidenote: "Afficher ou masquer la note",
    aria-marginnote: "Afficher ou masquer la note marginale",
  ),
)

/// The built-in symbols.
/// -> dictionary
#let default-symbols = (
  permalink: "§",
  note: "[+]",
  tag: "#",
  separator: " - ",
  attribution: "- ",
  languages: "·",
)

// A dictionary of dictionaries is per language, anything else is for every language.
#let _for-lang(overrides, lang) = {
  if overrides == none { return (:) }
  let out = (:)
  for (k, v) in overrides {
    if type(v) != dictionary { out.insert(k, v) }
  }
  let base = lang.split("-").first()
  for code in (base, lang).dedup() {
    if type(overrides.at(code, default: none)) == dictionary { out += overrides.at(code) }
  }
  out
}

/// Fail on a key no label has, so that a misspelling does not pass silently.
#let check-labels(overrides) = {
  let check(d) = for k in d.keys() {
    if k not in default-labels.en {
      panic("unknown label `" + k + "`; the labels are " + default-labels.en.keys().join(", "))
    }
  }
  if overrides != none {
    for (k, v) in overrides {
      if type(v) == dictionary { check(v) } else { check(((k): v)) }
    }
  }
}

/// Fail on an unknown symbol.
#let check-symbols(overrides) = {
  if overrides != none {
    for k in overrides.keys() {
      if k not in default-symbols {
        panic("unknown symbol `" + k + "`; the symbols are " + default-symbols.keys().join(", "))
      }
    }
  }
}

/// All labels for one language, with overrides applied.
/// -> dictionary
#let resolve-labels(
  /// BCP-47 code; `de-CH` uses `de`, an unknown language uses English.
  /// -> str
  lang,
  /// `(author: "By")` for every language or `(de: (author: "Von"))` for one.
  /// -> dictionary | none
  overrides: none,
) = {
  let lang = lower(str(lang))
  (
    default-labels.en + default-labels.at(lang.split("-").first(), default: (:)) + _for-lang(overrides, lang)
  )
}

// `<site-config>` without importing the core (the core imports this module).
#let _config() = {
  let found = query(<site-config>)
  if found.len() > 0 { found.first().value } else { (:) }
}

/// One label in one language (`auto`: the text language here). Needs `context`.
/// -> str | content
#let ui-label(key, lang: auto) = {
  let code = if lang == auto { text.lang } else { lang }
  resolve-labels(code, overrides: _config().at("labels", default: none)).at(key)
}

/// One label as a plain string, for attributes. Needs `context`.
/// -> str
#let ui-string(key, lang: auto) = to-plain-text(ui-label(key, lang: lang))

/// One label on a page in several languages: every translation, switched with the page.
/// Needs `context`.
/// -> str | content
#let ui-label-all(key, langs) = {
  if langs.len() == 0 { return ui-label(key) }
  let all = langs.map(l => (l, ui-label(key, lang: l)))
  if all.map(p => p.at(1)).dedup().len() <= 1 or target() != "html" {
    all.first().at(1)
  } else {
    all.map(((l, t)) => html.span(class: "thyme-tr", lang: l, t)).join()
  }
}

/// One symbol. Needs `context`.
/// -> str | content
#let ui-symbol(key) = (default-symbols + _config().at("symbols", default: (:))).at(key)

/// The date as a reader sees it. Needs `context`.
/// -> str | content | none
#let ui-date(
  /// The date.
  /// -> datetime | str | none
  d,
  /// The ISO form, shown when there is nothing to format.
  /// -> str | none
  iso,
  /// `auto` (ISO), a `datetime.display` pattern, `(de: "...", en: "...")` by language, or
  /// a function `(date, lang) => content`.
  /// -> auto | str | dictionary | function
  fmt: auto,
  /// Language for a dictionary or a function.
  /// -> auto | str
  lang: auto,
) = {
  if d == none { return iso }
  let fmt = if fmt == auto { _config().at("dates", default: auto) } else { fmt }
  let code = if lang == auto { text.lang } else { lang }
  let fmt = if type(fmt) == dictionary {
    fmt.at(code, default: fmt.at(code.split("-").first(), default: auto))
  } else { fmt }
  if type(fmt) == function {
    fmt(d, code)
  } else if fmt == auto or type(d) != datetime {
    iso
  } else {
    d.display(fmt)
  }
}

/// Reading speed of a page record: its own, else the site's, else 200. Needs `context`.
/// -> int
#let ui-wpm(meta) = {
  let own = meta.at("wpm", default: auto)
  if own != auto { own } else { _config().at("wpm", default: 200) }
}
