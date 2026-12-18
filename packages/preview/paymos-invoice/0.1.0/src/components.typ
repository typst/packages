// Editorial B2B UI components for Paymos invoices and payment summaries.
// Designed for crisp paged rendering with bundled Typst fonts and zero
// external package dependencies.

#import "decimal.typ": (
  add-decimals,
  compute-percentage,
  format-decimal,
  mul-decimal,
  parse-decimal,
  round-decimal,
)
#import "catalog.typ": (
  currency-decimals,
  paymos-assets,
  paymos-invoice-statuses,
  paymos-networks,
  resolve-network,
  validate-asset,
  validate-asset-network,
  validate-checkout-url,
  validate-currency,
  validate-invoice-id,
  validate-invoice-status,
)

/// Paymos editorial neutral + deep-emerald color palette.
#let paymos-palette = (
  ink: rgb("#14171F"),
  ink-muted: rgb("#525B6B"),
  ink-subtle: rgb("#707887"),
  surface-cream: rgb("#FAF8F4"),
  surface-tint: rgb("#F3EFE8"),
  border: rgb("#E2DCD2"),
  border-strong: rgb("#C8C0B2"),
  accent: rgb("#0F5132"),
  accent-soft: rgb("#E7F3EC"),
  gold-ink: rgb("#7A520B"),
  gold-bg: rgb("#FBF3DF"),
  gold-border: rgb("#E3CB8E"),
)

#let status-tone-styles = (
  "amber": (fg: rgb("#8A4F08"), bg: rgb("#FEF4E2"), border: rgb("#EED39C"), dot: rgb("#C67A12")),
  "blue": (fg: rgb("#1B4F8A"), bg: rgb("#EBF3FC"), border: rgb("#B8D2F0"), dot: rgb("#2A6DB8")),
  "green": (fg: rgb("#0F5132"), bg: rgb("#E7F4EC"), border: rgb("#A9D5BA"), dot: rgb("#167A4B")),
  "teal": (fg: rgb("#11595E"), bg: rgb("#E6F4F4"), border: rgb("#A9D4D6"), dot: rgb("#177B82")),
  "orange": (fg: rgb("#9A3D10"), bg: rgb("#FDEEE6"), border: rgb("#F0C2A8"), dot: rgb("#C85219")),
  "slate": (fg: rgb("#49505F"), bg: rgb("#F0F2F5"), border: rgb("#CFD5DF"), dot: rgb("#6C7585")),
  "red": (fg: rgb("#942232"), bg: rgb("#FCEAED"), border: rgb("#EAB6BE"), dot: rgb("#C03045")),
)

#let tabular-text(body, ..args) = text(
  number-type: "lining",
  number-width: "tabular",
  ..args,
  body,
)

#let trimmed-frac-len(value) = {
  let raw = str(value)
  let dot = raw.position(".")
  if dot == none {
    0
  } else {
    raw.slice(dot + 1).trim("0", at: end).len()
  }
}

/// Render a validated monetary amount enforcing exact currency minor-unit
/// precision on a non-breaking tabular numeric span.
#let paymos-amount(
  amount,
  currency,
  scale: auto,
  thousands-sep: ",",
  decimal-sep: ".",
  show-currency: true,
) = {
  let code = validate-currency(currency)
  let decimals = if scale == auto {
    currency-decimals(code)
  } else if type(scale) == int and scale >= 0 and scale <= 12 {
    scale
  } else {
    panic("paymos-invoice: scale must be auto or an integer between 0 and 12.")
  }
  let dec-val = parse-decimal(
    amount,
    allow-negative: false,
    max-decimals: decimals,
    label: "amount",
  )
  let formatted = format-decimal(
    dec-val,
    scale: decimals,
    thousands-sep: thousands-sep,
    decimal-sep: decimal-sep,
  )
  box(tabular-text(
    if show-currency { formatted + "\u{00A0}" + code } else { formatted },
  ))
}

