// Full-page B2B commercial invoice template for Paymos crypto settlements.

#import "catalog.typ": (
  paymos-stablecoins,
  resolve-network,
  validate-asset,
  validate-currency,
  validate-invoice-id,
  validate-invoice-status,
)
#import "components.typ": (
  calculate-invoice-totals,
  paymos-asset-badge,
  paymos-checkout-callout,
  paymos-line-items,
  paymos-network-badges,
  paymos-palette,
  paymos-status-badge,
  tabular-text,
)

#let render-party-block(heading-label, party) = {
  if type(party) != dictionary {
    panic("paymos-invoice: seller and buyer must be dictionaries.")
  }
  let name = party.at("name", default: none)
  let address = party.at("address", default: ())
  let tax-id = party.at("tax-id", default: none)
  let email = party.at("email", default: none)
  let website = party.at("website", default: none)

  block(
    width: 100%,
    breakable: false,
    stroke: (top: 0.8pt + paymos-palette.border-strong),
    inset: (top: 7pt),
  )[
    #text(size: 7.2pt, weight: "semibold", fill: paymos-palette.ink-subtle, tracking: 0.6pt)[#upper(heading-label)]
    #v(3pt)
    #if name != none [
      #text(size: 10pt, weight: "bold", fill: paymos-palette.ink)[#name]
      #v(2pt)
    ]
    #set text(size: 8.5pt, fill: paymos-palette.ink-muted)
    #set par(leading: 0.55em)
    #if type(address) == array {
      for line in address {
        [#line#linebreak()]
      }
    } else if address != none {
      [#address#linebreak()]
    }
    #if tax-id != none [Tax / VAT ID: #tax-id#linebreak()]
    #if email != none [#email#linebreak()]
    #if website != none [#website]
  ]
}

