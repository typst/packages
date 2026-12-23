// The public invoice and receipt functions.
// lib.typ re-exports only invoice, receipt, totals and format-money.
#import "core.typ": totals, format-money, to-dec, cents, format-date
#import "page.typ": page-document
#import "thermal.typ": thermal-document

// Body content can be passed positionally (or through a show rule).
// Unknown named arguments are reported instead of being ignored.
#let take-body(fn-name, extra) = {
  if extra.named().len() > 0 {
    panic("brisk-invoice: unknown argument(s) for " + fn-name + ": " + extra.named().keys().join(", "))
  }
  let pos = extra.pos()
  if pos.len() > 1 { panic("brisk-invoice: " + fn-name + " takes at most one body argument") }
  pos.at(0, default: none)
}

/// A US style invoice on a full page (US Letter by default).
///
/// Use it as a function call, `#invoice(seller: ..., items: ...)`, or as a show
/// rule, `#show: invoice.with(...)`. Any document body is placed after the totals.
#let invoice(
  seller: none,
  buyer: none,
  ship-to: none,
  logo: none,
  number: none,
  date: none,
  due-date: none,
  payment-terms: none,
  po-number: none,
  details: (),
  items: (),
  discount: 0,
  discount-rate: none,
  tax-rate: 0,
  tax-label: "Sales tax",
  shipping: 0,
  shipping-taxable: false,
  amount-paid: 0,
  status: none,
  notes: none,
  payment-info: none,
  terms: none,
  footer: none,
  title: "Invoice",
  currency: "$",
  date-format: "[month repr:long] [day padding:none], [year]",
  accent: rgb("#2563eb"),
  paper: "us-letter",
  font: "Libertinus Serif",
  font-size: 10pt,
  labels: (:),
  ..extra,
) = {
  let body = take-body("invoice", extra)
  let meta = (
    ("Invoice no.", number),
    ("Date", format-date(date, date-format)),
    ("Due date", format-date(due-date, date-format)),
    ("Terms", payment-terms),
    ("PO number", po-number),
  ) + details
  page-document(
    kind: "invoice",
    title: title,
    seller: seller,
    buyer: buyer,
    buyer-label: labels.at("bill-to", default: "Bill to"),
    ship-to: ship-to,
    logo: logo,
    meta: meta,
    items: items,
    discount: discount,
    discount-rate: discount-rate,
    tax-rate: tax-rate,
    tax-label: tax-label,
    shipping: shipping,
    shipping-taxable: shipping-taxable,
    paid: amount-paid,
    show-paid: to-dec(amount-paid) > decimal(0),
    status: status,
    notes: notes,
    payment-info: payment-info,
    terms-text: terms,
    footer: footer,
    currency: currency,
    accent: accent,
    paper: paper,
    font: font,
    font-size: font-size,
    labels: labels,
    body: body,
  )
}

/// A sales receipt. `layout: "thermal"` (default) gives a narrow 80 mm till roll;
/// `layout: "page"` gives a full page receipt in the same style as `invoice`.
///
/// When `tendered` is set, the receipt shows the amount paid and the change due.
#let receipt(
  seller: none,
  buyer: none,
  logo: none,
  number: none,
  date: none,
  time: none,
  cashier: none,
  details: (),
  items: (),
  discount: 0,
  discount-rate: none,
  tax-rate: 0,
  tax-label: "Sales tax",
  shipping: 0,
  shipping-taxable: false,
  payment-method: none,
  tendered: none,
  notes: none,
  footer: "Thank you for your purchase!",
  title: "Sales receipt",
  layout: "thermal",
  width: 80mm,
  currency: "$",
  date-format: "[month padding:zero]/[day padding:zero]/[year]",
  accent: rgb("#2563eb"),
  paper: "us-letter",
  font: auto,
  font-size: auto,
  labels: (:),
  ..extra,
) = {
  let body = take-body("receipt", extra)
  if layout not in ("thermal", "page") {
    panic("brisk-invoice: receipt layout must be \"thermal\" or \"page\", got " + repr(layout))
  }
  let t = totals(
    items,
    discount: discount,
    discount-rate: discount-rate,
    tax-rate: tax-rate,
    tax-label: tax-label,
    shipping: shipping,
    shipping-taxable: shipping-taxable,
  )
  let paid = if tendered == none { t.total } else { cents(tendered) }
  let change = if tendered != none and paid > t.total { paid - t.total } else { none }

  if layout == "thermal" {
    let meta = (
      ("Receipt", number),
      ("Date", format-date(date, date-format)),
      ("Time", time),
      ("Cashier", cashier),
    ) + details
    thermal-document(
      seller: seller,
      logo: logo,
      meta: meta,
      items: items,
      discount: discount,
      discount-rate: discount-rate,
      tax-rate: tax-rate,
      tax-label: tax-label,
      shipping: shipping,
      shipping-taxable: shipping-taxable,
      payment-method: payment-method,
      paid: paid,
      change: change,
      notes: notes,
      footer: footer,
      currency: currency,
      width: width,
      font: if font == auto { "DejaVu Sans Mono" } else { font },
      font-size: if font-size == auto { 8pt } else { font-size },
      labels: labels,
      body: body,
    )
  } else {
    let meta = (
      ("Receipt no.", number),
      ("Date", format-date(date, date-format)),
      ("Time", time),
      ("Cashier", cashier),
      ("Payment", payment-method),
    ) + details
    page-document(
      kind: "receipt",
      title: title,
      seller: seller,
      buyer: buyer,
      buyer-label: labels.at("sold-to", default: "Sold to"),
      logo: logo,
      meta: meta,
      items: items,
      discount: discount,
      discount-rate: discount-rate,
      tax-rate: tax-rate,
      tax-label: tax-label,
      shipping: shipping,
      shipping-taxable: shipping-taxable,
      paid: paid,
      show-paid: tendered != none,
      change: change,
      status: "Paid",
      notes: notes,
      footer: footer,
      currency: currency,
      accent: accent,
      paper: paper,
      font: if font == auto { "Libertinus Serif" } else { font },
      font-size: if font-size == auto { 10pt } else { font-size },
      labels: labels,
      body: body,
    )
  }
}
