// Swiss QR-bill: the payment part with receipt at the bottom of an invoice.
//
// Built after the Swiss Implementation Guidelines for the QR-bill
// (SIX, version 2.4, valid from 14 November 2026) and the Style Guide
// QR-bill (version 1.1, valid from 1 January 2026).
//
// The standard wins over the design rules of this library, and only inside
// the payment part: its measures are fixed in millimetres, its fonts are
// Liberation Sans, Arial, Helvetica or Frutiger, its sizes 6 to 11 pt,
// black only. Nothing of the grid, the tokens or the accent reaches it.

// ---- Checks -------------------------------------------------------------------

/// The height of the payment part with receipt, at the bottom of the page.
#let payment-part-height = 105mm

// The characters a Swiss QR Code may hold (IG 4.1.1): Basic Latin, Latin-1
// Supplement, Latin Extended-A, Ș ș Ț ț and €. Not the soft hyphen
// (U+00AD): it does not print, so the code would hold what nobody reads.
#let _allowed(c) = {
  let n = str.to-unicode(c)
  ((0x20 <= n and n <= 0x7E) or (0xA0 <= n and n <= 0x17F) or (0x218 <= n and n <= 0x21B) or n == 0x20AC) and n != 0xAD
}

#let _text(who, name, value, max, required: false) = {
  if value == none or value == "" {
    if required { panic(who + ": qr-bill needs " + name) }
    return ""
  }
  if type(value) != str {
    panic(who + ": qr-bill " + name + " must be text (a string), got " + repr(value))
  }
  // No-break spaces and runs of spaces read as one space on paper: the
  // code holds the same.
  let v = value.replace("\u{A0}", " ").replace(regex(" {2,}"), " ").trim()
  for c in v.clusters() {
    for ch in c.codepoints() {
      if not _allowed(ch) {
        panic(who + ": qr-bill " + name + " holds " + repr(ch) + ", which a Swiss QR Code may not hold (Latin letters, digits and punctuation only)")
      }
    }
  }
  if v.clusters().len() > max {
    panic(who + ": qr-bill " + name + " has " + str(v.clusters().len()) + " characters, at most " + str(max) + " are allowed")
  }
  v
}

// The value of a letter or digit for the modulo 97 checks: 0–9, A = 10 … Z = 35.
#let _alnum-value(c) = {
  let n = str.to-unicode(c)
  if 48 <= n and n <= 57 { str(n - 48) } else { str(n - 55) }
}

// A long number (as digits) modulo 97, digit by digit.
#let _mod97(digits) = digits.clusters().fold(0, (r, d) => calc.rem(r * 10 + int(d), 97))

/// An IBAN without spaces, in capitals, if it is a valid IBAN of
/// Switzerland or Liechtenstein (21 characters, check digits modulo 97).
#let check-iban(who, value) = {
  if type(value) != str { panic(who + ": qr-bill iban must be text, e.g. \"CH93 0076 2011 6238 5295 7\", got " + repr(value)) }
  let iban = upper(value.replace(regex("[\\s\u{A0}]"), ""))
  // country, check digits, the institution (5 digits), the account
  if iban.match(regex("^(CH|LI)[0-9]{7}[0-9A-Z]{12}$")) == none {
    panic(who + ": qr-bill iban must be a Swiss or Liechtenstein IBAN of 21 characters (CH or LI, then 19 digits and letters), got " + repr(value))
  }
  let moved = iban.slice(4) + iban.slice(0, 4)
  if _mod97(moved.clusters().map(_alnum-value).join()) != 1 {
    panic(who + ": qr-bill iban " + repr(value) + " has wrong check digits; check it for a typing error")
  }
  iban
}

/// Whether an IBAN is a QR-IBAN: its institution (QR-IID, positions 5 to 9)
/// lies between 30000 and 31999 (IG 2.8).
#let is-qr-iban(iban) = {
  let iid = int(iban.slice(4, 9))
  30000 <= iid and iid <= 31999
}

// The modulo 10 recursive check digit of a string of digits (IG Annex B).
#let _mod10-table = (0, 9, 4, 6, 8, 2, 7, 1, 3, 5)
#let mod10-check(digits) = {
  let carry = digits.clusters().fold(0, (c, d) => _mod10-table.at(calc.rem(c + int(d), 10)))
  calc.rem(10 - carry, 10)
}

