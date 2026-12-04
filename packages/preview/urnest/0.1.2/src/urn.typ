// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Niko Savola, https://github.com/nikosavola/urnest
// Typst's bibliography engine drops a BibTeX `urn` field, so `urn-bibliography` rewrites it into a
// `url` that points at a resolver, and `urn-links` shows such links as the URN instead of the URL.

/// National Bibliography Number resolvers by country code. Other NBNs use `general-resolver`.
#let nbn-resolvers = (
  at: "https://resolver.obvsg.at/",
  cz: "https://resolver.nkp.cz/web/",
  fi: "https://urn.fi/",
  hr: "https://urn.nsk.hr/",
  hu: "https://nbn.urn.hu/resolver/",
  it: "https://nbn.depositolegale.it/",
  nl: "https://www.persistent-identifier.nl/",
  no: "https://urn.nb.no/",
  se: "https://urn.kb.se/",
  si: "https://nbn.si/",
)
#let general-resolver = "https://nbn-resolving.org/"

#let https-lower(url) = lower(url.trim()).replace(regex("^http://"), "https://")

#let resolver-prefixes = (general-resolver, ..nbn-resolvers.values()).map(https-lower)

// Name characters of RFC 8141: unreserved, sub-delims, ":", "@", "/" and percent-encoded bytes.
#let nss = "(?:[A-Za-z0-9\\-._~!$&'()*+,;=:@/]|%[0-9A-Fa-f]{2})+"
#let nbn = regex("(?i)^urn:nbn:([a-z]+)[:-]" + nss + "$")

/// The resolver link for a URN such as `URN:NBN:fi:aalto-202305213270`, or `none` when it is not a
/// well-formed NBN.
#let resolve-urn(raw) = {
  let m = raw.trim().match(nbn)
  if m == none { return none }
  nbn-resolvers.at(lower(m.captures.first()), default: general-resolver) + raw.trim()
}

/// The `URN:NBN:..` part of a resolver link, or `none` for any other link.
#let urn-of-link(dest) = {
  if type(dest) != str { return none }
  let url = https-lower(dest)
  if not resolver-prefixes.any(p => url.starts-with(p)) { return none }
  let m = dest.match(regex("(?i)urn:nbn:[^\\s?#]+"))
  if m == none { none } else { m.text }
}

/// Show links to a URN resolver as the URN itself: `#show: urn-links`. Links with their own text
/// stay as they are.
#let urn-links(body) = {
  show link: it => {
    let urn = urn-of-link(it.dest)
    let bare = it.body.has("text") and it.body.text == it.dest
    if urn == none or not bare { it } else { link(it.dest, urn) }
  }
  body
}

// A BibTeX field value: braces (up to three levels), quotes, or a bare word.
#let field-value = (
  "(\\{(?:[^{}]|\\{(?:[^{}]|\\{[^{}]*\\})*\\})*\\}|\"[^\"]*\"|[^,\\s}{\"]+)"
)

// Matches `name = value,` after a line start, comma or brace. Group 1 is what precedes the name,
// 2 the value and 3 the trailing comma.
#let bib-field(name) = regex(
  "(?im)(^[ \\t]*|[,{][ \\t]*)" + name + "\\s*=\\s*" + field-value + "[ \\t]*(,?)",
)

#let urn-field = bib-field("urn")
#let url-field = bib-field("url")

// An entry starts with `@type{` at the beginning of a line, possibly indented.
#let entry-start = regex("(?m)^[ \\t]*@\\w+[ \\t]*[{(]")
#let not-an-entry = regex("(?i)^\\s*@(?:comment|string|preamble)\\b")

#let entries(bib) = {
  let bounds = (0, ..bib.matches(entry-start).map(m => m.start), bib.len())
  bounds.windows(2).map(p => bib.slice(p.at(0), p.at(1)))
}

#let entry-key(entry) = {
  let m = entry.match(regex("^\\s*@\\w+\\s*[{(]\\s*([^,\\s]+)\\s*,"))
  if m == none { "?" } else { m.captures.first() }
}

// A well-formed URN in a namespace other than NBN is valid but has no resolver here.
#let is-other-urn(raw) = (
  raw.match(regex("(?i)^urn:[a-z0-9][a-z0-9-]{0,30}[a-z0-9]:" + nss + "$")) != none
    and not raw.starts-with(regex("(?i)urn:nbn:"))
)

// Hayagriva reads `--` in a BibTeX value as an en dash, a url included. An empty group keeps the
// hyphens apart.
#let keep-hyphens(url) = url.replace(regex("-{2,}"), m => m.text.clusters().join("{}"))

#let rewrite-entry(entry) = {
  if not entry.starts-with(entry-start) or entry.starts-with(not-an-entry) { return entry }
  let m = entry.match(urn-field)
  if m == none { return entry }
  let raw = m.captures.at(1).replace(regex("^[{\"]+|[}\"]+$"), "").trim()
  if raw == "" { return entry }
  let url = if raw.starts-with(regex("(?i)https?://")) { raw } else { resolve-urn(raw) }
  if url == none {
    assert(
      is-other-urn(raw),
      message: "entry " + entry-key(entry) + ": urn " + repr(raw) + " is not a well-formed NBN",
    )
    return entry
  }
  // A URN is the persistent identifier, so it replaces any other link.
  entry
    .replace(url-field, m => m.captures.first())
    .replace(
      urn-field,
      count: 1,
      m => m.captures.first() + "url = {" + keep-hyphens(url) + "}" + m.captures.last(),
    )
}

/// BibTeX text with the `urn` field of each entry rewritten into a `url` field.
#let urn-bibtex(bib) = {
  let bib = if type(bib) == bytes { str(bib) } else { bib }
  assert(
    type(bib) == str,
    message: "urn-bibtex takes BibTeX text, as in urn-bibtex(read(\"refs.bib\"))",
  )
  assert(
    not (bib.trim().ends-with(".bib") and not bib.contains("@")),
    message: "urn-bibliography takes the BibTeX text, as in urn-bibliography(read(\"refs.bib\"))",
  )
  entries(bib).map(rewrite-entry).join()
}

/// Like `bibliography`, but takes BibTeX text, as in `urn-bibliography(read("refs.bib"))`, and
/// understands a `urn` field. Pass an array of texts for several files. Other arguments go to
/// `bibliography`.
#let urn-bibliography(sources, ..args) = {
  let sources = if type(sources) == array { sources } else { (sources,) }
  show: urn-links
  std.bibliography(sources.map(s => bytes(urn-bibtex(s))), ..args)
}
