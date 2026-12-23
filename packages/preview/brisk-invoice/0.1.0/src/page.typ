// Full page layout used by `invoice` and by `receipt(layout: "page")`.
#import "core.typ": totals, format-money, format-qty, format-rate, format-date

// A party (seller, buyer, ship to) can be a dictionary or plain content.
//   (name: "Contoso Ltd", address: ("1 Main St", "Austin, TX 78701"), email: "...", phone: "...", extra: ("Tax ID ...",))
#let party-lines(p) = {
  if p == none { return () }
  if type(p) != dictionary { return (p,) }
  let lines = ()
  let addr = p.at("address", default: none)
  if addr != none {
    if type(addr) == array { lines += addr } else { lines.push(addr) }
  }
  for key in ("phone", "email", "website") {
    let v = p.at(key, default: none)
    if v != none { lines.push(v) }
  }
  let extra = p.at("extra", default: none)
  if extra != none {
    if type(extra) == array { lines += extra } else { lines.push(extra) }
  }
  lines
}

#let party-name(p) = if type(p) == dictionary { p.at("name", default: none) } else { none }

#let party-block(label, p, accent) = {
  if p == none { return none }
  block(breakable: false, {
    block(below: 0.6em, text(size: 0.8em, weight: "bold", fill: accent, tracking: 0.06em, upper(label)))
    let name = party-name(p)
    if name != none { text(weight: "bold", name); linebreak() }
    party-lines(p).join(linebreak())
  })
}

#let meta-table(rows) = {
  let rows = rows.filter(r => r.at(1) != none)
  if rows.len() == 0 { return none }
  grid(
    columns: (auto, auto),
    column-gutter: 1.2em,
    row-gutter: 0.55em,
    align: (left, right),
    ..rows.map(r => (text(fill: luma(90), r.at(0)), text(weight: "medium", r.at(1)))).flatten()
  )
}

#let items-table(t, money, accent, labels) = {
  let header-cell(body, al) = table.cell(fill: accent, align: al, text(fill: white, weight: "bold", body))
  let has-non-taxable = t.items.any(it => not it.taxable)
  table(
    columns: (1fr, auto, auto, auto),
    stroke: none,
    inset: (x: 0.6em, y: 0.55em),
    fill: (_, y) => if y > 0 and calc.even(y) { luma(246) },
    table.header(
      header-cell(labels.description, left),
      header-cell(labels.qty, right),
      header-cell(labels.price, right),
      header-cell(labels.amount, right),
    ),
    ..t.items.map(it => {
      let desc = {
        it.description
        if it.sku != none { text(fill: luma(110), size: 0.85em, " (" + it.sku + ")") }
        if it.note != none { linebreak(); text(fill: luma(110), size: 0.85em, it.note) }
        if has-non-taxable and not it.taxable {
          linebreak(); text(fill: luma(110), size: 0.85em, labels.non-taxable)
        }
      }
      let qty = format-qty(it.qty) + if it.unit != none { " " + it.unit } else { "" }
      (
        table.cell(align: left, desc),
        table.cell(align: right, qty),
        table.cell(align: right, money(it.price)),
        table.cell(align: right, money(it.amount)),
      )
    }).flatten(),
    table.hline(stroke: 0.6pt + luma(200)),
  )
}

#let totals-block(t, money, accent, labels, show-paid, kind, change) = {
  let rows = ((labels.subtotal, money(t.subtotal)),)
  if t.discount > decimal(0) {
    let label = labels.discount + if t.discount-rate != none { " (" + format-rate(t.discount-rate) + ")" } else { "" }
    rows.push((label, money(-t.discount)))
  }
  for tx in t.taxes {
    rows.push((tx.label + " (" + format-rate(tx.rate) + ")", money(tx.amount)))
  }
  if t.shipping > decimal(0) { rows.push((labels.shipping, money(t.shipping))) }

  let after = ()
  if show-paid {
    after.push((labels.paid, money(t.paid)))
    if kind == "invoice" {
      after.push((strong(labels.balance), strong(money(t.balance))))
    } else if change != none {
      after.push((labels.change, money(change)))
    }
  }

  block(breakable: false, width: 100%, {
    grid(
      columns: (1fr, auto),
      column-gutter: 1.5em,
      row-gutter: 0.6em,
      align: (left, right),
      ..rows.flatten(),
    )
    v(0.5em)
    block(
      fill: accent,
      inset: (x: 0.7em, y: 0.6em),
      width: 100%,
      radius: 2pt,
      grid(
        columns: (1fr, auto),
        align: (left, right),
        text(fill: white, weight: "bold", labels.total),
        text(fill: white, weight: "bold", money(t.total)),
      ),
    )
    if after.len() > 0 {
      v(0.5em)
      grid(
        columns: (1fr, auto),
        column-gutter: 1.5em,
        row-gutter: 0.6em,
        align: (left, right),
        ..after.flatten(),
      )
    }
  })
}

