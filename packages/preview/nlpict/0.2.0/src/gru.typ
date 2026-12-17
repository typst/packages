#import "core.typ": node, transition, enclosure, scene, combine, render
#import "components.typ": matrix-grid, vector, value-label
#import "computations.typ": numeric-vector, numeric-matrix, matrix-product

// Stable at very large positive/negative gate preactivations.
#let sigmoid(x) = if x >= 0 { 1 / (1 + calc.exp(-x)) } else {
  let e = calc.exp(x)
  e / (1 + e)
}

// PyTorch's reset-after GRU, with row-vector matrices (transposed relative to
// torch.nn.GRUCell storage). Packed gate columns are reset, update, candidate.
#let gru-data(x, previous, input-weights, hidden-weights, input-bias: none, hidden-bias: none) = {
  assert(numeric-vector(x) and numeric-vector(previous), message: "nlpict: GRU input and previous state must be finite numeric vectors")
  let h = previous.len()
  assert(numeric-matrix(input-weights) and input-weights.len() == x.len() and input-weights.first().len() == 3 * h,
    message: "nlpict: GRU input weights must have shape [input dimension][3 * hidden size]")
  assert(numeric-matrix(hidden-weights) and hidden-weights.len() == h and hidden-weights.first().len() == 3 * h,
    message: "nlpict: GRU hidden weights must have shape [hidden size][3 * hidden size]")
  let bi = if input-bias == none { (0,) * (3 * h) } else { input-bias }
  let bh = if hidden-bias == none { (0,) * (3 * h) } else { hidden-bias }
  assert(numeric-vector(bi) and numeric-vector(bh) and bi.len() == 3 * h and bh.len() == 3 * h,
    message: "nlpict: GRU bias vectors must contain 3 * hidden size finite values")
  let a = matrix-product((x,), input-weights).first().zip(bi).map(((v, b)) => v + b)
  let b = matrix-product((previous,), hidden-weights).first().zip(bh).map(((v, bias)) => v + bias)
  assert(numeric-vector(a) and numeric-vector(b), message: "nlpict: GRU affine calculation overflowed")
  let pre-reset = range(h).map(i => a.at(i) + b.at(i))
  let pre-update = range(h).map(i => a.at(h + i) + b.at(h + i))
  assert(numeric-vector(pre-reset) and numeric-vector(pre-update), message: "nlpict: GRU gate calculation overflowed")
  let reset = pre-reset.map(sigmoid)
  let update = pre-update.map(sigmoid)
  let pre-candidate = range(h).map(i => a.at(2 * h + i) + reset.at(i) * b.at(2 * h + i))
  assert(numeric-vector(pre-candidate), message: "nlpict: GRU candidate calculation overflowed")
  let candidate = pre-candidate.map(calc.tanh)
  let retained = range(h).map(i => update.at(i) * previous.at(i))
  let proposed = range(h).map(i => (1 - update.at(i)) * candidate.at(i))
  let result = retained.zip(proposed).map(((old, new)) => old + new)
  assert(numeric-vector(result), message: "nlpict: GRU state update overflowed")
  (x: x, previous: previous, input-weights: input-weights, hidden-weights: hidden-weights,
    input-bias: bi, hidden-bias: bh, input-affine: a, hidden-affine: b,
    reset: reset, update: update, candidate: candidate, retained: retained, proposed: proposed, result: result)
}

#let row-values(values, digits) = values.map(x => value-label(x, digits: digits).body).join(($,$).body)