// A reference as text, its spaces left out.
#let _reference-text(who, value) = {
  if type(value) != str {
    panic(who + ": qr-bill reference must be text in quotes, e.g. \"21 00000 00003 13947 14300 09017\", got " + repr(value))
  }
  value.replace(regex("[\\s\u{A0}]"), "")
}

/// A QR reference (27 digits, the last the modulo 10 recursive check
/// digit), checked; spaces are left out.
#let check-qrr(who, value) = {
  let r = _reference-text(who, value)
  if r.match(regex("^[0-9]{27}$")) == none {
    panic(who + ": qr-bill reference with a QR-IBAN must be a QR reference of 27 digits, got " + repr(value))
  }
  if r.match(regex("^0+$")) != none { panic(who + ": qr-bill reference may not be only zeros") }
  if mod10-check(r.slice(0, 26)) != int(r.slice(26)) {
    panic(who + ": qr-bill reference " + repr(value) + " has a wrong check digit (the last one); check it for a typing error")
  }
  r
}

/// A QR reference from the digits of `number` (e.g. the invoice number
/// "2027-014"): spaces, hyphens, points and slashes left out, zeros in front
/// up to 26 digits, then the check digit. A number with letters gives none:
/// "A-1" and "B-1" would give the same reference.
#let make-qrr(who, number) = {
  let ask = who + ": a QR-IBAN needs a QR reference; give qr-bill: (reference: \"..\"), or an invoice number of digits as text, e.g. number: \"2027-014\""
  if type(number) not in (str, int) { panic(ask) }
  let n = str(number)
  if n.match(regex("^[0-9 ./-]+$")) == none { panic(ask + " (" + repr(n) + " has letters or other signs)") }
  let digits = n.replace(regex("[^0-9]"), "")
  if digits == "" or digits.match(regex("^0+$")) != none { panic(ask) }
  if digits.len() > 26 { panic(who + ": the invoice number has more than 26 digits, too many for a QR reference") }
  let body = "0" * (26 - digits.len()) + digits
  body + str(mod10-check(body))
}

/// A Creditor Reference (ISO 11649: RF, two check digits, 1 to 21 letters
/// and digits), checked; spaces are left out, letters set in capitals.
#let check-scor(who, value) = {
  let r = upper(_reference-text(who, value))
  if r.match(regex("^RF[0-9]{2}[0-9A-Z]{1,21}$")) == none {
    panic(who + ": qr-bill reference with an IBAN must be a Creditor Reference, RF and 3 to 23 letters and digits, e.g. \"RF18 5390 0754 7034\", got " + repr(value))
  }
  let moved = r.slice(4) + r.slice(0, 4)
  if _mod97(moved.clusters().map(_alnum-value).join()) != 1 {
    panic(who + ": qr-bill reference " + repr(value) + " has wrong check digits; check it for a typing error")
  }
  r
}

// ---- Addresses ------------------------------------------------------------------

#let _address-keys = ("name", "street", "building", "postcode", "town", "country")

// The old country letters before a postcode ("FL-9490 Vaduz", "D-80331")
// as ISO 3166 codes, which the code must hold.
#let _country-prefixes = (FL: "LI", D: "DE", A: "AT", F: "FR", I: "IT", B: "BE", L: "LU", NL: "NL")

