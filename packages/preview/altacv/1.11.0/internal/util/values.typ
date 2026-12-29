// Generic value helpers: presence checks, joins, grouping, rounding,
// label templates, URL encoding and content's plain text. Safe for every layer, components
// included; the dict readers are in `fields.typ`. `_present` is the
// canonical "is this field set" check.

// The three ways a field can be effectively absent.
#let _present(v) = v != none and v != "" and v != []

// The present parts (`_present`) joined by `sep`; `none` when no part
// is left, so callers can skip the whole line and an empty string
// never leaves a stray separator.
#let _join-present(parts, sep) = parts.filter(_present).join(sep)

// Stricter than `_present` where a plain string is required (PDF
// metadata, grouping keys).
#let _present-str(v) = type(v) == str and v != ""

// `{key}` label templates. One regex pass, so a substituted value
// containing `{…}` (e.g. a name) is never re-expanded. Unknown
// placeholders are rejected by `_validate-labels`.
#let _placeholder-re = regex("\{(\w+)\}")

// A language code as Typst's `text.lang` takes it: ISO 639, two or
// three lowercase letters.
#let _lang-re = regex("^[a-z]{2,3}$")
// A region as `text.region` takes it: ISO 3166-1 alpha-2, lowercase.
#let _region-re = regex("^[a-z]{2}$")

#let _fill-template(template, values) = template.replace(
  _placeholder-re,
  m => values.at(m.captures.first()),
)

// Per RFC 3986. Iterates UTF-8 bytes (not codepoints), so non-Latin
// locations like "Zürich" or "京都" round-trip through the maps URL.
#let _url-encode(s) = {
  let unreserved = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
  let hex = "0123456789ABCDEF"
  let out = ""
  for b in array(bytes(s)) {
    if b < 128 and str.from-unicode(b) in unreserved {
      out += str.from-unicode(b)
    } else {
      out += "%" + hex.at(int(b / 16)) + hex.at(int(calc.rem(b, 16)))
    }
  }
  out
}

// First-occurrence order (Typst dicts keep insertion order). Keys
// must be strings.
#let _group-by(items, key-of) = items.fold((:), (acc, item) => {
  let key = key-of(item)
  acc + ((key): acc.at(key, default: ()) + (item,))
})

// `table` with `f` applied to its value at `key` when that's of type
// `of` (`default` when `key` is absent); anything else, `table`
// included, passes through for validation to name.
#let _map-at(table, key, f, default: none, of: dictionary) = {
  let v = if type(table) == dictionary { table.at(key, default: default) }
  if type(v) != of { table } else { table + ((key): f(v)) }
}

#let _round-half(x) = calc.round(x * 2) / 2

// `https://jane.dev/` → `jane.dev`.
#let _display-url(url) = (
  url.replace(regex("^[a-zA-Z][a-zA-Z0-9+.-]*://"), "").trim("/", at: end)
)

// `overrides` merged into `base`, key by key where both hold a
// dictionary; any other value replaces the base's.
#let _deep-merge(base, overrides) = (
  base
    + overrides
      .pairs()
      .map(((k, v)) => (
        k,
        if type(v) == dictionary
          and type(base.at(k, default: none)) == dictionary {
          _deep-merge(base.at(k), v)
        } else {
          v
        },
      ))
      .to-dict()
)

// Content's text, as a string, for alt text and author matching
// (`none` stays `none`): `document.title` is content, `[Jane Doe]` set
// from a string. One case per kind of
// element, the first that matches returning.
#let _plain(it) = {
  if it == none or type(it) == str { return it }
  if it.has("text") { return _plain(it.text) }
  if it.has("children") { return it.children.map(_plain).join(default: "") }
  if it.has("body") { return _plain(it.body) }
  if it.func() == smartquote { return if it.double { "\"" } else { "'" } }
  if it.func() in ([ ].func(), linebreak) { return " " }
  // A gap (`h(0.3em)`, `h(1fr)`) reads as a space; a negative kern,
  // pulling its neighbours together, as nothing.
  if it.func() == h {
    let a = it.amount
    let gap = if type(a) == fraction {
      a > 0fr
    } else {
      let r = 0% + 0pt + a
      r.ratio > 0% or r.length.abs > 0pt or r.length.em > 0
    }
    return if gap { " " } else { "" }
  }
  ""
}
