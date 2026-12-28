// Internal helpers for youngst; not part of the public API.

#let seq-func = [*a* b].func()
#let space-func = [ ].func()
#let cell-kind = "youngtableaux-cell"
#let hole-kind = "youngtableaux-hole"

#let children-of(body) = if body.func() == seq-func { body.children } else { (body,) }

#let is-cell(it) = it.func() == metadata and type(it.value) == dictionary and it.value.at("kind", default: none) == cell-kind

// Split a content row on commas inside text nodes.
#let split-row(body) = {
  let entries = ()
  let cur = ()
  for child in children-of(body) {
    if child.func() == text and "," in child.text {
      let parts = child.text.split(",")
      for (i, part) in parts.enumerate() {
        if i > 0 { entries.push(cur); cur = () }
        if part.trim() != "" { cur.push(text(part.trim())) }
      }
    } else if child.func() != space-func and child != parbreak() and child != linebreak() {
      cur.push(child)
    }
  }
  entries.push(cur)
  entries.map(parts => {
    if parts.len() == 1 and is-cell(parts.first()) { return parts.first().value }
    if parts.len() == 1 and parts.first().func() == text and parts.first().text == "." {
      return (kind: hole-kind)
    }
    (kind: cell-kind, body: parts.join(), fill: none, stroke: auto)
  })
}

#let items(body) = children-of(body).map(it => if it.func() in (list, enum) { it.children } else { (it,) }).flatten()

#let rows-of(body) = items(body).filter(it => it.func() in (list.item, enum.item)).map(it => split-row(it.body))