/// A structured address (IG 4.3.1): name, street, building number,
/// postcode, town and country, each checked against its length.
/// `value`: a dictionary with these keys, or address lines to read it from
/// ("Name", .., "Street 12", "8000 Town").
#let address(who, role, value) = {
  let a = if type(value) == dictionary {
    for key in value.keys() {
      if key not in _address-keys {
        panic(who + ": qr-bill " + role + " has no " + repr(key) + "; use " + _address-keys.map(repr).join(", "))
      }
    }
    value
  } else if type(value) == array and value.len() >= 2 and value.all(l => type(l) == str) {
    // Read it from the address lines: the name first, the postcode and
    // town last, the street with its number before them; lines in between
    // (a contact person, "c/o") are not part of the structured address.
    let ask = "; give the address as (name:, street:, building:, postcode:, town:, country:)"
    let last = value.last().trim().match(regex("^(?:([A-Z]{1,2})[- ])?([0-9]{4,5})\\s+(.+)$"))
    if last == none {
      panic(who + ": qr-bill cannot read the " + role + "'s postcode and town from " + repr(value.last())
        + " (the last line, e.g. \"8000 Zurich\" or \"DE-79539 Lörrach\")" + ask)
    }
    let (prefix, postcode, town) = last.captures
    let country = if prefix != none and prefix in _country-prefixes { _country-prefixes.at(prefix) }
    else if prefix != none and prefix.len() == 2 { prefix }
    else if prefix != none {
      panic(who + ": qr-bill does not know the country " + repr(prefix) + " in " + repr(value.last()) + ask)
    } else if postcode.len() == 4 {
      // four digits: Switzerland, or Liechtenstein for 9485–9498
      if 9485 <= int(postcode) and int(postcode) <= 9498 { "LI" } else { "CH" }
    } else {
      panic(who + ": qr-bill cannot tell the " + role + "'s country from " + repr(value.last())
        + "; write it before the postcode, e.g. \"DE-" + postcode + " " + town + "\"" + ask)
    }
    let street = none
    let building = none
    if value.len() >= 3 {
      let s = value.at(-2).trim()
      let m = s.match(regex("^(.*\\S)\\s+([0-9]+\\s?[a-zA-Z]?)$"))
      if m != none { (street, building) = m.captures } else { street = s }
    }
    (name: value.first(), street: street, building: building, postcode: postcode, town: town, country: country)
  } else {
    panic(who + ": qr-bill " + role + " must be (name:, street:, building:, postcode:, town:, country:) or address lines, got " + repr(value))
  }
  let country = upper(a.at("country", default: "CH"))
  if country.match(regex("^[A-Z]{2}$")) == none {
    panic(who + ": qr-bill " + role + " country must be a two-letter code, e.g. \"CH\", got " + repr(country))
  }
  (
    name: _text(who, role + " name", a.at("name", default: none), 70, required: true),
    street: _text(who, role + " street", a.at("street", default: none), 70),
    building: _text(who, role + " building", a.at("building", default: none), 16),
    postcode: _text(who, role + " postcode", a.at("postcode", default: none), 16, required: true),
    town: _text(who, role + " town", a.at("town", default: none), 35, required: true),
    country: country,
  )
}

// ---- The Swiss QR Code -----------------------------------------------------------

/// Everything the payment part shows and the code holds, checked:
/// (iban:, creditor:, amount:, currency:, debtor:, reference-type:,
/// reference:, message:).
/// - iban: the IBAN or QR-IBAN of the creditor
/// - creditor, debtor: structured addresses (see `address`); debtor none
///   leaves a field to fill in by hand
/// - amount: a decimal, or none for a field to fill in by hand
/// - reference: auto | none | a QR reference or Creditor Reference. auto:
///   with a QR-IBAN a QR reference made from the digits of `number`,
///   with an IBAN none
/// - message: none | text, at most 140 characters
#let bill(who, iban: none, creditor: none, debtor: none, amount: none, currency: "CHF",
          reference: auto, number: none, message: none) = {
  if currency not in ("CHF", "EUR") { panic(who + ": a QR-bill is in CHF or EUR, got " + repr(currency)) }
  let iban = check-iban(who, iban)
  let qr = is-qr-iban(iban)
  if qr and currency != "CHF" {
    panic(who + ": a QR-IBAN can only be used for invoices in CHF; for EUR use the ordinary IBAN of the account")
  }
  let (kind, ref) = if qr {
    if reference == none { panic(who + ": a QR-IBAN needs a QR reference; give the account's ordinary IBAN for a bill without one") }
    ("QRR", if reference == auto { make-qrr(who, number) } else { check-qrr(who, reference) })
  } else if reference == none or reference == auto {
    ("NON", "")
  } else {
    if type(reference) != str { panic(who + ": qr-bill reference must be text, got " + repr(reference)) }
    if reference.replace(" ", "").match(regex("^[0-9]{27}$")) != none {
      panic(who + ": a QR reference needs a QR-IBAN; with the IBAN " + iban + " use a Creditor Reference (RF..)")
    }
    ("SCOR", check-scor(who, reference))
  }
  if amount != none {
    if amount < decimal("0.01") or amount > decimal("999999999.99") {
      panic(who + ": the amount of a QR-bill must be from 0.01 to 999 999 999.99, got " + str(amount) + "; for nothing to pay leave out the QR-bill")
    }
  }
  (
    iban: iban,
    creditor: address(who, "creditor", creditor),
    amount: amount,
    currency: currency,
    debtor: if debtor == none { none } else { address(who, "debtor", debtor) },
    reference-type: kind,
    reference: ref,
    message: _text(who, "message", message, 140),
  )
}

