# AllSwap Address Guard

Zero-dependency pure-Typst cryptographic validation for cryptocurrency wallet addresses, checksums, mandatory memo/destination tags, and address-poisoning protection inside security audit reports, treasury runbooks, and crypto invoices.

Try the interactive browser tool and protocol reference at [AllSwap Address Validator](https://allswap.io/tools/address-validator) or explore integration guides in [AllSwap Docs](https://allswap.io/docs).

## Features

- **12 Core Blockchain Families**: Supports `EVM`, `BTC`, `SOL`, `XRP`, `XLM`, `ATOM`, `TON`, `TRX`, `SUI`, `APT`, `HBAR`, and `EOS`.
- **Deterministic Checksums (No WASM / External Plugins)**:
  - Pure-Typst SHA-256 & Base58Check (`BTC` Legacy P2PKH/P2SH, `TRX`, `XRP` custom XRPL alphabet)
  - Bech32 & Bech32m (`BTC` SegWit v0 & Taproot v1, `ATOM`)
  - CRC16-XModem (`XLM` StrKey `G...`, `TON` user-friendly `EQ...`/`UQ...`)
- **Mandatory Custodial Memo & Destination Tag Enforcement**: Prevents omitted routing tags on `XRP`, `XLM`, `ATOM`, `TON`, `HBAR`, and `EOS`.
- **Address-Poisoning Protection**: Flags lookalike addresses matching the prefix and suffix of a trusted baseline while differing in interior bytes.

## Usage

```typst
#import "@preview/allswap-address-guard:0.1.0": (
  address-badge,
  detect-poisoning,
  validate-address,
  verification-table,
)

#let res = validate-address("BTC", "bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4")
#assert(res.valid)

Treasury Sign-off: #address-badge("XRP", "rHb9CJAWyB4rj91VRWn96DkukG4bwdtyTh", memo: "104729")

#verification-table((
  (chain: "BTC", address: "bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4"),
  (chain: "TRX", address: "TNPeeaaFB7K9cmo4uQpcU32zGK8G1NYqeL"),
  (chain: "XRP", address: "rHb9CJAWyB4rj91VRWn96DkukG4bwdtyTh", memo: "104729"),
  (
    chain: "EVM",
    address: "0xd8dA611111111111111111111111111111116045",
    trusted: "0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045",
  ),
))
```

## Exported Functions

| Function | Description |
| :--- | :--- |
| `chain-rules()` | Returns the dictionary of regex syntax and memo rules for all 12 supported chains. |
| `validate-address(chain, address, memo: "", trusted: "")` | Returns `(valid, code, chain, message)` verifying syntax, checksum, mandatory memo, and poisoning alerts. |
| `detect-poisoning(candidate, trusted)` | Returns `true` if `candidate` mimics the prefix/suffix of `trusted` with altered interior bytes. |
| `address-badge(chain, address, memo: "", trusted: "")` | Renders a color-coded inline pill badge for compiled PDFs. |
| `verification-table(entries)` | Renders a formatted pre-flight verification table across `(chain, address, memo, trusted)` entries. |
