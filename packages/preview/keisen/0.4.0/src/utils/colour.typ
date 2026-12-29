///! Colour helpers for data-driven fills.

#import "errors.typ": fail

// Whether a string is a hex colour, hash included: the serialised form tells a
// colour from a thickness by it. The lengths are the ones `rgb` reads: three or
// four digits, six, or eight. A looser range let "#12345" through to `rgb`,
// which reported it in Typst's words rather than in the package's.
#let is-hex-colour(value) = (
  type(value) == str and value.match(regex("^#([0-9A-Fa-f]{3,4}|[0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$")) != none
)

// A colour written as a string, resolved. `key` names the key the caller wrote,
// which tells one colour from another. The scope is the caller's, since a
// palette belongs to `data-colour` while a fill belongs to no public directive.
// `rgb` reads a string with or without its hash, so both are accepted unless
// `require-hash` is set.
#let resolve-colour(value, scope, key, require-hash: false) = {
  if type(value) != str { return value }
  let hashed = if require-hash { value } else { "#" + value.trim("#", at: start, repeat: false) }
  if not is-hex-colour(hashed) {
    fail(
      scope,
      key + " is not a colour",
      value: value,
      hint: "Write it as a hex string, for example \"#08519c\".",
    )
  }
  rgb(value)
}

// Position of `value` between `lo` and `hi`, clamped, with a degenerate domain
// reading as the middle rather than dividing by zero.
#let fraction-of(value, lo, hi) = {
  if hi == lo { return 0.5 }
  calc.max(0.0, calc.min(1.0, (value - lo) / (hi - lo)))
}

// The colour scale of a palette, as a function of a fraction from 0 to 1. Typst
// spaces plain colours evenly and places a stop at its offset, so two or more
// items are one gradient. The gradient is built once, not for each cell.
#let palette-scale(palette) = {
  if palette.len() == 1 { return fraction => palette.first() }
  let scale = gradient.linear(..palette)
  fraction => scale.sample(fraction * 100%)
}

// Black or white, whichever the eye reads more easily on `background`, using
// the relative luminance the WCAG contrast ratio is built on. A translucent
// fill shows what is behind it, which is unknown, so a white page is assumed.
#let readable-on(background) = {
  let (red, green, blue, alpha) = rgb(background).components().map(part => part / 100%)
  let channel(part) = {
    let value = part * alpha + (1 - alpha)
    if value <= 0.03928 { value / 12.92 } else { calc.pow((value + 0.055) / 1.055, 2.4) }
  }
  let luminance = 0.2126 * channel(red) + 0.7152 * channel(green) + 0.0722 * channel(blue)
  if luminance > 0.179 { black } else { white }
}