/// Render a styled Paymos `InvoiceStatus` badge.
/// Supports all 9 canonical Paymos invoice statuses: `awaiting_client`,
/// `awaiting_payment`, `confirming`, `underpaid_waiting`, `paid`, `paid_over`,
/// `underpaid`, `expired`, and `cancelled`.
#let paymos-status-badge(status) = {
  let key = validate-invoice-status(status)
  let meta = paymos-invoice-statuses.at(key)
  let style = status-tone-styles.at(meta.tone)
  box(
    fill: style.bg,
    stroke: 0.6pt + style.border,
    radius: 99pt,
    inset: (x: 7pt, y: 3pt),
    baseline: 18%,
  )[
    #set text(size: 7.5pt, weight: "semibold", fill: style.fg, tracking: 0.35pt)
    #box(
      width: 4.5pt,
      height: 4.5pt,
      radius: 99pt,
      fill: style.dot,
      baseline: -15%,
    )#h(4pt)#upper(meta.label)
  ]
}

/// Render a validated settlement asset badge (`USDT`, `USDC`, `USD1`, `DAI`, or
/// gold-backed `XAUT`), optionally paired with a validated compatible deposit network.
#let paymos-asset-badge(asset, network: none) = {
  let canon-asset = validate-asset(asset)
  let net-label = none
  if network != none {
    let pair = validate-asset-network(canon-asset, network)
    net-label = paymos-networks.at(pair.network).name
  }
  let meta = paymos-assets.at(canon-asset)
  let is-gold = meta.category == "gold-backed"

  let bg = if is-gold { paymos-palette.gold-bg } else { paymos-palette.surface-tint }
  let border = if is-gold { paymos-palette.gold-border } else { paymos-palette.border-strong }
  let fg = if is-gold { paymos-palette.gold-ink } else { paymos-palette.ink }

  box(
    fill: bg,
    stroke: 0.55pt + border,
    radius: 3pt,
    inset: (x: 5.5pt, y: 2.5pt),
    baseline: 16%,
  )[
    #set text(size: 7.5pt, fill: fg)
    #strong(canon-asset)
    #if is-gold {
      text(size: 6.8pt, fill: paymos-palette.gold-ink)[ · Gold]
    }
    #if net-label != none {
      text(size: 7pt, fill: paymos-palette.ink-muted)[ · #net-label]
    }
  ]
}

/// Render a wrapped strip of validated Paymos mainnet deposit network badges.
#let paymos-network-badges(networks, show-code: false) = {
  if type(networks) != array or networks.len() == 0 {
    panic("paymos-invoice: paymos-network-badges expects a non-empty array of networks.")
  }

  let seen = ()
  for item in networks {
    let code = resolve-network(item)
    if code not in seen {
      seen.push(code)
    }
  }

  let pills = seen.map(code => {
    let meta = paymos-networks.at(code)
    let caption = if show-code and meta.name != meta.code {
      meta.name + " (" + meta.code + ")"
    } else {
      meta.name
    }
    box(
      fill: paymos-palette.surface-cream,
      stroke: 0.55pt + paymos-palette.border-strong,
      radius: 3pt,
      inset: (x: 5.5pt, y: 2.3pt),
      baseline: 15%,
    )[
      #text(size: 7.4pt, weight: "medium", fill: paymos-palette.ink)[#caption]
    ]
  })

  block(spacing: 0pt)[#pills.join(h(4pt))]
}

