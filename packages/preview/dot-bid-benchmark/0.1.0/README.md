# dot-bid-benchmark

Add a unit price appendix to a public works estimate. Each row shows a pay item, unit, median and the middle half of observed prices. A dot marks the median between the two quartiles. Each row has its own scale, so compare dollar amounts using the numbers.

```typ
#import "@preview/dot-bid-benchmark:0.1.0": appendix

#appendix(
  (
    (item: "Aggregate base", unit: "ton", prices: (36, 48, 65)),
    (item: "Pavement milling", unit: "sq yd", prices: (2.60, 5.20, 11)),
    (item: "Hot mix asphalt", unit: "ton", prices: (124, 175, 273)),
    (item: "Tack coat", unit: "gal", prices: (3.30, 3.90, 4.30)),
    (item: "Example withheld item", unit: "each", prices: none),
  ),
  title: [Arkansas | Winning unit prices],
  period: [36 months through November 2026],
  source: [#link("https://www.velocitybids.ai/unit-prices/ar")[VelocityBids],
    Arkansas DOT, December 21, 2026 snapshot, CC BY 4.0.],
)
```

## Arguments

Pass a nonempty array of dictionaries as the first argument to `appendix`. Each dictionary needs `item` and `unit`. Supply `prices` as three nonnegative numbers in ascending order (P25, median, P75). Equal values are allowed. Omit `prices` or pass `none` to withhold all three values. Zero is a price. The function rounds displayed amounts to cents and repeats headers on later pages.

Supply the named arguments `period` and `source` for your observations. Optional arguments are `title` (Unit price benchmarks), `currency` (USD) and `withheld` (Withheld). Changing the currency label does no conversion.

The first four example rows adapt the [VelocityBids public benchmark data](https://github.com/deep-velocity/public-bid-benchmarks) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The last row demonstrates suppression. No prices or publisher names are built into the function.