#let gru-scene(data: none, stage: "result", digits: 3, gate-fill: auto,
  operation-fill: auto, cell-fill: auto) = {
  let stages = ("gates", "candidate", "result")
  assert(stage in stages, message: "nlpict: GRU stage must be gates, candidate, or result")
  let level = stages.position(s => s == stage)
  if data != none {
    assert(type(data) == dictionary and ("reset", "update", "candidate", "result", "previous", "x", "input-affine", "hidden-affine").all(k => k in data),
      message: "nlpict: GRU scene data must come from gru-data")
    assert(("reset", "update", "candidate", "result", "previous").all(k => numeric-vector(data.at(k)) and data.at(k).len() == data.previous.len()),
      message: "nlpict: GRU scene vectors must share one hidden size")
  }
  let h = if data == none { 1 } else { data.previous.len() }
  let sx = calc.max(1, h / 2)
  let position(p) = (p.at(0) * sx, p.at(1))
  let value-width = calc.max(1.6, h * 0.95)
  let label(id, body, at, tags: ()) = node(id, body, at: position(at), shape: "none", tags: tags)
  let gate(id, body, at, tags: (), width: 2.1, role: "gate") = node(id, body, at: position(at),
    shape: "rect", size: (width, 0.85), fill: gate-fill, role: role, tags: tags)
  let op(id, body, at, tags: ()) = node(id, body, at: position(at), size: (0.6, 0.6), fill: operation-fill, role: "operator", tags: tags)
  let junction(id, at, tags: ()) = node(id, [], at: position(at), size: (0.09, 0.09), role: "junction", tags: tags)
  let values(id, symbol, key, at, tags: ()) = {
    let body = symbol
    if data != none { let entries = row-values(data.at(key), digits); body = $(#entries)$ }
    scene(nodes: (
      (..node(id, body, at: position(at), shape: "rect", size: (value-width, 0.7), role: "representation",
        tags: (..tags, ..if data == none { () } else { ("answers",) })), auto-width: auto),
      (..label(id + "/title", symbol, (at.at(0), at.at(1) + 0.8), tags: tags), visible: data != none),
    ))
  }
  let inputs = if data == none { $(x_t, h_(t-1))$ } else {
    let x = row-values(data.x, digits)
    let p = row-values(data.previous, digits)
    [$x_t = (#x)$ \ $h_(t-1) = (#p)$]
  }
  let previous = if data == none { $h_(t-1)$ } else {
    let p = row-values(data.previous, digits)
    $h_(t-1) = (#p)$
  }
  let x = if data == none { $x_t$ } else { let v = row-values(data.x, digits); $x_t = (#v)$ }
  let result = combine(
    values("update", $z_t$, "update", (5, 7), tags: ("update-path",)),
    values("reset", $r_t$, "reset", (5, 4), tags: ("reset-path",)),
    values("candidate", $n_t$, "candidate", (10.3, 1), tags: ("candidate-path",)),
    values("result", $h_t$, "result", (16.3, 4), tags: ("blend",)),
    scene(nodes: (
      label("update-input", inputs, (0, 7), tags: ("inputs", "update-path")),
      label("reset-input", inputs, (0, 4), tags: ("inputs", "reset-path")),
      label("previous", previous, (0, 1), tags: ("inputs", "candidate-path")),
      label("input", x, (0, -1), tags: ("inputs", "candidate-path")),
      label("carry-input", previous, (12.6, 9), tags: ("inputs", "blend")),
      gate("update-gate", $sigma(a_z + b_z)$, (2.5, 7), tags: ("update-path",)),
      gate("reset-gate", $sigma(a_r + b_r)$, (2.5, 4), tags: ("reset-path",)),
      gate("hidden-affine", role: "projection", $b_n$, (2.5, 1), tags: ("candidate-path", "reset-path")),
      gate("input-affine", role: "projection", $a_n$, (2.5, -1), tags: ("candidate-path",)),
      op("reset-product", $times$, (5, 1), tags: ("reset-path", "candidate-path")),
      op("candidate-add", $+$, (7, 1), tags: ("candidate-path",)),
      gate("candidate-tanh", role: "activation", $tanh$, (8.4, 1), tags: ("candidate-path",), width: 1),
      junction("update-branch", (9, 7), tags: ("update-path", "blend")),
      gate("complement", role: "operator", $1-z_t$, (9, 4), tags: ("update-path", "blend"), width: 1.6),
      op("retain", $times$, (12.6, 7), tags: ("update-path", "blend")),
      op("propose", $times$, (12.6, 1), tags: ("update-path", "blend")),
      op("mix", $+$, (14.5, 4), tags: ("blend",)),
      label("formula/affine", $a = x_t W_i + b_i quad b = h_(t-1) W_h + b_h$, (8, -2.6)),
      label("formula/candidate", $n_t = tanh(a_n + r_t dot.op b_n)$, (8, -3.7), tags: ("candidate-path",)),
      label("formula/blend", $h_t = z_t dot.op h_(t-1) + (1-z_t) dot.op n_t$, (8, -4.8), tags: ("blend",)),
    ), edges: (
      transition("update-input", "update-gate", id: "update/input", tags: ("update-path",)),
      transition("update-gate", "update", id: "update/value", tags: ("update-path",)),
      transition("reset-input", "reset-gate", id: "reset/input", tags: ("reset-path",)),
      transition("reset-gate", "reset", id: "reset/value", tags: ("reset-path",)),
      transition("previous", "hidden-affine", id: "candidate/recurrent", tags: ("candidate-path", "reset-path")),
      transition("hidden-affine", "reset-product", id: "reset/affine", tags: ("reset-path", "candidate-path")),
      transition("reset", "reset-product", id: "reset/apply", tags: ("reset-path", "candidate-path")),
      transition("reset-product", "candidate-add", id: "candidate/reset", tags: ("candidate-path", "reset-path")),
      transition("input", "input-affine", id: "candidate/input", tags: ("candidate-path",)),
      transition("input-affine", "candidate-add", via: (position((7, -1)),), id: "candidate/add", tags: ("candidate-path",)),
      transition("candidate-add", "candidate-tanh", id: "candidate/activate", tags: ("candidate-path",)),
      transition("candidate-tanh", "candidate", id: "candidate/value", tags: ("candidate-path",)),
      transition("update", "update-branch", arrow: false, id: "update/branch", tags: ("update-path", "blend")),
      transition("update-branch", "complement", id: "update/complement", tags: ("update-path", "blend")),
      transition("update-branch", "retain", id: "update/retain", tags: ("update-path", "blend")),
      transition("carry-input", "retain", id: "blend/previous", tags: ("blend",)),
      transition("complement", "propose", via: (position((12.6, 4)),), id: "update/propose", tags: ("update-path", "blend")),
      transition("candidate", "propose", id: "blend/candidate", tags: ("blend",)),
      transition("retain", "mix", id: "blend/retained", tags: ("blend",)),
      transition("propose", "mix", id: "blend/proposed", tags: ("blend",)),
      transition("mix", "result", id: "blend/output", tags: ("blend",)),
    ), enclosures: (enclosure(position((-1.7, -1.8)), position((15.2, 8.2)), fill: cell-fill, role: "enclosure"),)),
  )
  let candidate-ids = ("previous", "input", "hidden-affine", "input-affine", "reset-product", "candidate-add", "candidate-tanh", "candidate", "candidate/title", "formula/candidate")
  let blend-ids = ("carry-input", "update-branch", "complement", "retain", "propose", "mix", "result", "result/title", "formula/blend")
  let nodes = result.nodes.map(n => (..n, visible: n.visible and not ((level < 1 and n.id in candidate-ids) or (level < 2 and n.id in blend-ids))))
  let edges = result.edges.map(e => {
    let blend = e.id.starts-with("blend/") or e.id in ("update/branch", "update/complement", "update/retain", "update/propose")
    let candidate = e.id.starts-with("candidate/") or e.id in ("reset/affine", "reset/apply")
    (..e, visible: not ((level < 1 and candidate) or (level < 2 and blend)))
  })
  (..result, nodes: nodes, edges: edges, data: data)
}

#let gru-cell(stage: "result", gate-fill: auto, operation-fill: auto, cell-fill: auto, ..style) = {
  render(gru-scene(stage: stage, gate-fill: gate-fill, operation-fill: operation-fill, cell-fill: cell-fill), ..style)
}

#let gru-calculation(x, previous, input-weights, hidden-weights, input-bias: none, hidden-bias: none,
  stage: "result", digits: 3, ..style) = {
  let data = gru-data(x, previous, input-weights, hidden-weights, input-bias: input-bias, hidden-bias: hidden-bias)
  let part = gru-scene(data: data, stage: stage, digits: digits)
  let width = 3 * previous.len() * 0.9
  let second = width + 2
  let third = 2 * (width + 2)
  let y = -7
  let next = y - calc.max(x.len(), previous.len()) * 0.65 - 2.4
  let columns = (..range(previous.len()).map(i => $r_#i$), ..range(previous.len()).map(i => $z_#i$), ..range(previous.len()).map(i => $n_#i$))
  let answers(component) = (..component, nodes: component.nodes.map(n => if n.id.ends-with("/title") { n } else { (..n, tags: (..n.tags, "answers")) }))
  part = combine(part,
    matrix-grid(input-weights, id: "parameters/input", at: (0, y), label: $W_i$, column-labels: columns, digits: digits),
    matrix-grid(hidden-weights, id: "parameters/hidden", at: (second, y), label: $W_h$, column-labels: columns, digits: digits),
    vector(data.input-bias, id: "parameters/input-bias", at: (0, next), orientation: "row", label: $b_i$, digits: digits),
    vector(data.hidden-bias, id: "parameters/hidden-bias", at: (second, next), orientation: "row", label: $b_h$, digits: digits),
    answers(vector(data.input-affine, id: "affine/input", at: (third, y), orientation: "row", label: $a = x_t W_i + b_i$, digits: digits)),
    answers(vector(data.hidden-affine, id: "affine/hidden", at: (third, next), orientation: "row", label: $b = h_(t-1) W_h + b_h$, digits: digits)),
  )
  render(part, ..style)
}
