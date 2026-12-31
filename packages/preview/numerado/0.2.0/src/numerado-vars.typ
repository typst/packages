/// State
#let list-depth = state("list-depth", 0)

/// Magic variables:
/// The list of supported numbering systems.
#let system-list = ("cyclic", "symbolic", "alphabetic", "fixed", "numeric", "additive")
/// The list systems allowing negative numbers.
#let allow-negative = ("symbolic", "alphabetic", "numeric", "additive")
/// The dictionary of lower bounds of numbering ranges.
/// The upper bound for all ranges is calc.inf.
#let range-min = (
  cyclic: -calc.inf,
  numeric: -calc.inf,
  fixed: -calc.inf,
  alphabetic: 1,
  symbolic: 1,
  additive: 0,
)

/// System specific formatting routines.
/// Input: systen specification and number
/// Output: formatted number
#let format-functions = (
  cyclic: (spec, n) => {
    spec.symbols.at(calc.rem(n - 1, spec.symbols.len()))
  },
  fixed: (spec, n) => {
    let (min, max) = (spec.offset, spec.offset + spec.symbols.len() - 1)
    if n < min or n > max { return false }
    spec.symbols.at(n - min)
  },
  symbolic: (spec, n) => {
    let sym = spec.symbols.at(calc.rem(n - 1, spec.symbols.len()))
    let len = calc.ceil(n / spec.symbols.len())
    sym * len
  },
  alphabetic: (spec, n) => {
    let s = ""
    let len = spec.symbols.len()
    while n != 0 {
      n = n - 1
      s = spec.symbols.at(calc.rem(n, len)) + s
      n = calc.quo(n, len)
    }
    s
  },
  numeric: (spec, n) => {
    if n == 0 { return spec.symbols.at(0) }
    let s = ""
    let len = spec.symbols.len()
    while n != 0 {
      s = spec.symbols.at(calc.rem(n, len)) + s
      n = calc.quo(n, len)
    }
    s
  },
  additive: (spec, n) => {
    let tups = spec.symbols
    if n == 0 {
      let sym = tups.find(s => s.at(0) == 0)
      return if sym != none { sym.at(1) } else { false }
    }
    let s = ""
    for (weight, sym) in tups {
      if weight >= 1 and weight <= n {
        s = s + sym * calc.quo(n, weight)
        n = calc.rem(n, weight)
        if n == 0 { return s }
      }
    }
    if n == 0 { s } else { return false }
  },
)
