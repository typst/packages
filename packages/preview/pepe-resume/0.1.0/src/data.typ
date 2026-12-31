// Reads the resume object: fields, dates, text markup, JSON Resume conversion.

// A field that is absent, null, "" or empty counts as missing.
#let get(obj, key, default: none) = {
  let value = obj.at(key, default: none)
  if value in (none, "", (), (:)) { default } else { value }
}

#let need(obj, key, place) = {
  let value = get(obj, key)
  if value == none { panic("pepe-resume: " + place + " needs \"" + key + "\"") }
  value
}

#let as-list(value) = if value == none { () } else if type(value) == array { value } else { (value,) }

// "9.6pt" -> 9.6pt, so that settings can also come from a JSON file.
#let to-length(value) = {
  if type(value) != str { return value }
  let units = (pt: 1pt, mm: 1mm, cm: 1cm, "in": 1in, em: 1em)
  let hit = value.trim().match(regex("^([+-]?\d*\.?\d+)(pt|mm|cm|in|em)$"))
  if hit == none { panic("pepe-resume: \"" + value + "\" is not a length such as \"9.6pt\"") }
  float(hit.captures.at(0)) * units.at(hit.captures.at(1))
}

#let to-color(value) = if type(value) == str { rgb(value) } else { value }

// "2026", "2026-05", "2026-05-31" or (5, 2026)
#let show-date(value, format) = {
  let (year, month) = if type(value) == array { (value.at(1), value.at(0)) } else {
    let hit = str(value).match(regex("^(\d{4})(?:-(\d{1,2}))?(?:-\d{1,2})?$"))
    if hit == none { panic("pepe-resume: \"" + str(value) + "\" is not a date such as \"2026-05\"") }
    let month = hit.captures.at(1)
    (int(hit.captures.at(0)), if month != none { int(month) })
  }
  if month == none { str(year) } else { datetime(day: 1, month: month, year: year).display(format) }
}

#let show-range(entry, format, present) = {
  let from = get(entry, "from")
  let to = get(entry, "to")
  if from == none {
    if to != none { show-date(to, format) }
  } else if to == none {
    show-date(from, format) + " – " + present
  } else if to == from {
    show-date(from, format)
  } else {
    show-date(from, format) + " – " + show-date(to, format)
  }
}

// "github.com/you" -> "https://github.com/you", "you@example.com" -> "mailto:…", "+1 555" -> "tel:…"
#let to-url(value) = {
  let value = value.trim()
  if value.contains(regex("^[a-zA-Z][a-zA-Z+.-]*:")) { value }
  else if value.contains(regex("^[^/\s]+@[^/\s]+$")) { "mailto:" + value }
  else if value.contains(regex("^\+[\d\s()-]+$")) { "tel:" + value.replace(regex("[^+\d]"), "") }
  else { "https://" + value }
}

// Text markup: *bold*, `code`, [words](url) and #link("url")[words].
// Everything else is printed as written, so "C#", "$5" or "x86_64" need no
// escaping. "\*" prints an asterisk. Content is returned unchanged.
#let rich(source, link-to: none) = {
  if type(source) == content { return source }
  let source = str(source).replace(regex("\s+"), " ").trim()

  // Links are taken out first and put back by the evaluated markup.
  let links = ()
  let marked = ""
  let end = 0
  for m in source.matches(regex("`[^`]+`|#link\(\"([^\"]+)\"\)\[([^\]]*)\]|\[([^\]]*)\]\(([^()\s]+)\)")) {
    let (url-a, label-a, label-b, url-b) = m.captures
    let url = if url-a != none { url-a } else { url-b }
    if url == none { continue } // code
    let label = if url-a != none { label-a } else { label-b }
    marked += source.slice(end, m.start) + "\u{E000}" + str(links.len()) + "\u{E001}"
    links.push(link-to(url, if label != "" { rich(label, link-to: link-to) }))
    end = m.end
  }
  marked += source.slice(end)

  let token = regex("`[^`]+`|\\\\[!-/:-@\[-`{-~]|[*`\\\\#$@<>_~\[\]/]")
  // An asterisk without a partner is a plain asterisk.
  let bold = calc.even(marked.matches(token).filter(m => m.text == "*").len())
  let safe = marked
    .replace(token, m => if m.text.len() > 1 or (m.text == "*" and bold) { m.text } else { "\\" + m.text })
    // Keep a leading "-", "+", "=" or "1." from starting a list or heading.
    .replace(regex("^[-+=]"), m => "\\" + m.text)
    .replace(regex("^\d+\."), m => m.text.slice(0, -1) + "\\.")
    .replace(regex("\u{E000}(\d+)\u{E001}"), m => "#links.at(" + m.captures.at(0) + ");")
  eval(safe, mode: "markup", scope: (links: links))
}

