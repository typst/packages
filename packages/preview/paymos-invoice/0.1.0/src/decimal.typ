// Exact arbitrary-precision fixed-decimal arithmetic for monetary invoices.
// Built exclusively on Typst's native `decimal` type (>= 0.12.0) to eliminate
// binary IEEE-754 floating-point drift on commercial totals and crypto amounts.

#let decimal-unsigned-re = regex("^(0|[1-9][0-9]{0,27})(\\.[0-9]{1,28})?$")
#let decimal-signed-re = regex("^-?(0|[1-9][0-9]{0,27})(\\.[0-9]{1,28})?$")
#let nonzero-digit-re = regex("[1-9]")
#let rounding-modes = ("half-up", "half-even", "floor")
#let max-decimal-digits = 28

#let repeat-zero(count) = {
  if count <= 0 { "" } else { "0" * count }
}

#let split-decimal-parts(value) = {
  if value == decimal(0) {
    return (negative: false, int-part: "0", frac-part: "")
  }
  let abs-val = if value < decimal(0) { -value } else { value }
  let raw = str(abs-val)
  let dot = raw.position(".")
  if dot == none {
    (negative: value < decimal(0), int-part: raw, frac-part: "")
  } else {
    (
      negative: value < decimal(0),
      int-part: raw.slice(0, dot),
      frac-part: raw.slice(dot + 1),
    )
  }
}

#let count-decimal-places(raw) = {
  let dot = raw.position(".")
  if dot == none { 0 } else { raw.len() - dot - 1 }
}

#let decimal-step(scale) = {
  if scale == 0 {
    decimal(1)
  } else {
    decimal("0." + repeat-zero(scale - 1) + "1")
  }
}

#let validate-scale(scale) = {
  if type(scale) != int or scale < 0 or scale > 12 {
    panic("paymos-invoice: scale must be an integer between 0 and 12.")
  }
}

#let validate-rounding-mode(mode) = {
  if type(mode) != str or mode not in rounding-modes {
    panic(
      "paymos-invoice: unsupported rounding mode; expected one of: "
        + rounding-modes.join(", ")
        + ".",
    )
  }
}

/// Non-panicking parser for monetary values.
/// Accepts `decimal`, `int`, or strict ASCII decimal `str` (up to 28 total digits).
/// Explicitly rejects `float` values to prevent binary floating-point drift and
/// normalizes negative zero to `decimal(0)`.
#let try-parse-decimal(
  value,
  allow-negative: false,
  max-decimals: none,
) = {
  if max-decimals != none and (type(max-decimals) != int or max-decimals < 0 or max-decimals > 18) {
    return (
      ok: false,
      value: none,
      error: "max-decimals must be none or an integer between 0 and 18.",
    )
  }

  let parsed = none
  if type(value) == float {
    return (
      ok: false,
      value: none,
      error: "Floating-point values are not permitted for monetary amounts; use a string (e.g. \"19.99\"), int, or decimal.",
    )
  } else if type(value) == int {
    parsed = decimal(value)
  } else if type(value) == decimal {
    parsed = value
  } else if type(value) == str {
    if value.len() == 0 {
      return (ok: false, value: none, error: "Decimal string must not be empty.")
    }
    let pattern = if allow-negative { decimal-signed-re } else { decimal-unsigned-re }
    if value.match(pattern) == none {
      return (
        ok: false,
        value: none,
        error: "Malformed decimal string; expected canonical ASCII digits with optional fractional part.",
      )
    }
    let digit-count = value.replace("-", "").replace(".", "").len()
    if digit-count > max-decimal-digits {
      return (
        ok: false,
        value: none,
        error: "Decimal string exceeds maximum 28-digit fixed-decimal precision.",
      )
    }
    if max-decimals != none and count-decimal-places(value) > max-decimals {
      return (
        ok: false,
        value: none,
        error: "Decimal string exceeds maximum permitted precision (" + str(max-decimals) + " decimal places).",
      )
    }
    parsed = decimal(value)
  } else {
    return (
      ok: false,
      value: none,
      error: "Expected decimal, int, or decimal string.",
    )
  }

  if parsed == decimal(0) {
    parsed = decimal(0)
  }

  if not allow-negative and parsed < decimal(0) {
    return (ok: false, value: none, error: "Negative values are not permitted.")
  }

  if max-decimals != none and type(value) == decimal {
    let parts = split-decimal-parts(parsed)
    // Trim trailing zeros only when comparing intrinsic precision on decimal values.
    let trimmed = parts.frac-part.trim("0", at: end)
    if trimmed.len() > max-decimals {
      return (
        ok: false,
        value: none,
        error: "Decimal value exceeds maximum permitted precision (" + str(max-decimals) + " decimal places).",
      )
    }
  }

  (ok: true, value: parsed, error: none)
}

/// Strictly parse a monetary or quantity value into a `decimal`, panicking on invalid input.
#let parse-decimal(
  value,
  allow-negative: false,
  max-decimals: none,
  label: "amount",
) = {
  let result = try-parse-decimal(
    value,
    allow-negative: allow-negative,
    max-decimals: max-decimals,
  )
  if not result.ok {
    panic("paymos-invoice: invalid " + label + " — " + result.error)
  }
  result.value
}