#let page-document(
  kind: "invoice",
  title: "Invoice",
  seller: none,
  buyer: none,
  buyer-label: "Bill to",
  ship-to: none,
  logo: none,
  meta: (),
  items: (),
  discount: 0,
  discount-rate: none,
  tax-rate: 0,
  tax-label: "Sales tax",
  shipping: 0,
  shipping-taxable: false,
  paid: 0,
  show-paid: false,
  change: none,
  status: none,
  notes: none,
  payment-info: none,
  terms-text: none,
  footer: none,
  currency: "$",
  accent: rgb("#2563eb"),
  paper: "us-letter",
  font: "Libertinus Serif",
  font-size: 10pt,
  labels: (:),
  body: none,
) = {
  let labels = (
    description: "Description",
    qty: "Qty",
    price: "Unit price",
    amount: "Amount",
    subtotal: "Subtotal",
    discount: "Discount",
    shipping: "Shipping",
    total: if kind == "invoice" { "Total" } else { "Total paid" },
    paid: "Amount paid",
    balance: "Balance due",
    change: "Change",
    non-taxable: "Not taxable",
    notes: "Notes",
    payment: "Payment",
    terms: "Terms",
    page: "Page",
    of: "of",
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
  let doc-number = meta.find(r => r.at(1) != none)
  set document(
    title: title + if doc-number != none { " " + doc-number.at(1) } else { "" },
    author: if type(seller-name) == str { seller-name } else { () },
  )
  set page(
    paper: paper,
    margin: (x: 0.8in, top: 0.75in, bottom: 0.9in),
    footer: context {
      set text(size: 0.8em, fill: luma(110))
      let total-pages = counter(page).final().first()
      grid(
        columns: (1fr, auto),
        if footer != none { footer },
        if total-pages > 1 {
          labels.page + " " + str(counter(page).get().first()) + " " + labels.of + " " + str(total-pages)
        },
      )
    },
  )
  set text(font: font, size: font-size, fill: luma(25))
  set par(justify: false)

  // Header: seller on the left, title and details on the right.
  grid(
    columns: (1fr, auto),
    column-gutter: 2em,
    {
      if logo != none { block(below: 0.8em, logo) }
      if seller-name != none {
        block(below: 0.7em, text(size: 1.5em, weight: "bold", fill: accent, seller-name))
      }
      if seller != none { text(fill: luma(60), party-lines(seller).join(linebreak())) }
    },
    align(right, {
      block(below: 0.9em, {
        text(size: 2.2em, weight: "bold", tracking: 0.04em, upper(title))
        if status != none {
          h(0.6em)
          box(
            stroke: 1.2pt + accent,
            inset: (x: 0.4em, y: 0.25em),
            radius: 2pt,
            baseline: -0.2em,
            text(fill: accent, weight: "bold", size: 0.9em, upper(status)),
          )
        }
      })
      meta-table(meta)
    }),
  )

  v(1.6em)
  if buyer != none or ship-to != none {
    grid(
      columns: (1fr, 1fr),
      column-gutter: 2em,
      party-block(buyer-label, buyer, accent),
      party-block(labels.at("ship-to", default: "Ship to"), ship-to, accent),
    )
    v(1.4em)
  }

  items-table(t, money, accent, labels)
  v(0.6em)

  grid(
    columns: (1fr, 18em),
    column-gutter: 2.5em,
    {
      let section(label, content) = if content != none {
        block(breakable: false, below: 1.1em, {
          block(below: 0.6em, text(size: 0.8em, weight: "bold", fill: accent, tracking: 0.06em, upper(label)))
          content
        })
      }
      section(labels.notes, notes)
      section(labels.payment, payment-info)
      section(labels.terms, terms-text)
    },
    totals-block(t, money, accent, labels, show-paid, kind, change),
  )

  if body != none {
    v(1.2em)
    body
  }
}
