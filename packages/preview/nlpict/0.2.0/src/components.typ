#import "core.typ": node, scene, numeric

#let value-label(value, digits: 3) = {
  if type(value) == content { return value }
  if numeric(value) {
    if value == -calc.inf { return $-infinity$ }
    if value == calc.inf { return $infinity$ }
    return $#(calc.round(value, digits: digits))$
  }
  [#value]
}

// `at` is the top-left corner. Top-to-bottom row order matches ordinary tables.
#let token-row(tokens, id: "tokens", at: (0, 0), cell-size: (1.6, 0.7), gap: 0.25) = {
  assert(type(tokens) == array and tokens.len() > 0, message: "nlpict: token-row needs tokens")
  let nodes = tokens.enumerate().map(((i, token)) => node(id + "/" + str(i), value-label(token),
    at: (at.at(0) + cell-size.at(0) / 2 + i * (cell-size.at(0) + gap), at.at(1) - cell-size.at(1) / 2),
    shape: "rect", size: cell-size, role: "token", tags: (id,)))
  scene(nodes: nodes, width: tokens.len() * (cell-size.at(0) + gap) - gap, height: cell-size.at(1))
}

#let matrix-grid(values, id: "matrix", at: (0, 0), cell-size: (0.9, 0.65),
  row-labels: none, column-labels: none, row-gap: 0, column-gap: 0, label: none, digits: 3,
  auto-width: auto) = {
  assert(type(values) == array and values.len() > 0 and type(values.first()) == array
    and values.first().len() > 0, message: "nlpict: matrix-grid needs a nonempty matrix")
  let columns = values.first().len()
  assert(values.all(row => type(row) == array and row.len() == columns),
    message: "nlpict: matrix rows must have equal lengths")
  assert(row-labels == none or row-labels.len() == values.len(), message: "nlpict: row-label count must match matrix")
  assert(column-labels == none or column-labels.len() == columns, message: "nlpict: column-label count must match matrix")
  let nodes = ()
  for (r, row) in values.enumerate() {
    for (c, value) in row.enumerate() {
      nodes.push((..node(id + "/row/" + str(r) + "/col/" + str(c), value-label(value, digits: digits),
        at: (at.at(0) + c * (cell-size.at(0) + column-gap) + cell-size.at(0) / 2,
          at.at(1) - r * (cell-size.at(1) + row-gap) - cell-size.at(1) / 2),
        size: cell-size, shape: "rect", role: "matrix-cell",
        tags: (id, id + "/row/" + str(r), id + "/col/" + str(c))),
        auto-width: auto-width, column-key: id + "/col/" + str(c),
        row-key: id + "/row/" + str(r), matrix-key: id))
    }
    if row-labels != none {
      nodes.push((..node(id + "/row-label/" + str(r), value-label(row-labels.at(r)),
        at: (at.at(0) - 0.9, at.at(1) - r * (cell-size.at(1) + row-gap) - cell-size.at(1) / 2), shape: "none",
        tags: (id + "/row/" + str(r),)), row-header: id, row-label-for: id + "/row/" + str(r)))
    }
  }
  if column-labels != none {
    for (c, body) in column-labels.enumerate() {
      nodes.push((..node(id + "/column-label/" + str(c), value-label(body),
        at: (at.at(0) + c * (cell-size.at(0) + column-gap) + cell-size.at(0) / 2, at.at(1) + 0.5), shape: "none",
        tags: (id + "/col/" + str(c),)), column-header: id + "/col/" + str(c), header-for: id))
    }
  }
  if label != none {
    nodes.push((..node(id + "/title", label, shape: "none",
      at: (at.at(0) + (columns * cell-size.at(0) + (columns - 1) * column-gap) / 2,
        at.at(1) + if column-labels == none { 0.65 } else { 1.2 })),
      width-span: (at.at(0), at.at(0) + columns * cell-size.at(0) + (columns - 1) * column-gap), table-title: id))
  }
  scene(nodes: nodes, width: columns * cell-size.at(0) + (columns - 1) * column-gap,
    height: values.len() * cell-size.at(1) + (values.len() - 1) * row-gap)
}

#let vector(values, id: "vector", at: (0, 0), orientation: "column", cell-size: (0.9, 0.65),
  row-gap: 0, column-gap: 0, label: none, digits: 3, auto-width: auto) = {
  assert(type(values) == array and values.len() > 0, message: "nlpict: vector needs values")
  assert(orientation in ("column", "row"), message: "nlpict: vector orientation must be column or row")
  let data = if orientation == "column" { values.map(v => (v,)) } else { (values,) }
  let result = matrix-grid(data, id: id, at: at, cell-size: cell-size, row-gap: row-gap,
    column-gap: column-gap, label: label, digits: digits, auto-width: auto-width)
  result.nodes = result.nodes.enumerate().map(((i, n)) => {
    if n.id == id + "/title" { return n }
    (..n, id: id + "/" + str(i), tags: (..n.tags, id + "/entry/" + str(i)))
  })
  result
}
