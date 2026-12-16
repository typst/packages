// Canonical Paymos asset, network, fiat currency, invoice status, and checkout
// URL validation catalog.
//
// Product truths:
// - Custodial B2B crypto payment processor for merchants.
// - 4 stablecoins (USDT, USDC, USD1, DAI) + 1 separate gold-backed asset (XAUT).
// - 13 mainnet deposit networks; 11 withdrawal networks (NEAR and SUI are deposit-only).
// - 45 ISO 4217 fiat invoicing currencies.
// - 9 canonical InvoiceStatus values.
// - Hosted Checkout URLs strictly use https://checkout.paymos.io/invoice/<id>
//   or https://pay.paymos.io/i/<id>.

/// Four supported Paymos stablecoins (2 invoice decimal places).
#let paymos-stablecoins = ("USDT", "USDC", "USD1", "DAI")

/// Gold-backed settlement asset supported separately from stablecoins (6 invoice decimal places).
#let paymos-gold-assets = ("XAUT",)

/// Full canonical Paymos settlement asset metadata.
#let paymos-assets = (
  "USDT": (
    symbol: "USDT",
    name: "Tether USD",
    category: "stablecoin",
    decimals: 2,
    deposit-networks: (
      "TRC20",
      "ERC20",
      "BEP20",
      "POLYGON",
      "ARBITRUM",
      "OPTIMISM",
      "TON",
      "AVAX",
      "SOL",
      "NEAR",
      "PLASMA",
    ),
  ),
  "USDC": (
    symbol: "USDC",
    name: "USD Coin",
    category: "stablecoin",
    decimals: 2,
    deposit-networks: (
      "ERC20",
      "BEP20",
      "POLYGON",
      "ARBITRUM",
      "OPTIMISM",
      "BASE",
      "AVAX",
      "SOL",
      "NEAR",
      "SUI",
    ),
  ),
  "USD1": (
    symbol: "USD1",
    name: "World Liberty Financial USD",
    category: "stablecoin",
    decimals: 2,
    deposit-networks: ("ERC20", "SOL"),
  ),
  "DAI": (
    symbol: "DAI",
    name: "Dai",
    category: "stablecoin",
    decimals: 2,
    deposit-networks: ("ERC20",),
  ),
  "XAUT": (
    symbol: "XAUT",
    name: "Tether Gold",
    category: "gold-backed",
    decimals: 6,
    deposit-networks: ("ERC20",),
  ),
)

/// Thirteen canonical Paymos mainnet deposit networks.
/// Eleven support withdrawals; NEAR and SUI are deposit-only.
#let paymos-networks = (
  "TRC20": (code: "TRC20", name: "Tron", short: "TRC20", deposit: true, withdrawal: true),
  "ERC20": (code: "ERC20", name: "Ethereum", short: "ERC20", deposit: true, withdrawal: true),
  "BEP20": (code: "BEP20", name: "BNB Smart Chain", short: "BEP20", deposit: true, withdrawal: true),
  "POLYGON": (code: "POLYGON", name: "Polygon", short: "Polygon", deposit: true, withdrawal: true),
  "ARBITRUM": (code: "ARBITRUM", name: "Arbitrum", short: "Arbitrum", deposit: true, withdrawal: true),
  "OPTIMISM": (code: "OPTIMISM", name: "Optimism", short: "Optimism", deposit: true, withdrawal: true),
  "BASE": (code: "BASE", name: "Base", short: "Base", deposit: true, withdrawal: true),
  "TON": (code: "TON", name: "TON", short: "TON", deposit: true, withdrawal: true),
  "AVAX": (code: "AVAX", name: "Avalanche", short: "Avalanche", deposit: true, withdrawal: true),
  "SOL": (code: "SOL", name: "Solana", short: "Solana", deposit: true, withdrawal: true),
  "NEAR": (code: "NEAR", name: "NEAR", short: "NEAR", deposit: true, withdrawal: false),
  "SUI": (code: "SUI", name: "Sui", short: "Sui", deposit: true, withdrawal: false),
  "PLASMA": (code: "PLASMA", name: "Plasma", short: "Plasma", deposit: true, withdrawal: true),
)

/// Ordered list of all 13 Paymos mainnet deposit network codes.
#let paymos-deposit-networks = (
  "TRC20",
  "ERC20",
  "BEP20",
  "POLYGON",
  "ARBITRUM",
  "OPTIMISM",
  "BASE",
  "TON",
  "AVAX",
  "SOL",
  "NEAR",
  "SUI",
  "PLASMA",
)

/// Ordered list of all 11 Paymos mainnet withdrawal network codes (NEAR and SUI are deposit-only).
#let paymos-withdrawal-networks = (
  "TRC20",
  "ERC20",
  "BEP20",
  "POLYGON",
  "ARBITRUM",
  "OPTIMISM",
  "BASE",
  "TON",
  "AVAX",
  "SOL",
  "PLASMA",
)

