// classmates – comic-style portraits of people, drawn with CeTZ.
//
// Every style is made from the same drawing: drawing-parts() returns a list of
// filled shapes and lines, stylize() recolours it. A person therefore looks the
// same in every style (hair, glasses, clothes).
#import "@preview/cetz:0.5.3": canvas, draw
#import "internal/check.typ": fail, check-named, check-value, check-type, check-positional
#import "internal/geometry.typ": render-parts, navy
#import "internal/parts.typ": drawing-parts

#let package-name = "classmates"

// ───────── Choices ─────────

/// Skin tones from very light to very dark; `skin: 0` to `5` picks one.
#let skin-tones = (rgb("#fbe2cf"), rgb("#f5cfae"), rgb("#e4b48c"), rgb("#c99068"), rgb("#9c6641"), rgb("#6b4430"))

/// Named hair colours; `hair-color` takes one of these names or a colour.
#let hair-colors = (
  brown: rgb("#6b4529"),
  "dark-brown": rgb("#4a3020"),
  "light-brown": rgb("#9a6a3e"),
  black: rgb("#2f2a2b"),
  blond: rgb("#e0b659"),
  "dark-blond": rgb("#b8904a"),
  red: rgb("#b9572c"),
  auburn: rgb("#8a3b24"),
  grey: rgb("#9a9a9a"),
  white: rgb("#e6e4e0"),
)

/// Named eye colours; `eyes: auto` picks one that suits the hair colour.
#let eye-colors = (brown: rgb("#4a2d1a"), blue: rgb("#4a7596"), green: rgb("#55793f"), grey: rgb("#6c7680"), hazel: rgb("#7a5a2a"))

/// The values of `hair`.
#let hairstyles = ("short", "side-part", "buzz", "spiky", "curls", "afro", "long", "bob", "braids", "ponytail", "bun", "bald")
/// The values of `extras`.
#let extra-names = ("glasses", "sunglasses", "cap", "headscarf", "headband", "bow", "headphones", "earrings", "freckles", "beard", "mustache", "stubble", "scarf", "tie")
/// The values of `top`.
#let tops = ("t-shirt", "stripes", "sweater", "hoodie", "shirt", "blazer")
/// The values of `expression`.
#let expressions = ("happy", "smile", "laughing", "wink", "neutral", "surprised", "thinking", "sad", "skeptical", "angry")
/// The values of `age`.
#let ages = ("child", "adult", "senior")

/// The styles with a short description.
#let styles = (
  comic: "bold navy outline, full colours (default)",
  storybook: "outline in a darker shade of each colour, soft gradients",
  watercolor: "light centre, darker edge, delicate outline",
  greyscale: "shades of grey like a pencil drawing, for black-and-white copies",
)

// ───────── Styles ─────────

#let alpha-of(c) = rgb(c).components().at(3)
#let lightness(c) = { let (r, g, b, a) = rgb(c).components(); (0.3*r + 0.59*g + 0.11*b) / 100% }
#let map-color(c, f) = if type(c) == color { f(rgb(c)).transparentize(100% - alpha-of(c)) } else { c }
#let is-opaque(c) = type(c) == color and alpha-of(c) > 95%

// Greyscale lifts dark tones so that faces and hair stay light and friendly;
// only very dark parts (pupils, mouth) stay dark.
#let grey-of(c) = { let l = lightness(c); if l < 0.12 { luma(30) } else { luma(int(255 * (0.2 + 0.79*l))) } }

#let stylize(parts, style) = {
  if style == "comic" { return parts }
  let fill(c) = {
    if style == "storybook" { gradient.linear(c.lighten(14%), c.darken(7%), angle: 60deg) }
    else if style == "watercolor" { gradient.radial((c.lighten(10% + 32%*lightness(c)), 0%), (c.lighten(4% + 12%*lightness(c)), 65%), (c.darken(4%), 100%), center: (40%, 35%), radius: 80%) }
    else if style == "greyscale" { let g = grey-of(c); gradient.linear(g.lighten(12%), g.darken(6%), angle: 60deg) }
  }
  parts.map(e => {
    // Own colour of the outline; transparent shapes (lenses) keep a dark outline.
    let own = if is-opaque(e.f) { rgb(e.f) } else { rgb("#5b5f66") }
    if e.s == navy {
      if style == "storybook" { e.s = own.darken(58%); e.w = e.w*0.62 }
      else if style == "watercolor" { e.s = own.darken(35%).transparentize(25%); e.w = e.w*0.5 }
      else if style == "greyscale" { e.s = luma(45); e.w = e.w*0.6 }
    } else if style == "greyscale" { e.s = map-color(e.s, c => grey-of(c).darken(10%)) }
    if is-opaque(e.f) { e.f = fill(rgb(e.f)) }
    else if style == "greyscale" { e.f = map-color(e.f, grey-of) }
    e
  })
}

// ───────── Checking and resolving ─────────

#let resolve-skin(fn, v) = {
  check-type(package-name, fn, "skin", v, (int, color), example: "1")
  if type(v) == color { v } else if v >= 0 and v < skin-tones.len() { skin-tones.at(v) } else {
    fail(package-name, fn, "`skin: " + repr(v) + "` is not a valid value – allowed: `0` (very light) to `5` (very dark) or a colour")
  }
}

