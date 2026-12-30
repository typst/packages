// The TeX and LaTeX logos as LaTeX draws them (`\TeX`, `\LaTeX` in latex.ltx).

/// The x-height of the current font.
#let x-height() = measure(text(top-edge: "x-height", bottom-edge: "baseline")[x]).height

/// The TeX logo: an E lowered by half an ex between T and X.
#let TeX = box(context [T#h(-0.1667em)#box(move(dy: 0.5 * x-height())[E])#h(-0.125em)X])

/// The LaTeX logo: a small-capital-sized A tucked into the L, top-aligned
/// with the T, followed by the TeX logo.
#let LaTeX = box(context {
  let glyph-height(body) = measure(text(top-edge: "bounds", bottom-edge: "baseline", body)).height
  let cap-height = glyph-height[T]
  let small = text.size * 2 / 3
  let a-height = glyph-height(text(size: small)[A])
  [L#h(-0.36em)]
  box(move(dy: a-height - cap-height, text(size: small)[A]))
  [#h(-0.15em)#TeX]
})
