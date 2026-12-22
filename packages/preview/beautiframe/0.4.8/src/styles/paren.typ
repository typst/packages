// Parentheses around an environment's name, sized to the formulas it contains.

// Every equation in a piece of content, however deeply nested.
#let _equations(it) = {
  if type(it) != content { return () }
  if it.func() == math.equation { return (it,) }
  let found = ()
  for field in ("children", "body", "child") {
    if it.has(field) {
      let inner = it.at(field)
      for c in if type(inner) == array { inner } else { (inner,) } {
        found += _equations(c)
      }
    }
  }
  found
}

/// `(name)`. The parentheses are plain text, unless the name holds a formula
/// clearly taller than them: they then stretch to its height. Only the two
/// glyphs are set in math, so a long name still breaks across lines.
#let paren-name(name) = {
  let equations = _equations(name)
  if equations.len() == 0 { "(" + name + ")" } else {
    context {
      let height(it) = measure(text(top-edge: "bounds", bottom-edge: "bounds", it)).height
      let tallest = calc.max(..equations.map(height))
      if tallest <= 1.25 * height("(") { "(" + name + ")" } else {
        let glyph(p) = math.equation(math.lr(p, size: tallest))
        glyph("(") + name + glyph(")")
      }
    }
  }
}
