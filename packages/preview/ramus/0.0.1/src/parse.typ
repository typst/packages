/// Annotates a formula with a world inside math, e.g. $p world(w_1)$.
/// Integer arguments are shorthand for a subscript on w.
#let world(w) = metadata((
  tableau-world: if type(w) == int or (type(w) == content and w.func() == text and w.text.match(regex("^[0-9]+$")) != none) {
    $w_#w$
  } else {
    [#w]
  },
))

#let content-parts(x) = if x.func() == [].func() { x.children } else { (x,) }

#let mark-kind(x) = {
  let t = x.at("text", default: none)
  if t == "×" { "closed" } else if t == "⚬" { "open" }
}

#let is-mark(x) = mark-kind(x) != none

// Split only the top-level equation. A matrix or another nested expression
// can contain its own line breaks.
#let parse-equation(row, name: none) = {
  let formula = []
  let location = none
  for token in row {
    if token.func() == metadata and type(token.value) == dictionary and "tableau-world" in token.value {
      assert(location == none, message: "Only one world is allowed per formula.")
      location = token.value.tableau-world
    } else if token.func() == raw and token.lang == "typc" and token.text.match(regex("^<[^<>]+>$")) != none {
      panic("Place the line label after the equation, e.g. $p$ <premise>.")
    } else if content-parts(token).any(it => it.func() == ref) {
      panic("Place line references after the equation, e.g. $q$ @premise.")
    } else {
      formula += token
    }
  }
  let tokens = content-parts(formula).filter(it => it != [ ])
  if tokens.len() == 0 { return none }
  let mark = if tokens.len() == 1 { mark-kind(tokens.first()) }
  (formula: math.equation(formula), mark: mark, number: none, name: name, world: location, refs: ())
}

// Split adjacent bracket groups and isolate parens surrounding math worlds,
// e.g. "(w)(1)" -> ("(w)", "(1)") and ")(1)" -> (")", "(1)").
#let tokenize-node(body) = {
  let tokens = ()
  for x in content-parts(body) {
    if x == [ ] or x.func() == linebreak or x.func() == parbreak or x == [,] { continue }
    if x.func() == text and not is-mark(x) {
      for m in x.text.matches(regex("\([^()]*\)|[()]|[^()\s]+")) {
        if m.text != "," { tokens.push(text(m.text)) }
      }
    } else {
      tokens.push(x)
    }
  }
  tokens
}

// Require a single root bullet, or return none for an empty tableau.
#let root-body(body) = {
  let roots = content-parts(body).filter(x => x != [ ] and x.func() != parbreak)
  if roots.len() == 0 { return none }
  assert(
    roots.len() == 1,
    message: "Expected a single root bullet (-), found multiple top-level items.",
  )
  assert(
    roots.first().func() == list.item,
    message: "Start the tableau with a root bullet (-), e.g. - $p$.",
  )
  roots.first().body
}

// Parse one node at a time. Leave subtrees intact until their parent has
// established the lines that descendants can cite.
#let parse-node(body) = {
  let steps = ()
  let children = ()
  let tokens = tokenize-node(body)
  let i = 0
  while i < tokens.len() {
    let x = tokens.at(i)
    if x.func() == list.item {
      children.push(x.body)
    } else if children.len() > 0 {
      panic("Place all formulas and annotations before the child branches.")
    } else if x.func() == enum.item {
      let (lines, nested) = parse-node(x.body)
      assert(x.number != none and x.number > 0, message: "Use an explicit positive line number, e.g. 1. $p$.")
      assert(lines.len() > 0 and lines.first().mark == none and nested.len() == 0,
        message: "Expected a formula ($...$) after the line number.")
      lines.first().number = x.number
      steps += lines
    } else if x.func() == math.equation {
      let name = if x.has("label") { str(x.label) }
      for row in content-parts(x.body).split(linebreak()) {
        let step = parse-equation(row, name: name)
        if step != none { steps.push(step) }
        name = none
      }
    } else if is-mark(x) {
      steps.push(parse-equation((x,)))
    } else {
      let is-ref = x.func() == ref
      let is-math-world = x == [(] and i + 2 < tokens.len() and tokens.at(i + 1).func() == math.equation and tokens.at(i + 2) == [)]
      let is-text-world = x.func() == text and x.text.match(regex("^\([a-zA-Z][a-zA-Z0-9]*\)$")) != none
      let is-text-refs = x.func() == text and x.text.match(regex("^\(\s*[1-9][0-9]*(\s*,\s*[1-9][0-9]*)*\s*\)$")) != none

      if is-ref or is-math-world or is-text-world or is-text-refs {
        assert(steps.len() > 0, message: "Place annotations like (1), (w), or @label after a formula.")
        if is-ref {
          steps.last().refs.push(str(x.target))
        } else if is-math-world {
          assert(steps.last().world == none, message: "Only one world is allowed per formula.")
          steps.last().world = tokens.at(i + 1).body
          i += 2
        } else if is-text-world {
          assert(steps.last().world == none, message: "Only one world is allowed per formula.")
          let key = x.text.slice(1, -1)
          // Wrap single letters as a symbol so math.equation renders them in math italic.
          steps.last().world = if key.len() == 1 { symbol(key) } else { [#key] }
        } else {
          steps.last().refs += x.text.slice(1, -1).split(",").map(n => n.trim())
        }
      } else if steps.len() == 0 {
        panic("Expected a math formula ($...$), found " + repr(x) + ". Wrap formulas in $...$, e.g. - $p$.")
      } else {
        panic("Unexpected content in tableau: " + repr(x) + ". Expected a formula ($...$), world (w), reference (1)/@label, or marker (#open/#closed).")
      }
    }
    i += 1
  }
  let marks = steps.filter(step => step.mark != none)
  assert(marks.len() <= 1, message: "A branch can have only one marker.")
  if marks.len() == 1 {
    assert(steps.last().mark != none, message: "The branch marker must be the last step.")
    assert(children.len() == 0, message: "A marked branch cannot have children.")
  }
  (steps, children)
}
