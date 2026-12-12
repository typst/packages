// HM brand colors, usable in documents and in `config-colors`.

/// HM brand palette, from the HM design guidelines (2026): the primary red and
/// grays, then the secondary colors for fills and graphics.
#let colors = (
  red: rgb("#FC5555"),
  light-gray: rgb("#E6E6E6"),
  mid-gray: rgb("#C6C6C6"),
  dark-gray: rgb("#6E6E6E"),
  yellow: rgb("#FFFF00"),
  green: rgb("#4AD386"),
  dark-green: rgb("#006D6D"),
  turquoise: rgb("#50DDDC"),
  light-blue: rgb("#00B4E6"),
  blue: rgb("#3E46D9"),
  dark-blue: rgb("#2F109D"),
  violet: rgb("#9170FF"),
)

/// Neutral colors for touying's `config-colors`, on a white or a dark
/// background. They are roles rather than shades: `neutral-lightest` is the
/// background, `neutral-darkest` the text, `neutral-dark` muted text and
/// `neutral-light` lines. The dark ones are HM's web colors for dark sections,
/// softer than black and white.
#let neutrals(dark: false) = if dark {
  (
    neutral-lightest: rgb("#161616"),
    neutral-light: colors.dark-gray,
    neutral-dark: colors.mid-gray,
    neutral-darkest: rgb("#F4F4F4"),
  )
} else {
  (
    neutral-lightest: white,
    neutral-light: colors.mid-gray,
    neutral-dark: colors.dark-gray,
    neutral-darkest: black,
  )
}

/// Relative luminance of a color after WCAG 2.1, from 0 for black to 1 for
/// white.
#let luminance(fill) = {
  let linear(channel) = {
    let c = channel / 100%
    if c <= .04045 { c / 12.92 } else { calc.pow((c + .055) / 1.055, 2.4) }
  }
  let (r, g, b) = rgb(fill).components(alpha: false).map(linear)
  .2126 * r + .7152 * g + .0722 * b
}

/// Contrast ratio of two colors after WCAG 2.1, from 1 to 21.
#let contrast(a, b) = {
  let (la, lb) = (luminance(a), luminance(b))
  (calc.max(la, lb) + .05) / (calc.min(la, lb) + .05)
}

/// Black or white, whichever stands out more on `background`.
#let text-on(background) = if (
  contrast(black, background) >= contrast(white, background)
) {
  black
} else {
  white
}

/// `base`, mixed towards black or white until it reaches `ratio` contrast on
/// `background`. WCAG asks for 4.5 for text and 3 for graphics.
#let readable(base, background, ratio: 4.5) = {
  let target = text-on(background)
  for percent in range(0, 100, step: 5) {
    let mixed = color.mix((base, 100% - percent * 1%), (target, percent * 1%))
    if contrast(mixed, background) >= ratio { return mixed }
  }
  target
}