#let network-alias-map = (
  "trc20": "TRC20",
  "tron": "TRC20",
  "erc20": "ERC20",
  "ethereum": "ERC20",
  "eth": "ERC20",
  "bep20": "BEP20",
  "bsc": "BEP20",
  "bnb": "BEP20",
  "bnb smart chain": "BEP20",
  "polygon": "POLYGON",
  "polygon pos": "POLYGON",
  "arbitrum": "ARBITRUM",
  "arbitrum one": "ARBITRUM",
  "optimism": "OPTIMISM",
  "base": "BASE",
  "ton": "TON",
  "avax": "AVAX",
  "avalanche": "AVAX",
  "sol": "SOL",
  "solana": "SOL",
  "near": "NEAR",
  "sui": "SUI",
  "plasma": "PLASMA",
)

/// Forty-five canonical ISO 4217 fiat invoicing currencies mapped to minor-unit decimals.
#let paymos-fiat-currencies = (
  // Zero-decimal currencies (4)
  "JPY": 0,
  "KRW": 0,
  "VND": 0,
  "CLP": 0,
  // Three-decimal currencies (2)
  "BHD": 3,
  "KWD": 3,
  // Two-decimal currencies (39)
  "USD": 2,
  "EUR": 2,
  "GBP": 2,
  "CHF": 2,
  "CAD": 2,
  "AUD": 2,
  "NZD": 2,
  "PLN": 2,
  "CZK": 2,
  "DKK": 2,
  "SEK": 2,
  "NOK": 2,
  "HUF": 2,
  "RUB": 2,
  "UAH": 2,
  "GEL": 2,
  "CNY": 2,
  "HKD": 2,
  "INR": 2,
  "IDR": 2,
  "MYR": 2,
  "PHP": 2,
  "THB": 2,
  "PKR": 2,
  "SGD": 2,
  "BRL": 2,
  "MXN": 2,
  "ARS": 2,
  "TRY": 2,
  "AED": 2,
  "ILS": 2,
  "NGN": 2,
  "ZAR": 2,
  "BDT": 2,
  "BMD": 2,
  "LKR": 2,
  "MMK": 2,
  "SAR": 2,
  "TWD": 2,
)

/// Nine canonical Paymos `InvoiceStatus` lifecycle values.
#let paymos-invoice-statuses = (
  "awaiting_client": (label: "Awaiting Client", tone: "slate"),
  "awaiting_payment": (label: "Awaiting Payment", tone: "amber"),
  "confirming": (label: "Confirming", tone: "blue"),
  "underpaid_waiting": (label: "Underpaid (Waiting)", tone: "orange"),
  "paid": (label: "Paid", tone: "green"),
  "paid_over": (label: "Paid (Overpaid)", tone: "teal"),
  "underpaid": (label: "Underpaid", tone: "orange"),
  "expired": (label: "Expired", tone: "slate"),
  "cancelled": (label: "Cancelled", tone: "red"),
)

#let allowed-checkout-path-prefix = (
  "checkout.paymos.io": "invoice",
  "pay.paymos.io": "i",
)

// Disallow whitespace, ASCII control chars, DEL, quotes, angle brackets, backslashes,
// braces, pipes, carets, backticks, and non-ASCII characters in checkout URLs.
#let unsafe-url-char-re = regex("[^\\x21-\\x7E]|[\\x22\\x27\\x3C\\x3E\\x5C\\x5E\\x60\\x7B\\x7C\\x7D]")

// Reject malformed percent escapes (% not followed by exactly two hex digits).
#let malformed-percent-re = regex("%(?:[^0-9A-Fa-f]|$|[0-9A-Fa-f](?:[^0-9A-Fa-f]|$))")

// Reject percent-encoded ASCII control characters (0x00..0x1F) and DEL (0x7F).
#let percent-control-re = regex("%(?:0[0-9A-Fa-f]|1[0-9A-Fa-f]|7[Ff])")

// Reject percent-encoded dots (%2e), slashes (%2f), and backslashes (%5c) in URL path.
#let percent-path-danger-re = regex("%(?:2[EeFf]|5[Cc])")

// Two-digit ASCII hex helper regex.
#let hex-pair-re = regex("^[0-9a-f]{2}$")

// Defense-in-depth: block accidentally embedded Paymos secret, payout, or webhook keys.
#let secret-key-re = regex("(?:sk_live_|sk_test_|rk_live_|rk_test_|rs_live_|rs_test_|whsec_)")

// Printable ASCII invoice identifier (non-empty when trimmed, no control characters).
#let printable-ascii-re = regex("^[\\x20-\\x7E]+$")