// The amount as the code holds it: two decimals, a point, no separators.
#let _amount-data(v) = {
  let s = str(calc.round(v, digits: 2))
  let (whole, frac) = if s.contains(".") { s.split(".") } else { (s, "") }
  whole + "." + (frac + "00").slice(0, 2)
}

/// The content of the Swiss QR Code (IG 4.2.2), the lines joined with LF,
/// none after the last.
#let qr-data(b) = {
  let addr(a) = if a == none { ("",) * 7 } else {
    ("S", a.name, a.street, a.building, a.postcode, a.town, a.country)
  }
  let lines = (
    "SPC", "0200", "1",
    b.iban,
    ..addr(b.creditor),
    ..("",) * 7,                      // ultimate creditor: for future use, empty
    if b.amount == none { "" } else { _amount-data(b.amount) },
    b.currency,
    ..addr(b.debtor),
    b.reference-type,
    b.reference,
    b.message,
    "EPD",
  )
  let data = lines.join("\n")
  // the standard's limit; the fields' own limits keep a bill below it
  if data.clusters().len() > 997 { panic("qr-bill: the code would hold more than 997 characters; shorten the message or the addresses") }
  data
}

// ---- Display ------------------------------------------------------------------

// IBAN and Creditor Reference in blocks of 4 from the left; a QR reference
// in blocks of 5 from the right (2 + 5 × 5).
#let _blocks(s, n) = range(0, s.len(), step: n).map(i => s.slice(i, calc.min(i + n, s.len()))).join(" ")
#let _qrr-blocks(s) = s.slice(0, 2) + " " + _blocks(s.slice(2), 5)

// The amount as printed: a space between thousands, a point, two decimals.
#let _amount-text(v) = {
  let (whole, frac) = _amount-data(v).split(".")
  let digits = whole.clusters()
  let parts = ()
  while digits.len() > 3 {
    parts.insert(0, digits.slice(-3).join())
    digits = digits.slice(0, -3)
  }
  parts.insert(0, digits.join())
  parts.join(" ") + "." + frac
}

#let _address-lines(a) = {
  let street = (a.street, a.building).filter(x => x != "").join(" ")
  let town = (if a.country != "CH" { a.country + "-" } else { "" }) + a.postcode + " " + a.town
  (a.name, street, town).filter(x => x != "" and x != none)
}

// The labels of the payment part (IG Annex C), per language.
#let _labels = (
  en: (receipt: "Receipt", payment: "Payment part", account: "Account / Payable to", reference: "Reference",
    info: "Additional information", payable-by: "Payable by", payable-by-blank: "Payable by (name/address)",
    currency: "Currency", amount: "Amount", acceptance: "Acceptance point", separate: "Separate before paying in"),
  de: (receipt: "Empfangsschein", payment: "Zahlteil", account: "Konto / Zahlbar an", reference: "Referenz",
    info: "Zusätzliche Informationen", payable-by: "Zahlbar durch", payable-by-blank: "Zahlbar durch (Name/Adresse)",
    currency: "Währung", amount: "Betrag", acceptance: "Annahmestelle", separate: "Vor der Einzahlung abzutrennen"),
  fr: (receipt: "Récépissé", payment: "Section paiement", account: "Compte / Payable à", reference: "Référence",
    info: "Informations supplémentaires", payable-by: "Payable par", payable-by-blank: "Payable par (nom/adresse)",
    currency: "Monnaie", amount: "Montant", acceptance: "Point de dépôt", separate: "A détacher avant le versement"),
  it: (receipt: "Ricevuta", payment: "Sezione pagamento", account: "Conto / Pagabile a", reference: "Riferimento",
    info: "Informazioni supplementari", payable-by: "Pagabile da", payable-by-blank: "Pagabile da (nome/indirizzo)",
    currency: "Valuta", amount: "Importo", acceptance: "Punto di accettazione", separate: "Da staccare prima del versamento"),
)