#let resolve-hair-color(fn, v) = {
  check-value(package-name, fn, "hair-color", v, (color, ..hair-colors.keys()))
  if type(v) == color { v } else { hair-colors.at(v) }
}

#let resolve-extras(fn, v) = {
  check-type(package-name, fn, "extras", v, (str, array, none), example: "(\"glasses\", \"cap\")")
  let list = if v == none { () } else if type(v) == str { (v,) } else { v }
  for e in list { check-value(package-name, fn, "extras", e, extra-names) }
  list
}

#let resolve-eyes(fn, eyes, hair-color) = {
  check-value(package-name, fn, "eyes", eyes, (auto, color, ..eye-colors.keys()))
  if type(eyes) == color { eyes }
  else if eyes != auto { eye-colors.at(eyes) }
  else if hair-color in ("blond", "dark-blond") { eye-colors.blue }
  else if hair-color in ("red", "auburn") { eye-colors.green }
  else { eye-colors.brown }
}

// Names of the person parameters, shared by classmate and cetz-classmate.
#let person-names = ("hair", "hair-color", "skin", "eyes", "shirt", "top", "extras", "expression", "age", "style")

// The frame in drawing units: width -1.05 … 1.05, height -1.75 … 1.0.
#let frame = ((-1.05, -1.75), (1.05, 1.0))
#let frame-height = 2.75

// Checks all person parameters and returns the styled parts.
#let person-parts(fn,
  hair: "short", hair-color: "brown", skin: 1, eyes: auto, shirt: rgb("#3f6f9a"), top: "t-shirt",
  extras: none, expression: "happy", age: "child", style: "comic",
) = {
  check-value(package-name, fn, "hair", hair, hairstyles)
  check-value(package-name, fn, "top", top, tops)
  check-value(package-name, fn, "expression", expression, expressions)
  check-value(package-name, fn, "age", age, ages)
  check-value(package-name, fn, "style", style, styles.keys())
  check-type(package-name, fn, "shirt", shirt, color, example: "rgb(\"#3f6f9a\")")
  let parts = drawing-parts(
    hair: hair, h: resolve-hair-color(fn, hair-color), hf: resolve-skin(fn, skin), shirt: shirt,
    extras: resolve-extras(fn, extras), top: top, expression: expression, age: age,
    iris: resolve-eyes(fn, eyes, hair-color),
  )
  stylize(parts, style)
}

// ───────── Public functions ─────────

/// The portrait of a person as a picture of its own.
///
/// - height (length): height of the frame; portraits of equal height share one
///   scale, whatever the hair or age
/// - hair (str): a value of `hairstyles`
/// - hair-color (str, color): a name from `hair-colors` or a colour
/// - skin (int, color): skin tone `0` (very light) to `5` (very dark) or a colour
/// - eyes (auto, str, color): a name from `eye-colors` or a colour; `auto` suits the hair
/// - shirt (color): colour of the top (for `"blazer"`: of the jacket)
/// - top (str): a value of `tops`
/// - extras (str, array, none): one or more values of `extra-names`
/// - expression (str): a value of `expressions`
/// - age (str): `"child"`, `"adult"` or `"senior"`
/// - style (str): `"comic"`, `"storybook"`, `"watercolor"` or `"greyscale"`
/// -> content
#let classmate(height: 2cm, ..args) = {
  let fn = "classmate"
  check-positional(package-name, fn, args, hint: "write the values as named arguments, for example `hair: \"long\"`")
  if "scale" in args.named() { fail(package-name, fn, "`scale` belongs to `cetz-classmate` – here choose the size with `height`") }
  check-named(package-name, fn, args, allowed: ("height",) + person-names)
  check-type(package-name, fn, "height", height, length, example: "2cm")
  if height <= 0pt { fail(package-name, fn, "`height: " + repr(height) + "` – the height must be greater than zero") }
  let parts = person-parts(fn, ..args.named())
  box(canvas(length: height / frame-height, {
    draw.rect(..frame, stroke: none)
    render-parts(parts)
  }))
}

/// The same portrait as CeTZ elements, for a drawing of your own.
///
/// - position (array): optional first argument, the centre of the face in
///   drawing units; default `(0, 0)`
/// - scale (int, float): scale; at `1` the portrait is about 2.75 units high
/// - hair, hair-color, skin, eyes, shirt, top, extras, expression, age, style: as in `classmate`
/// -> CeTZ elements
#let cetz-classmate(scale: 1, ..args) = {
  let fn = "cetz-classmate"
  check-positional(package-name, fn, args, max: 1, hint: "only the position comes first, for example `cetz-classmate((2, 0), hair: \"long\")`")
  if "height" in args.named() { fail(package-name, fn, "`height` belongs to `classmate` – here choose the size with `scale`") }
  check-named(package-name, fn, args, allowed: ("scale",) + person-names)
  let position = args.pos().at(0, default: (0, 0))
  check-type(package-name, fn, "position", position, array, example: "(2, 0)")
  if position.len() != 2 { fail(package-name, fn, "the position needs two numbers (x, y), got " + str(position.len()) + " – for example `(2, 0)`") }
  check-type(package-name, fn, "scale", scale, (int, float), example: "0.5")
  if scale <= 0 { fail(package-name, fn, "`scale: " + repr(scale) + "` – the scale must be greater than zero") }
  render-parts(person-parts(fn, ..args.named()), x: position.at(0), y: position.at(1), q: scale)
}
