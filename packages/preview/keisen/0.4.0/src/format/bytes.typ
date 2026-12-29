///! Byte sizes.
///!
///! The unit is chosen so the number stays readable, and it says which
///! convention it counted in: 1 kB is a thousand bytes and 1 KiB is 1024, and a
///! table that does not say which it means is telling the reader nothing.

#import "../utils/errors.typ": fail-enum
#import "number.typ": check-options, convention, format-family, format-value, in-units, resolve-decimals, to-decimal

#let _UNITS = (
  "1024": ([B], [KiB], [MiB], [GiB], [TiB], [PiB]),
  "1000": ([B], [kB], [MB], [GB], [TB], [PB]),
)

#let _slots(value, options) = {
  let number = to-decimal(value)
  // Not a number: format-value reports it in the grammar the rest of the family
  // uses, naming this formatter.
  if number == none { return format-value(value, options) }

  let step = decimal(str(options.base))
  let units = _UNITS.at(str(options.base))

  // Whole bytes: a fractional byte is not a quantity anyone has.
  let places(at) = if at == 0 { 0 } else { options.decimals }

  let render(at, scaled) = format-value(
    scaled,
    options + (decimals: places(at), grouping: none, suffix: sym.space.nobreak + units.at(at)),
  )

  in-units(number, step, units.len(), options, render)
}

#let format-bytes(
  columns,
  rows: auto,
  base: 1024,
  // `auto` means one decimal place, as it does across the family.
  decimals: auto,
  grouping: 3,
  group-separator: auto,
  decimal-separator: auto,
  sign: false,
  // `auto` means the theme decides, through number-rounding.
  rounding: auto,
  infinity: none,
) = {
  if base not in (1000, 1024) {
    fail-enum("format-bytes", "base", base, (1000, 1024))
  }
  let places = resolve-decimals("format-bytes", decimals, 1, minimum: 0)
  check-options(
    "format-bytes",
    grouping: grouping,
    group-separator: group-separator,
    decimal-separator: decimal-separator,
    sign: sign,
    rounding: rounding,
    infinity: infinity,
  )

  format-family(
    columns,
    rows: rows,
    scope: "format-bytes",
    conventions => value => _slots(value, (
      scope: "format-bytes",
      base: base,
      prefix: none,
      suffix: none,
      exponent: none,
      infinity: infinity,
      decimals: places,
      significant: none,
      grouping: grouping,
      group-separator: convention(group-separator, conventions.group),
      decimal-separator: convention(decimal-separator, conventions.decimal),
      scale: 1,
      sign: sign,
      rounding: convention(rounding, conventions.rounding),
      negative-zero: false,
      negative: "minus",
    )),
  )
}
