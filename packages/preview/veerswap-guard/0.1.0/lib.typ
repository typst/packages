// crypto-addr-check — Multi-chain cryptocurrency address format & memo validation for Typst

#let address-rules = (
  eth: (pattern: "^0x[0-9a-fA-F]{40}$", memo: false, label: "EVM (ETH)"),
  btc: (pattern: "^(bc1|[13])[a-zA-HJ-NP-Z0-9]{25,62}$", memo: false, label: "Bitcoin (BTC)"),
  sol: (pattern: "^[1-9A-HJ-NP-Za-km-z]{32,44}$", memo: false, label: "Solana (SOL)"),
  trx: (pattern: "^T[1-9A-HJ-NP-Za-km-z]{33}$", memo: false, label: "TRON (TRX)"),
  xrp: (pattern: "^r[1-9A-HJ-NP-Za-km-z]{24,34}$", memo: true, label: "XRP Ledger (XRP)"),
  xlm: (pattern: "^G[A-Z2-7]{55}$", memo: true, label: "Stellar (XLM)"),
  ton: (pattern: "^(EQ|UQ)[A-Za-z0-9_-]{46}$", memo: true, label: "TON"),
)

#let validate-address(network, address) = {
  let key = lower(str(network))
  if key not in address-rules {
    return (valid: false, memo-required: false, reason: "Unsupported network: " + str(network))
  }
  let rule = address-rules.at(key)
  let clean = str(address).trim()
  let ok = clean.match(regex(rule.pattern)) != none
  (
    valid: ok,
    memo-required: rule.memo,
    network: rule.label,
    reason: if ok { "" } else { "Invalid " + rule.label + " address format" },
  )
}

#let address-badge(network, address) = {
  let res = validate-address(network, address)
  if res.valid {
    box(fill: rgb("#e6fcf5"), inset: (x: 6pt, y: 3pt), radius: 4pt)[
      #text(fill: rgb("#087f5b"), weight: "bold")[Valid #res.network]
      #if res.memo-required [ #text(fill: rgb("#d9480f"))[(Memo/Tag Required)] ]
    ]
  } else {
    box(fill: rgb("#fff5f5"), inset: (x: 6pt, y: 3pt), radius: 4pt)[
      #text(fill: rgb("#c92a2a"), weight: "bold")[#res.reason]
    ]
  }
}
