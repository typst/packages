// Label formatter helpers for the `labels:` callback on scales.
//
// Each helper returns a closure suitable for `scale-*(labels: ...)`. The
// closure takes a single break value and returns either a plain string,
// content, or a `typst()`-tagged value when it produces math markup.
//
// Compose freely with `typst()` on the aes side: when the originating
// aesthetic mapping is typst-tagged, plain-string callback returns are
// wrapped automatically by the render path so they evaluate as markup.

#import "./errors.typ": check, fail-type
#import "./types.typ": parse-number
#import "./wrap.typ": soft-wrap
#import "./typst-markup.typ": typst

// A break as a number: an int stays an int, so its label keeps no decimals,
// and anything else goes through `parse-number`, which reads NaN as no value.
#let _numeric(value) = if type(value) == int { value } else {
  parse-number(value)
}

#let _check-string(scope, name, value) = {
  if type(value) != str { fail-type(scope, name, value, "a string") }
}

#let _check-number(scope, name, value) = {
  if type(value) != int and type(value) != float {
    fail-type(scope, name, value, "a number")
  }
}

#let _check-digits(scope, digits, allow-auto: true) = {
  let expected = if allow-auto { "`auto` or a non-negative integer" } else {
    "a non-negative integer"
  }
  if (digits != auto or not allow-auto) and type(digits) != int {
    fail-type(scope, "digits", digits, expected)
  }
  check(
    digits == auto or digits >= 0,
    scope,
    "digits must be " + expected + "; got " + repr(digits),
  )
}

#let _check-number-style(scope, big-mark, decimal-mark, digits) = {
  _check-string(scope, "big-mark", big-mark)
  _check-string(scope, "decimal-mark", decimal-mark)
  _check-digits(scope, digits)
}

#let _format-number-impl(n, big-mark: ",", decimal-mark: ".", digits: auto) = {
  if n == none { return none }
  let value = _numeric(n)
  if value == none { return str(n) }
  let abs-val = if value < 0 { -value } else { value }
  let d = if digits == auto { 6 } else { int(digits) }
  // Round before splitting so a fraction that rounds up to a whole unit
  // carries into the integer part instead of being dropped.
  let abs-rounded = calc.round(abs-val, digits: d)
  let int-part = int(abs-rounded)
  let frac-part = abs-rounded - int-part
  let int-str = str(int-part)
  let with-sep = if big-mark == "" { int-str } else {
    let chars = int-str.clusters().rev()
    let groups = ()
    let buf = ""
    for (i, c) in chars.enumerate() {
      buf = c + buf
      if calc.rem(i + 1, 3) == 0 and i + 1 < chars.len() {
        groups.push(buf)
        buf = ""
      }
    }
    if buf != "" { groups.push(buf) }
    groups.rev().join(big-mark)
  }
  let frac-str = if (digits == auto and frac-part == 0) or digits == 0 {
    ""
  } else {
    let scaled = calc.round(frac-part * calc.pow(10, d))
    let s = str(int(scaled))
    while s.len() < d { s = "0" + s }
    if digits == auto {
      while s.len() > 0 and s.ends-with("0") {
        s = s.slice(0, s.len() - 1)
      }
      if s == "" { "" } else { decimal-mark + s }
    } else {
      decimal-mark + s
    }
  }
  // A value that rounds to zero loses its sign, so no label reads "-0.00".
  let sign = if value < 0 and abs-rounded != 0 { "-" } else { "" }
  sign + with-sep + frac-str
}

/// Format a numeric break with optional thousands separator and decimals.
///
/// Returns a closure suitable for `scale-*(labels: ...)`. Non-numeric values pass through `str()`.
///
/// - big-mark: Thousands separator (e.g., `","` for English).
/// - decimal-mark: Decimal separator (e.g., `"."` for English).
/// - digits: Decimal digits to keep, or `auto` to drop trailing zeros.
/// - prefix: String prepended to every formatted value.
/// - suffix: String appended to every formatted value.
///
/// Returns: A closure `value => string`.
///
/// Format y-axis breaks with English thousands separators.
///
/// ```typst
/// #plot(
///   data: ((x: 1, y: 1234.5), (x: 2, y: 23456.7)),
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(),),
///   scales: scales(y: scale-continuous(labels: format-number())),
///   width: 8cm,
///   height: 5cm,
/// )
/// ```
#let format-number(
  big-mark: ",",
  decimal-mark: ".",
  digits: auto,
  prefix: "",
  suffix: "",
) = {
  _check-number-style("format-number", big-mark, decimal-mark, digits)
  _check-string("format-number", "prefix", prefix)
  _check-string("format-number", "suffix", suffix)
  value => {
    let formatted = _format-number-impl(
      value,
      big-mark: big-mark,
      decimal-mark: decimal-mark,
      digits: digits,
    )
    if formatted == none { return none }
    prefix + formatted + suffix
  }
}

