// Parsing and aggregation for checkbox list markers; no display policy.
// Preserve explicit text styling when removing the three-character marker.
#let _slice-text(body, offset) = {
  let fields = body.fields()
  let value = fields.remove("text")
  text(..fields, value.slice(offset))
}

#let _literal(body) = {
  if body.func() == text or body.func() == [\[].func() { body.text }
  else if body.func() == [ ].func() { " " }
  else { none }
}

#let _prefix(body) = {
  let literal = _literal(body)
  if literal != none { return literal }
  if body.func() == [].func() and body.has("children") {
    let result = ""
    for child in body.children {
      let literal = _literal(child)
      if literal == none { break }
      result += literal
    }
    return result
  }
  ""
}
#let checkbox-state(body) = {
  let matched = _prefix(body).match(regex("^\\[([ X%\\-])\\]"))
  if matched == none { none } else { matched.captures.first() }
}
#let checkbox-counts(body) = {
  let done = 0
  let total = 0
  if body.func() == list.item {
    let state = checkbox-state(body.body)
    if state == " " or state == "X" {
      total = 1
      if state == "X" { done = 1 }
    }
  }
  let children = if body.has("children") { body.children } else if body.has("body") { (body.body,) } else { () }
  for child in children {
    let (d, t) = checkbox-counts(child)
    done += d
    total += t
  }
  (done, total)
}
#let checkbox-body(body) = {
  if body.func() == text { return _slice-text(body, 3) }
  let remaining = 3
  let result = []
  for child in body.children {
    if remaining > 0 {
      let literal = _literal(child)
      let amount = calc.min(remaining, literal.len())
      remaining -= amount
      if amount < literal.len() { result += _slice-text(child, amount) }
    } else { result += child }
  }
  result
}