/// The headings of the payment part in a language (IG Annex C):
/// "en" | "de" | "fr" | "it"; another language gets the English ones.
#let labels(lang) = _labels.at(lang, default: _labels.en)

/// The fonts the standard allows (IG 3.4).
#let fonts = ("Liberation Sans", "Arial", "Helvetica", "Frutiger")

// A field to fill in by hand: black corner marks 3 mm long, 0.75 pt
// (Style Guide, p. 7).
#let _blank(w, h) = block(width: w, height: h, {
  let s = 0.75pt + black
  for (x, y, dx, dy) in ((0mm, 0mm, 1, 1), (w, 0mm, -1, 1), (0mm, h, 1, -1), (w, h, -1, -1)) {
    place(top + left, line(start: (x, y), end: (x + dx * 3mm, y), stroke: s))
    place(top + left, line(start: (x, y), end: (x, y + dy * 3mm), stroke: s))
  }
})

// The Swiss cross over the middle of the code, 7 × 7 mm (IG 6.4.2): a
// white border, a black square, the white cross of the flag (arms 6 by
// 20 of 32 parts).
#let _cross = box(width: 7mm, height: 7mm, fill: white, inset: 0.5mm,
  box(width: 6mm, height: 6mm, fill: black, {
    place(center + horizon, rect(width: 6mm * 6 / 32, height: 6mm * 20 / 32, fill: white, stroke: none))
    place(center + horizon, rect(width: 6mm * 20 / 32, height: 6mm * 6 / 32, fill: white, stroke: none))
  }))

// Lines of text `spacing` apart, baseline to baseline (Style Guide p. 15):
// each line is exactly that high.
#let _lines(size, spacing, weight: "regular", lines) = {
  set text(size: size, weight: weight, top-edge: spacing * 0.8, bottom-edge: -spacing * 0.2)
  set par(leading: 0pt, spacing: 0pt)
  for (k, line) in lines.enumerate() {
    if k > 0 { linebreak() }
    line
  }
}

// A heading and its values, the heading bold and 2 pt smaller (IG 3.4).
#let _part(sizes, heading, values) = {
  let (head, value, spacing) = sizes
  stack(block(_lines(head, spacing, weight: "bold", (heading,))), block(_lines(value, spacing, values)))
}

