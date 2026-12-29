///! Currency formatting.
///!
///! The symbol fills the prefix or the suffix slot of the formatted value. A
///! leading symbol sits with the sign against the integer digits, so a column of
///! prices lines up on its separator and each symbol stays beside its number;
///! leading symbols do not line up with one another when the integers differ in
///! width.

#import "../utils/errors.typ": check-type, fail-enum
#import "number.typ": TEXT-TYPES, forward-decimals, number-directive, refuse-positional, refuse-private

// The currencies worth spelling. Anything else is written as its code, which is
// what a reader would accept and what an unknown symbol could not be.
#let _SYMBOLS = (
  EUR: [€],
  GBP: [£],
  USD: [\$],
  JPY: [¥],
  CHF: [CHF],
)

// The decimal places of each currency that does not use two, from ISO 4217 list
// one, published 2026-09-17 (six-group.com). A code that is not here takes two.
#let _PLACES = (
  BIF: 0, CLP: 0, DJF: 0, GNF: 0, ISK: 0, JPY: 0, KMF: 0, KRW: 0, PYG: 0,
  RWF: 0, UGX: 0, UYI: 0, VND: 0, VUV: 0, XAF: 0, XOF: 0, XPF: 0,
  BHD: 3, IQD: 3, JOD: 3, KWD: 3, LYD: 3, OMR: 3, TND: 3,
  CLF: 4, UYW: 4,
)

#let format-currency(
  columns,
  rows: auto,
  currency: "EUR",
  decimals: auto,
  symbol: auto,
  position: start,
  space: auto,
  ..options
) = {
  refuse-positional("format-currency", options)
  refuse-private("format-currency", options)
  if position not in (start, end) {
    fail-enum("format-currency", "position", position, ("start", "end"))
  }

  check-type("format-currency", "currency", currency, str, "a string", hint: "Write an ISO 4217 code, such as \"EUR\".")
  check-type(
    "format-currency",
    "symbol",
    symbol,
    (..TEXT-TYPES, none, auto),
    "a string, a symbol, content, none or auto",
  )
  check-type("format-currency", "space", space, (bool, auto), "a boolean or auto")

  let mark = if symbol == auto { _SYMBOLS.at(currency, default: [#currency]) } else { symbol }
  // A trailing symbol takes a space, as "1 234,00 €" is written; a leading one
  // sits against its number, as "€1,234.00" is. The space never breaks, so the
  // symbol cannot begin a line on its own.
  let spaced = if space == auto { position == end } else { space }
  let affix = if not spaced { mark } else if position == end {
    sym.space.nobreak + mark
  } else {
    mark + sym.space.nobreak
  }

  number-directive(
    columns,
    rows: rows,
    // The currency's own count yields to `significant`: see `forward-decimals`
    // in src/format/number.typ.
    decimals: forward-decimals(decimals, options, _PLACES.at(currency, default: 2)),
    scope: "format-currency",
    // A currency with no decimals still shows one place beside a compact unit.
    unit-place: decimals == auto,
    ..if position == end { (suffix: affix) } else { (prefix: affix) },
    ..options,
  )
}
