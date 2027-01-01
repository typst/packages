// Typst values as CSS source: colours, lengths, `light-dark()` pairs and custom
// properties. Preset-independent, so the core and any preset can use it.

/// Format any Typst `color` as a lowercase `#rrggbb` hex string, for contexts that
/// need a plain sRGB literal rather than `oklch(...)` (e.g. `<meta name="theme-color">`).
/// -> str
#let css-hex(
  /// The colour.
  /// -> color
  col,
) = {
  let (r, g, b, ..) = rgb(col).components()
  let h(v) = {
    // Channels are ratios in 0..1. Scale to an integer 0..255, then print it in
    // base 16 and pad to two digits so low channels do not collapse to `#f22`.
    let digits = str(int(calc.round(float(v) * 255)), base: 16)
    if digits.len() == 1 { "0" + digits } else { digits }
  }
  "#" + h(r) + h(g) + h(b)
}

/// Convert any Typst `color` into a perceptual CSS Color 4 `oklch(...)` string.
/// -> str
#let css-oklch(
  /// The colour.
  /// -> color
  col,
) = {
  let (l, c, h, a) = oklch(col).components()
  let c-clean = if calc.abs(c) < 0.0005 { 0 } else { calc.round(c, digits: 4) }
  let h-clean = if c-clean == 0 { "0" } else {
    str(calc.round(h.deg(), digits: 2)) + "deg"
  }
  let l-str = str(calc.round(l / 1%, digits: 2)) + "%"
  if a < 100% {
    (
      "oklch(" + l-str + " " + str(c-clean) + " " + h-clean + " / " + str(calc.round(a / 1%, digits: 2)) + "%)"
    )
  } else {
    "oklch(" + l-str + " " + str(c-clean) + " " + h-clean + ")"
  }
}

#let _num(x) = str(calc.round(float(x), digits: 4)).replace("−", "-")

#let _css-length(l) = {
  let abs = l.abs.pt()
  if l.em == 0 { _num(abs) + "pt" } else if abs == 0 { _num(l.em) + "em" } else {
    "calc(" + _num(l.em) + "em + " + _num(abs) + "pt)"
  }
}

/// Convert a Typst value to CSS: a `str` is taken as it is; numbers, lengths, ratios,
/// angles and colours are printed; `(light: .., dark: ..)` becomes `light-dark(.., ..)`;
/// an array is joined with commas.
/// -> str
#let css-value(
  /// Value to print.
  /// -> str | int | float | length | ratio | relative | angle | color | dictionary | array | none | auto
  v,
) = {
  let t = type(v)
  if t == str {
    v
  } else if t == int or t == float {
    _num(v)
  } else if t == length {
    _css-length(v)
  } else if t == ratio {
    _num(v / 1%) + "%"
  } else if t == relative {
    "calc(" + _num(v.ratio / 1%) + "% + " + _css-length(v.length) + ")"
  } else if t == angle {
    _num(v.deg()) + "deg"
  } else if t == color {
    css-oklch(v)
  } else if t == array {
    v.map(css-value).join(", ")
  } else if t == dictionary and v.keys().sorted() == ("dark", "light") {
    "light-dark(" + css-value(v.light) + ", " + css-value(v.dark) + ")"
  } else if v == none {
    "none"
  } else if v == auto {
    "auto"
  } else {
    panic("no CSS form for a value of type " + str(t) + ": " + repr(v))
  }
}

/// Print a dictionary as custom-property declarations. Keys work with or without the
/// leading `--`.
/// -> str
#let css-vars(
  /// `(measure: 70%, "--accent": red)`.
  /// -> dictionary
  vars,
) = {
  vars
    .pairs()
    .map(((k, v)) => {
      let name = if k.starts-with("--") { k } else { "--" + k }
      "  " + name + ": " + css-value(v) + ";"
    })
    .join("\n", default: "")
}

/// Quote a CSS string.
/// -> str
#let css-string(s) = "\"" + str(s).replace("\\", "\\\\").replace("\"", "\\\"") + "\""
