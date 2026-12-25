// Invoice: a letter for a window envelope with the items, the VAT per
// rate, a discount and the totals, exact to the cent.
//
// Sender, recipient, letterhead and the reference line come from the
// letter (same window geometry); the items take all 12 columns. Every sum
// is computed with decimals, never floats, and rounded half away from
// zero: each line to the cent, the VAT per rate to the cent, the total to
// the rounding step (5 Rappen for CHF).

#import "../tokens.typ": resolve, u, leading, line-gap
#import "../grid.typ": span-width
#import "../components.typ": one-of, md, content-rules, pairs-of
#import "../i18n.typ": str-for, format-date
#import "../blocks.typ": format-number-with
#import "letter.typ": letter
#import "../qr-bill.typ" as qr

// ---- Numbers -------------------------------------------------------------------

// A number as a decimal: an int, a decimal, a string such as "12.50" or a
// float (by its shortest form, 0.1 stays 0.1).
#let _dec(who, name, value) = {
  if type(value) == decimal { value }
  else if type(value) == int { decimal(value) }
  else if type(value) == float { decimal(str(value)) }
  else if type(value) == str and value.match(regex("^-?[0-9]+(\\.[0-9]+)?$")) != none { decimal(value) }
  else {
    panic(who + ": " + name + " must be a number, e.g. 120, 12.5 or \"12.50\", got " + repr(value))
  }
}

// To the cent, half away from zero (commercial rounding).
#let _cents(v) = calc.round(v, digits: 2)

// To a multiple of `step` (0.05: 5 Rappen), half away from zero.
#let _round-to(v, step) = calc.round(v / step) * step

// A decimal without trailing zeros: 2.50 → 2.5, 3.0 → 3.
#let _trim(v) = {
  let s = str(v).replace("\u{2212}", "-")
  if s.contains(".") { s = s.trim("0", at: end).trim(".", at: end) }
  decimal(s)
}

// The decimal places a decimal needs: 0.125 → 3.
#let _places(v) = {
  let s = str(_trim(v))
  if s.contains(".") { s.split(".").last().len() } else { 0 }
}

// A number with the separators of the document: 1’234.50 in Switzerland;
// `decimals`: auto keeps the digits it needs (a quantity, a rate).
#let _number(t, v, decimals: auto) = format-number-with(t, if decimals == auto { _trim(v) } else { v }, decimals: decimals)

#let _money(t, v) = _number(t, v, decimals: 2)

// A unit price: two decimals, more when it has them (0.125).
#let _price(t, v) = _number(t, v, decimals: calc.max(2, _places(v)))

// A VAT rate or a discount in per cent: "8.1 %", in English "8.1%".
#let _percent(t, v) = format-number-with(t, _trim(v), unit: "%")

// A share as a decimal per cent: 5% → 5, 33.3% → 33.3.
#let _share(r) = decimal(str(calc.round(float(r) * 100, digits: 6)))

// ---- Items and sums -------------------------------------------------------------

#let _item-keys = ("description", "quantity", "unit", "price", "vat")

/// The items as decimals: (description:, quantity:, unit:, price:, vat:,
/// amount:), each amount rounded to the cent. `vat-rate` is the rate of the
/// items without one; none when the sender charges no VAT.
#let invoice-items(items, vat-rate: decimal("8.1"), who: "invoice") = {
  if type(items) != array {
    panic(who + ": items must be a list of (description:, quantity:, unit:, price:, vat:), got " + repr(items))
  }
  items.map(it => {
    if type(it) != dictionary or "description" not in it or "price" not in it {
      panic(who + ": each item needs a description and a price, e.g. (description: \"Design\", quantity: 3, unit: \"h\", price: 120), got " + repr(it))
    }
    for key in it.keys() {
      if key not in _item-keys {
        panic(who + ": an item has no " + repr(key) + "; use " + _item-keys.map(repr).join(", "))
      }
    }
    let quantity = _dec(who, "quantity", it.at("quantity", default: 1))
    let price = _dec(who, "price", it.price)
    let rate = it.at("vat", default: auto)
    if rate == auto { rate = vat-rate }
    else if rate != none {
      if vat-rate == none {
        panic(who + ": an item has a VAT rate, but vat-rate is none (no VAT is charged); set vat-rate, or leave out the item's vat")
      }
      rate = _dec(who, "vat", rate)
    }
    if rate != none and (rate < 0 or rate >= 100) {
      panic(who + ": a VAT rate is in per cent, from 0 to under 100, e.g. 8.1, got " + str(rate))
    }
    (
      description: it.description,
      quantity: quantity,
      unit: it.at("unit", default: none),
      price: price,
      vat: rate,
      amount: _cents(quantity * price),
    )
  })
}

