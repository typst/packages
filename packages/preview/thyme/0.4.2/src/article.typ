// The head of an article: title, subtitle and the rows of properties.

#import "config.typ": config, tags-linked, use-slot
#import "labels.typ": ui-date, ui-label-all, ui-symbol, ui-wpm
#import "paths.typ": join-path, rel-href, tag-slug
#import "text.typ": estimate-reading-minutes, query-body-words

/// The properties an article can show, in their default order.
/// -> array
#let default-props = ("author", "monograph", "created", "modified", "words", "reading", "tags")

// The value of one property, or `none` when the article has none.
#let _value(key, a) = {
  let time(d, iso) = if iso != none {
    let shown = ui-date(d, iso, fmt: a.date-format, lang: a.langs.first())
    if target() == "html" { html.elem("time", attrs: (datetime: iso), shown) } else { shown }
  }
  let words() = query-body-words(a.meta.base-words, doc-el: a.doc)
  if key in ("author", "monograph") {
    a.at(key)
  } else if key == "created" {
    time(a.meta.created, a.meta.created-str)
  } else if key == "modified" {
    time(a.meta.modified, a.meta.modified-str)
  } else if key == "words" {
    context str(words())
  } else if key == "reading" {
    context {
      str(estimate-reading-minutes(words(), wpm: ui-wpm(a.meta)))
      " "
      ui-label-all("minutes", a.langs)
    }
  } else if key == "tags" and a.meta.tags.len() > 0 {
    let sym = ui-symbol("tag")
    if target() == "html" {
      let linked = a.path != none and tags-linked(a.meta.collection)
      for t in a.meta.tags.map(str) {
        if linked {
          let to = join-path(config("tags-dir", default: "tags"), tag-slug(t), "index.html")
          html.a(class: "prop-tag", href: rel-href(a.path, to), sym + t)
        } else {
          html.span(class: "prop-tag", sym + t)
        }
      }
    } else {
      a.meta.tags.map(t => sym + str(t)).join("  ")
    }
  }
}

/// The rows of properties of an article, as `(key:, label:, value:)`. `props` names them in
/// order; a dictionary `(key:, label:)` renames one, `(label:, value:)` adds one. Needs
/// `context`.
/// -> array
#let article-props(
  /// `meta` (the page record), `author`, `monograph`, `langs`, `path`, `doc`, `date-format`.
  /// -> dictionary
  a,
  /// -> array
  props: default-props,
) = {
  let rows = ()
  for p in props {
    let spec = if type(p) == str { (key: p) } else { p }
    let key = spec.at("key", default: none)
    if key == none and not ("label" in spec and "value" in spec) {
      panic("a property is a name, (key:, label:) or (label:, value:): " + repr(p))
    }
    if key != none and key not in default-props {
      panic("unknown property `" + key + "`; the properties are " + default-props.join(", "))
    }
    let value = if "value" in spec { spec.value } else { _value(key, a) }
    if value != none {
      rows.push((
        key: key,
        label: if "label" in spec { spec.label } else { ui-label-all(key, a.langs) },
        value: value,
      ))
    }
  }
  rows
}

#let _header(data) = html.header(class: "article-header", {
  html.h1(data.title)
  if data.subtitle != none { html.p(class: "article-subtitle", data.subtitle) }
  if data.props.len() > 0 {
    html.dl(class: "post-props", {
      for row in data.props {
        html.dt(row.label)
        html.dd(row.value)
      }
    })
  }
})

/// The head of an article in HTML (the slot `article-header`). Needs `context`.
/// -> content
#let article-header(
  /// `title`, `subtitle`, `props` (from `article-props`), `meta`, `langs`.
  /// -> dictionary
  data,
) = use-slot("article-header", data, _header)
