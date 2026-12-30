#import "core.typ": node, transition, scene, combine, render, matches
#import "components.typ": token-row, vector, matrix-grid
#import "computations.typ": embedding-data, attention-data

#let cell-id(id, row, col) = id + "/row/" + str(row) + "/col/" + str(col)

#let embedding-scene(vocabulary, embeddings, token, digits: 3) = {
  let data = embedding-data(vocabulary, embeddings, token)
  let w = 0.9
  let h = 0.7
  let table-x = 4.1
  let result-x = table-x + data.dimensions * w + 2
  let result-y = -data.index * h
  let one-hot = vector(data.one-hot, id: "one-hot", cell-size: (w, h), label: $x$)
  let table = matrix-grid(embeddings, id: "table", at: (table-x, 0), cell-size: (w, h),
    row-labels: vocabulary, label: $E in RR^(#(data.rows) times #(data.dimensions))$, digits: digits)
  let result = vector(data.result, id: "result", at: (result-x, result-y), orientation: "row",
    cell-size: (w, h), label: $e = x^T E$, digits: digits)
  let selected = str(data.index)
  let extra = scene(nodes: (
    node("token", [#token], at: (0.45, 1.8), shape: "rect", size: (1.8, 0.7), role: "token"),
    node("one-hot/dimensions", $x in {0, 1}^#(data.rows)$, shape: "none", at: (0.45, -data.rows * h - 0.7)),
    node("result/dimensions", $e in RR^#(data.dimensions)$, shape: "none",
      at: (result-x + data.dimensions * w / 2, result-y - h - 0.65)),
    node("formula", $e_j = sum_(i=0)^(#(data.rows - 1)) x_i E_(i j)$, shape: "none",
      at: ((result-x + data.dimensions * w) / 2, -data.rows * h - 1.5)),
  ), edges: (
    transition("one-hot/" + selected, "table/row-label/" + selected, id: "select", tags: ("lookup",)),
    transition("table/row-label/" + selected, cell-id("table", data.index, 0), id: "select-row", tags: ("lookup",)),
    transition(cell-id("table", data.index, data.dimensions - 1), "result/0", id: "lookup"),
  ))
  (..combine(one-hot, table, result, extra), data: data)
}

#let embedding-lookup(vocabulary, embeddings, token, digits: 3, highlight: auto, ..style) = {
  let part = embedding-scene(vocabulary, embeddings, token, digits: digits)
  let selected = str(part.data.index)
  let highlight = if highlight == auto {
    ("token", "one-hot/" + selected, "table/row/" + selected, "lookup", "result")
  } else { highlight }
  render(part, highlight: highlight, ..style)
}

#let attention-scene(query, keys, values, tokens: none, mask: (), scale: auto,
  stage: "result", digits: 3) = {
  let data = attention-data(query, keys, values, mask: mask, scale: scale)
  assert(tokens == none or (type(tokens) == array and tokens.len() == keys.len()),
    message: "nlpict: one token label per key required")
  let stages = ("inputs", "scores", "weights", "result")
  assert(stage in stages, message: "nlpict: attention stage must be inputs, scores, weights, or result")
  let level = stages.position(s => s == stage)
  let n = keys.len()
  let dk = query.len()
  let dv = values.first().len()
  let w = 0.9
  let h = 0.65
  let row-gap = 0.65
  let stride = h + row-gap
  let height = n * h + (n - 1) * row-gap
  let key-x = 2.5
  let score-x = key-x + dk * w + 1.4
  let weight-x = score-x + 2
  let value-x = weight-x + 2
  let contribution-x = value-x + dv * w + 1.3
  let sum-x = contribution-x + dv * w + 1.2
  let result-x = sum-x + 1.2
  let middle = -height / 2
  let parts = (
    vector(query, id: "query", at: (key-x, 2.3), orientation: "row", label: $q in RR^#dk$, digits: digits),
    matrix-grid(keys, id: "keys", at: (key-x, 0), cell-size: (w, h), row-gap: row-gap, label: $K$, digits: digits),
    vector(data.scores, id: "scores", at: (score-x, 0), cell-size: (w, h), row-gap: row-gap, label: $s$, digits: digits),
    vector(data.weights, id: "weights", at: (weight-x, 0), cell-size: (w, h), row-gap: row-gap, label: $alpha$, digits: digits),
    matrix-grid(values, id: "values", at: (value-x, 0), cell-size: (w, h), row-gap: row-gap, label: $V$, digits: digits),
    matrix-grid(data.contributions, id: "contributions", at: (contribution-x, 0), cell-size: (w, h),
      row-gap: row-gap, label: $alpha_i v_i$, digits: digits),
    vector(data.result, id: "result", at: (result-x, middle + h / 2), orientation: "row",
      cell-size: (w, h), label: $z$, digits: digits),
  )
  let result = combine(..parts)
  result.nodes += (
    node("tokens/title", [Tokens], shape: "none", at: (0.8, 0.65)),
    node("sum", $sum$, role: "operator", at: (sum-x, middle), size: (0.65, 0.65), tags: ("result-stage",)),
    node("score-formula", if scale == auto { $s_i = (q dot.op k_i) / sqrt(d_k)$ }
      else { $s_i = #scale (q dot.op k_i)$ }, shape: "none", at: (score-x + 0.45, 2.5)),
    node("weight-formula", $alpha = op("softmax")(s)$, shape: "none", at: (weight-x + 0.45, -height - 1.2)),
    node("result-formula", $z = sum_i alpha_i v_i$, shape: "none",
      at: (contribution-x + dv * w / 2, -height - 1.2)),
  )
  let edges = ()
  for i in range(n) {
    let item = "item/" + str(i)
    let y = -i * stride - h / 2
    let label = if tokens == none { $t_#i$ } else { tokens.at(i) }
    result.nodes.push(node("tokens/" + str(i), label, shape: "rect", size: (1.6, 0.65),
      at: (0.8, y), role: "token", tags: (item,)))
    result.nodes.push(node("product/" + str(i), $times$, role: "operator", at: (contribution-x - 0.6, y),
      size: (0.5, 0.5), tags: (item, "result-stage")))
    edges += (
      transition("tokens/" + str(i), cell-id("keys", i, 0), id: "key/" + str(i), tags: (item,)),
      transition(cell-id("keys", i, dk - 1), "scores/" + str(i), id: "score/" + str(i), tags: (item, "score-stage")),
      transition("scores/" + str(i), "weights/" + str(i), id: "normalize/" + str(i), tags: (item, "weight-stage")),
      transition("weights/" + str(i), "product/" + str(i), id: "apply/" + str(i), tags: (item, "result-stage"),
        via: ((weight-x + w / 2, y - 0.6), (contribution-x - 0.6, y - 0.6))),
      transition(cell-id("values", i, dv - 1), "product/" + str(i),
        id: "multiply/" + str(i), tags: (item, "result-stage")),
      transition("product/" + str(i), cell-id("contributions", i, 0),
        id: "contribution/" + str(i), tags: (item, "result-stage")),
      transition(cell-id("contributions", i, dv - 1), "sum", id: "sum/" + str(i), tags: (item, "result-stage")),
    )
  }
  edges.push(transition("sum", "result/0", id: "output", tags: ("result-stage",)))
  // Keep every component in the scene; visibility changes never change bounds.
  result.nodes = result.nodes.map(n => {
    let tags = n.tags
    for i in range(keys.len()) {
      if matches(n.id, n.tags, ("keys/row/" + str(i), "scores/" + str(i), "weights/" + str(i),
        "values/row/" + str(i), "contributions/row/" + str(i))) { tags += ("item/" + str(i),) }
    }
    if n.id.starts-with("scores/") or n.id == "score-formula" { tags += ("score-stage",) }
    if n.id.starts-with("weights/") or n.id == "weight-formula" { tags += ("weight-stage",) }
    if n.id.starts-with("contributions/") or n.id.starts-with("result/") or n.id == "result-formula" { tags += ("result-stage",) }
    let visible = not ((level < 1 and "score-stage" in tags) or (level < 2 and "weight-stage" in tags)
      or (level < 3 and "result-stage" in tags))
    (..n, tags: tags, visible: visible)
  })
  edges = edges.map(e => (..e, visible: not (
    (level < 1 and "score-stage" in e.tags) or (level < 2 and "weight-stage" in e.tags)
    or (level < 3 and "result-stage" in e.tags))))
  (..result, edges: edges, data: data)
}

#let attention(query, keys, values, tokens: none, mask: (), scale: auto,
  stage: "result", digits: 3, ..style) = {
  render(attention-scene(query, keys, values, tokens: tokens, mask: mask, scale: scale,
    stage: stage, digits: digits), ..style)
}