#let hex-nibble-map = (
  "0": 0,
  "1": 1,
  "2": 2,
  "3": 3,
  "4": 4,
  "5": 5,
  "6": 6,
  "7": 7,
  "8": 8,
  "9": 9,
  "a": 10,
  "b": 11,
  "c": 12,
  "d": 13,
  "e": 14,
  "f": 15,
)

#let decode-ascii-percent-once(raw) = {
  let lower-raw = lower(raw)
  if "%" not in lower-raw {
    return lower-raw
  }
  let chunks = lower-raw.split("%")
  let out = chunks.at(0)
  for chunk in chunks.slice(1) {
    if chunk.len() >= 2 and chunk.slice(0, 2).match(hex-pair-re) != none {
      let hi = hex-nibble-map.at(chunk.slice(0, 1))
      let lo = hex-nibble-map.at(chunk.slice(1, 2))
      let code = hi * 16 + lo
      if code >= 32 and code <= 126 {
        out = out + lower(str.from-unicode(code)) + chunk.slice(2)
      } else {
        out = out + "%" + chunk
      }
    } else {
      out = out + "%" + chunk
    }
  }
  out
}

#let contains-secret-key(raw) = {
  let candidate = lower(raw)
  if candidate.contains(secret-key-re) {
    return true
  }
  // Decode up to 3 bounded passes to catch single and double percent-encoded secrets.
  for _ in range(3) {
    let next = decode-ascii-percent-once(candidate)
    if next.contains(secret-key-re) {
      return true
    }
    if next == candidate {
      break
    }
    candidate = next
  }
  false
}

/// Resolve a network display name or Merchant API code to its canonical Paymos code.
/// Returns `none` if unrecognized.
#let try-resolve-network(network) = {
  if type(network) != str {
    return none
  }
  let key = lower(network.trim())
  network-alias-map.at(key, default: none)
}

/// Resolve and validate a Paymos mainnet deposit network code, panicking if unsupported.
#let resolve-network(network) = {
  let code = try-resolve-network(network)
  if code == none {
    panic(
      "paymos-invoice: unsupported Paymos network. Expected one of the 13 canonical mainnet networks: "
        + paymos-deposit-networks.join(", ")
        + ".",
    )
  }
  code
}

/// Validate a Paymos crypto settlement asset (`USDT`, `USDC`, `USD1`, `DAI`, or `XAUT`).
#let validate-asset(asset) = {
  if type(asset) != str {
    panic("paymos-invoice: asset ticker must be a string.")
  }
  let code = upper(asset.trim())
  if code not in paymos-assets {
    panic(
      "paymos-invoice: unsupported settlement asset. Expected one of the 4 stablecoins (USDT, USDC, USD1, DAI) or gold-backed XAUT.",
    )
  }
  code
}

/// Validate that `asset` is accepted on deposit `network`, returning `(asset, network)`.
#let validate-asset-network(asset, network) = {
  let canon-asset = validate-asset(asset)
  let canon-net = resolve-network(network)
  let allowed = paymos-assets.at(canon-asset).deposit-networks
  if canon-net not in allowed {
    panic(
      "paymos-invoice: asset "
        + canon-asset
        + " is not supported on deposit network "
        + canon-net
        + ". Supported networks for "
        + canon-asset
        + ": "
        + allowed.join(", ")
        + ".",
    )
  }
  (asset: canon-asset, network: canon-net)
}

/// Validate a fiat or crypto invoice currency code and return its normalized uppercase code.
#let validate-currency(currency) = {
  if type(currency) != str {
    panic("paymos-invoice: currency code must be a string.")
  }
  let code = upper(currency.trim())
  if code in paymos-fiat-currencies or code in paymos-assets {
    code
  } else {
    panic("paymos-invoice: unsupported currency code '" + code + "'.")
  }
}

/// Return the exact canonical decimal precision for any supported fiat or crypto currency.
#let currency-decimals(currency) = {
  let code = validate-currency(currency)
  if code in paymos-fiat-currencies {
    paymos-fiat-currencies.at(code)
  } else {
    paymos-assets.at(code).decimals
  }
}

/// Validate and normalize a canonical Paymos `InvoiceStatus` string.
#let validate-invoice-status(status) = {
  if type(status) != str {
    panic("paymos-invoice: invoice status must be a string.")
  }
  let norm = lower(status.trim()).replace("-", "_")
  if norm not in paymos-invoice-statuses {
    panic(
      "paymos-invoice: unsupported invoice status '"
        + norm
        + "'. Expected one of: "
        + paymos-invoice-statuses.keys().join(", ")
        + ".",
    )
  }
  norm
}

