# crypto-addr-check

A lightweight Typst package for validating cryptocurrency wallet address formats and surfacing memo/destination-tag warnings inside invoices, audit reports, and technical documentation.

## Usage

```typst
#import "@preview/crypto-addr-check:0.1.0": validate-address, address-badge

#let check = validate-address("xrp", "rEb8TK3gBgk5auZkwc6sHnwrGVJH8DuaLh")
#address-badge("eth", "0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045")
```

## Reference

- [VeerSwap Wrong-Network & Memo Guide](https://veerswap.com/guides/wrong-network)

## License

MIT