/// Compute exact arbitrary-precision invoice line totals, subtotal, discount,
/// tax, optional fee pass-through, and grand total using Typst `decimal`.
#let calculate-invoice-totals(
  items,
  currency: "USD",
  tax-percent: none,
  discount: none,
  fee-pass-through: none,
) = {
  let code = validate-currency(currency)
  let scale = currency-decimals(code)

  if type(items) != array or items.len() == 0 {
    panic("paymos-invoice: items must be a non-empty array of line-item dictionaries.")
  }

  let computed-lines = ()
  let line-totals = ()

  for (idx, item) in items.enumerate() {
    if type(item) != dictionary {
      panic("paymos-invoice: line item #" + str(idx + 1) + " must be a dictionary.")
    }
    if "description" not in item or "quantity" not in item or "unit-price" not in item {
      panic(
        "paymos-invoice: line item #"
          + str(idx + 1)
          + " must provide 'description', 'quantity', and 'unit-price'.",
      )
    }
    let desc = item.description
    if type(desc) == str and desc.trim().len() == 0 {
      panic("paymos-invoice: line item #" + str(idx + 1) + " description must not be empty.")
    }
    let qty = parse-decimal(
      item.quantity,
      allow-negative: false,
      label: "line item #" + str(idx + 1) + " quantity",
    )
    let unit-price = parse-decimal(
      item.unit-price,
      allow-negative: false,
      label: "line item #" + str(idx + 1) + " unit-price",
    )
    let line-total = round-decimal(mul-decimal(qty, unit-price), scale: scale)
    line-totals.push(line-total)
    computed-lines.push((
      description: desc,
      details: item.at("details", default: none),
      unit: item.at("unit", default: none),
      quantity: qty,
      unit-price: unit-price,
      total: line-total,
    ))
  }

  let subtotal = round-decimal(add-decimals(line-totals), scale: scale)
  let raw-discount = if discount == none {
    decimal(0)
  } else {
    parse-decimal(
      discount,
      allow-negative: false,
      max-decimals: scale,
      label: "discount",
    )
  }

  if raw-discount > subtotal {
    panic("paymos-invoice: discount must not exceed the invoice subtotal.")
  }
  let discount-dec = round-decimal(raw-discount, scale: scale)

  let taxable-subtotal = round-decimal(subtotal - discount-dec, scale: scale)

  let tax-pct-dec = if tax-percent == none {
    none
  } else {
    parse-decimal(tax-percent, allow-negative: false, label: "tax-percent")
  }
  let tax-dec = if tax-pct-dec == none {
    round-decimal(decimal(0), scale: scale)
  } else {
    compute-percentage(taxable-subtotal, tax-pct-dec, scale: scale)
  }

  let fee-dec = if fee-pass-through == none {
    round-decimal(decimal(0), scale: scale)
  } else {
    round-decimal(
      parse-decimal(
        fee-pass-through,
        allow-negative: false,
        max-decimals: scale,
        label: "fee-pass-through",
      ),
      scale: scale,
    )
  }

  let grand-total = round-decimal(taxable-subtotal + tax-dec + fee-dec, scale: scale)

  (
    currency: code,
    scale: scale,
    lines: computed-lines,
    subtotal: subtotal,
    discount: discount-dec,
    taxable-subtotal: taxable-subtotal,
    tax-percent: tax-pct-dec,
    tax: tax-dec,
    fee: fee-dec,
    total: grand-total,
  )
}

#let format-quantity(qty) = {
  let raw = str(qty)
  if "." in raw {
    raw.trim("0", at: end).trim(".", at: end)
  } else {
    raw
  }
}

