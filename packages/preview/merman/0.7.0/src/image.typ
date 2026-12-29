#import "context.typ": typst-layout
#import "errors.typ": diagram-error, error-message
#import "units.typ": css-pixels-per-point, css-px-number-string, typst-length-to-css-px

#let scale-factor(factor) = {
  if type(factor) == int or type(factor) == float {
    factor * 100%
  } else {
    factor
  }
}

#let scaled(body, factor) = {
  if factor == none {
    body
  } else {
    scale(x: scale-factor(factor), y: scale-factor(factor), reflow: true, body)
  }
}

#let svg-bytes-or-panic(result) = {
  if result.ok {
    bytes(result.svg)
  } else {
    panic(error-message(result))
  }
}

#let result-image(
  result,
  width,
  max-width,
  height,
  fit,
  alt,
  scale,
  error-mode,
) = {
  if result.ok {
    let diagram = width => image(
      bytes(result.svg),
      format: "svg",
      width: width,
      height: height,
      fit: fit,
      alt: alt,
    )
    if max-width == none { return scaled(diagram(width), scale) }
    let pixels = if type(max-width) == length {
      typst-length-to-css-px(max-width, name: "merman max-width")
    } else {
      let _ = css-px-number-string(max-width, name: "merman max-width")
      max-width
    }
    let max-width = pixels / css-pixels-per-point * 1pt
    typst-layout(size => {
      let available = if size.width == float.inf * 1pt { auto } else { size.width }
      let limit = calc.min(size.width, max-width)
      if limit <= 0pt { return none }
      let original = diagram(width)
      let measured = measure(original, width: available)
      scaled(if measured.width > limit { diagram(limit) } else { original }, scale)
    })
  } else if error-mode == "panic" {
    panic(error-message(result))
  } else {
    diagram-error(result, error-mode, width)
  }
}