/// Shorthand for `format-number(big-mark: ",")`.
///
/// - digits: Decimal digits to keep, or `auto` to drop trailing zeros.
/// - prefix: String prepended to every formatted value.
/// - suffix: String appended to every formatted value.
///
/// Returns: A closure `value => string`.
///
/// See also: `format-number`, `format-currency`.
///
/// Thread `format-comma()` into `scale-continuous(labels: ...)` so y-axis breaks render with English thousands separators.
///
/// ```typst
/// #plot(
///   data: ((x: 1, y: 1234), (x: 2, y: 23456), (x: 3, y: 345678)),
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 3pt),),
///   scales: scales(y: scale-continuous(labels: format-comma())),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let format-comma(digits: auto, prefix: "", suffix: "") = {
  _check-digits("format-comma", digits)
  _check-string("format-comma", "prefix", prefix)
  _check-string("format-comma", "suffix", suffix)
  format-number(
    big-mark: ",",
    decimal-mark: ".",
    digits: digits,
    prefix: prefix,
    suffix: suffix,
  )
}

/// Format a numeric break as a percentage.
///
/// Multiplies the value by `scale` (default `100`) before formatting and appends `suffix`.
///
/// - scale: Multiplier applied before formatting.
/// - suffix: Trailing string (default `"%"`).
/// - big-mark: Thousands separator.
/// - decimal-mark: Decimal separator.
/// - digits: Decimal digits to keep.
///
/// Returns: A closure `value => string`.
///
/// See also: `format-number`, `format-currency`.
///
/// Map proportions in `[0, 1]` to percent labels on the y-axis.
///
/// ```typst
/// #plot(
///   data: ((g: "a", y: 0.1), (g: "b", y: 0.45), (g: "c", y: 0.9)),
///   mapping: aes(x: "g", y: "y"),
///   layers: (geom-col(),),
///   scales: scales(y: scale-continuous(labels: format-percent())),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let format-percent(
  scale: 100,
  suffix: "%",
  big-mark: "",
  decimal-mark: ".",
  digits: 0,
) = {
  _check-number("format-percent", "scale", scale)
  _check-string("format-percent", "suffix", suffix)
  _check-number-style("format-percent", big-mark, decimal-mark, digits)
  value => {
    if value == none { return none }
    let v = _numeric(value)
    if v == none { return str(value) }
    (
      _format-number-impl(
        v * scale,
        big-mark: big-mark,
        decimal-mark: decimal-mark,
        digits: digits,
      )
        + suffix
    )
  }
}

/// Format a numeric break as currency.
///
/// Defaults to a leading dollar sign and English thousands separator.
///
/// - symbol: Currency symbol prepended to the value.
/// - big-mark: Thousands separator.
/// - decimal-mark: Decimal separator.
/// - digits: Decimal digits to keep.
///
/// Returns: A closure `value => string`.
///
/// See also: `format-number`, `format-comma`.
///
/// Pin a leading pound sign and two decimal digits on the y-axis labels.
///
/// ```typst
/// #plot(
///   data: ((x: 1, y: 1234.5), (x: 2, y: 7890.1), (x: 3, y: 12345.6)),
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 3pt),),
///   scales: scales(y: scale-continuous(labels: format-currency(symbol: "£"))),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let format-currency(
  symbol: "$",
  big-mark: ",",
  decimal-mark: ".",
  digits: 2,
) = {
  _check-string("format-currency", "symbol", symbol)
  _check-number-style("format-currency", big-mark, decimal-mark, digits)
  value => {
    let formatted = _format-number-impl(
      value,
      big-mark: big-mark,
      decimal-mark: decimal-mark,
      digits: digits,
    )
    if formatted == none { return none }
    symbol + formatted
  }
}