/// The payment part with receipt, 210 × 105 mm, to place at the bottom
/// edge of an A4 page. Nothing of the document's design reaches it: the
/// standard fixes its measures, fonts and sizes.
/// - b: the checked data from `bill`
/// - lang: "en" (default) | "de" | "fr" | "it", the language of the
///   headings; another language gets the English ones
/// - font: one of `fonts`
/// - lines: true (default; a bill sent as PDF: a line above and between
///   receipt and payment part to cut along) | false (perforated paper)
#let payment-part(b, lang: "en", font: "Liberation Sans", lines: true) = {
  import "@preview/tiaoma:0.4.0"
  let l = labels(lang)
  // no fallback: a missing font shows as boxes (and a warning), never as
  // another font the standard does not allow
  set text(font: font, fallback: false, fill: black, lang: lang, hyphenate: false, number-width: "proportional",
    tracking: 0pt, spacing: 100%, ligatures: true, features: (:))
  set par(justify: false, first-line-indent: 0pt, hanging-indent: 0pt)
  // only the spaces given here, none from the document
  set block(spacing: 0pt, above: 0pt, below: 0pt, inset: 0pt, outset: 0pt, fill: none, stroke: none)

  let account = (_blocks(b.iban, 4),) + _address-lines(b.creditor)
  let ref = if b.reference-type == "QRR" { _qrr-blocks(b.reference) }
    else if b.reference-type == "SCOR" { _blocks(b.reference, 4) }
  let amount = if b.amount != none { _amount-text(b.amount) }

  // Sizes as (heading, value, line spacing).
  let receipt-sizes = (6pt, 8pt, 9pt)
  let payment-sizes = (8pt, 10pt, 11pt)

  // The information, blocks one empty line apart (Style Guide p. 15).
  let info(receipt, width) = {
    let sizes = if receipt { receipt-sizes } else { payment-sizes }
    let gap = sizes.at(2)
    let blocks = (_part(sizes, l.account, account),)
    if ref != none { blocks.push(_part(sizes, l.reference, (ref,))) }
    if not receipt and b.message != "" { blocks.push(_part(sizes, l.info, (b.message,))) }
    blocks.push(if b.debtor != none {
      _part(sizes, l.payable-by, _address-lines(b.debtor))
    } else {
      block(_lines(sizes.at(0), gap, weight: "bold", (l.payable-by-blank,)))
      v(1mm, weak: false)
      if receipt { _blank(52mm, 20mm) } else { _blank(65mm, 25mm) }
    })
    block(width: width, stack(spacing: gap, ..blocks.map(x => block(width: width, x))))
  }

  // Currency and amount side by side. Without an amount a field to fill
  // in, placed as in the Style Guide (p. 7): in the receipt 30 × 10 mm at
  // the right, level with the headings; in the payment part 40 × 15 mm
  // beside the currency.
  let amounts(receipt) = {
    let (head, value, _) = if receipt { receipt-sizes } else { payment-sizes }
    let spacing = if receipt { 11pt } else { 13pt }
    let gap = if receipt { 13mm } else { 15mm }
    let currency = _part((head, value, spacing), l.currency, (b.currency,))
    if amount != none {
      grid(columns: (gap, 1fr), currency, _part((head, value, spacing), l.amount, (amount,)))
    } else if receipt {
      grid(columns: (gap, 1fr), currency, _lines(head, spacing, weight: "bold", (l.amount,)))
      place(top + right, _blank(30mm, 10mm))
    } else {
      grid(columns: (gap, 1fr), currency, _lines(head, spacing, weight: "bold", (l.amount,)))
      place(top + left, dx: 9mm, dy: 5mm, _blank(40mm, 15mm))
    }
  }

  // Where too much text would run out of its section, stop: the
  // standard forbids anything outside it, and cutting it off loses data.
  // (Measured in its own context, inside the styles set here.)
  let fit(what, body, width, height) = box(width: width, height: height, context {
    let h = measure(block(width: width, body)).height
    if h > height {
      panic("qr-bill: the " + what + " does not fit its section (" + str(calc.round(h.mm(), digits: 1))
        + " of " + str(height.mm()) + " mm); shorten the addresses or the message")
    }
    body
  })

  box(width: 210mm, height: 105mm, {
    set align(top + left)
    // Receipt, 62 mm wide: title, information, amount, acceptance point
    place(top + left, dx: 5mm, dy: 5mm, _lines(11pt, 11pt, weight: "bold", (l.receipt,)))
    place(top + left, dx: 5mm, dy: 12mm, fit("receipt", info(true, 52mm), 52mm, 56mm))
    place(top + left, dx: 5mm, dy: 68mm, box(width: 52mm, height: 14mm, amounts(true)))
    place(top + left, dx: 5mm, dy: 82mm, box(width: 52mm, height: 18mm,
      align(right, _lines(6pt, 8pt, weight: "bold", (l.acceptance,)))))
    // Payment part, 148 mm wide: title, code and amount left, information right
    place(top + left, dx: 67mm, dy: 5mm, _lines(11pt, 11pt, weight: "bold", (l.payment,)))
    place(top + left, dx: 67mm, dy: 17mm, box(width: 46mm, height: 46mm, {
      // error correction level M (option-1: 2), the bytes as UTF-8
      tiaoma.qrcode(bytes(qr-data(b)), options: (input-mode: "data", option-1: 2), fill: black, width: 46mm, height: 46mm)
      place(center + horizon, _cross)
    }))
    place(top + left, dx: 67mm, dy: 68mm, box(width: 46mm, height: 22mm, amounts(false)))
    place(top + left, dx: 118mm, dy: 5mm, fit("payment part", info(false, 87mm), 87mm, 95mm))
    // Lines to cut along, for a bill sent as PDF (IG 3.7)
    if lines {
      place(top + left, line(length: 210mm, stroke: 0.5pt + black))
      place(top + left, dx: 62mm, line(angle: 90deg, length: 105mm, stroke: 0.5pt + black))
    }
  })
}