/// Round an exact decimal value to `scale` fractional digits without float conversion.
/// Supported modes:
/// - `"half-up"` (commercial half-away-from-zero, default)
/// - `"half-even"` (banker's rounding)
/// - `"floor"` (truncate magnitude toward zero for non-negative settlement amounts)
#let round-decimal(value, scale: 2, mode: "half-up") = {
  validate-scale(scale)
  validate-rounding-mode(mode)

  let parsed = parse-decimal(value, allow-negative: true, label: "decimal value")
  let parts = split-decimal-parts(parsed)
  let int-str = parts.int-part
  let frac-str = parts.frac-part

  if frac-str.len() <= scale {
    let padded = frac-str + repeat-zero(scale - frac-str.len())
    let combined = if scale == 0 { int-str } else { int-str + "." + padded }
    let mag = decimal(combined)
    if mag == decimal(0) {
      return decimal(if scale == 0 { "0" } else { "0." + repeat-zero(scale) })
    }
    return if parts.negative { -mag } else { mag }
  }

  let kept = frac-str.slice(0, scale)
  let dropped = frac-str.slice(scale)
  let first-drop = int(dropped.slice(0, 1))
  let tail = dropped.slice(1)
  let has-nonzero-tail = tail.len() > 0 and tail.contains(nonzero-digit-re)

  let increment = if mode == "half-up" {
    first-drop >= 5
  } else if mode == "floor" {
    if parts.negative {
      first-drop > 0 or has-nonzero-tail
    } else {
      false
    }
  } else {
    // half-even
    if first-drop > 5 {
      true
    } else if first-drop < 5 {
      false
    } else if has-nonzero-tail {
      true
    } else {
      let last-kept-char = if scale > 0 {
        kept.slice(scale - 1, scale)
      } else {
        int-str.slice(int-str.len() - 1, int-str.len())
      }
      calc.rem(int(last-kept-char), 2) == 1
    }
  }

  let base-str = if scale == 0 { int-str } else { int-str + "." + kept }
  let mag = decimal(base-str)
  if increment {
    mag = mag + decimal-step(scale)
  }

  // Re-normalize to exact `scale` trailing digits and avoid negative zero.
  let out-parts = split-decimal-parts(mag)
  let out-frac = out-parts.frac-part
  let final-frac = if out-frac.len() >= scale {
    out-frac.slice(0, scale)
  } else {
    out-frac + repeat-zero(scale - out-frac.len())
  }
  let final-str = if scale == 0 { out-parts.int-part } else { out-parts.int-part + "." + final-frac }
  let final-mag = decimal(final-str)
  if final-mag == decimal(0) {
    decimal(if scale == 0 { "0" } else { "0." + repeat-zero(scale) })
  } else if parts.negative {
    -final-mag
  } else {
    final-mag
  }
}

#let group-integer-digits(int-str, sep) = {
  if sep == "" or int-str.len() <= 3 {
    return int-str
  }
  let n = int-str.len()
  let rem = calc.rem(n, 3)
  let groups = ()
  let idx = 0
  if rem > 0 {
    groups.push(int-str.slice(0, rem))
    idx = rem
  }
  while idx < n {
    groups.push(int-str.slice(idx, idx + 3))
    idx += 3
  }
  groups.join(sep)
}

/// Format an exact decimal value with fixed `scale` decimal places and optional grouping.
#let format-decimal(
  value,
  scale: 2,
  thousands-sep: ",",
  decimal-sep: ".",
  mode: "half-up",
) = {
  validate-scale(scale)
  validate-rounding-mode(mode)
  if type(thousands-sep) != str {
    panic("paymos-invoice: thousands-sep must be a string.")
  }
  if type(decimal-sep) != str or decimal-sep.len() == 0 {
    panic("paymos-invoice: decimal-sep must be a non-empty string.")
  }

  let rounded = round-decimal(value, scale: scale, mode: mode)
  let parts = split-decimal-parts(rounded)
  let grouped = group-integer-digits(parts.int-part, thousands-sep)
  let sign = if parts.negative { "-" } else { "" }

  if scale == 0 {
    sign + grouped
  } else {
    let frac = if parts.frac-part.len() >= scale {
      parts.frac-part.slice(0, scale)
    } else {
      parts.frac-part + repeat-zero(scale - parts.frac-part.len())
    }
    sign + grouped + decimal-sep + frac
  }
}

/// Sum an array of exact decimal values (empty array yields `decimal(0)`).
#let add-decimals(values, allow-negative: false) = {
  if type(values) != array {
    panic("paymos-invoice: add-decimals expects an array of decimal values.")
  }
  let total = decimal(0)
  for entry in values {
    total = total + parse-decimal(entry, allow-negative: allow-negative, label: "summand")
  }
  total
}

/// Multiply two exact decimal values without float conversion.
#let mul-decimal(left, right, allow-negative: false) = {
  let a = parse-decimal(left, allow-negative: allow-negative, label: "multiplicand")
  let b = parse-decimal(right, allow-negative: allow-negative, label: "multiplier")
  a * b
}

/// Compute an exact percentage (`base * percent / 100`) rounded to `scale`.
#let compute-percentage(
  base,
  percent,
  scale: 2,
  mode: "half-up",
) = {
  let base-dec = parse-decimal(base, allow-negative: false, label: "percentage base")
  let pct-dec = parse-decimal(percent, allow-negative: false, label: "percentage rate")
  if pct-dec > decimal(100) {
    panic("paymos-invoice: percentage rate must be between 0 and 100.")
  }
  let raw = (base-dec * pct-dec) / decimal(100)
  round-decimal(raw, scale: scale, mode: mode)
}