/// Format a numeric break as a size in bytes, with an automatic unit.
///
/// Picks the largest unit that keeps the number at or above one, so `1536` reads `1.5 kB`. The default `"si"` base divides by 1000 (kB, MB, GB); `"binary"` divides by 1024 (KiB, MiB, GiB). The counterpart of `scales::label_bytes()`.
///
/// - base: `"si"` for powers of 1000 or `"binary"` for powers of 1024.
/// - digits: Decimal digits to keep before trailing zeros are dropped.
/// - decimal-mark: Decimal separator.
/// - space: String between the number and the unit.
///
/// Returns: A closure `value => string`.
///
/// See also: `format-number`, `format-comma`.
///
/// Label a y axis of file sizes in binary units.
///
/// ```typst
/// #plot(
///   data: ((x: 1, y: 2048), (x: 2, y: 524288), (x: 3, y: 3145728), (x: 4, y: 5242880)),
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 3pt),),
///   scales: scales(y: scale-continuous(labels: format-bytes(base: "binary"))),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let format-bytes(base: "si", digits: 1, decimal-mark: ".", space: " ") = {
  check(
    base in ("si", "binary"),
    "format-bytes",
    "base must be \"si\" or \"binary\"; got " + repr(base),
  )
  _check-digits("format-bytes", digits, allow-auto: false)
  _check-string("format-bytes", "decimal-mark", decimal-mark)
  _check-string("format-bytes", "space", space)
  let step = if base == "si" { 1000 } else { 1024 }
  let units = if base == "si" {
    ("B", "kB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB")
  } else {
    ("B", "KiB", "MiB", "GiB", "TiB", "PiB", "EiB", "ZiB", "YiB")
  }
  value => {
    if value == none { return none }
    let v = _numeric(value)
    if v == none { return str(value) }
    let abs-v = calc.abs(v)
    let i = 0
    while abs-v >= step and i < units.len() - 1 {
      abs-v = abs-v / step
      v = v / step
      i += 1
    }
    // Rounding can carry a value up to the next unit (999.96 kB to 1000 kB).
    if calc.round(calc.abs(v), digits: digits) >= step and i < units.len() - 1 {
      v = v / step
      i += 1
    }
    let n = _format-number-impl(
      v,
      big-mark: "",
      decimal-mark: decimal-mark,
      digits: digits,
    )
    // Fixed digits would read "1.0 kB"; trim zeros so a whole size is plain.
    if decimal-mark in n {
      n = n.trim("0", at: end).trim(decimal-mark, at: end)
    }
    n + space + units.at(i)
  }
}

/// Format a numeric break as a p-value.
///
/// Values below `10^-digits` read `<0.001` and values above `1 - 10^-digits` read `>0.999`, for the default three digits. Other values keep `digits` decimals. The counterpart of `scales::label_pvalue()`.
///
/// - digits: Decimal digits to keep; sets the `<` and `>` thresholds.
/// - decimal-mark: Decimal separator.
/// - add-p: If `true`, write `p = 0.012` and `p < 0.001` instead of the bare number.
///
/// Returns: A closure `value => string`.
///
/// See also: `format-number`, `format-percent`.
///
/// Label an axis of p-values with the `<0.001` convention.
///
/// ```typst
/// #plot(
///   data: ((x: 1, y: 0.0001), (x: 2, y: 0.004), (x: 3, y: 0.03), (x: 4, y: 0.2)),
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 3pt),),
///   scales: scales(y: scale-continuous(labels: format-pvalue())),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let format-pvalue(digits: 3, decimal-mark: ".", add-p: false) = {
  _check-digits("format-pvalue", digits, allow-auto: false)
  check(digits >= 1, "format-pvalue", "digits must be at least 1; got " + repr(digits))
  _check-string("format-pvalue", "decimal-mark", decimal-mark)
  if type(add-p) != bool { fail-type("format-pvalue", "add-p", add-p, "a boolean") }
  let floor-v = calc.pow(10.0, -digits)
  let num(x) = _format-number-impl(x, big-mark: "", decimal-mark: decimal-mark, digits: digits)
  value => {
    if value == none { return none }
    let v = _numeric(value)
    if v == none { return str(value) }
    let (op, body) = if v < floor-v {
      ("<", num(floor-v))
    } else if v > 1 - floor-v {
      (">", num(1 - floor-v))
    } else {
      ("=", num(v))
    }
    if add-p { "p " + op + " " + body } else if op == "=" { body } else { op + body }
  }
}

