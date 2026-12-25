// Letter, Swiss format (SN 010 130) for C5/C6 window envelopes.
//
// The recipient block snaps to the grid column that lies inside the
// envelope window: column 7 for a right window, column 1 for a left one.

#import "../tokens.typ": resolve, u, leading, line-gap
#import "../grid.typ": span-row-with, span-width, page-width, page-height
#import "../components.typ": base, hrule-with, type-size-with, md, auto-link, one-of, check-flags, as-list, pairs-of
#import "../band.typ": slots, page-band, number, logo-image
#import "../i18n.typ": str-for, format-date
#import "../qr-bill.typ": payment-part-height

// Window geometry measured from the top-left paper corner (KOMA-Script
// SN.lco / SNleft.lco). `top` is the top edge of the window area,
// `ref` the position of the place/date line.
#let windows = (
  right: (top: 45mm, left: 112mm, width: 90mm, height: 45mm, ref: 98.5mm, column: 7),
  left: (top: 35.5mm, left: 20mm, width: 100mm, height: 45mm, ref: 89mm, column: 1),
)

#let _lines(value) = {
  if value == none { () }
  else if type(value) == array { value.map(md) }
  else if type(value) == str { value.split("\n").map(md) }
  else { (value,) }
}

#let _contact-pairs(contact) = pairs-of("letter", "contact", contact)

// Whether the current page holds a payment part (<swiss-payment-part>,
// at the bottom edge). In context.
#let _has-payment-part() = {
  let pg = here().page()
  query(<swiss-payment-part>).any(m => m.location().page() == pg)
}

// Whether height `y` of the current page lies in its payment part.
#let _in-payment-part(y) = _has-payment-part() and y >= page-height() - payment-part-height

// Letterhead: an accent bar over columns 1–3 and the name (or logo).
#let _letterhead(t, sender, logo) = {
  let name = sender.at("name", default: none)
  span-row-with(t, (3, {
    hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 1))
    if logo != none {
      logo-image(logo, u(t, 2), who: "letter")
    } else { type-size-with(t, "large", weight: "bold", text(hyphenate: false, md(name))) }
  }))
}

// Sender details, set beside the address window: address, then contact.
#let _sender(t, sender) = {
  set text(size: t.size.small, hyphenate: false)
  set par(leading: leading(t, "small"), spacing: leading(t, "small"))
  let addr = _lines(sender.at("address", default: none))
  let contact = _contact-pairs(sender.at("contact", default: none))
  if addr.len() > 0 { par(addr.join(linebreak())) }
  if contact.len() > 0 {
    if addr.len() > 0 { v(u(t, 1)) }
    grid(
      columns: (auto, 1fr),
      column-gutter: 0.75em,
      row-gutter: leading(t, "small"),
      ..contact.map(((k, v)) => (text(fill: t.gray, k), auto-link(v))).flatten(),
    )
  }
}

#let _address(t, recipient, return-address) = {
  set text(hyphenate: false)
  if return-address != none {
    block(below: u(t, 1), text(size: t.size.small, fill: t.gray, return-address))
  }
  _lines(recipient).join(linebreak())
}

