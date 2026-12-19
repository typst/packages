/// Creates hidden Unicode text for PDF copying.
///
/// - body (content, str, symbol): The text or symbol to copy.
/// - size (length): The resolved surrounding math font size.
/// -> content
#let copy-layer(body, size) = hide(text(
  size: size,
  top-edge: "bounds",
  bottom-edge: "bounds",
  math.equation(block: false, numbering: none, math.inline(body)),
))
