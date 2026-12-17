// Public validation API and Typst rendering helpers across 12 blockchain families.
#import "checksum.typ": (
  base58-alphabet,
  xrp-alphabet,
  verify-base58check,
  verify-bech32,
  verify-stellar-strkey,
  verify-ton-friendly,
)

/// Returns the deterministic syntax and memo rules for all 12 core blockchain families.
#let chain-rules() = (
  EVM: (
    name: "Ethereum / L2 / EVM",
    pattern: regex("^0x[a-fA-F0-9]{40}$"),
    requires-memo: false,
    memo-name: "None",
    memo-pattern: none,
  ),
  BTC: (
    name: "Bitcoin (Legacy / SegWit / Taproot)",
    pattern: regex("^(1[a-km-zA-HJ-NP-Z1-9]{25,34}|3[a-km-zA-HJ-NP-Z1-9]{25,34}|bc1[qpzry9x8gf2tvdw0s3jn54khce6mua7l]{25,87})$"),
    requires-memo: false,
    memo-name: "None",
    memo-pattern: none,
  ),
  SOL: (
    name: "Solana (Ed25519 Base58)",
    pattern: regex("^[1-9A-HJ-NP-Za-km-z]{32,44}$"),
    requires-memo: false,
    memo-name: "SPL Memo (Optional)",
    memo-pattern: none,
  ),
  XRP: (
    name: "XRP Ledger (XRPL Base58Check)",
    pattern: regex("^r[rpshnaf39wBUDNEGHJKLM4PQRST7VWXYZ2bcdeCg65jkm8oFqi1tuvAxyz]{24,34}$"),
    requires-memo: true,
    memo-name: "Destination Tag",
    memo-pattern: regex("^[0-9]{1,10}$"),
  ),
  XLM: (
    name: "Stellar Lumens (StrKey CRC16-XModem)",
    pattern: regex("^G[A-Z2-7]{55}$"),
    requires-memo: true,
    memo-name: "Stellar Memo",
    memo-pattern: regex("^.{1,28}$"),
  ),
  ATOM: (
    name: "Cosmos Hub (Bech32)",
    pattern: regex("^cosmos1[qpzry9x8gf2tvdw0s3jn54khce6mua7l]{38}$"),
    requires-memo: true,
    memo-name: "Cosmos Memo",
    memo-pattern: regex("^.{1,256}$"),
  ),
  TON: (
    name: "The Open Network (TON CRC16-XModem / Raw)",
    pattern: regex("^((EQ|UQ)[A-Za-z0-9_-]{46}|(0|-1):[a-fA-F0-9]{64})$"),
    requires-memo: true,
    memo-name: "TON Comment / Memo",
    memo-pattern: regex("^.{1,120}$"),
  ),
  TRX: (
    name: "TRON (TVM Base58Check)",
    pattern: regex("^T[1-9A-HJ-NP-Za-km-z]{33}$"),
    requires-memo: false,
    memo-name: "None",
    memo-pattern: none,
  ),
  SUI: (
    name: "Sui Network",
    pattern: regex("^0x[a-fA-F0-9]{64}$"),
    requires-memo: false,
    memo-name: "None",
    memo-pattern: none,
  ),
  APT: (
    name: "Aptos Network",
    pattern: regex("^0x[a-fA-F0-9]{1,64}$"),
    requires-memo: false,
    memo-name: "None",
    memo-pattern: none,
  ),
  HBAR: (
    name: "Hedera Hashgraph",
    pattern: regex("^0\\.0\\.[1-9][0-9]{0,9}$"),
    requires-memo: true,
    memo-name: "Hedera Memo",
    memo-pattern: regex("^.{1,100}$"),
  ),
  EOS: (
    name: "EOSIO / Vaulta",
    pattern: regex("^[a-z1-5.]{1,12}$"),
    requires-memo: true,
    memo-name: "EOS Memo",
    memo-pattern: regex("^.{1,256}$"),
  ),
)

/// Detects lookalike address-poisoning candidates that match the prefix and suffix of a trusted address while differing in interior bytes.
#let detect-poisoning(candidate, trusted) = {
  let a = lower(candidate.trim())
  let b = lower(trusted.trim())
  if a == "" or b == "" or a == b { return false }

  let ca = a.clusters()
  let cb = b.clusters()
  let la = ca.len()
  let lb = cb.len()
  if la >= 12 and lb >= 12 {
    return ca.slice(0, 5) == cb.slice(0, 5) and ca.slice(la - 4) == cb.slice(lb - 4)
  }
  if la >= 7 and lb >= 7 {
    return ca.slice(0, 4) == cb.slice(0, 4) and ca.slice(la - 2) == cb.slice(lb - 2)
  }
  false
}

