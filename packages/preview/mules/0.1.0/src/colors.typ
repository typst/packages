// Colours: the palette, the colour schemes of the page, and the functions that make
// the three strengths of a colour.

// The palette.
#let indigo = rgb("#635BBD")
#let amber = rgb("#D99A42")
#let coral = rgb("#D47763")
#let sage = rgb("#79A99B")
#let default-palette = (indigo, amber, coral, sage)

// A colour scheme: the page (`ground`), the type on it (`ink`), the small grey type
// (`muted`), the hairlines and the empty progress line (`track`), the fill behind a
// statement in a colour without hue (`shade`), and the plate a plot lies on (`plate`).
#let schemes = (
  // A parchment page and warm charcoal type. The default.
  parchment: (
    ground: rgb("#FAF7F0"),
    ink: rgb("#292B32"),
    muted: rgb("#716C67"),
    track: rgb("#E2DACB"),
    shade: rgb("#F1EADB"),
    plate: white,
  ),
  // A white page, for a projector that washes colours out, or for print.
  paper: (
    ground: white,
    ink: rgb("#1F2126"),
    muted: rgb("#6B6B6B"),
    track: rgb("#DEDEDE"),
    shade: rgb("#F0F0F0"),
    plate: white,
  ),
  // A dark page.
  night: (
    ground: rgb("#1D1E24"),
    ink: rgb("#ECE8DF"),
    muted: rgb("#A29D95"),
    track: rgb("#3A3B44"),
    shade: rgb("#2A2B33"),
    plate: white,
  ),
)

#let lightness(c) = oklch(c).components().first()
#let is-dark(c) = lightness(c) < 50%

// `c` made strong enough for small type on the page `ground`: darkened to `lightness`
// on a light page, lightened to its mirror on a dark one. A colour that is already
// strong enough is returned as it is.
#let deep(c, lightness: 50%, ground: schemes.parchment.ground) = {
  let (l, chroma, hue, alpha) = oklch(c).components()
  if is-dark(ground) {
    let least = 100% - lightness + 22%
    if l >= least { c } else { rgb(oklch(least, chroma, hue, alpha)) }
  } else if l <= lightness { c } else { rgb(oklch(lightness, chroma, hue, alpha)) }
}

// A tint of the page `ground` in `c`, for whatever is filled. It goes towards the page
// in lightness but keeps more of the colour than a plain mixture with the page would,
// which greys an indigo on a yellowish page.
#let wash(c, strength: 15%, ground: schemes.parchment.ground) = {
  let (l, chroma, hue, alpha) = oklch(c).components()
  let page = lightness(ground)
  rgb(oklch(page + (l - page) * strength, chroma * calc.min(1, 1.4 * strength / 100%), hue))
}

// The colour of text that lies on `c`: `light` on a dark colour, `dark` on a light one.
#let on(c, light: white, dark: schemes.parchment.ink) = {
  if lightness(c) < 72% { light } else { dark }
}
