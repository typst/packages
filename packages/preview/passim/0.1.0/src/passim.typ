#let mark-label = <passim-citation>

/// The groups a table is divided into, in printing order.
#let default-groups = (
  cases: [Cases],
  constitutions: [Constitutional Provisions],
  statutes: [Statutes],
  rules: [Rules and Regulations],
  other: [Other Authorities],
)

// The text of some content, without its formatting.
#let plain(it) = {
  if it == none { "" }
  else if type(it) == str { it }
  else if type(it) != content { str(it) }
  else if it.func() == metadata { "" }
  else if it.func() == smartquote { if it.double { "\"" } else { "'" } }
  else if it.has("text") { plain(it.text) }
  else if it.has("children") { it.children.map(plain).sum(default: "") }
  else if it.has("body") { plain(it.body) }
  else if it.has("child") { plain(it.child) }
  else { " " }
}

// Alphabetical, ignoring case, accents and punctuation. Numbers are padded so
// that they compare by value: 28 U.S.C. before 42 U.S.C., § 241 before § 1331.
#let sort-key(text) = {
  lower(text)
    .normalize(form: "nfd")
    .replace(regex("\p{M}"), "")
    .replace(regex("['’]"), "")
    .replace(regex("[^\p{L}\p{N}]+"), " ")
    .replace(regex("[0-9]+"), m => "0" * calc.max(0, 12 - m.text.len()) + m.text)
    .trim()
}

/// Describes one authority. Bind the result to a name and hand it to `cited`.
///
/// - kind (str): The group it is listed under, such as `"cases"`.
/// - full (content, str): The full citation, as the table should print it.
/// - sort-as (none, str): Text to alphabetise by, if not the citation itself.
/// - principal (bool): Whether to mark it as principally relied upon.
#let authority(kind, full, sort-as: none, principal: false) = {
  assert(type(kind) == str, message: "passim: the first argument of `authority` is its group, a string such as \"cases\"")
  let id = plain(full).replace(regex("\s+"), " ").trim()
  assert(id != "", message: "passim: an authority needs a citation")
  (
    passim: "authority",
    kind: kind,
    full: full,
    id: id,
    sort: sort-key(if sort-as == none { id } else { sort-as }),
    principal: principal,
  )
}

/// Cites an authority here, so that this page is listed in the table.
///
/// - authority (dictionary): What `authority` returned.
/// - ..shown (content, none): What to print instead of the full citation.
///   `none` prints nothing and only records the page.
#let cited(authority, ..shown) = {
  assert(
    type(authority) == dictionary and authority.at("passim", default: none) == "authority",
    message: "passim: `cited` expects a value made with `authority`",
  )
  assert(shown.named().len() == 0, message: "passim: `cited` takes no named arguments")
  assert(shown.pos().len() <= 1, message: "passim: `cited` takes one authority and at most one text to print")
  let text = if shown.pos().len() == 1 { shown.pos().first() } else { authority.full }
  // A bare mark stays at the end of the line before when a line break falls
  // ahead of the citation, which at the top of a page is the wrong page. The
  // word joiner keeps the mark on the line where the citation starts.
  [#if text != none { sym.wj }#metadata(authority)#mark-label#text]
}

// The authorities marked inside some content, in order.
#let marks-in(it) = {
  if type(it) == array { it.map(marks-in).flatten() }
  else if type(it) != content { () }
  else if it.func() == metadata {
    if it.at("label", default: none) == mark-label { (it.value.id,) } else { () }
  }
  else { it.fields().values().map(marks-in).flatten() }
}

// Every citation in the document. An outline repeats the headings and captions
// it lists, and with them any citation they contain; those copies are skipped.
#let citations() = {
  let found = ()
  let copies = ()
  for it in query(selector(mark-label).or(outline.entry)) {
    if it.func() == outline.entry {
      let of = it.element
      copies = marks-in(if of.func() == figure { of.caption } else { of.at("body", default: none) })
    } else if copies.len() > 0 and copies.first() == it.value.id {
      copies = copies.slice(1)
    } else {
      copies = ()
      found.push(it)
    }
  }
  found
}

#let page-label(loc) = {
  let pattern = loc.page-numbering()
  numbering(if pattern == none { "1" } else { pattern }, counter(page).at(loc).first())
}

/// Prints the table of authorities.
///
/// - title (content, none): The heading, or `none` for no heading.
/// - groups (dictionary): Group titles by kind, in printing order.
/// - passim (none, int): Print _passim_ for an authority cited on at least this
///   many pages. By default every page is listed.
/// - page-format (auto, function): Turns a location into the page to print. By
///   default, the page number as the page itself is numbered.
/// - pages-title (content, none): What to print above the page numbers.
/// - leader (content, none): What fills the line up to the page numbers.
/// - principal-mark (content): What marks an authority relied upon principally.
/// - principal-note (content, none): Printed below the table if there is one.
#let table-of-authorities(
  title: [Table of Authorities],
  groups: default-groups,
  passim: none,
  page-format: auto,
  pages-title: [Page(s)],
  leader: repeat(gap: 0.25em)[.],
  principal-mark: [\*],
  principal-note: [\* Authorities principally relied upon.],
) = {
  assert(passim == none or (type(passim) == int and passim > 0), message: "passim: `passim` is `none` or a number of pages")
  if title != none { heading(level: 1, numbering: none, title) }

  context {
    let label-of = if page-format == auto { page-label } else { page-format }
    let entries = (:)
    for it in citations() {
      let a = it.value
      assert(
        a.kind in groups,
        message: "passim: no group \"" + a.kind + "\" for \"" + a.id + "\"; the groups are " + groups.keys().join(", "),
      )
      let key = a.kind + "|" + a.id
      let entry = entries.at(key, default: (..a, pages: ()))
      entry.principal = entry.principal or a.principal
      let loc = it.location()
      let shown = label-of(loc)
      if not entry.pages.any(p => p.shown == shown) {
        entry.pages.push((shown: shown, loc: loc))
      }
      entries.insert(key, entry)
    }
    let entries = entries.values()

    set par(first-line-indent: 0pt, justify: false)
    set text(hyphenate: false)

    let row(entry) = block(breakable: false, width: 100%, spacing: 0.9em, layout(size => {
      let pages = if passim != none and entry.pages.len() >= passim {
        emph[passim]
      } else {
        entry.pages.map(p => link(p.loc, box[#p.shown])).join[, ]
      }
      // A long list of pages wraps in its own column, clear of the citation.
      let width = calc.min(measure(pages).width, size.width * 0.3)
      if entry.principal {
        place(top + left, dx: -measure(principal-mark).width - 0.2em.to-absolute(), principal-mark)
      }
      grid(
        columns: (1fr, width),
        column-gutter: 0.4em,
        align: (left, right + bottom),
        {
          set par(hanging-indent: 1.5em)
          entry.full
          if leader != none { [ ]; box(width: 1fr, leader) }
        },
        pages,
      )
    }))

    if entries.len() > 0 and pages-title != none {
      block(width: 100%, below: 0.9em, sticky: true, align(right, strong(pages-title)))
    }
    for (kind, name) in groups {
      let members = entries.filter(e => e.kind == kind).sorted(key: e => e.sort)
      if members.len() == 0 { continue }
      block(above: 1.5em, below: 0.9em, sticky: true, strong(name))
      members.map(row).join()
    }
    if principal-note != none and entries.any(e => e.principal) {
      block(above: 1.5em, principal-note)
    }
  }
}