/// Render a commercial B2B line-items table with exact `decimal` calculations
/// and right-aligned tabular summary totals.
/// Metered unit prices with sub-minor-unit precision (e.g. `0.0025 USD`) retain
/// their significant fractional digits in the Unit Price column.
#let paymos-line-items(
  items,
  currency: "USD",
  tax-percent: none,
  tax-label: "Tax",
  discount: none,
  discount-label: "Discount",
  fee-pass-through: none,
  fee-label: "Processing fee",
  thousands-sep: ",",
  accent-color: paymos-palette.accent,
) = {
  let calc-res = calculate-invoice-totals(
    items,
    currency: currency,
    tax-percent: tax-percent,
    discount: discount,
    fee-pass-through: fee-pass-through,
  )
  let code = calc-res.currency
  let scale = calc-res.scale

  let rows = ()
  for line in calc-res.lines {
    let qty-str = format-quantity(line.quantity)
    let qty-display = if line.unit != none {
      qty-str + "\u{00A0}" + str(line.unit)
    } else {
      qty-str
    }
    let unit-scale = calc.min(12, calc.max(scale, trimmed-frac-len(line.unit-price)))
    let desc-cell = [
      #text(weight: "medium", fill: paymos-palette.ink)[#line.description]
      #if line.details != none [
        #linebreak()
        #text(size: 8pt, fill: paymos-palette.ink-muted)[#line.details]
      ]
    ]
    rows.push(desc-cell)
    rows.push(tabular-text(size: 9pt, fill: paymos-palette.ink-muted)[#qty-display])
    rows.push(tabular-text(size: 9pt, fill: paymos-palette.ink-muted)[#format-decimal(line.unit-price, scale: unit-scale, thousands-sep: thousands-sep)])
    rows.push(tabular-text(size: 9pt, weight: "medium", fill: paymos-palette.ink)[#format-decimal(line.total, scale: scale, thousands-sep: thousands-sep)])
  }

  let header-style(body) = text(
    size: 7.5pt,
    weight: "semibold",
    fill: paymos-palette.ink-muted,
    tracking: 0.45pt,
  )[#upper(body)]

  table(
    columns: (1fr, auto, auto, auto),
    align: (left, right, right, right),
    inset: (x: 8pt, y: 7pt),
    stroke: (x, y) => (
      top: if y == 0 { 0.8pt + paymos-palette.ink } else if y == 1 { 0.7pt + paymos-palette.border-strong } else { 0.45pt + paymos-palette.border },
      bottom: if y == calc-res.lines.len() { 0.8pt + paymos-palette.border-strong } else { none },
    ),
    fill: (x, y) => if y == 0 { paymos-palette.surface-cream } else { none },
    table.header(
      header-style[Description],
      header-style[Qty],
      header-style[Unit Price (#code)],
      header-style[Amount (#code)],
    ),
    ..rows,
  )

  v(6pt)

  let summary-rows = ()
  summary-rows.push(text(size: 8.8pt, fill: paymos-palette.ink-muted)[Subtotal])
  summary-rows.push(tabular-text(size: 8.8pt, fill: paymos-palette.ink)[#format-decimal(calc-res.subtotal, scale: scale, thousands-sep: thousands-sep)\u{00A0}#code])

  if calc-res.discount > decimal(0) {
    summary-rows.push(text(size: 8.8pt, fill: paymos-palette.ink-muted)[#discount-label])
    summary-rows.push(tabular-text(size: 8.8pt, fill: paymos-palette.ink)[−#format-decimal(calc-res.discount, scale: scale, thousands-sep: thousands-sep)\u{00A0}#code])
  }

  if calc-res.tax-percent != none {
    let pct-str = format-quantity(calc-res.tax-percent)
    summary-rows.push(text(size: 8.8pt, fill: paymos-palette.ink-muted)[#tax-label (#pct-str%)])
    summary-rows.push(tabular-text(size: 8.8pt, fill: paymos-palette.ink)[#format-decimal(calc-res.tax, scale: scale, thousands-sep: thousands-sep)\u{00A0}#code])
  }

  if calc-res.fee > decimal(0) {
    summary-rows.push(text(size: 8.8pt, fill: paymos-palette.ink-muted)[#fee-label])
    summary-rows.push(tabular-text(size: 8.8pt, fill: paymos-palette.ink)[#format-decimal(calc-res.fee, scale: scale, thousands-sep: thousands-sep)\u{00A0}#code])
  }

  align(right)[
    #block(width: 48%, breakable: false)[
      #stack(
        dir: ttb,
        spacing: 7pt,
        grid(
          columns: (1fr, auto),
          align: (left, right),
          row-gutter: 5pt,
          column-gutter: 12pt,
          ..summary-rows,
        ),
        line(length: 100%, stroke: 0.9pt + accent-color),
        grid(
          columns: (1fr, auto),
          align: (left, right),
          column-gutter: 12pt,
          text(size: 10pt, weight: "bold", fill: paymos-palette.ink)[Total Due],
          tabular-text(size: 11pt, weight: "bold", fill: accent-color)[#format-decimal(calc-res.total, scale: scale, thousands-sep: thousands-sep)\u{00A0}#code],
        ),
      )
    ]
  ]
}

/// Render a validated Paymos Hosted Checkout callout block with clickable HTTPS
/// payment link and settlement metadata.
/// Strictly panics if `payment-url` is not a valid `https://checkout.paymos.io/invoice/<id>`
/// or `https://pay.paymos.io/i/<id>` URL, or if `amount` exceeds currency precision
/// or rounds to `<= 0`.
#let paymos-checkout-callout(
  payment-url,
  invoice-id,
  amount,
  currency,
  asset: none,
  network: none,
  expires-at: none,
  label: "Open Paymos Hosted Checkout",
  accent-color: paymos-palette.accent,
  mono-font: "DejaVu Sans Mono",
) = {
  let valid-url = validate-checkout-url(payment-url)
  let valid-id = validate-invoice-id(invoice-id, label: "Paymos invoice ID")
  let code = validate-currency(currency)
  let scale = currency-decimals(code)
  let dec-amount = parse-decimal(
    amount,
    allow-negative: false,
    max-decimals: scale,
    label: "checkout amount",
  )
  if dec-amount <= decimal(0) or round-decimal(dec-amount, scale: scale) <= decimal(0) {
    panic("paymos-invoice: checkout amount must be strictly greater than zero.")
  }

  let validated-asset = none
  let validated-network = none
  if asset != none and network != none {
    let pair = validate-asset-network(asset, network)
    validated-asset = pair.asset
    validated-network = pair.network
  } else if asset != none {
    validated-asset = validate-asset(asset)
  } else if network != none {
    validated-network = resolve-network(network)
  }

  block(
    width: 100%,
    breakable: false,
    fill: paymos-palette.surface-cream,
    stroke: (
      left: 3pt + accent-color,
      top: 0.6pt + paymos-palette.border,
      right: 0.6pt + paymos-palette.border,
      bottom: 0.6pt + paymos-palette.border,
    ),
    radius: (right: 4pt),
    inset: (x: 12pt, y: 10pt),
  )[
    #grid(
      columns: (1fr, auto),
      align: (left + top, right + top),
      column-gutter: 12pt,
      [
        #stack(
          dir: ttb,
          spacing: 4pt,
          text(size: 7.2pt, weight: "semibold", fill: accent-color, tracking: 0.7pt)[PAYMOS HOSTED CHECKOUT],
          text(size: 8.6pt, fill: paymos-palette.ink)[
            Complete settlement in supported stablecoins (*USDT*, *USDC*, *USD1*, *DAI*) or gold-backed *XAUT* via the verified Paymos Checkout link below.
          ],
        )
      ],
      [
        #stack(
          dir: ttb,
          spacing: 3pt,
          align(right)[#text(size: 7pt, weight: "semibold", fill: paymos-palette.ink-muted, tracking: 0.4pt)[AMOUNT DUE]],
          align(right)[#tabular-text(size: 12pt, weight: "bold", fill: paymos-palette.ink)[#format-decimal(dec-amount, scale: scale)\u{00A0}#code]],
        )
      ],
    )

    #v(7pt)
    #line(length: 100%, stroke: 0.5pt + paymos-palette.border)
    #v(7pt)

    #grid(
      columns: (1fr, auto),
      align: (left + horizon, right + horizon),
      column-gutter: 10pt,
      [
        #set text(size: 8pt, fill: paymos-palette.ink-muted)
        #stack(
          dir: ttb,
          spacing: 3.5pt,
          [
            Paymos Invoice ID:
            #text(font: mono-font, size: 7.8pt, fill: paymos-palette.ink)[#valid-id]
          ],
          ..if validated-asset != none or validated-network != none {
            let parts = ()
            if validated-asset != none {
              parts.push([Preferred Asset: #paymos-asset-badge(validated-asset, network: validated-network)])
            } else {
              let net-name = paymos-networks.at(validated-network).name
              parts.push([Deposit Network: #strong(net-name) (#validated-network)])
            }
            if expires-at != none {
              parts.push([Expires: #text(fill: paymos-palette.ink)[#expires-at]])
            }
            (parts.join(h(10pt)),)
          } else if expires-at != none {
            ([Expires: #text(fill: paymos-palette.ink)[#expires-at]],)
          } else {
            ()
          },
          [
            Checkout URL:
            #link(valid-url)[#text(font: mono-font, size: 7.3pt, fill: accent-color)[#valid-url]]
          ],
        )
      ],
      link(valid-url)[
        #box(
          fill: accent-color,
          radius: 4pt,
          inset: (x: 10pt, y: 6pt),
        )[
          #text(size: 8.2pt, weight: "semibold", fill: white)[#label →]
        ]
      ],
    )
  ]
}