/// Letter for Swiss C5/C6 window envelopes.
///
/// - sender: (name:, address: lines, contact: dict | list of {label, value})
/// - recipient: lines (array or string with newlines) or content
/// - place: none (default) | content, e.g. "Zurich"
/// - date: auto (default, today) | datetime | content | none
/// - subject: bold subject line
/// - closing: none (default) | auto | content. auto: the usual closing of
///   the document language; or e.g. "Kind regards"
/// - signature: none (default) | image(..) | content, or an array of them for
///   several signers side by side (space above the name)
/// - signer: auto (default, sender.name) | content; an array of names stands side by side
/// - enclosures: array of strings (one alone may be a string)
/// - cc: array of strings: who gets a copy, listed after the enclosures
/// - references: ((label, value), ..) or (label: value, ..): reference line
///   above the subject ("Your reference", "Our reference"); the date joins it
/// - logo: none | path(..) | image(..). Replaces the name in the letterhead;
///   also `logo` in a header or footer slot
/// - window: "right" (default) | "left"
/// - window-geometry: dictionary overriding entries of `windows.at(window)`
/// - return-address: auto (built from sender) | none | content
/// - fold-marks: true (default) | false. Marks on the left edge for folding
/// - header: auto (follow-up pages: recipient, date and page x/y) | none |
///   (left:, middle:, right:, first:) slots | content; from the second page
///   (the first has the letterhead)
/// - footer: auto (name and subject, only when multi-page) | none | slots |
///   content
/// - tokens, accent: design overrides
/// - before: (internal) content placed at the start of the first page (the
///   dossier puts its bookmark there)
/// - wide: (internal) the body over all 12 columns instead of 9 (the invoice)
/// - after: (internal) content after the body, over all 12 columns (the
///   payment part of the invoice)
#let letter(
  sender: (:),
  recipient: (),
  place: none,
  date: auto,
  subject: none,
  closing: none,
  signature: none,
  signer: auto,
  enclosures: (),
  cc: (),
  references: (),
  logo: none,
  window: "right",
  window-geometry: (:),
  return-address: auto,
  fold-marks: true,
  header: auto,
  footer: auto,
  tokens: (:),
  accent: auto,
  before: none,
  wide: false,
  after: none,
  body,
) = {
  let t = resolve(tokens, accent: accent, logo: logo)
  let logo = t.logo
  one-of("letter", "window", window, windows.keys())
  check-flags("letter", (fold-marks: fold-marks,))
  for key in window-geometry.keys() {
    if key not in windows.right {
      panic("letter: window-geometry has no " + repr(key) + "; use " + windows.right.keys().map(repr).join(", "))
    }
  }
  let win = windows.at(window) + window-geometry
  let enclosures = as-list("letter", "enclosures", enclosures)
  let cc = as-list("letter", "cc", cc)
  // auto: the usual closing of the document language, as in the dossier
  let closing = if closing == auto { str-for(t, "closing") } else { closing }
  let name = sender.at("name", default: none)

  set document(title: if type(subject) in (str, content) { subject } else { none })
  show: base.with(t)
  set page(
    // Follow-up pages say whom the letter is for, from when, and which page
    // they are; the footer names the sender and the subject.
    header: page-band(t, kind: "header", spans: (left: 6, right: 2), slots(header, (
      left: if type(recipient) in (array, str) and _lines(recipient).len() > 0 {
        text(weight: "bold", fill: t.ink, _lines(recipient).first())
      },
      middle: format-date(t, date),
      right: number(t),
    ), who: "letter", kind: "header", keep: "right")),
    // Nothing may be printed on a payment part (the invoice's QR-bill):
    // no footer on its page, no fold mark inside it.
    footer: page-band(t, hide-single: true, spans: (left: 6, right: 2), when: () => not _has-payment-part(), slots(footer, (
      left: md(name),
      middle: if subject != none { md(subject) },
    ), who: "letter")),
    background: if fold-marks {
      context if counter(page).get().first() == 1 {
        for y in (105mm, 210mm) {
          if not _in-payment-part(y) {
            std.place(dx: 4mm, dy: y, line(length: 4mm, stroke: t.stroke.hair + t.rule))
          }
        }
      }
    },
  )

  before

  let ret = if return-address == auto {
    let addr = _lines(sender.at("address", default: none))
    if name != none { (md(name),) + addr } else { addr }.join(", ")
  } else { return-address }

  // ---- First page: absolutely positioned parts
  context {
    let m = t.margin
    let total = page-width() - m.left - m.right
    // Left edge of grid column c (span-width of 0 columns is -gutter).
    let col-x(c) = if c > 1 { span-width(t, c - 1, total) + t.gutter } else { 0pt }

    std.place(top + left, _letterhead(t, sender, logo))
    // Sender details beside the window, level with the return address.
    let side = if win.column == 1 { 9 } else { 1 }
    std.place(top + left,
      dx: col-x(side),
      dy: win.top - m.top + u(t, 1),
      block(width: span-width(t, 4, total), _sender(t, sender)),
    )
    std.place(top + left,
      dx: col-x(win.column),
      dy: win.top - m.top + u(t, 1),
      block(width: span-width(t, 6, total), _address(t, recipient, ret)),
    )
    // Move the flow to the reference line.
    v(win.ref - m.top)
  }

  // ---- Place, date, subject
  let when = (
    if place != none { md(place) },
    format-date(t, date),
  ).filter(x => x != none)
  let refs = if type(references) == dictionary { references.pairs() } else { references }
  if refs.len() > 0 {
    // Reference line: small grey labels, values below, the date last.
    let cells = refs.map(((k, v)) => (k, md(v)))
    if when.len() > 0 { cells.push((str-for(t, "date"), when.join(", "))) }
    span-row-with(t, row-gutter: u(t, 1), ..cells.map(((k, v)) => (3, {
      set par(leading: leading(t, "small"))
      text(size: t.size.small, fill: t.gray, k)
      linebreak()
      v
    })))
  } else if when.len() > 0 { par(when.join(", ")) }
  if subject != none {
    v(u(t, 2), weak: true)
    block(below: line-gap(t, 1), type-size-with(t, "body", weight: "bold", md(subject)))
  } else {
    v(u(t, 2))
  }

  // ---- Body in columns 1–9 for a comfortable line length
  context {
    let total = page-width() - t.margin.left - t.margin.right
    block(width: if wide { total } else { span-width(t, 9, total) }, {
      body
      if closing != none {
        block(above: line-gap(t, 1), sticky: true, md(closing))
      }
      let who = if signer == auto { name } else { signer }
      if type(who) == array {
        // Several signers side by side, three grid columns each.
        let sigs = if type(signature) == array { signature } else { (signature,) * who.len() }
        span-row-with((..t, columns: 9), ..who.enumerate().map(((i, w)) => (3, {
          let sig = sigs.at(i, default: none)
          if sig != none { block(above: u(t, 1), below: u(t, 1), sig) } else { v(u(t, 3)) }
          md(w)
        })))
      } else {
        if signature != none {
          block(above: u(t, 1), below: u(t, 1), sticky: true, signature)
        } else if closing != none {
          v(u(t, 3))
        }
        if who != none and closing != none { par(md(who)) }
      }
      if enclosures.len() > 0 {
        block(above: line-gap(t, 2), {
          text(weight: "bold", str-for(t, "enclosures"))
          linebreak()
          enclosures.map(md).join(linebreak())
        })
      }
      if cc.len() > 0 {
        block(above: line-gap(t, if enclosures.len() > 0 { 1 } else { 2 }), {
          text(weight: "bold", str-for(t, "copy"))
          linebreak()
          cc.map(md).join(linebreak())
        })
      }
    })
  }
  after
}
