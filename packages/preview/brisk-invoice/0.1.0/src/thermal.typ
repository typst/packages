// Narrow till-roll layout for `receipt(layout: "thermal")`.
#import "core.typ": totals, format-money, format-qty, format-rate, format-date
#import "page.typ": party-lines, party-name

#let thermal-document(
  seller: none,
  logo: none,
  meta: (),
  items: (),
  discount: 0,
  discount-rate: none,
  tax-rate: 0,
  tax-label: "Sales tax",
  shipping: 0,
  shipping-taxable: false,
  payment-method: none,
  paid: 0,
  change: none,
  notes: none,
  footer: none,
  currency: "$",
  width: 80mm,
  font: "DejaVu Sans Mono",
  font-size: 8pt,
  labels: (:),
  body: none,
) = {
  let labels = (
    subtotal: "SUBTOTAL",
    discount: "DISCOUNT",
    shipping: "SHIPPING",
    total: "TOTAL",
    payment: "PAID",
    change: "CHANGE",
    items: "ITEMS",
    non-taxable: "N",
  ) + labels
  let money(v) = format-money(v, currency: currency)
  let t = totals(
    items,
    discount: discount,
    discount-rate: discount-rate,
    tax-rate: tax-rate,
    tax-label: tax-label,
    shipping: shipping,
    shipping-taxable: shipping-taxable,
    paid: paid,
  )

  let seller-name = party-name(seller)
  set document(
    title: "Receipt",
    author: if type(seller-name) == str { seller-name } else { () },
  )
  set page(width: width, height: auto, margin: (x: 4mm, top: 6mm, bottom: 8mm))
  set text(font: font, size: font-size, fill: black)
  set par(justify: false, leading: 0.5em, spacing: 0.6em)

  let rule = line(length: 100%, stroke: (thickness: 0.6pt, dash: "dashed"))
  // When some items are not taxable, every row gets a narrow marker column
  // so that all amounts stay lined up.
  let has-non-taxable = t.items.any(it => not it.taxable)
  let row(left-side, right-side, mark: none, bold: false) = {
    let w = if bold { "bold" } else { "regular" }
    grid(
      columns: (1fr, auto, if has-non-taxable { 1.6em } else { 0pt }),
      column-gutter: (0.8em, 0pt),
      align: (left, right, right),
      text(weight: w, left-side),
      text(weight: w, right-side),
      mark,
    )
  }

  // Store header.
  align(center, {
    if logo != none { logo; v(0.4em, weak: true) }
    if seller-name != none { text(size: 1.35em, weight: "bold", upper(seller-name)) }
    v(0.3em, weak: true)
    if seller != none { party-lines(seller).join(linebreak()) }
  })
  v(0.3em)
  rule
  for r in meta.filter(r => r.at(1) != none) { row(r.at(0), r.at(1)) }
  rule

  // Items: description on its own line, then qty x price and the amount.
  for it in t.items {
    block(breakable: false, spacing: 0.55em, {
      it.description
      if it.sku != none { " " + it.sku }
      linebreak()
      row(
        h(1.2em) + format-qty(it.qty) + " x " + money(it.price) + if it.unit != none { "/" + it.unit } else { "" },
        money(it.amount),
        mark: if not it.taxable { labels.non-taxable },
      )
    })
  }
  rule
  row(labels.subtotal, money(t.subtotal))
  if t.discount > decimal(0) {
    let label = labels.discount + if t.discount-rate != none { " " + format-rate(t.discount-rate) } else { "" }
    row(label, money(-t.discount))
  }
  for tx in t.taxes { row(upper(tx.label) + " " + format-rate(tx.rate), money(tx.amount)) }
  if t.shipping > decimal(0) { row(labels.shipping, money(t.shipping)) }
  v(0.2em)
  text(size: 1.25em, row(labels.total, money(t.total), bold: true))
  v(0.2em)
  rule
  if payment-method != none or t.paid > decimal(0) {
    row(
      labels.payment + if payment-method != none { " " + upper(payment-method) } else { "" },
      money(if t.paid > decimal(0) { t.paid } else { t.total }),
    )
  }
  if change != none { row(labels.change, money(change)) }
  row(labels.items, format-qty(t.items.fold(decimal(0), (acc, it) => acc + it.qty)))
  if has-non-taxable { text(size: 0.9em, labels.non-taxable + " = not taxable") }
  rule

  if notes != none { align(center, notes) }
  if footer != none {
    v(0.4em)
    align(center, text(weight: "bold", footer))
  }
  if body != none { body }
}
