#let typst-layout = layout

#let relative-luminance(paint, backdrop: 1) = {
  let (red, green, blue, alpha) = color.linear-rgb(paint).components()
  let luminance = 0.2126 * float(red) + 0.7152 * float(green) + 0.0722 * float(blue)
  luminance * float(alpha) + backdrop * (1 - float(alpha))
}

#let dark-page(page-fill, text-fill) = {
  if type(page-fill) == color {
    relative-luminance(page-fill) < 0.179
  } else {
    type(text-fill) == color and relative-luminance(text-fill, backdrop: 0) > 0.5
  }
}