/// The sums of an invoice from `invoice-items`, exact to the cent:
///   subtotal   the sum of the lines
///   discount   the discount in money (0 without one)
///   groups     one per VAT rate, in the order of the items:
///              (rate:, base:, vat:); base is the amount after the
///              discount, net or gross as the prices are
///   vat        the VAT of all rates
///   net        the total without VAT
///   rounding   the difference to the rounded total (0.05: 5 Rappen)
///   total      what is to be paid
/// - discount: none | ratio, e.g. 5% | int or float, an amount, e.g. 50
/// - prices: "net" (default; VAT is added) | "gross" (VAT is included)
/// - rounding: the step of the total, e.g. 0.05 or 0.01
/// An amount discount is split in proportion to the rates; the largest
/// takes what rounding leaves.
#let invoice-totals(items, discount: none, prices: "net", rounding: 0.05, who: "invoice") = {
  one-of(who, "prices", prices, ("net", "gross"))
  let step = _dec(who, "rounding", rounding)
  if step <= decimal(0) { panic(who + ": rounding must be more than 0, e.g. 0.05, got " + str(step)) }
  let subtotal = items.map(i => i.amount).sum(default: decimal(0))

  // The lines per VAT rate, in the order the rates first appear.
  let rates = items.map(i => i.vat).dedup()
  let sums = rates.map(r => items.filter(i => i.vat == r).map(i => i.amount).sum(default: decimal(0)))

  // The discount per rate: a share of each, or an amount split in
  // proportion to the rates, the last one taking what rounding leaves.
  let cut = if discount == none { sums.map(_ => decimal(0)) }
  else if type(discount) == ratio {
    let p = _share(discount)
    if p < decimal(0) or p > decimal(100) {
      panic(who + ": discount must be from 0% to 100%, got " + repr(discount))
    }
    sums.map(s => _cents(s * p / 100))
  } else {
    let d = _cents(_dec(who, "discount", discount))
    if d < decimal(0) or d > subtotal {
      panic(who + ": discount must be from 0 to the subtotal " + str(subtotal) + ", got " + str(d))
    }
    if subtotal == decimal(0) { sums.map(_ => decimal(0)) } else {
      // the largest rate takes the remainder, so no rate goes below 0
      let largest = sums.position(s => s == calc.max(..sums))
      let parts = sums.map(s => _cents(d * s / subtotal))
      parts.at(largest) += d - parts.sum(default: decimal(0))
      parts
    }
  }

  let groups = rates.enumerate().map(((k, r)) => {
    let base = sums.at(k) - cut.at(k)
    let vat = if r == none or r == decimal(0) { decimal(0) }
      else if prices == "net" { _cents(base * r / 100) }
      else { _cents(base * r / (100 + r)) }
    (rate: r, base: base, vat: vat)
  })
  let reduced = groups.map(g => g.base).sum(default: decimal(0))
  let vat = groups.map(g => g.vat).sum(default: decimal(0))
  let exact = if prices == "net" { reduced + vat } else { reduced }
  let total = _round-to(exact, step)
  (
    subtotal: subtotal,
    discount: cut.sum(default: decimal(0)),
    groups: groups,
    vat: vat,
    net: exact - vat,
    rounding: total - exact,
    total: total,
  )
}

// ---- QR-bill ------------------------------------------------------------------

#let _qr-keys = ("iban", "reference", "message", "creditor", "debtor", "amount", "font", "lines")

// Address lines from a string with line breaks or a list of strings; none
// when they are content, which a QR code cannot hold.
#let _plain-lines(v) = {
  if type(v) == str { v.split("\n").map(l => l.trim()).filter(l => l != "") }
  else if type(v) == array and v.all(l => type(l) == str) { v }
}

