// Money math and formatting shared by invoices and receipts.
// All amounts are handled as `decimal` values so that cents never drift.

// Convert an int, float, string or decimal into a decimal.
#let to-dec(value, what: "amount") = {
  if value == none { return decimal(0) }
  let t = type(value)
  if t == decimal { value }
  else if t == int { decimal(value) }
  else if t == float { decimal(str(value)) }
  else if t == str { decimal(value.replace(",", "").replace("$", "").trim()) }
  else { panic("brisk-invoice: " + what + " must be a number or a string, got " + repr(value)) }
}

#let cents(value) = calc.round(to-dec(value), digits: 2)

// Group the digits of a whole number with a separator: "1234567" -> "1,234,567".
#let group-digits(digits, sep) = {
  let out = ""
  let n = digits.len()
  for (i, ch) in digits.clusters().enumerate() {
    if i > 0 and calc.rem(n - i, 3) == 0 { out += sep }
    out += ch
  }
  out
}

/// Format an amount as money, for example `format-money(1234.5)` gives "$1,234.50".
///
/// - value (int, float, str, decimal): The amount.
/// - currency (str): Symbol placed before the number.
/// - thousands (str): Thousands separator.
/// - decimal-mark (str): Separator between dollars and cents.
#let format-money(value, currency: "$", thousands: ",", decimal-mark: ".") = {
  let v = cents(value)
  let negative = v < decimal(0)
  let s = str(calc.abs(v))
  let parts = s.split(".")
  let whole = parts.at(0)
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  while frac.len() < 2 { frac += "0" }
  let out = currency + group-digits(whole, thousands) + decimal-mark + frac.slice(0, 2)
  if negative { "-" + out } else { out }
}

// Show a quantity without trailing zeros: 2 -> "2", 1.50 -> "1.5".
#let format-qty(value) = {
  let s = str(to-dec(value, what: "qty"))
  if s.contains(".") {
    s = s.trim("0", at: end)
    s = s.trim(".", at: end)
  }
  s
}

// Show a rate without trailing zeros: 8.250 -> "8.25%".
#let format-rate(value) = format-qty(value) + "%"

// Normalize one line item. Accepts a dictionary or a short array.
//   (description: "Logo design", qty: 2, price: 150, taxable: true, unit: "hr", note: "...")
//   ("Logo design", 2, 150)
#let normalize-item(item) = {
  let d = if type(item) == array {
    if item.len() < 2 or item.len() > 3 {
      panic("brisk-invoice: an item array must be (description, price) or (description, qty, price), got " + repr(item))
    }
    if item.len() == 2 { (description: item.at(0), qty: 1, price: item.at(1)) }
    else { (description: item.at(0), qty: item.at(1), price: item.at(2)) }
  } else if type(item) == dictionary {
    item
  } else {
    panic("brisk-invoice: each item must be a dictionary or an array, got " + repr(item))
  }
  if "price" not in d {
    panic("brisk-invoice: item is missing a price: " + repr(item))
  }
  let qty = to-dec(d.at("qty", default: 1), what: "qty")
  let price = to-dec(d.at("price"), what: "price")
  (
    description: d.at("description", default: ""),
    note: d.at("note", default: none),
    unit: d.at("unit", default: none),
    sku: d.at("sku", default: none),
    qty: qty,
    price: price,
    amount: cents(qty * price),
    taxable: d.at("taxable", default: true),
  )
}

// Normalize the tax setting into an array of (label, rate) lines.
//   tax-rate: 8.25                                  -> one line labelled with `tax-label`
//   tax-rate: ((label: "State tax", rate: 6.25), (label: "City tax", rate: 2))
#let normalize-taxes(tax-rate, tax-label) = {
  if tax-rate == none { return () }
  if type(tax-rate) == array {
    tax-rate.map(t => {
      if type(t) == dictionary {
        (label: t.at("label", default: tax-label), rate: to-dec(t.at("rate"), what: "tax rate"))
      } else if type(t) == array and t.len() == 2 {
        (label: t.at(0), rate: to-dec(t.at(1), what: "tax rate"))
      } else {
        panic("brisk-invoice: each tax line must be (label: ..., rate: ...), got " + repr(t))
      }
    })
  } else {
    let r = to-dec(tax-rate, what: "tax rate")
    if r == decimal(0) { () } else { ((label: tax-label, rate: r),) }
  }
}

/// Compute every total for a list of items. Returns a dictionary of decimals:
/// `items`, `subtotal`, `discount`, `taxable`, `taxes` (array of label, rate, amount),
/// `tax`, `shipping`, `total`, `paid` and `balance`.
///
/// The discount is taken before tax. When only some items are taxable, the discount
/// is shared between taxable and non-taxable items in proportion to their value.
/// Each tax line is rounded to the cent (half away from zero).
#let totals(
  items,
  discount: 0,
  discount-rate: none,
  tax-rate: 0,
  tax-label: "Sales tax",
  shipping: 0,
  shipping-taxable: false,
  paid: 0,
) = {
  let items = items.map(normalize-item)
  let subtotal = items.fold(decimal(0), (acc, it) => acc + it.amount)
  let taxable-subtotal = items.filter(it => it.taxable).fold(decimal(0), (acc, it) => acc + it.amount)

  let disc = if discount-rate != none {
    cents(subtotal * to-dec(discount-rate, what: "discount rate") / 100)
  } else {
    cents(discount)
  }
  if disc < decimal(0) { panic("brisk-invoice: discount must not be negative") }
  if disc > subtotal { disc = subtotal }

  let taxable-discount = if subtotal == decimal(0) { decimal(0) } else {
    cents(disc * taxable-subtotal / subtotal)
  }
  let ship = cents(shipping)
  let taxable = taxable-subtotal - taxable-discount + (if shipping-taxable { ship } else { decimal(0) })

  let taxes = normalize-taxes(tax-rate, tax-label).map(t => (
    label: t.label,
    rate: t.rate,
    amount: cents(taxable * t.rate / 100),
  ))
  let tax = taxes.fold(decimal(0), (acc, t) => acc + t.amount)
  let total = subtotal - disc + tax + ship
  let paid = cents(paid)
  (
    items: items,
    subtotal: subtotal,
    discount: disc,
    discount-rate: if discount-rate == none { none } else { to-dec(discount-rate) },
    taxable: taxable,
    taxes: taxes,
    tax: tax,
    shipping: ship,
    total: total,
    paid: paid,
    balance: total - paid,
  )
}

// Render a date. Accepts a datetime, a string or content.
#let format-date(value, fmt) = {
  if value == none { none }
  else if type(value) == datetime { value.display(fmt) }
  else { value }
}
