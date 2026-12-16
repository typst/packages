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
    tagline: "Managed Data Infrastructure & API Platform",
    address: (
      "24 Bishopsgate, Suite 1400",
      "London EC2N 4BQ, United Kingdom",
    ),
    tax-id: "GB 842 1903 54",
    email: "billing@northwind-cloud.example",
    website: "https://northwind-cloud.example",
  ),
  buyer: (
    name: "Meridian Data Systems GmbH",
    address: (
      "Maximilianstrasse 35",
      "80539 Munich, Germany",
    ),
    tax-id: "DE 319 482 017",
    email: "accounts-payable@meridian-data.example",
  ),
  items: (
    (
      description: "Dedicated Compute Cluster — Enterprise Tier",
      details: "Billing period: 2026-12-01 to 2026-12-31 (EU-Central)",
      quantity: 2,
      unit: "nodes",
      unit-price: "1450.00",
    ),
    (
      description: "Managed Postgres High-Availability Replica",
      details: "Multi-zone storage & automated point-in-time recovery",
      quantity: 1,
      unit: "cluster",
      unit-price: "680.50",
    ),
    (
      description: "Egress Bandwidth & Observability Telemetry",
      details: "Metered usage above included 5 TB monthly allowance",
      quantity: "14.5",
      unit: "TB",
      unit-price: "28.40",
    ),
  ),
  discount: "150.00",
  discount-label: "Annual contract credit",
  tax-percent: "0",
  tax-label: "VAT (B2B Reverse Charge)",
  checkout: (
    payment-url: "https://checkout.paymos.io/invoice/inv_01JXYZ84K2M9P3Q7R5T6",
    invoice-id: "inv_01JXYZ84K2M9P3Q7R5T6",
    asset: "USDT",
    network: "TRC20",
    expires-at: "2026-12-23 18:00 UTC",
  ),
  accepted-assets: ("USDT", "USDC", "USD1", "DAI", "XAUT"),
  accepted-networks: ("TRC20", "ERC20", "ARBITRUM", "BASE", "SOL", "TON"),
  notes: "Settlement is processed in the selected asset via Paymos Hosted Checkout. Please retain your Paymos Invoice ID for reconciliation. Reverse-charge VAT applies under EU cross-border B2B supply rules.",
)
