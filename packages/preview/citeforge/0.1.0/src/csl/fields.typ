// `@a[title]`, `@a[publisher]`: one value from the entry, on its own.
//
// Typst does not hand a package the bibliography's fields, so this goes through
// CSL: the document's style with its citation layout swapped for that value.
// Only what Typst passes on to CSL can be printed.

#import "@preview/smooth-pandoc:0.1.0": csl

#let element = csl.element

// BibTeX name (or CSL's own) to CSL variables, tried in order. Typst passes a
// school, institution or organization as `authority`.
#let variables = (
  publisher: ("publisher", "authority"), institution: ("authority", "publisher"),
  school: ("authority", "publisher"), organization: ("authority", "publisher"),
  address: "publisher-place", location: "publisher-place",
  journal: "container-title", journaltitle: "container-title",
  booktitle: "container-title",
  series: "collection-title",
  volume: "volume", number: ("number", "issue"), issue: ("issue", "number"), edition: "edition",
  chapter: "chapter-number", "page-range": "page",
  doi: "DOI", url: "URL", isbn: "ISBN", issn: "ISSN",
  note: "note", abstract: "abstract",
)

#let people = ("editor", "translator")

#let titles = ("title", "short-title", "shorttitle", "title-short")

#let names = titles + people + variables.keys()

// `look` is "italic", "quotes", "plain", or auto: italics for whole works and
// quotes for parts of one, as running text is usually written. The style's own
// title macros are not used, since they are written for the reference list.
#let title-parts(short, look, mark, inside) = {
  let attrs = (variable: "title")
  if short { attrs.insert("form", "short") }
  // Typst's CSL processor ignores `punctuation-in-quote`, so a mark that goes
  // inside is printed between the two quote terms.
  let shown(how) = if how == "quotes" and inside and mark != "" {
    element("group", children: (
      element("text", attrs: (term: "open-quote")),
      element("text", attrs: attrs),
      element("text", attrs: (value: mark)),
      element("text", attrs: (term: "close-quote")),
    ))
  } else {
    let text = element(
      "text",
      attrs: attrs + (italic: ("font-style": "italic"), quotes: (quotes: "true"), plain: (:)).at(how),
    )
    if mark == "" { return text }
    element("group", children: (text, element("text", attrs: (value: mark))))
  }
  if look != auto { return shown(look) }
  element("choose", children: (
    element(
      "if",
      attrs: (type: "book report thesis motion_picture song manuscript webpage", match: "any"),
      children: (shown("italic"),),
    ),
    element("else", children: (shown("quotes"),)),
  ))
}

#let wanted-node(name, look, mark, inside) = {
  if name in titles { return title-parts(name != "title", look, mark, inside) }
  let chain = if name in people { (name,) } else { variables.at(name) }
  if type(chain) == str { chain = (chain,) }
  let shown(variable) = if name in people {
    element("names", attrs: (variable: variable), children: (
      element("name", attrs: ("and": "text", delimiter: ", ")),
    ))
  } else {
    element("text", attrs: (variable: variable))
  }
  // Say so rather than print nothing when the entry has no such value.
  let branches = chain.enumerate().map(((i, variable)) => element(
    if i == 0 { "if" } else { "else-if" },
    attrs: (variable: variable),
    children: (shown(variable),),
  ))
  branches.push(element("else", children: (element("text", attrs: (value: "[no " + name + "]")),)))
  element("choose", children: branches)
}

// Whether commas and periods go inside quotes: what the style says for the
// language, else the usual rule, which is inside for American English only.
#let quotes-punctuation(root, lang) = {
  let (language, region) = lang
  let written = root.attrs.at("default-locale", default: none)
  if written != none {
    let pieces = written.split("-")
    (language, region) = (pieces.first(), pieces.at(1, default: none))
  }
  let full = if region == none { language } else { language + "-" + region }
  let says = none
  // The general locale first, so that the closer one wins.
  for wanted in (none, language, full) {
    for locale in csl.elements(root, "locale") {
      if locale.attrs.at("lang", default: locale.attrs.at("xml:lang", default: none)) != wanted { continue }
      for options in csl.elements(locale, "style-options") {
        says = options.attrs.at("punctuation-in-quote", default: says)
      }
    }
  }
  if says != none { return says == "true" }
  language == "en" and (region == none or upper(region) == "US")
}

/// A style whose citations print only `name`, in running text.
#let field-style(source, name, titles: auto, mark: "", inside: auto, lang: ("en", none)) = {
  let root = csl.load-style(source)
  assert(
    root != none,
    message: "citeforge: @key[" + name + "] needs the CSL file. Use `path(\"your-style.csl\")`.",
  )
  let inside = if inside == auto { quotes-punctuation(root, lang) } else { inside }
  let citation = element("citation", children: (
    element("layout", attrs: (delimiter: "; "), children: (wanted-node(name, titles, mark, inside),)),
  ))
  let children = root.children.map(c => {
    if type(c) == dictionary and c.tag == "citation" { citation } else { c }
  })
  // "in-text" keeps a note style from making a footnote of it.
  let style = element("style", attrs: root.attrs + (class: "in-text"), children: children)
  bytes(csl.serialize(style) + csl.derived-mark)
}
