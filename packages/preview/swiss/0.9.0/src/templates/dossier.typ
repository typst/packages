// Job application dossier: one PDF in the Swiss order.
//
//   1. cover letter (the letter template; sender taken from the CV data)
//   2. contents: "Application as … at …", the parts with their page numbers,
//      name and contact at the foot of the page
//   3. CV (the cv template, from the same data)
//   4. documents: references, diplomas, … each page of each PDF at full size
//
// Every part gets a PDF bookmark. Typst cannot tell how many pages a PDF
// has, so `swiss build` (and swiss ui, swiss edit) count them and pass the
// counts as the input `swiss-pages`; with plain typst, give `pages: n`.

#import "../tokens.typ": resolve, u, leading
#import "../grid.typ": span-row-with, page-width, page-height
#import "../components.typ": base, hrule-with, label-row-with, type-size-with, md, pairs-of
#import "../i18n.typ": str-for
#import "../band.typ": band, slots, page-band, number
#import "letter.typ": letter
#import "cv.typ": cv, _contact-grid, _title, _title-columns

// Hidden heading on the first page of a part: a PDF bookmark, and the anchor
// the contents page reads its page numbers from.
#let _part(title, listed: true) = place(hide[
  #heading(level: 1, outlined: false, bookmarked: true, title)
  #if listed [#metadata(title) <swiss-dossier-part>]
])

#let _pairs(contact) = pairs-of("dossier", "contact", contact)

// Letter sender from the CV data: the address entry (split at its commas),
// phone numbers and e-mail addresses. Web links stay in the CV: they are
// too long for the narrow sender column.
#let _sender-from(data) = {
  let pairs = _pairs(data.at("contact", default: none))
  let address = ()
  let city = ()
  let contact = ()
  for (k, v) in pairs {
    let lines = if type(v) == array { v } else { str(v).split(", ") }
    if lower(k) in ("address", "adresse", "anschrift", "indirizzo") {
      address = lines
    } else if lower(k) in ("city", "ort", "wohnort", "ville", "città", "localité") {
      city = lines
    } else if type(v) == str and (v.starts-with("+") or (v.contains("@") and not v.contains("/"))) {
      contact.push((label: k, value: v))
    }
  }
  (name: data.at("name", default: none), address: if address.len() > 0 { address } else { city }, contact: contact)
}

// Source key of a document: its path relative to the project root, as
// `swiss build` writes it into swiss-pages ("/documents/reference.pdf"), in
// one Unicode form (macOS lists "ü" as u + ¨, the source has ü).
#let _key(file) = {
  let r = repr(file)
  if r.starts-with("path(\"") { r.slice(6, -2).replace("\\\"", "\"").normalize(form: "nfc") } else { none }
}
#let _count(counts, key) = {
  let hit = counts.pairs().find(((k, _)) => k.normalize(form: "nfc") == key)
  if hit != none { hit.at(1) }
}

#let _document-pages(d, counts) = {
  let file = d.at("file", default: none)
  let title = d.at("title", default: none)
  if title == none { panic("dossier: every document needs a title") }
  if type(file) == str {
    panic(
      "dossier: pass the file of \"" + title + "\" as path(\"" + file + "\"), "
        + "a plain string would be resolved inside the package.",
    )
  }
  let pages = d.at("pages", default: auto)
  if pages == auto {
    let key = _key(file)
    let n = if key != none { _count(counts, key) }
    if n == none {
      panic(
        "dossier: the page count of \"" + title + "\" is unknown. Build with "
          + "swiss build (it counts the pages) or add pages: n to the document.",
      )
    }
    if n == 0 { panic("dossier: \"" + title + "\" (" + key + ") is not a PDF typst can read") }
    pages = range(1, n + 1)
  } else if type(pages) == int {
    pages = range(1, pages + 1)
  }
  (file: file, title: title, pages: pages)
}

// The page number alone, where the footers of the letter and the CV have
// it: every page of the PDF carries one, so the contents can point to them.
#let _number-only(t) = slots(auto, (right: number(t), first: true), who: "dossier")

// The same on a page without margins (a scanned document): placed where the
// footer would be, on a white field so it reads over the scan.
#let _number-stamp(t) = context {
  let mb = t.margin.bottom
  place(top + left, dx: t.margin.left, dy: page-height() - mb + 0.3 * mb + u(t, 0.5) + t.stroke.hair,
    block(width: page-width() - t.margin.left - t.margin.right,
      band(t, slots(auto, (right: box(fill: white, outset: 1mm, number(t)), first: true), who: "dossier"),
        spans: (left: 6, right: 2), rule: none)))
}