// The payment part with receipt, at the bottom edge of the last page
// (a new page when the text leaves no room for it).
#let _payment-part(t, spec, sender, recipient, number, total, currency) = {
  let who = "invoice"
  if type(spec) != dictionary {
    panic(who + ": qr-bill must be none or (iban: .., reference: .., message: ..), got " + repr(spec))
  }
  for key in spec.keys() {
    if key not in _qr-keys { panic(who + ": qr-bill has no " + repr(key) + "; use " + _qr-keys.map(repr).join(", ")) }
  }
  let font = spec.at("font", default: "Liberation Sans")
  one-of(who, "qr-bill font", font, qr.fonts)
  let lines = spec.at("lines", default: true)
  one-of(who, "qr-bill lines", lines, (true, false))
  // The creditor is the sender, the debtor the recipient, unless given.
  let creditor = spec.at("creditor", default: auto)
  if creditor == auto {
    let address = _plain-lines(sender.at("address", default: ()))
    if type(sender.at("name", default: none)) != str or address == none {
      panic(who + ": the qr-bill needs the sender's name and address as text; give qr-bill: (creditor: (name:, street:, building:, postcode:, town:, country:))")
    }
    creditor = (sender.name,) + address
  }
  let debtor = spec.at("debtor", default: auto)
  if debtor == auto {
    debtor = _plain-lines(recipient)
    if debtor == none {
      panic(who + ": the qr-bill reads the debtor from the recipient, which must then be lines of text; give qr-bill: (debtor: (name:, street:, building:, postcode:, town:, country:)), or debtor: none for a field to fill in")
    }
  }
  let amount = spec.at("amount", default: auto)
  if amount == auto { amount = total }
  else if amount != none { panic(who + ": qr-bill amount must be auto (the total) or none (a field to fill in), got " + repr(amount)) }
  let message = spec.at("message", default: auto)
  if message == auto {
    message = if type(number) in (str, int) { str-for(t, "invoice") + " " + str(number) }
  }
  let b = qr.bill(who, iban: spec.at("iban", default: none), creditor: creditor, debtor: debtor,
    amount: amount, currency: currency, reference: spec.at("reference", default: auto),
    number: number, message: message)
  // At the bottom edge of the page, the note to cut along the line above
  // it; a float, so it moves to a new page when the text leaves no room.
  let height = qr.payment-part-height - t.margin.bottom
  place(bottom + left, float: true, clearance: u(t, 2), block(width: 100%, height: height, {
    [#metadata(b)<swiss-payment-part>]
    if lines {
      place(top + left, dy: -u(t, 1), text(size: t.size.small, fill: t.gray, qr.labels(t.lang).separate))
    }
    place(bottom + left, dx: -t.margin.left, dy: t.margin.bottom,
      qr.payment-part(b, lang: t.lang, font: font, lines: lines))
  }))
}

// ---- Layout -------------------------------------------------------------------

// The column spans of the item table, in grid columns: number,
// description, quantity, price, (VAT,) amount.
#let _spans(with-vat) = if with-vat { (1, 4, 2, 2, 1, 2) } else { (1, 5, 2, 2, 2) }

#let _item-table(t, items, with-vat) = layout(size => {
  let spans = _spans(with-vat)
  // Every column but the last takes its gutter as the cell's right inset.
  let widths = spans.slice(0, -1).map(n => span-width(t, n, size.width) + t.gutter) + (1fr,)
  let right = if with-vat { (2, 3, 4, 5) } else { (2, 3, 4) }
  let head = (
    str-for(t, "position"), str-for(t, "description"), str-for(t, "quantity"),
    str-for(t, "unit-price"), ..if with-vat { (str-for(t, "vat"),) }, str-for(t, "amount"),
  )
  let last = spans.len() - 1
  table(
    columns: widths,
    // the last column ends on the text edge, as the totals under it
    inset: (x, y) => (left: 0pt, right: if x == last { 0pt } else { t.gutter }, y: u(t, 0.5)),
    align: (x, y) => if x in right { end } else { start },
    table.header(..head),
    ..items.enumerate().map(((k, i)) => (
      str(k + 1),
      md(i.description),
      [#_number(t, i.quantity)#if i.unit != none [#"\u{202F}"#md(i.unit)]],
      _price(t, i.price),
      ..if with-vat { (if i.vat == none { [–] } else { _percent(t, i.vat) },) },
      _money(t, i.amount),
    )).flatten(),
  )
})

