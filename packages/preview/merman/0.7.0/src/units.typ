#let css-pixels-per-point = 96 / 72

#let typst-length-to-css-px(value, name: "merman length", allow-infinite: false, positive: true) = {
  if type(value) != length {
    panic(name + " must be a Typst length")
  }
  if value.em != 0 {
    panic(name + " must be absolute; use pt or resolve em units in Typst context")
  }

  let points = value.pt()
  if float.is-nan(points) {
    panic(name + " must not be NaN")
  } else if float.is-infinite(points) {
    if allow-infinite {
      none
    } else {
      panic(name + " must be finite")
    }
  } else {
    let pixels = points * css-pixels-per-point
    if positive and pixels <= 0 {
      panic(name + " must be positive")
    }
    pixels
  }
}

#let css-px-number-string(value, name: "merman CSS pixel value") = {
  if (type(value) != int and type(value) != float) or float.is-nan(value) or float.is-infinite(value) or value <= 0 {
    panic(name + " must be positive and finite")
  }
  str(value) + "px"
}

#let canonical-css-px-string(value, name: "merman CSS pixel value") = {
  let value = value.trim()
  if not value.ends-with("px") {
    panic(name + " must use CSS px units")
  }
  css-px-number-string(float(value.slice(0, -2).trim()), name: name)
}

#let context-width-css-px(width) = {
  if width <= 0pt { return none }
  typst-length-to-css-px(
    width,
    name: "merman document context width",
    allow-infinite: true,
  )
}

#let binding-value(value, name: "merman option") = {
  if type(value) == color {
    value.to-hex()
  } else if type(value) == length {
    typst-length-to-css-px(value, name: name, positive: false)
  } else if type(value) == dictionary {
    value.pairs().map(((key, item)) => (key, binding-value(item, name: name + "." + key))).to-dict()
  } else if type(value) == array {
    value.map(item => binding-value(item, name: name))
  } else {
    value
  }
}

#let css-px-string(value, name: "merman length") = {
  css-px-number-string(typst-length-to-css-px(value, name: name), name: name)
}