/// Non-panicking validation for Paymos Hosted Checkout URLs.
/// Strictly permits ONLY:
/// - `https://checkout.paymos.io/invoice/<id>` (with optional query/fragment)
/// - `https://pay.paymos.io/i/<id>` (with optional query/fragment)
/// Rejects non-HTTPS schemes, foreign hosts, userinfo (`@`), non-standard ports,
/// empty or extra path segments, dot-segments, malformed or control-byte percent escapes,
/// percent-encoded path dots/slashes/backslashes, whitespace, and embedded secret keys.
#let check-checkout-url(url) = {
  if type(url) != str {
    return (ok: false, error: "Checkout URL must be a string.")
  }
  if url.len() == 0 {
    return (ok: false, error: "Checkout URL must not be empty.")
  }
  if url.len() > 2048 {
    return (ok: false, error: "Checkout URL exceeds maximum permitted length (2048 characters).")
  }
  if url.contains(unsafe-url-char-re) {
    return (
      ok: false,
      error: "Checkout URL contains forbidden whitespace, control characters, or unsafe delimiters.",
    )
  }
  if url.contains(malformed-percent-re) {
    return (
      ok: false,
      error: "Checkout URL contains malformed percent-encoding.",
    )
  }
  if url.contains(percent-control-re) {
    return (
      ok: false,
      error: "Checkout URL must not contain percent-encoded control or DEL bytes.",
    )
  }
  if contains-secret-key(url) {
    return (
      ok: false,
      error: "Checkout URL must not contain Paymos secret, payout, or webhook signing keys.",
    )
  }
  if not url.starts-with("https://") {
    return (
      ok: false,
      error: "Checkout URL must use the lowercase https:// scheme.",
    )
  }

  let rest = url.slice(8)
  if rest.len() == 0 {
    return (ok: false, error: "Checkout URL is missing a hostname.")
  }

  let slash-idx = rest.position("/")
  let query-idx = rest.position("?")
  let hash-idx = rest.position("#")

  let auth-end = rest.len()
  for idx in (slash-idx, query-idx, hash-idx) {
    if idx != none and idx < auth-end {
      auth-end = idx
    }
  }

  let authority = rest.slice(0, auth-end)
  if authority.contains("@") {
    return (ok: false, error: "Checkout URL must not contain userinfo credentials (@).")
  }
  let host = lower(authority)
  if host not in allowed-checkout-path-prefix {
    return (
      ok: false,
      error: "Checkout URL host must be strictly checkout.paymos.io or pay.paymos.io.",
    )
  }

  if slash-idx == none or slash-idx != auth-end {
    return (
      ok: false,
      error: "Checkout URL must include a canonical invoice path starting with '/'.",
    )
  }

  let after-host = rest.slice(auth-end)
  let path-end = after-host.len()
  for sep in ("?", "#") {
    let idx = after-host.position(sep)
    if idx != none and idx < path-end {
      path-end = idx
    }
  }
  let path = after-host.slice(0, path-end)
  if path.contains(percent-path-danger-re) {
    return (
      ok: false,
      error: "Checkout URL path must not contain percent-encoded dots, slashes, or backslashes.",
    )
  }

  let segments = path.slice(1).split("/")
  for seg in segments {
    if seg.len() == 0 {
      return (ok: false, error: "Checkout URL path must not contain empty segments.")
    }
    if seg == ".." or seg == "." {
      return (ok: false, error: "Checkout URL path must not contain dot-segments.")
    }
  }

  let expected-prefix = allowed-checkout-path-prefix.at(host)
  if segments.len() != 2 or segments.at(0) != expected-prefix {
    return (
      ok: false,
      error: "Checkout URL path must match /" + expected-prefix + "/<id> for " + host + ".",
    )
  }

  (ok: true, error: none)
}

/// Return `true` if `url` is a valid Paymos Hosted Checkout URL, otherwise `false`.
#let is-valid-checkout-url(url) = check-checkout-url(url).ok

/// Strictly validate a Paymos Hosted Checkout URL, panicking with a safe message on failure.
#let validate-checkout-url(url) = {
  let check = check-checkout-url(url)
  if not check.ok {
    panic("paymos-invoice: invalid checkout URL — " + check.error)
  }
  url
}

/// Strictly validate a printable ASCII invoice reference or Paymos invoice ID.
#let validate-invoice-id(value, label: "invoice ID") = {
  if type(value) != str {
    panic("paymos-invoice: " + label + " must be a string.")
  }
  let trimmed = value.trim()
  if trimmed.len() == 0 {
    panic("paymos-invoice: " + label + " must not be empty.")
  }
  if trimmed.len() > 128 {
    panic("paymos-invoice: " + label + " exceeds maximum length (128 characters).")
  }
  if trimmed.match(printable-ascii-re) == none {
    panic("paymos-invoice: " + label + " must contain printable ASCII characters only.")
  }
  if contains-secret-key(trimmed) {
    panic("paymos-invoice: " + label + " must not contain Paymos secret, payout, or webhook keys.")
  }
  trimmed
}