// The sums under the table: labels in columns 7–10, amounts in 11–12, the
// total bold under a regular rule.
#let _totals(t, sums, currency, prices, discount, vat-rate) = layout(size => {
  let label-x = span-width(t, 6, size.width) + t.gutter
  let label-w = span-width(t, 4, size.width) + t.gutter
  let row(label, value, strong: false, fill: auto) = {
    set text(fill: if fill == auto { t.ink } else { fill })
    set text(weight: "bold") if strong
    pad(left: label-x, grid(columns: (label-w, 1fr), label, align(end, value)))
  }
  let lines = ()
  let has-vat = vat-rate != none
  if discount != none {
    lines.push(row(str-for(t, "subtotal"), _money(t, sums.subtotal)))
    let what = if type(discount) == ratio {
      [#str-for(t, "discount") #_percent(t, _share(discount))]
    } else { str-for(t, "discount") }
    lines.push(row(what, _money(t, -sums.discount)))
  }
  if has-vat and prices == "net" {
    lines.push(row(str-for(t, "net-total"), _money(t, sums.net)))
  }
  // only rates with something to tax: a free item adds no VAT line
  let vat-lines = sums.groups.filter(g => g.rate != none and g.rate > decimal(0) and g.base != decimal(0)).map(g => (
    [#if prices == "net" { str-for(t, "vat") } else { str-for(t, "vat-included") } #_percent(t, g.rate) #str-for(t, "vat-on") #_money(t, g.base)],
    _money(t, g.vat),
  ))
  if prices == "net" { for (l, v) in vat-lines { lines.push(row(l, v)) } }
  if sums.rounding != decimal(0) { lines.push(row(str-for(t, "rounding"), _money(t, sums.rounding))) }

  block(above: u(t, 1), below: 0pt, {
    set par(spacing: leading(t, "body"))
    for l in lines { block(above: leading(t, "body"), below: 0pt, l) }
    // a rule between the sums and the total; the table's own rule above
    // a total that stands alone
    if lines.len() > 0 {
      block(above: u(t, 1), below: u(t, 1),
        pad(left: label-x, line(length: 100%, stroke: t.stroke.regular + t.ink)))
    }
    row([#str-for(t, "total") #currency], _money(t, sums.total), strong: true)
    // Gross prices: the VAT they include, grey, under the total.
    if prices == "gross" {
      for (l, v) in vat-lines { block(above: leading(t, "body"), below: 0pt, row(l, v, fill: t.gray)) }
    }
  })
})

/// Invoice for a Swiss window envelope: the items, VAT per rate, a
/// discount and the totals, exact to the cent.
///
/// - sender: (name:, address: lines, contact: dict | list, vat-number:)
///   as for the letter; vat-number joins the reference line
/// - recipient: lines (array or string with newlines) or content
/// - number: none (default) | text | int. The invoice number, in the
///   subject, the reference line and the QR-bill
/// - date: auto (default, today) | datetime | content
/// - due: 30 (default) | int, days after the date | datetime | content |
///   none. The date to pay by, in the reference line
/// - place: none (default) | content, before the date
/// - subject: auto (default, "Invoice" and the number) | content
/// - references: () (default). More ((label, value), ..) or (label: value, ..)
///   for the reference line, e.g. (Customer: "K-204")
/// - items: list of (description:, quantity:, unit:, price:, vat:); quantity
///   is 1 and vat the vat-rate when left out
/// - currency: "CHF" (default) | "EUR"
/// - vat-rate: 8.1 (default) | none. The VAT in per cent for items without
///   their own; none when the sender charges no VAT
/// - prices: "net" (default) | "gross". Prices without VAT (VAT is added),
///   or with VAT (VAT is shown as included)
/// - discount: none (default) | ratio | int | float. A share, e.g. 5%, or
///   an amount, e.g. 50, off the subtotal
/// - rounding: auto (default) | 0.05 | 0.01. The step of the total; auto:
///   5 Rappen for CHF, else the cent
/// - qr-bill: none (default) | (iban:, ..). The Swiss QR-bill: a payment
///   part with receipt at the bottom of the last page, see the docs
/// - logo: none | path(..) | image(..). Replaces the name in the letterhead
/// - window: "right" (default) | "left"
/// - window-geometry: dictionary overriding the window, as for the letter
/// - return-address: auto (built from sender) | none | content
/// - fold-marks: true (default) | false
/// - header: auto | none | slots | content, as for the letter
/// - footer: auto | none | slots | content, as for the letter
/// - tokens, accent: design overrides
#let invoice(
  sender: (:),
  recipient: (),
  number: none,
  date: auto,
  due: 30,
  place: none,
  subject: auto,
  references: (),
  items: (),
  currency: "CHF",
  vat-rate: 8.1,
  prices: "net",
  discount: none,
  rounding: auto,
  qr-bill: none,
  logo: none,
  window: "right",
  window-geometry: (:),
  return-address: auto,
  fold-marks: true,
  header: auto,
  footer: auto,
  tokens: (:),
  accent: auto,
  body,
) = {
  one-of("invoice", "currency", currency, ("CHF", "EUR"))
  one-of("invoice", "prices", prices, ("net", "gross"))
  let rounding = if rounding == auto { auto } else { _dec("invoice", "rounding", rounding) }
  if rounding not in (auto, decimal("0.05"), decimal("0.01")) {
    panic("invoice: rounding must be auto, 0.05 or 0.01, got " + str(rounding))
  }
  if discount != none and type(discount) not in (ratio, int, float, decimal, str) {
    panic("invoice: discount must be none, a share such as 5% or an amount such as 50, got " + repr(discount))
  }
  if type(sender) != dictionary {
    panic("invoice: sender must be (name:, address:, contact:), as for the letter, got " + repr(sender))
  }
  let vat-rate = if vat-rate == none { none } else { _dec("invoice", "vat-rate", vat-rate) }
  let rows = invoice-items(items, vat-rate: vat-rate)
  if rows.len() == 0 { panic("invoice: items is empty; add at least one (description:, price:)") }
  let step = if rounding == auto { if currency == "CHF" { decimal("0.05") } else { decimal("0.01") } } else { rounding }
  let sums = invoice-totals(rows, discount: discount, prices: prices, rounding: step)

  // The date to pay by: a number of days after the invoice date.
  let day = if date == auto { datetime.today() } else { date }
  let pay-by = if due == none { none } else if type(due) == int {
    if due < 0 { panic("invoice: due must be 0 days or more, or a date, got " + str(due)) }
    if type(day) != datetime {
      panic("invoice: due: " + str(due) + " counts days from the date, which must then be a datetime, e.g. datetime(year: 2027, month: 1, day: 31)")
    }
    day + duration(days: due)
  } else if type(due) in (datetime, str, content) { due }
  else { panic("invoice: due must be a number of days, e.g. 30, a date or none, got " + repr(due)) }

  let t = resolve(tokens, accent: accent, logo: logo)
  let refs = if type(references) == dictionary { references.pairs() } else { references }
  let lead = ()
  if number != none { lead.push((str-for(t, "invoice-number"), number)) }
  let tail = if pay-by != none { ((str-for(t, "due-date"), format-date(t, pay-by)),) } else { () }
  // The VAT number joins the sender's contact details, beside the window.
  let letter-sender = sender
  let vat-number = letter-sender.remove("vat-number", default: none)
  if vat-number != none {
    letter-sender.contact = pairs-of("invoice", "contact", sender.at("contact", default: none)) + ((str-for(t, "vat-number"), vat-number),)
  }

  // More rates than one: a VAT column says which line has which.
  let with-vat = rows.map(i => i.vat).dedup().len() > 1

  letter(
    sender: letter-sender,
    recipient: recipient,
    place: place,
    date: day,
    subject: if subject == auto {
      [#str-for(t, "invoice")#if number != none [ #number]]
    } else { subject },
    references: lead + refs + tail,
    logo: logo,
    window: window,
    window-geometry: window-geometry,
    return-address: return-address,
    fold-marks: fold-marks,
    header: header,
    footer: footer,
    tokens: tokens,
    accent: accent,
    wide: true,
    after: if qr-bill != none { _payment-part(t, qr-bill, sender, recipient, number, sums.total, currency) },
    content-rules(t, {
      set text(number-width: "tabular")
      _item-table(t, rows, with-vat)
      _totals(t, sums, currency, prices, discount, vat-rate)
      [#metadata((total: sums.total, currency: currency))<swiss-invoice>]
      if body != [] and body != none {
        set text(number-width: t.figures)
        // the text in columns 1–9, as in the letter
        block(above: line-gap(t, 2), layout(size => block(width: span-width(t, 9, size.width), body)))
      }
    }),
  )
}
