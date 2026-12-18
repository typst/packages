# paymos-invoice

B2B commercial invoices and crypto payment summaries for [Paymos](https://paymos.io) settlements, built in pure Typst (`>= 0.12.0`) with zero external package dependencies.

Paymos is a custodial crypto payment processor for merchants accepting **4 stablecoins** (`USDT`, `USDC`, `USD1`, `DAI`) and **1 gold-backed asset** (`XAUT`) across **13 mainnet deposit networks** (**11 withdrawal networks**; `NEAR` and `Sui` are deposit-only), with invoice pricing in **45 ISO 4217 fiat currencies** and Hosted Checkout on `https://checkout.paymos.io` and `https://pay.paymos.io`.

## Features

- **Exact arbitrary-precision decimal arithmetic:** Every line item, subtotal, discount, tax, and grand total is computed with Typst's native `decimal` type (`>= 0.12.0`, up to 28 digits). Binary floating-point (`float`) monetary inputs, negative quantities, negative unit prices, sub-minor-unit monetary totals, and malformed strings fail closed at compile time. Metered unit prices (such as `0.0025 USD`) preserve their significant fractional digits on display while rounding line totals to the currency minor unit.
- **Strict Hosted Checkout URL validation:** `validate-checkout-url` and `paymos-checkout-callout` allow only canonical `https://checkout.paymos.io/invoice/<id>` and `https://pay.paymos.io/i/<id>` URLs, rejecting `http://`, foreign hosts, userinfo (`@`), non-standard ports, empty or extra path segments, dot-segments, malformed or percent-encoded control/path bytes (`%00`, `%2e`, `%2f`, `%5c`), whitespace, and raw or percent-encoded Paymos secret/payout/webhook keys.
- **Canonical Paymos asset, network, currency, and status catalog:** Validates all 45 ISO 4217 fiat currencies (`0` decimals for `JPY`, `KRW`, `VND`, `CLP`; `3` decimals for `BHD`, `KWD`; `2` decimals for the remaining 39), 4 stablecoins (`USDT`, `USDC`, `USD1`, `DAI` at `2` decimals), gold-backed `XAUT` (`6` decimals), 13 mainnet deposit networks (plus asset-to-network compatibility), and all 9 canonical Paymos `InvoiceStatus` values (`awaiting_client`, `awaiting_payment`, `confirming`, `underpaid_waiting`, `paid`, `paid_over`, `underpaid`, `expired`, `cancelled`).
- **Zero external dependencies and bundled fonts:** Renders cleanly in headless Linux, CI, and the Typst web app using Typst's bundled `Libertinus Serif` and `DejaVu Sans Mono` fonts with tabular lining numerals.

## Quick Start (Template)

Initialize a ready-to-compile B2B invoice project directly from Typst Universe:

```bash
typst init @preview/paymos-invoice:0.1.0 my-invoice
cd my-invoice
typst compile main.typ
```

## Full Invoice Template Example

```typ
#import "@preview/paymos-invoice:0.1.0": *

#show: paymos-invoice.with(
  invoice-number: "INV-2026-0418",
  external-order-id: "ORD-NW-88241",
  paymos-invoice-id: "inv_01JXYZ84K2M9P3Q7R5T6",
  issue-date: "2026-12-16",
  due-date: "2026-12-23",
  status: "awaiting_payment",
  currency: "USD",
  seller: (
    name: "Northwind Cloud Services Ltd.",
    address: ("24 Bishopsgate", "London EC2N 4BQ, United Kingdom"),
    tax-id: "GB 842 1903 54",
    email: "billing@northwind-cloud.example",
  ),
  buyer: (
    name: "Meridian Data Systems GmbH",
    address: ("Maximilianstrasse 35", "80539 Munich, Germany"),
    tax-id: "DE 319 482 017",
    email: "accounts-payable@meridian-data.example",
  ),
  items: (
    (
      description: "Dedicated Compute Cluster",
      quantity: 2,
      unit: "nodes",
      unit-price: "1450.00",
    ),
    (
      description: "Egress Bandwidth & Telemetry",
      quantity: "14.5",
      unit: "TB",
      unit-price: "28.40",
    ),
  ),
  discount: "150.00",
  tax-percent: "0",
  tax-label: "VAT (Reverse Charge)",
  checkout: (
    payment-url: "https://checkout.paymos.io/invoice/inv_01JXYZ84K2M9P3Q7R5T6",
    asset: "USDT",
    network: "TRC20",
    expires-at: "2026-12-23 18:00 UTC",
  ),
  accepted-assets: ("USDT", "USDC", "USD1", "DAI", "XAUT"),
  accepted-networks: ("TRC20", "ERC20", "ARBITRUM", "BASE", "SOL"),
)
```

## Standalone Components Example

You can also embed individual Paymos components inside existing commercial proposals, billing statements, or settlement reports:

```typ
#import "@preview/paymos-invoice:0.1.0": (
  paymos-amount,
  paymos-asset-badge,
  paymos-checkout-callout,
  paymos-line-items,
  paymos-network-badges,
  paymos-status-badge,
)

Status: #paymos-status-badge("confirming")
#h(8pt)
Amount: #paymos-amount("1250.00", "USD")

Accepted stablecoins:
#paymos-asset-badge("USDT", network: "TRC20")
#h(4pt)
#paymos-asset-badge("USDC", network: "Arbitrum")
#h(4pt)
Gold-backed asset:
#paymos-asset-badge("XAUT", network: "ERC20")

#v(8pt)
#paymos-network-badges(("TRC20", "ERC20", "BEP20", "BASE", "SOL", "TON"))

#v(10pt)
#paymos-line-items(
  (
    (description: "Annual API Subscription", quantity: 1, unit-price: "1200.00"),
    (description: "Dedicated Webhook Relay", quantity: 2, unit-price: "25.00"),
  ),
  currency: "USD",
)

#v(10pt)
#paymos-checkout-callout(
  "https://checkout.paymos.io/invoice/inv_01JXYZ84K2M9P3Q7R5T6",
  "inv_01JXYZ84K2M9P3Q7R5T6",
  "1250.00",
  "USD",
  asset: "USDT",
  network: "TRC20",
  expires-at: "2026-12-23 18:00 UTC",
)
```

## Public API Reference

### Template & Components

| Symbol | Purpose |
| --- | --- |
| `paymos-invoice(..args, body)` | Full-page commercial B2B invoice template (`#show: paymos-invoice.with(...)`) with seller/buyer blocks, exact decimal line items, Hosted Checkout callout, accepted settlement strip, notes, and page numbering. |
| `paymos-line-items(items, currency: "USD", ...)` | Commercial line-items table and summary block using exact `decimal` arithmetic (supports `discount`, `tax-percent`, `fee-pass-through`, and metered sub-minor-unit prices). |
| `calculate-invoice-totals(items, currency: "USD", ...)` | Pure exact-decimal calculator returning `(currency, scale, lines, subtotal, discount, taxable-subtotal, tax-percent, tax, fee, total)`. |
| `paymos-checkout-callout(payment-url, invoice-id, amount, currency, ...)` | Validated Paymos Hosted Checkout block with clickable HTTPS payment link, invoice ID, exact amount, and optional asset, network, and expiry. |
| `paymos-status-badge(status)` | Pill badge for all 9 canonical Paymos `InvoiceStatus` values (`awaiting_client`, `awaiting_payment`, `confirming`, `underpaid_waiting`, `paid`, `paid_over`, `underpaid`, `expired`, `cancelled`). |
| `paymos-asset-badge(asset, network: none)` | Styled badge for the 4 stablecoins (`USDT`, `USDC`, `USD1`, `DAI`) and gold-backed `XAUT`, with optional asset-to-network compatibility check. |
| `paymos-network-badges(networks, show-code: false)` | Deduplicated row of validated Paymos mainnet deposit network pills. |
| `paymos-amount(amount, currency, scale: auto, ...)` | Non-breaking tabular formatted amount enforcing exact ISO 4217 or crypto decimal scale. |

### Exact Decimal Helpers

| Symbol | Purpose |
| --- | --- |
| `parse-decimal(value, allow-negative: false, max-decimals: none, label: "amount")` | Strictly parse `decimal`, `int`, or canonical ASCII decimal `str` up to 28 digits (rejecting `float`). |
| `try-parse-decimal(value, allow-negative: false, max-decimals: none)` | Non-panicking parser returning `(ok, value, error)`. |
| `round-decimal(value, scale: 2, mode: "half-up")` | Exact rounding without float conversion (`half-up`, `half-even`, `floor`). |
| `format-decimal(value, scale: 2, thousands-sep: ",", decimal-sep: ".", mode: "half-up")` | Format exact decimals with fixed fractional digits and optional grouping. |
| `add-decimals(values, allow-negative: false)` | Exact sum of decimal values. |
| `mul-decimal(left, right, allow-negative: false)` | Exact product of two decimal values. |
| `compute-percentage(base, percent, scale: 2, mode: "half-up")` | Exact percentage calculation (`base * percent / 100`). |

### Catalog & Validation Helpers

| Symbol | Purpose |
| --- | --- |
| `validate-checkout-url(url)` / `is-valid-checkout-url(url)` / `check-checkout-url(url)` | Strictly validate `https://checkout.paymos.io/invoice/<id>` and `https://pay.paymos.io/i/<id>` checkout URLs. |
| `validate-invoice-id(value)` | Validate printable ASCII invoice references (1–128 chars, rejecting raw and percent-encoded secret prefixes). |
| `validate-currency(currency)` / `currency-decimals(currency)` | Validate all 45 ISO 4217 fiat currencies and 5 crypto settlement assets and return their exact decimal scale. |
| `validate-asset(asset)` / `resolve-network(network)` / `validate-asset-network(asset, network)` | Validate settlement assets, 13 deposit networks (codes or names), and asset-to-network deposit compatibility. |
| `paymos-stablecoins`, `paymos-gold-assets`, `paymos-assets` | Canonical constants separating the 4 stablecoins from gold-backed `XAUT`. |
| `paymos-deposit-networks`, `paymos-withdrawal-networks`, `paymos-networks` | Canonical constants for all 13 mainnet deposit networks and 11 withdrawal networks (`NEAR` and `SUI` are deposit-only). |
| `paymos-fiat-currencies`, `paymos-invoice-statuses`, `paymos-palette` | Canonical fiat precision map, invoice lifecycle statuses, and editorial color palette. |

## Paymos Platform & Pricing Notes

- **Merchant API:** `https://api.paymos.io` (create invoices, query status, and verify HMAC-signed `invoice.paid` webhooks before fulfilling orders — see [Testing & Sandbox](https://paymos.io/docs/testing)).
- **Processing fees:** **1.0%** standard incoming processing fee per settled transfer (rounded down, with configurable `0–100%` payer pass-through), reduced down to **0.3%** on request for high-volume merchants, with no Paymos withdrawal commission (only the route's disclosed subsidised network fee applies). See [Paymos Pricing](https://paymos.io/pricing).

## Links

- Home: [https://paymos.io](https://paymos.io)
- Documentation: [https://paymos.io/docs/overview](https://paymos.io/docs/overview)
- Supported Currencies & Networks: [https://paymos.io/docs/supported-currencies](https://paymos.io/docs/supported-currencies)
- Sandbox & Testing: [https://paymos.io/docs/testing](https://paymos.io/docs/testing)
- Pricing: [https://paymos.io/pricing](https://paymos.io/pricing)
- Privacy Policy: [https://paymos.io/privacy](https://paymos.io/privacy)
- Terms of Service: [https://paymos.io/terms](https://paymos.io/terms)
- Repository: [https://github.com/Paymos-labs/typst-paymos](https://github.com/Paymos-labs/typst-paymos)

## License

Copyright (c) 2026 Paymos Labs. Released under the [MIT License](LICENSE).