// Contents page: title, parts with page numbers, name and contact at the foot.
#let _contents-page(t, data, company, position, numbers: true) = {
  set page(footer: if numbers { page-band(t, _number-only(t), spans: (left: 6, right: 2)) })
  _part(str-for(t, "application-documents"), listed: false)
  hrule-with(t, strength: "heavy", color: t.accent)
  v(u(t, 2))
  block(below: 0pt, {
    set text(hyphenate: false)
    type-size-with(t, "display", weight: "bold", str-for(t, "application"))
    // Company and position are plain text (C# Developer, $Money Inc).
    let as-line = if position != none { [#str-for(t, "application-as-short") #position] }
    let at-line = if company != none { [#str-for(t, "application-at") #company] }
    if as-line != none or at-line != none {
      v(u(t, 1), weak: true)
      block(type-size-with(t, "large", {
        if as-line != none { as-line }
        if as-line != none and at-line != none { linebreak() }
        if at-line != none { text(fill: t.gray, at-line) }
      }))
    }
  })
  v(u(t, 6))

  // Parts: page number in column 4, title from column 5, both links.
  hrule-with(t, strength: "hair", below: u(t, 1))
  let te = (..t, columns: t.columns - _title-columns)
  span-row-with(t, (_title-columns, _title(t, str-for(t, "contents"))), (t.columns - _title-columns, context {
    for m in query(<swiss-dossier-part>) {
      let loc = m.location()
      label-row-with(
        te,
        link(loc, text(number-width: "tabular", str(loc.page()))),
        link(loc, m.value),
        label-style: "plain",
        split: 1,
        gap: leading(t, "body"),
      )
    }
  }))

  // Name and contact at the foot, on the CV's edges.
  v(1fr)
  hrule-with(t, strength: "hair", below: u(t, 1))
  context {
    let total = page-width() - t.margin.left - t.margin.right
    span-row-with(t, (_title-columns, {
      set text(hyphenate: false)
      set par(leading: leading(t, "body"))
      strong(md(data.at("name", default: "")))
      let role = data.at("role", default: none)
      if role != none { linebreak(); text(fill: t.gray, md(role)) }
    }), (t.columns - _title-columns, _contact-grid(t, data.at("contact", default: none), total)))
  }
}

/// Job application dossier: cover letter, contents, CV and documents in one
/// PDF, from the CV data.
///
/// - data: the CV data, usually yaml("data.yaml") (see cv)
/// - photo: path(..) of the photo, for the CV
/// - company, position: for the subject and the contents page
/// - recipient: address lines of the letter
/// - sender: auto (name, address and phone/e-mail/web from data.contact) or a
///   letter sender dictionary
/// - place: auto (default, the town of the sender address, without postcode) | content
/// - date, closing, signature: as in letter; closing auto gives the usual
///   greeting in the document language
/// - window: "right" (default) | "left". The window of the envelope, as in
///   letter
/// - subject: auto ("Application as <position>") or text
/// - enclosures: auto (the CV and the documents) | array | ()
/// - documents: ((title: "Reference", file: path("documents/x.pdf"),
///   pages: auto | n | (1, 3)), ..), each page at full size after the CV
/// - contents: true | false, the contents page after the letter
/// - cv-options: named arguments for cv, e.g. (dates: "inline")
/// - header, footer: as in letter and cv, for both parts (auto: their own,
///   the letter's follow-up header and the CV's footer, and the page number
///   on every page, which the contents list points to; none: no numbers)
/// - tokens, accent: design overrides for all parts
/// - body: the text of the cover letter
#let dossier(
  data: (:),
  photo: none,
  company: none,
  position: none,
  recipient: (),
  sender: auto,
  place: auto,
  date: auto,
  subject: auto,
  closing: auto,
  signature: none,
  enclosures: auto,
  window: "right",
  documents: (),
  contents: true,
  cv-options: (:),
  header: auto,
  footer: auto,
  tokens: (:),
  accent: auto,
  body,
) = {
  // Job portals read the whole dossier: no hyphenation in any part.
  let tokens = (hyphenate: false) + tokens
  let t = resolve(tokens, accent: accent)
  if type(contents) != bool { panic("dossier: contents must be true or false, got " + repr(contents)) }
  if type(cv-options) != dictionary { panic("dossier: cv-options must be a dictionary, got " + repr(cv-options)) }
  let counts = json(bytes(sys.inputs.at("swiss-pages", default: "{}")))
  let docs = documents.map(d => _document-pages(d, counts))
  let name = data.at("name", default: none)
  let sender = if sender == auto { _sender-from(data) } else { sender }
  // Place: the town of the last address line ("5704 Egliswil" -> Egliswil).
  let place = if place == auto {
    let lines = sender.at("address", default: ())
    let last = if type(lines) == array and lines.len() > 0 { lines.last() }
    if type(last) == str { last.replace(regex("^[A-Z]{0,2}-?\\d{4,5}\\s+"), "") }
  } else { place }

  let meta = (
    title: str-for(t, "application") + if name != none { " – " + name } else { "" },
    author: if name != none { name } else { () },
  )

  // 1. Cover letter
  letter(
    sender: sender,
    recipient: recipient,
    place: place,
    date: date,
    subject: if subject == auto {
      if position != none [#str-for(t, "application-as") #position] else { str-for(t, "application") }
    } else { subject },
    closing: if closing == auto { str-for(t, "closing") } else { closing },
    signature: signature,
    enclosures: if enclosures == auto { (str-for(t, "cv"),) + docs.map(d => d.title) } else { enclosures },
    window: window,
    header: header,
    // the letter's own footer, with the page number on its first page too
    footer: if footer == auto {
      (right: context if counter(page).get().first() == 1 { number(t) })
    } else { footer },
    tokens: tokens,
    accent: accent,
    before: _part(str-for(t, "cover-letter")),
    body,
  )

  // 2. Contents
  if contents {
    show: base.with(t)
    _contents-page(t, data, company, position, numbers: footer != none)
  }

  // 3. CV
  cv(data: data, photo: photo, tokens: tokens, accent: accent, before: _part(str-for(t, "cv")),
    ..((header: header, footer: footer) + cv-options))

  // 4. Documents, each page at full size (the type settings for the number)
  show: base.with(t)
  for d in docs {
    for (i, p) in d.pages.enumerate() {
      page(margin: 0pt, header: none, footer: none, background: none,
        foreground: if footer != none { _number-stamp(t) }, {
        if i == 0 { _part(d.title) }
        image(d.file, page: p, width: 100%, height: 100%, fit: "contain", alt: d.title)
      })
    }
  }
  // Last, so it wins over the titles the letter and the CV set.
  set document(..meta)
}
