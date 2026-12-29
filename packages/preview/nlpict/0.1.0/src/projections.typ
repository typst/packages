#import "core.typ": node, scene, combine, render
#import "components.typ": matrix-grid, value-label
#import "computations.typ": qkv-data
#import "nlp.typ": attention-scene

#let product-expression(left, right, digits) = {
  left.zip(right).map(((a, b)) => {
    let term = $(#(calc.round(a, digits: digits))) times (#(calc.round(b, digits: digits)))$
    term.body
  }).join(($+$).body)
}

#let row-expression(row, digits) = row.map(x => value-label(x, digits: digits).body).join(($,$).body)
#let exact-display(values, digits) = values.all(x => x == -calc.inf or calc.round(x, digits: digits) == x)
#let relation(exact) = if exact { ($=$).body } else { ($approx$).body }

#let qkv-scene(inputs, wq, wk, wv, tokens: none, cell: ("Q", 0, 0), digits: 3) = {
  let data = qkv-data(inputs, wq, wk, wv)
  assert(tokens == none or (type(tokens) == array and tokens.len() == data.tokens),
    message: "nlpict: one token label per input row required")
  let matrices = (Q: data.queries, K: data.keys, V: data.values)
  let weights = (Q: wq, K: wk, V: wv)
  if cell != none {
    assert(type(cell) == array and cell.len() == 3 and cell.at(0) in ("Q", "K", "V")
      and type(cell.at(1)) == int and type(cell.at(2)) == int,
      message: "nlpict: projection cell must be (Q/K/V, row, column)")
    assert(cell.at(1) >= 0 and cell.at(1) < data.tokens and cell.at(2) >= 0
      and cell.at(2) < matrices.at(cell.at(0)).first().len(), message: "nlpict: projection cell is out of range")
  }
  let w = 0.9
  let h = 0.65
  let lane-height = calc.max(data.tokens, data.input-dimensions) * h
  let result = scene()
  for (lane, kind) in ("Q", "K", "V").enumerate() {
    let weight = weights.at(kind)
    let output = matrices.at(kind)
    let middle = -lane * (lane-height + 3.2) - lane-height / 2
    let weight-x = data.input-dimensions * w + 2.1
    let output-x = weight-x + output.first().len() * w + 2.1
    let formula = if kind == "Q" { $Q_(i j) = sum_k X_(i k) W^Q_(k j)$ }
      else if kind == "K" { $K_(i j) = sum_k X_(i k) W^K_(k j)$ }
      else { $V_(i j) = sum_k X_(i k) W^V_(k j)$ }
    if cell != none and kind == cell.at(0) {
      let r = cell.at(1)
      let c = cell.at(2)
      let lhs = if kind == "Q" { $Q_(#r,#c)$ } else if kind == "K" { $K_(#r,#c)$ } else { $V_(#r,#c)$ }
      let expression = product-expression(inputs.at(r), weight.map(row => row.at(c)), digits)
      let exact = exact-display(inputs.at(r) + weight.map(row => row.at(c)), digits)
      let first-relation = relation(exact)
      let last-relation = relation(exact and exact-display((output.at(r).at(c),), digits))
      formula = $#(lhs.body) #first-relation #expression #last-relation #(calc.round(output.at(r).at(c), digits: digits))$
    }
    let symbols = if kind == "Q" { ($W^Q$, $Q$) } else if kind == "K" { ($W^K$, $K$) } else { ($W^V$, $V$) }
    let part = combine(
      matrix-grid(inputs, id: "inputs/" + kind, at: (0, middle + data.tokens * h / 2),
        row-labels: tokens, label: $X in RR^(#(data.tokens) times #(data.input-dimensions))$, digits: digits),
      matrix-grid(weight, id: "weights/" + kind, at: (weight-x, middle + data.input-dimensions * h / 2),
        label: symbols.at(0), digits: digits),
      matrix-grid(output, id: kind, at: (output-x, middle + data.tokens * h / 2), label: symbols.at(1), digits: digits),
      scene(nodes: (
        node("projection/" + kind + "/multiply", $times$, at: (weight-x - 1.05, middle), shape: "none"),
        node("projection/" + kind + "/equals", $=$, at: (output-x - 1.05, middle), shape: "none"),
        node("calculation/" + kind, formula, at: ((output-x + output.first().len() * w) / 2,
          middle - lane-height / 2 - 0.95), shape: "none"),
      )),
    )
    result = combine(result, (..part, nodes: part.nodes.map(n => {
      let tags = (..n.tags, "projection/" + kind)
      if n.id.starts-with("inputs/") { tags += ("inputs",) }
      for r in range(data.tokens) {
        if (n.id.starts-with("inputs/" + kind + "/row/" + str(r) + "/")
          or n.id.starts-with(kind + "/row/" + str(r) + "/")) { tags += ("token/" + str(r),) }
      }
      (..n, tags: tags)
    })))
  }
  (..result, data: data)
}

#let qkv-projection(inputs, wq, wk, wv, tokens: none, cell: ("Q", 0, 0), digits: 3, highlight: auto, ..style) = {
  let part = qkv-scene(inputs, wq, wk, wv, tokens: tokens, cell: cell, digits: digits)
  let highlight = if highlight == auto {
    if cell == none { () } else {
      let kind = cell.at(0)
      let row = str(cell.at(1))
      let col = str(cell.at(2))
      ("inputs/" + kind + "/row/" + row, "weights/" + kind + "/col/" + col,
        kind + "/row/" + row + "/col/" + col, "calculation/" + kind)
    }
  } else { highlight }
  render(part, highlight: highlight, ..style)
}

#let attention-calculation-scene(inputs, wq, wk, wv, tokens: none, query-index: 0, key-index: 0,
  mask: (), scale: auto, digits: 3) = {
  let projection = qkv-data(inputs, wq, wk, wv)
  assert(type(query-index) == int and query-index >= 0 and query-index < projection.tokens,
    message: "nlpict: query-index is out of range")
  assert(type(key-index) == int and key-index >= 0 and key-index < projection.tokens,
    message: "nlpict: key-index is out of range")
  let query = projection.queries.at(query-index)
  let part = attention-scene(query, projection.keys, projection.values, tokens: tokens, mask: mask, scale: scale, digits: digits)
  let data = part.data
  // Guard digits keep the printed multiplication reproducible after softmax.
  let working-digits = digits + 3
  let detail = product-expression(query, projection.keys.at(key-index), working-digits)
  let score = data.scores.at(key-index)
  let probability = data.weights.at(key-index)
  let dimension = value-label(query.len())
  let maximum = calc.max(..data.scores)
  let score-inputs-exact = exact-display(query + projection.keys.at(key-index), working-digits)
  let score-first = relation(score-inputs-exact)
  let score-last = relation(score-inputs-exact and exact-display((score,), working-digits))
  let weight-first = relation(exact-display(data.scores, working-digits))
  let weight-last = relation(exact-display(data.scores + (probability,), working-digits))
  let denominator = data.scores.map(s => {
    let term = if s == -calc.inf { $0$ } else {
      $e^(#(calc.round(s, digits: working-digits)) - #(calc.round(maximum, digits: working-digits)))$
    }
    term.body
  }).join(($+$).body)
  let score-formula = if key-index in mask { $s_(#query-index,#key-index) = -infinity quad op("masked")$ }
    else if scale == auto {
      $s_(#query-index,#key-index) #score-first (#detail) / sqrt(#(dimension.body)) #score-last #(calc.round(score, digits: working-digits))$
    } else {
      $s_(#query-index,#key-index) #score-first #scale times (#detail) #score-last #(calc.round(score, digits: working-digits))$
    }
  let weight-formula = if key-index in mask { $alpha_(#query-index,#key-index) = 0$ } else {
    $alpha_(#query-index,#key-index) #weight-first e^(#(calc.round(score, digits: working-digits)) - #(calc.round(maximum, digits: working-digits))) /
      (#denominator) #weight-last #(calc.round(probability, digits: working-digits))$
  }
  let original-row = row-expression(projection.values.at(key-index), working-digits)
  let weighted-row = row-expression(data.contributions.at(key-index), digits)
  let contribution-first = relation(exact-display((probability,) + projection.values.at(key-index), working-digits))
  let contribution-last = relation(exact-display((probability,) + projection.values.at(key-index) + data.contributions.at(key-index), digits))
  let contribution-formula = $alpha_(#query-index,#key-index) v_#key-index #contribution-first
    #(calc.round(probability, digits: working-digits)) times (#original-row) #contribution-last (#weighted-row)$
  let nodes = part.nodes.map(n => if n.id == "query/title" {
    (..n, body: $q = Q_#query-index in RR^#(query.len())$)
  } else { n })
  let center = (calc.min(..nodes.map(n => n.at.at(0))) + calc.max(..nodes.map(n => n.at.at(0)))) / 2
  let bottom = calc.min(..nodes.map(n => n.at.at(1))) - 1.3
  nodes += (
    node("calculation/score", score-formula, at: (center, bottom), shape: "none"),
    node("calculation/weight", weight-formula, at: (center, bottom - 1.2), shape: "none"),
    node("calculation/contribution", contribution-formula, at: (center, bottom - 2.4), shape: "none"),
  )
  (..part, nodes: nodes, data: (..data, projections: projection, query-index: query-index, key-index: key-index))
}

#let attention-calculation(inputs, wq, wk, wv, tokens: none, query-index: 0, key-index: 0,
  mask: (), scale: auto, digits: 3, highlight: auto, ..style) = {
  let part = attention-calculation-scene(inputs, wq, wk, wv, tokens: tokens, query-index: query-index,
    key-index: key-index, mask: mask, scale: scale, digits: digits)
  let highlight = if highlight == auto { ("query", "item/" + str(key-index), "calculation") } else { highlight }
  render(part, highlight: highlight, ..style)
}