/// Validates a blockchain wallet address, its cryptographic checksum, optional/mandatory memo tag, and optional trusted baseline.
#let validate-address(chain, address, memo: "", trusted: "") = {
  let code = upper(chain.trim())
  let rules = chain-rules()
  if code not in rules {
    return (
      valid: false,
      code: "UNSUPPORTED_CHAIN",
      chain: code,
      message: "Unsupported blockchain ticker: " + code,
    )
  }

  let rule = rules.at(code)
  let clean-addr = address.trim()
  let clean-memo = memo.trim()

  if clean-addr == "" or clean-addr.match(rule.pattern) == none {
    return (
      valid: false,
      code: "INVALID_ADDRESS_SYNTAX",
      chain: code,
      message: "Invalid " + rule.name + " wallet address syntax.",
    )
  }

  if code == "BTC" {
    let ok = if clean-addr.starts-with("1") or clean-addr.starts-with("3") {
      verify-base58check(clean-addr, alphabet: base58-alphabet)
    } else {
      verify-bech32(clean-addr, expected-hrp: "bc", has-witness-ver: true)
    }
    if not ok {
      return (
        valid: false,
        code: "INVALID_CHECKSUM",
        chain: code,
        message: "Bitcoin Base58Check / Bech32(m) checksum failed.",
      )
    }
  } else if code == "TRX" {
    if not verify-base58check(clean-addr, alphabet: base58-alphabet) {
      return (
        valid: false,
        code: "INVALID_CHECKSUM",
        chain: code,
        message: "TRON Base58Check checksum failed.",
      )
    }
  } else if code == "XRP" {
    if not verify-base58check(clean-addr, alphabet: xrp-alphabet) {
      return (
        valid: false,
        code: "INVALID_CHECKSUM",
        chain: code,
        message: "XRP Ledger Base58Check checksum failed.",
      )
    }
  } else if code == "XLM" {
    if not verify-stellar-strkey(clean-addr) {
      return (
        valid: false,
        code: "INVALID_CHECKSUM",
        chain: code,
        message: "Stellar StrKey CRC16-XModem checksum failed.",
      )
    }
  } else if code == "ATOM" {
    if not verify-bech32(clean-addr, expected-hrp: "cosmos", has-witness-ver: false) {
      return (
        valid: false,
        code: "INVALID_CHECKSUM",
        chain: code,
        message: "Cosmos Bech32 checksum failed.",
      )
    }
  } else if code == "TON" and (clean-addr.starts-with("EQ") or clean-addr.starts-with("UQ")) {
    if not verify-ton-friendly(clean-addr) {
      return (
        valid: false,
        code: "INVALID_CHECKSUM",
        chain: code,
        message: "TON Base64url CRC16-XModem checksum failed.",
      )
    }
  }

  if rule.requires-memo {
    if clean-memo == "" {
      return (
        valid: false,
        code: "MISSING_MANDATORY_MEMO",
        chain: code,
        message: code + " transfers require a mandatory " + rule.memo-name + ".",
      )
    }
    if rule.memo-pattern != none and clean-memo.match(rule.memo-pattern) == none {
      return (
        valid: false,
        code: "INVALID_MEMO_FORMAT",
        chain: code,
        message: "Invalid " + rule.memo-name + " format for " + code + ".",
      )
    }
  }

  let clean-trusted = trusted.trim()
  if clean-trusted != "" and detect-poisoning(clean-addr, clean-trusted) {
    return (
      valid: false,
      code: "ADDRESS_POISONING_ALERT",
      chain: code,
      message: "Candidate shares prefix/suffix with trusted address while differing inside.",
    )
  }

  (
    valid: true,
    code: "VALID_VERIFIED",
    chain: code,
    message: "Verified valid " + rule.name + " destination.",
  )
}

/// Renders a compact inline verification pill badge for security audits and crypto invoices.
#let address-badge(chain, address, memo: "", trusted: "") = {
  let res = validate-address(chain, address, memo: memo, trusted: trusted)
  let fg = if res.valid { rgb("#166534") } else { rgb("#991b1b") }
  let bg = if res.valid { rgb("#dcfce7") } else { rgb("#fee2e2") }
  let border = if res.valid { rgb("#86efac") } else { rgb("#fca5a5") }
  let label = if res.valid { "VERIFIED " + res.chain } else { res.code + " (" + res.chain + ")" }

  box(
    fill: bg,
    stroke: 0.6pt + border,
    radius: 3pt,
    inset: (x: 5pt, y: 2pt),
    text(size: 8pt, weight: "bold", fill: fg, label),
  )
}

/// Renders a formatted multi-chain pre-flight verification table from `(chain, address, memo, trusted)` entries.
#let verification-table(entries) = {
  table(
    columns: (auto, 1fr, auto, auto),
    stroke: 0.5pt + luma(210),
    inset: 6pt,
    align: (left, left, left, left),
    [*Chain*], [*Destination Address*], [*Memo / Tag*], [*Status*],
    ..entries.map(e => {
      let chain = e.at("chain", default: "")
      let addr = e.at("address", default: "")
      let memo = e.at("memo", default: "")
      let trusted = e.at("trusted", default: "")
      let shown-memo = if memo == "" { "—" } else { memo }
      (
        strong(upper(chain)),
        raw(addr),
        raw(shown-memo),
        address-badge(chain, addr, memo: memo, trusted: trusted),
      )
    }).flatten(),
  )
}