/// Format a numeric break in scientific notation as Typst math.
///
/// Returns a `typst()`-tagged string so the render path evaluates the result as Typst math markup. Values within `[10^(-3), 10^3)` are formatted as plain numbers via `format-number`.
///
/// - digits: Significant decimal digits in the mantissa.
///
/// Returns: A closure `value => content`.
///
/// See also: `format-number`, `typst`.
///
/// Spread y across decades so the labels switch into Typst-math scientific notation.
///
/// ```typst
/// #plot(
///   data: ((x: 1, y: 1e-4), (x: 2, y: 1e-2), (x: 3, y: 1), (x: 4, y: 1e4)),
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 3pt),),
///   scales: scales(y: scale-continuous(labels: format-scientific(digits: 2))),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let format-scientific(digits: 2) = {
  _check-digits("format-scientific", digits, allow-auto: false)
  value => {
    if value == none { return none }
    let v = _numeric(value)
    if v == none { return str(value) }
    if v == 0 { return typst("$0$") }
    let abs-v = if v < 0 { -v } else { v }
    if abs-v >= 1e-3 and abs-v < 1e3 {
      let formatted = _format-number-impl(v, digits: digits)
      return typst("$" + formatted + "$")
    }
    let exp = int(calc.floor(calc.log(abs-v, base: 10)))
    let mantissa = v / calc.pow(10, exp)
    // Rounding the mantissa can push it to 10 (e.g. 9.999 -> 10.00); carry the
    // overflow into the exponent so the notation stays in [1, 10).
    if calc.abs(calc.round(mantissa, digits: digits)) >= 10 {
      exp += 1
      mantissa = v / calc.pow(10, exp)
    }
    let m-str = _format-number-impl(mantissa, digits: digits)
    typst("$" + m-str + " times 10^(" + str(exp) + ")$")
  }
}

/// Format a numeric break as a power of a base, in Typst math.
///
/// Returns a `typst()`-tagged string, so a break that is an exact power reads as `10^3` with a real superscript. A break that is not an exact power keeps a mantissa, which is what an automatic log axis needs: its breaks fall on 1, 2, and 5 times a power. The counterpart of `scales::label_log()`, except that `scales` writes a fractional exponent where this keeps the mantissa.
///
/// A secondary axis formats the value it has already transformed, so a `dup-axis` or `sec-axis` needs its own `labels:` to match the primary.
///
/// - base: Base of the powers; must be above 1.
/// - digits: Significant decimal digits in the mantissa.
///
/// Returns: A closure `value => content`.
///
/// See also: `format-scientific`, `breaks-log`, `typst`.
///
/// Decade labels on a log axis, written as powers of ten.
///
/// ```typst
/// #plot(
///   data: (
///     (x: 1, y: 3), (x: 2, y: 12), (x: 3, y: 60), (x: 4, y: 250),
///     (x: 5, y: 900), (x: 6, y: 4000), (x: 7, y: 20000),
///   ),
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 3pt),),
///   scales: scales(y: scale-log10(labels: format-log())),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let format-log(base: 10, digits: 3) = {
  if type(base) != int and type(base) != float {
    fail-type("format-log", "base", base, "a number")
  }
  check(base > 1, "format-log", "base must be above 1; got " + repr(base))
  _check-digits("format-log", digits, allow-auto: false)
  let base-str = _format-number-impl(base, big-mark: "")
  value => {
    if value == none { return none }
    let v = _numeric(value)
    if v == none { return str(value) }
    // A logarithm is undefined at or below zero. Such a break belongs to a
    // linear axis, so label it plainly rather than fail.
    if v <= 0 { return _format-number-impl(v, big-mark: "") }
    let e = calc.log(v, base: base)
    let rounded = calc.round(e)
    // `calc.log(1000, base: 10)` gives 2.9999999999999996, so an exact power is
    // recognised by proximity rather than by equality.
    if calc.abs(e - rounded) < 1e-9 {
      return typst("$" + base-str + "^(" + str(int(rounded)) + ")$")
    }
    let exp = int(calc.floor(e))
    let mantissa = calc.round(v / calc.pow(float(base), exp), digits: digits)
    // Rounding can push the mantissa up to the base itself; carry the overflow
    // into the exponent so the notation stays below one whole step.
    if mantissa >= base {
      exp += 1
      mantissa = calc.round(v / calc.pow(float(base), exp), digits: digits)
    }
    let m-str = _format-number-impl(mantissa, big-mark: "")
    if exp == 0 { return typst("$" + m-str + "$") }
    typst("$" + m-str + " times " + base-str + "^(" + str(exp) + ")$")
  }
}