/// Full-page B2B commercial invoice and Paymos crypto payment summary template.
///
/// Apply via `#show: paymos-invoice.with(...)` or call directly with body content.
#let paymos-invoice(
  invoice-number: "INV-2026-0001",
  external-order-id: none,
  paymos-invoice-id: none,
  issue-date: none,
  due-date: none,
  status: "awaiting_payment",
  currency: "USD",
  seller: (:),
  buyer: (:),
  items: (),
  tax-percent: none,
  tax-label: "Tax",
  discount: none,
  discount-label: "Discount",
  fee-pass-through: none,
  fee-label: "Processing fee",
  checkout: none,
  accepted-assets: ("USDT", "USDC", "USD1", "DAI", "XAUT"),
  accepted-networks: ("TRC20", "ERC20", "ARBITRUM", "BASE", "SOL"),
  notes: none,
  footer-note: none,
  paper: "a4",
  font: "Libertinus Serif",
  mono-font: "DejaVu Sans Mono",
  accent-color: paymos-palette.accent,
  body,
) = {
  if type(seller) != dictionary {
    panic("paymos-invoice: seller must be a dictionary.")
  }
  if type(buyer) != dictionary {
    panic("paymos-invoice: buyer must be a dictionary.")
  }
  if type(items) != array {
    panic("paymos-invoice: items must be an array of line-item dictionaries.")
  }

  let valid-inv-num = validate-invoice-id(invoice-number, label: "invoice-number")
  let valid-order-id = if external-order-id != none {
    validate-invoice-id(external-order-id, label: "external-order-id")
  } else {
    none
  }
  let valid-paymos-id = if paymos-invoice-id != none {
    validate-invoice-id(paymos-invoice-id, label: "paymos-invoice-id")
  } else {
    none
  }
  let valid-status = validate-invoice-status(status)
  let valid-currency = validate-currency(currency)

  // Validate accepted assets list (strictly separating stablecoins from gold-backed XAUT).
  let stablecoin-list = ()
  let gold-list = ()
  if accepted-assets != none {
    if type(accepted-assets) != array {
      panic("paymos-invoice: accepted-assets must be an array of asset symbols or none.")
    }
    for asset in accepted-assets {
      let code = validate-asset(asset)
      if code in paymos-stablecoins {
        if code not in stablecoin-list { stablecoin-list.push(code) }
      } else if code not in gold-list {
        gold-list.push(code)
      }
    }
  }

  // Validate accepted networks list upfront.
  if accepted-networks != none {
    if type(accepted-networks) != array {
      panic("paymos-invoice: accepted-networks must be an array of network names/codes or none.")
    }
    for net in accepted-networks {
      let _ = resolve-network(net)
    }
  }

  let computed = if items.len() > 0 {
    calculate-invoice-totals(
      items,
      currency: valid-currency,
      tax-percent: tax-percent,
      discount: discount,
      fee-pass-through: fee-pass-through,
    )
  } else {
    none
  }

  let seller-name = seller.at("name", default: none)
  let seller-tagline = seller.at("tagline", default: none)
  let doc-title = if type(seller-name) == str and seller-name.trim().len() > 0 {
    "Invoice " + valid-inv-num + " — " + seller-name.trim()
  } else {
    "Invoice " + valid-inv-num
  }
  let doc-author = if type(seller-name) == str and seller-name.trim().len() > 0 {
    seller-name.trim()
  } else {
    ()
  }

  set document(
    title: doc-title,
    author: doc-author,
  )

  set page(
    paper: paper,
    margin: (top: 17mm, bottom: 20mm, x: 18mm),
    footer: context {
      set text(size: 7.5pt, fill: paymos-palette.ink-subtle)
      line(length: 100%, stroke: 0.5pt + paymos-palette.border)
      v(4pt)
      grid(
        columns: (1fr, auto),
        align: (left, right),
        if footer-note != none {
          footer-note
        } else {
          [Crypto settlement powered by #link("https://paymos.io")[Paymos] · Verify final settlement via server-side webhooks.]
        },
        tabular-text[Page #counter(page).display("1 / 1", both: true)],
      )
    },
  )

  set text(font: font, size: 9.5pt, fill: paymos-palette.ink)
  set par(justify: false, leading: 0.6em)
  show raw: set text(font: mono-font, size: 8.4pt)

  // --- Header Band ---
  grid(
    columns: (1fr, auto),
    align: (left + top, right + top),
    column-gutter: 16pt,
    [
      #if seller-name != none {
        stack(
          dir: ttb,
          spacing: 3pt,
          text(size: 14pt, weight: "bold", fill: paymos-palette.ink)[#seller-name],
          ..if seller-tagline != none {
            (text(size: 8.5pt, fill: paymos-palette.ink-muted)[#seller-tagline],)
          } else {
            ()
          },
        )
      }
    ],
    [
      #stack(
        dir: ttb,
        spacing: 5pt,
        align(right)[
          #text(size: 18pt, weight: "bold", fill: accent-color, tracking: 0.8pt)[INVOICE]
        ],
        align(right)[#paymos-status-badge(valid-status)],
      )
    ],
  )

  v(10pt)

  // --- Metadata Bar ---
  let meta-entries = (
    ("Invoice No.", 1.05fr, text(font: mono-font, size: 8pt, weight: "semibold")[#valid-inv-num]),
  )
  if issue-date != none {
    meta-entries.push(("Issue Date", 0.8fr, tabular-text[#issue-date]))
  }
  if due-date != none {
    meta-entries.push(("Due Date", 0.8fr, tabular-text[#due-date]))
  }
  if valid-order-id != none {
    meta-entries.push(("Order Ref.", 1fr, text(font: mono-font, size: 7.8pt)[#valid-order-id]))
  }
  if valid-paymos-id != none {
    meta-entries.push(("Paymos ID", 1.55fr, text(font: mono-font, size: 7.3pt)[#valid-paymos-id]))
  }

  block(
    width: 100%,
    fill: paymos-palette.surface-cream,
    stroke: 0.6pt + paymos-palette.border,
    radius: 4pt,
    inset: (x: 10pt, y: 7pt),
  )[
    #grid(
      columns: meta-entries.map(e => e.at(1)),
      column-gutter: 8pt,
      ..meta-entries.map(e => stack(
        dir: ttb,
        spacing: 3pt,
        text(size: 6.7pt, weight: "semibold", fill: paymos-palette.ink-subtle, tracking: 0.45pt)[#upper(e.at(0))],
        text(size: 8.4pt, fill: paymos-palette.ink)[#e.at(2)],
      ))
    )
  ]

  v(12pt)

  // --- Bill From / Bill To ---
  if seller.len() > 0 or buyer.len() > 0 {
    grid(
      columns: (1fr, 1fr),
      column-gutter: 18pt,
      render-party-block("Bill From", seller),
      render-party-block("Bill To", buyer),
    )
    v(14pt)
  }

  // --- Line Items & Totals ---
  if items.len() > 0 {
    paymos-line-items(
      items,
      currency: valid-currency,
      tax-percent: tax-percent,
      tax-label: tax-label,
      discount: discount,
      discount-label: discount-label,
      fee-pass-through: fee-pass-through,
      fee-label: fee-label,
      accent-color: accent-color,
    )
    v(12pt)
  }

  // --- Paymos Hosted Checkout Callout ---
  if checkout != none {
    if type(checkout) != dictionary {
      panic("paymos-invoice: checkout must be a dictionary or none.")
    }
    if "payment-url" not in checkout {
      panic("paymos-invoice: checkout dictionary must include 'payment-url'.")
    }
    let chk-invoice-id = checkout.at(
      "invoice-id",
      default: if valid-paymos-id != none { valid-paymos-id } else { valid-inv-num },
    )
    let chk-currency = checkout.at("currency", default: valid-currency)
    let chk-amount = checkout.at("amount", default: auto)
    let resolved-amount = if chk-amount == auto {
      if computed == none {
        panic("paymos-invoice: checkout.amount must be specified when items is empty.")
      }
      computed.total
    } else {
      chk-amount
    }

    paymos-checkout-callout(
      checkout.payment-url,
      chk-invoice-id,
      resolved-amount,
      chk-currency,
      asset: checkout.at("asset", default: none),
      network: checkout.at("network", default: none),
      expires-at: checkout.at("expires-at", default: none),
      label: checkout.at("label", default: "Open Paymos Hosted Checkout"),
      accent-color: accent-color,
      mono-font: mono-font,
    )
    v(10pt)
  }

  // --- Accepted Settlement Assets & Deposit Networks Strip ---
  if (stablecoin-list.len() > 0 or gold-list.len() > 0) or (accepted-networks != none and accepted-networks.len() > 0) {
    block(
      width: 100%,
      breakable: false,
      stroke: (top: 0.6pt + paymos-palette.border),
      inset: (top: 8pt),
    )[
      #text(size: 7.2pt, weight: "semibold", fill: paymos-palette.ink-subtle, tracking: 0.55pt)[ACCEPTED PAYMOS SETTLEMENT OPTIONS]
      #v(5pt)
      #if stablecoin-list.len() > 0 or gold-list.len() > 0 [
        #set text(size: 8pt, fill: paymos-palette.ink-muted)
        #if stablecoin-list.len() > 0 [
          Stablecoins:#h(5pt)#stablecoin-list.map(a => paymos-asset-badge(a)).join(h(4pt))
        ]
        #if stablecoin-list.len() > 0 and gold-list.len() > 0 { h(10pt) }
        #if gold-list.len() > 0 [
          Gold-backed asset:#h(5pt)#gold-list.map(a => paymos-asset-badge(a)).join(h(4pt))
        ]
        #v(5pt)
      ]
      #if accepted-networks != none and accepted-networks.len() > 0 [
        #text(size: 7.8pt, fill: paymos-palette.ink-muted)[Mainnet deposit networks:]
        #v(3pt)
        #paymos-network-badges(accepted-networks)
      ]
    ]
    v(8pt)
  }

  // --- Notes & Optional Additional Document Body ---
  if notes != none {
    block(
      width: 100%,
      breakable: false,
      stroke: (top: 0.6pt + paymos-palette.border),
      inset: (top: 7pt),
    )[
      #text(size: 7.2pt, weight: "semibold", fill: paymos-palette.ink-subtle, tracking: 0.55pt)[NOTES & PAYMENT TERMS]
      #v(3pt)
      #text(size: 8.3pt, fill: paymos-palette.ink-muted)[#notes]
    ]
  }

  if body != [] {
    v(6pt)
    body
  }
}
