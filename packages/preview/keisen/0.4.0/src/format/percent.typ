///! Percentage formatting.

#import "../utils/errors.typ": check-type
#import "number.typ": TEXT-TYPES, forward-decimals, number-directive, refuse-positional, refuse-private

// `scale: 100` suits a proportion; pass `scale: 1` when the values already sit
// on a 0 to 100 range.
#let format-percent(
  columns,
  rows: auto,
  // `auto` means one decimal place, and yields to `significant`: see
  // `forward-decimals` in src/format/number.typ.
  decimals: auto,
  scale: 100,
  symbol: [%],
  space: true,
  ..options
) = {
  refuse-positional("format-percent", options)
  refuse-private("format-percent", options)
  check-type("format-percent", "symbol", symbol, (..TEXT-TYPES, none), "a string, a symbol, content or none")
  check-type("format-percent", "space", space, bool, "a boolean")

  number-directive(
    columns,
    rows: rows,
    decimals: forward-decimals(decimals, options, 1),
    scale: scale,
    scope: "format-percent",
    suffix: if space { sym.space.nobreak + symbol } else { symbol },
    ..options,
  )
}