// {"label", "href"} objects and (url, label) pairs -> one shape
#let as-link(item) = if type(item) == array { (href: item.at(0), label: item.at(1)) } else {
  let _ = need(item, "href", "a link")
  item
}

#let bare-url(url) = url.replace(regex("^https?://(www\.)?"), "").trim("/", at: end)

#let web-link(url) = (label: bare-url(url), href: url)

// jsonresume.org -> the shape used by this package.
// Fields this package adds ("highlights", "open_source", "positions", ...) pass through.
#let from-json-resume(data) = {
  let basics = data.basics
  let entry(e, title) = (
    title: title,
    href: get(e, "url"),
    subtitle: get(e, "description"),
    from: get(e, "startDate"),
    to: get(e, "endDate"),
    type: get(e, "type"),
    links: get(e, "links", default: ()),
    tech: get(e, "keywords", default: ()),
    bullets: get(e, "highlights", default: as-list(get(e, "summary"))),
  )
  let joined(separator, ..parts) = parts.pos().filter(p => p != none).join(separator)
  let role(e, organisation) = joined(" @ ", get(e, "position"), get(e, organisation))

  let phone = get(basics, "phone")
  let email = get(basics, "email")
  let url = get(basics, "url")
  let contact = ()
  if phone != none { contact.push((label: phone, href: "tel:" + phone.replace(regex("[^+\d]"), ""))) }
  if email != none { contact.push((label: email, href: "mailto:" + email)) }
  if url != none { contact.push(web-link(url)) }
  for profile in get(basics, "profiles", default: ()) {
    let url = get(profile, "url")
    contact.push(if url != none { web-link(url) } else {
      (label: joined(": ", get(profile, "network"), get(profile, "username")))
    })
  }

  let converted = (
    name: get(basics, "name"),
    contact: contact,
    summary: get(basics, "summary"),
    education: get(data, "education", default: ()).map(e => (
      institution: get(e, "institution"),
      degree: joined(" in ", get(e, "studyType"), get(e, "area")),
      score: get(e, "score"),
      from: get(e, "startDate"),
      to: get(e, "endDate"),
    )),
    experience: get(data, "work", default: ()).map(e => entry(e, role(e, "name"))),
    projects: get(data, "projects", default: ()).map(e => entry(e, get(e, "name"))),
    achievements: get(data, "awards", default: ()).map(a => joined(", ", get(a, "title"), get(a, "awarder"), get(a, "summary"))),
    positions: get(data, "volunteer", default: ()).map(v => (
      text: joined(", ", get(v, "position"), get(v, "organization"), get(v, "summary")),
      href: get(v, "url"),
    )),
    skills: get(data, "skills", default: ()).map(s => (
      category: get(s, "name"),
      items: get(s, "keywords", default: as-list(get(s, "level"))),
    )),
  )
  for key in ("contact", "highlights", "open_source", "achievements", "positions", "other") {
    let value = get(data, key)
    if value != none { converted.insert(key, value) }
  }
  converted
}

// Leaves out blank items and those marked "visible": false.
#let shown(items) = as-list(items).filter(item => {
  if type(item) == dictionary { item.at("visible", default: true) }
  else if type(item) == str { item.trim() != "" }
  else { item != none }
})

// A bullet is text, or {"text", "href", "label"} / {"text", "links"} for links after it.
#let item-text(item, rich, links) = if type(item) != dictionary { rich(item) } else {
  rich(need(item, "text", "an item written as an object"))
  let own = if get(item, "href") != none { (item,) } else { () }
  links(..own, ..as-list(get(item, "links")))
}