#let _lower-clusters = "abcdefghijklmnopqrstuvwxyz".clusters()
#let _upper-clusters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".clusters()
#let _to-upper-map = {
  let m = (:)
  for (i, c) in _lower-clusters.enumerate() {
    m.insert(c, _upper-clusters.at(i))
  }
  m
}
#let _to-lower-map = {
  let m = (:)
  for (i, c) in _upper-clusters.enumerate() {
    m.insert(c, _lower-clusters.at(i))
  }
  m
}

#let _to-upper(s) = (
  s.clusters().map(c => _to-upper-map.at(c, default: c)).join()
)
#let _to-lower(s) = (
  s.clusters().map(c => _to-lower-map.at(c, default: c)).join()
)

/// Title-case a string break: capitalise the first letter of each space-separated word.
///
/// Returns: A closure `value => string`.
///
/// See also: `format-upper`, `format-lower`, `format-wrap`.
///
/// Title-case discrete x-axis levels without renaming the underlying data.
///
/// ```typst
/// #let d = ((g: "alpha", y: 4), (g: "beta", y: 7), (g: "gamma", y: 3))
/// #plot(
///   data: d,
///   mapping: aes(x: "g", y: "y"),
///   layers: (geom-col(),),
///   scales: scales(x: scale-discrete(labels: format-title())),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let format-title() = value => {
  if value == none { return none }
  let s = str(value)
  if s == "" { return s }
  let words = s.split(" ")
  let out = words.map(w => {
    if w == "" { return w }
    let first = w.first()
    let rest = w.slice(1)
    _to-upper(first) + _to-lower(rest)
  })
  out.join(" ")
}

/// Upper-case a string break (ASCII letters only).
///
/// Returns: A closure `value => string`.
///
/// See also: `format-lower`, `format-title`.
///
/// Upper-case the discrete x-axis tick labels via the closure.
///
/// ```typst
/// #let d = ((g: "alpha", y: 4), (g: "beta", y: 7), (g: "gamma", y: 3))
/// #plot(
///   data: d,
///   mapping: aes(x: "g", y: "y"),
///   layers: (geom-col(),),
///   scales: scales(x: scale-discrete(labels: format-upper())),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let format-upper() = value => {
  if value == none { return none }
  _to-upper(str(value))
}

/// Lower-case a string break (ASCII letters only).
///
/// Returns: A closure `value => string`.
///
/// See also: `format-upper`, `format-title`.
///
/// Lower-case the discrete x-axis tick labels via the closure.
///
/// ```typst
/// #let d = ((g: "ALPHA", y: 4), (g: "BETA", y: 7), (g: "GAMMA", y: 3))
/// #plot(
///   data: d,
///   mapping: aes(x: "g", y: "y"),
///   layers: (geom-col(),),
///   scales: scales(x: scale-discrete(labels: format-lower())),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let format-lower() = value => {
  if value == none { return none }
  _to-lower(str(value))
}

/// Soft-wrap a long string by inserting a newline at word boundaries.
///
/// - width: Maximum line width in characters.
///
/// Returns: A closure `value => string`.
///
/// See also: `format-title`, `label-wrap`.
///
/// Soft-wrap long discrete tick labels onto multiple lines at a width of eight characters.
///
/// ```typst
/// #let d = (
///   (g: "alpha quadrant", y: 4),
///   (g: "beta sector", y: 7),
///   (g: "gamma frontier", y: 3),
/// )
/// #plot(
///   data: d,
///   mapping: aes(x: "g", y: "y"),
///   layers: (geom-col(),),
///   scales: scales(x: scale-discrete(labels: format-wrap(width: 8))),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let format-wrap(width: 20) = {
  if type(width) != int {
    fail-type("format-wrap", "width", width, "a positive integer")
  }
  check(
    width >= 1,
    "format-wrap",
    "width must be a positive integer; got " + repr(width),
  )
  value => {
    if value == none { return none }
    soft-wrap(str(value), width)
  }
}

// Compact numeric tick formatter shared by axis ticks, secondary-axis ticks,
// and legend colour-bar tick labels. Integers print as integers; near-integer
// floats round to the nearest integer; everything else prints with up to
// three significant decimal places.
#let format-break(n) = {
  if type(n) == int { return str(n) }
  if calc.abs(n - calc.round(n)) < 1e-9 { return str(calc.round(n)) }
  str(calc.round(n, digits: 3))
}
