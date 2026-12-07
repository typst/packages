#import "core.typ": node, anchor, transition, scene, combine, render, matches, numeric
#import "components.typ": matrix-grid, vector, value-label
#import "computations.typ": numeric-matrix
#import "transformer-data.typ": mask-data, attention-matrix-data, multi-head-data, positional-data, rotary-data, normalization-data, feed-forward-data, language-model-data, positive-integer

#let tagged(part, tags, step: 0) = (
  ..part,
  nodes: part.nodes.map(n => (..n, tags: (..n.tags, ..tags), step: step)),
  edges: part.edges.map(e => (..e, tags: (..e.tags, ..tags), step: step)),
)

#let reveal(part, stage, stages) = {
  assert(stage in stages, message: "nlpict: invalid diagram stage")
  let level = stages.position(x => x == stage)
  (..part, nodes: part.nodes.map(n => (..n, visible: n.visible and n.at("step", default: 0) <= level)),
    edges: part.edges.map(e => (..e, visible: e.visible and e.at("step", default: 0) <= level)))
}

// Matrix-side anchors sit on the border, centred on the entire token matrix.
#let panel(values, id, at: (0, 0), label: none, row-labels: none, column-labels: none, digits: 3) = {
  let part = matrix-grid(values, id: id, at: at, label: label, row-labels: row-labels,
    column-labels: column-labels, digits: digits)
  (..part, nodes: (..part.nodes,
    (..anchor(id + "/in", (at.at(0), at.at(1) - part.height / 2)), height-span: (at.at(1) - part.height, at.at(1))),
    (..anchor(id + "/out", (at.at(0) + part.width, at.at(1) - part.height / 2)), height-span: (at.at(1) - part.height, at.at(1)))))
}

#let attention-mask-scene(length, kind: "causal", valid-length: auto, prefix-length: 0, tokens: none) = {
  let data = mask-data(length, kind: kind, valid-length: valid-length, prefix-length: prefix-length)
  assert(tokens == none or (type(tokens) == array and tokens.len() == length), message: "nlpict: mask tokens must match length")
  let labels = if tokens == none { range(length).map(i => $#i$) } else { tokens }
  let grid = matrix-grid(data.map(row => row.map(blocked => if blocked { -calc.inf } else { 0 })),
    id: "mask", label: $M$, row-labels: labels, column-labels: labels)
  let nodes = grid.nodes.map(n => {
    let tags = n.tags
    let role = n.role
    for (i, row) in data.enumerate() {
      for (j, blocked) in row.enumerate() {
        if n.id == "mask/row/" + str(i) + "/col/" + str(j) {
          tags += (if blocked { "blocked" } else { "allowed" },)
          if blocked { role = "mask-blocked" }
        }
      }
    }
    (..n, tags: tags, role: role)
  })
  nodes.push((..node("formula", $A = op("softmax")_"row"(S + M)$,
    shape: "none", at: (grid.width / 2, -grid.height - 1.1)), width-span: (0, grid.width)))
  (..grid, nodes: nodes, data: data)
}

#let attention-mask(length, kind: "causal", valid-length: auto, prefix-length: 0, tokens: none, ..style) = {
  render(attention-mask-scene(length, kind: kind, valid-length: valid-length, prefix-length: prefix-length, tokens: tokens), ..style)
}

#let attention-matrix-scene(queries, keys, values, causal: false, key-mask: (), mask: none,
  query-tokens: none, key-tokens: none, scale: auto, stage: "result", digits: 3) = {
  let data = attention-matrix-data(queries, keys, values, causal: causal, key-mask: key-mask, mask: mask, scale: scale)
  let n = queries.len()
  let m = keys.len()
  assert(query-tokens == none or query-tokens.len() == n, message: "nlpict: query token count must match queries")
  assert(key-tokens == none or key-tokens.len() == m, message: "nlpict: key token count must match keys")
  let top = -calc.max(n, m) * 0.65 - 3
  let key-x = queries.first().len() * 0.9 + 2.7
  let value-x = key-x + keys.first().len() * 0.9 + 2.7
  let weight-x = m * 0.9 + 2.7
  let result-x = 2 * (m * 0.9 + 2.7)
  let parts = (
    tagged(panel(queries, "queries", label: $Q$, row-labels: query-tokens, digits: digits), ("inputs",)),
    tagged(panel(keys, "keys", at: (key-x, 0), label: $K$, row-labels: key-tokens, digits: digits), ("inputs",)),
    tagged(panel(values, "values", at: (value-x, 0), label: $V$, digits: digits), ("inputs",)),
    tagged(panel(data.scores, "scores", at: (0, top), label: $S+M$, row-labels: query-tokens, column-labels: key-tokens, digits: digits), (), step: 1),
    tagged(panel(data.weights, "weights", at: (weight-x, top), label: $A$, digits: digits), ("answers",), step: 2),
    tagged(panel(data.result, "result", at: (result-x, top), label: $Z=A V$, digits: digits), ("answers",), step: 3),
  )
  let result = combine(..parts)
  result.nodes += (node("score-formula", if scale == auto { $S = Q K^T / sqrt(d_k)$ }
    else { $S = #scale Q K^T$ }, shape: "none", at: (key-x + 0.9, top + 2.4)),)
  result.edges += (
    (..transition("scores/out", "weights/in", body: $op("softmax")_"row"$, label-gap: 3pt), step: 2),
    (..transition("weights/out", "result/in", body: $times V$, label-gap: 3pt), step: 3),
  )
  result.nodes = result.nodes.map(n => {
    let tags = n.tags
    for i in range(queries.len()) {
      if matches(n.id, tags, ("queries/row/" + str(i), "scores/row/" + str(i),
        "weights/row/" + str(i), "result/row/" + str(i))) { tags += ("query/" + str(i),) }
    }
    for j in range(keys.len()) {
      if matches(n.id, tags, ("keys/row/" + str(j), "values/row/" + str(j),
        "scores/col/" + str(j), "weights/col/" + str(j))) { tags += ("key/" + str(j),) }
    }
    for (i, row) in data.mask.enumerate() {
      for (j, blocked) in row.enumerate() {
        if blocked and n.id in ("scores/row/" + str(i) + "/col/" + str(j), "weights/row/" + str(i) + "/col/" + str(j)) { tags += ("masked",) }
      }
    }
    (..n, tags: tags)
  })
  (..reveal(result, stage, ("inputs", "scores", "weights", "result")), data: data)
}

#let attention-matrix(queries, keys, values, causal: false, key-mask: (), mask: none,
  query-tokens: none, key-tokens: none, scale: auto, stage: "result", digits: 3, ..style) = {
  render(attention-matrix-scene(queries, keys, values, causal: causal, key-mask: key-mask, mask: mask,
    query-tokens: query-tokens, key-tokens: key-tokens, scale: scale, stage: stage, digits: digits), ..style)
}

#let attention-map-scene(weights, query-tokens: none, key-tokens: none, mask: none, show-values: true, digits: 3) = {
  assert(numeric-matrix(weights) and weights.all(row => row.all(w => w >= 0 and w <= 1)),
    message: "nlpict: attention map weights must be between zero and one")
  assert(type(show-values) == bool, message: "nlpict: show-values must be a boolean")
  let rows = weights.len()
  let columns = weights.first().len()
  assert(query-tokens == none or query-tokens.len() == rows, message: "nlpict: attention map query labels must match rows")
  assert(key-tokens == none or key-tokens.len() == columns, message: "nlpict: attention map key labels must match columns")
  assert(mask == none or (type(mask) == array and mask.len() == rows and mask.all(row =>
    type(row) == array and row.len() == columns and row.all(x => type(x) == bool))), message: "nlpict: attention map mask must match weights")
  let part = matrix-grid(weights, id: "attention-map", label: $A$,
    row-labels: if query-tokens == none { range(rows).map(i => $#i$) } else { query-tokens },
    column-labels: if key-tokens == none { range(columns).map(i => $#i$) } else { key-tokens }, digits: digits)
  part.nodes = part.nodes.map(n => {
    let result = n
    for (i, row) in weights.enumerate() {
      for (j, weight) in row.enumerate() {
        if n.id == "attention-map/row/" + str(i) + "/col/" + str(j) {
          let blocked = mask != none and mask.at(i).at(j)
          assert(not blocked or weight == 0, message: "nlpict: masked attention map entries must have zero weight")
          result = (..n, role: "attention-cell", fill: auto, encoding: (scale: "attention", value: weight, masked: blocked),
            body: if show-values { n.body } else { hide(n.body) },
            tags: (..n.tags, "query/" + str(i), "key/" + str(j), if blocked { "masked" } else { "weights" }))
        }
      }
    }
    result
  })
  part.nodes += (
    (..node("axes", [Query rows / key columns], at: (part.width / 2, 2), shape: "none"), width-span: (0, part.width)),
    (..node("legend", [], at: (part.width / 2, -part.height - 1), shape: "none"), scale-legend: "attention", width-span: (0, part.width)),
  )
  (..part, data: (weights: weights, mask: mask))
}

#let attention-map(weights, query-tokens: none, key-tokens: none, mask: none, show-values: true, digits: 3, ..style) = {
  render(attention-map-scene(weights, query-tokens: query-tokens, key-tokens: key-tokens,
    mask: mask, show-values: show-values, digits: digits), ..style)
}

#let multi-head-scene(heads: 4, kv-heads: auto, model-size: 512, kind: "self", causal: false, stage: "result") = {
  let kv = if kv-heads == auto { heads } else { kv-heads }
  assert(positive-integer(heads) and positive-integer(kv) and calc.rem(heads, kv) == 0,
    message: "nlpict: query heads must be a positive multiple of KV heads")
  assert(positive-integer(model-size) and calc.rem(model-size, heads) == 0,
    message: "nlpict: model-size must be divisible by query heads")
  assert(kind in ("self", "cross"), message: "nlpict: attention kind must be self or cross")
  let group-size = int(heads / kv)
  let center = (heads - 1) * 3.2 / 2
  let source = if kind == "self" { $X$ } else { $H_"enc"$ }
  let query-source = if kind == "self" { $X$ } else { $H_"dec"$ }
  let nodes = ()
  let edges = ()
  for g in range(kv) {
    let x = (g * group-size + (group-size - 1) / 2) * 3.2
    nodes.push(node("kv/" + str(g), role: "projection", [$K_#g = #(source.body) W_#g^K$ \ $V_#g = #(source.body) W_#g^V$],
      shape: "rect", at: (x, 0), size: (2.6, 1.2), tags: ("projections", "kv-group/" + str(g))))
  }
  for h in range(heads) {
    let x = h * 3.2
    let group = int(calc.floor(h / group-size))
    let tags = ("head/" + str(h), "kv-group/" + str(group))
    nodes += (
      node("query/" + str(h), role: "projection", $Q_#h = #(query-source.body) W_#h^Q$, shape: "rect", at: (x, 1.8), size: (2.3, 0.8), tags: (..tags, "projections")),
      (..node("head/" + str(h), role: "attention", if causal { [Masked \ attention #h] } else { [Attention #h] },
        shape: "rect", at: (x, 3.9), size: (2.3, 1), tags: tags), step: 1),
    )
    edges += (
      (..transition("query/" + str(h), "head/" + str(h), tags: tags), step: 1),
      (..transition("kv/" + str(group), "head/" + str(h),
        via: ((x + 1.4, 0.7), (x + 1.4, 3.2)), tags: tags), step: 1),
      (..transition("head/" + str(h), "concat", tags: (..tags, "concat")), step: 2),
    )
  }
  nodes += (
    node("source", if kind == "self" { [Self-attention: Q, K, V from the same sequence] }
      else { [Cross-attention: decoder queries, encoder keys and values] }, shape: "none", at: (center, -1.3)),
    node("dimensions", $d_k = d_v = #(int(model-size / heads)) quad h_Q = #heads quad h_(K V) = #kv$,
      shape: "none", at: (center, -2.2)),
    (..node("concat", role: "concatenation", [Concatenate heads], shape: "rect", at: (center, 6), size: (3.6, 0.85)), step: 2),
    (..node("projection", role: "projection", $W^O in RR^(#model-size times #model-size)$, shape: "rect", at: (center, 7.8), size: (3.6, 0.85)), step: 3),
    (..node("result", $Z in RR^(n times #model-size)$, shape: "none", at: (center, 9.3)), step: 3),
  )
  edges += ((..transition("concat", "projection"), step: 3), (..transition("projection", "result"), step: 3))
  reveal(scene(nodes: nodes, edges: edges), stage, ("inputs", "heads", "concat", "result"))
}

#let multi-head-attention(heads: 4, kv-heads: auto, model-size: 512, kind: "self", causal: false, stage: "result", ..style) = {
  render(multi-head-scene(heads: heads, kv-heads: kv-heads, model-size: model-size, kind: kind, causal: causal, stage: stage), ..style)
}

#let multi-head-calculation-scene(inputs, heads, output-weights, memory: none, causal: false, key-mask: (), mask: none, digits: 3) = {
  let data = multi-head-data(inputs, heads, output-weights, memory: memory, causal: causal, key-mask: key-mask, mask: mask)
  let bottom = -inputs.len() * 0.65 - 3
  let joined = panel(data.concatenated, "concat", at: (0, bottom), digits: digits)
  let result = tagged(joined, ("answers",))
  let x = 0
  let offset = 0
  for (h, part) in data.heads.enumerate() {
    let width = part.result.first().len() * 0.9
    result = combine(result, tagged(panel(part.result, "head/" + str(h), at: (x, 0), label: $Z_#h$, digits: digits), ("answers",)))
    let target = "concat/head/" + str(h)
    result.nodes.push((..anchor(target, (offset + width / 2, bottom), tags: ("head/" + str(h),)),
      width-span: (offset, offset + width)))
    let lane = bottom + 0.5 + (data.heads.len() - 1 - h) * 1.6 / calc.max(1, data.heads.len() - 1)
    result.edges += (transition("head/" + str(h) + "/out", target,
      via: ((x + width + 0.35, -inputs.len() * 0.325),
        (x + width + 0.35, lane), (offset + width / 2, lane)), tags: ("head/" + str(h), "concat")),)
    x += width + 2.3
    offset += width
  }
  let weight-x = joined.width + 2.4
  let output-x = weight-x + output-weights.first().len() * 0.9 + 2.4
  result = combine(result,
    panel(output-weights, "output-weights", at: (weight-x, bottom), label: $W^O$, digits: digits),
    tagged(panel(data.result, "result", at: (output-x, bottom), label: $Z$, digits: digits), ("answers",)))
  result.nodes += (
    (..node("concat/title", $op("Concat")(Z_0, dots)$,
      at: (joined.width / 2, bottom - joined.height - 0.8), shape: "none"), width-span: (0, joined.width)),
    node("multiply", $times$, at: (weight-x - 1.2, bottom - inputs.len() * 0.325), shape: "none"),
    node("equals", $=$, at: (output-x - 1.2, bottom - inputs.len() * 0.325), shape: "none"),
  )
  (..result, data: data)
}

#let multi-head-calculation(inputs, heads, output-weights, memory: none, causal: false, key-mask: (), mask: none, digits: 3, ..style) = {
  render(multi-head-calculation-scene(inputs, heads, output-weights, memory: memory, causal: causal,
    key-mask: key-mask, mask: mask, digits: digits), ..style)
}

#let positional-encoding-scene(tokens, dimensions: 4, embeddings: none, method: "sinusoidal", position-values: none,
  base: 10000, offset: 0, embedding-scale: 1, digits: 3) = {
  assert(type(tokens) == array and tokens.len() > 0, message: "nlpict: positional encoding needs tokens")
  assert(positive-integer(dimensions), message: "nlpict: positional dimensions must be positive")
  assert(numeric(embedding-scale) and calc.abs(embedding-scale) < calc.inf, message: "nlpict: embedding-scale must be finite")
  assert(method in ("sinusoidal", "learned"), message: "nlpict: additive positions must be sinusoidal or learned; use rotary-encoding for RoPE")
  let n = tokens.len()
  assert(embeddings == none or (numeric-matrix(embeddings) and embeddings.len() == n and embeddings.first().len() == dimensions),
    message: "nlpict: embeddings must match token count and position dimensions")
  let encoded = if method == "sinusoidal" { positional-data(n, dimensions, base: base, offset: offset).result } else { position-values }
  assert(encoded == none or (numeric-matrix(encoded) and encoded.len() == n and encoded.first().len() == dimensions),
    message: "nlpict: learned positions must match embedding shape")
  let source = if embeddings == none { range(n).map(i => range(dimensions).map(j => $E_(#i,#j)$)) }
    else { embeddings.map(row => row.map(x => x * embedding-scale)) }
  let positions = if encoded == none { range(n).map(i => range(dimensions).map(j => $P_(#i,#j)$)) } else { encoded }
  let values = if embeddings != none and encoded != none {
    source.zip(encoded).map(((row, pos)) => row.zip(pos).map(((e, p)) => e + p))
  } else { range(n).map(i => range(dimensions).map(j => $X_(#i,#j)$)) }
  let width = dimensions * 0.9
  let part = combine(panel(source, "embeddings", label: $s E$, row-labels: tokens, digits: digits),
    panel(positions, "positions", at: (width + 2.5, 0), label: $P$, digits: digits),
    tagged(panel(values, "result", at: (2 * (width + 2.5), 0), label: $X=s E+P$, digits: digits), ("answers",)),
    scene(nodes: (
      node("plus", $+$, at: (width + 1.25, -n * 0.325), shape: "none"),
      node("equals", $=$, at: (2 * width + 3.75, -n * 0.325), shape: "none"),
      node("formula", if method == "sinusoidal" { $P_(p,2i) = sin(p / #base^(2i/d)) quad P_(p,2i+1) = cos(p / #base^(2i/d))$ }
        else { [Learned position rows are trainable parameters.] }, shape: "none", at: (1.5 * width + 2.5, -n * 0.65 - 1.5)),
    )))
  (..part, data: (embeddings: source, positions: encoded, result: if embeddings != none and encoded != none { values } else { none }))
}

#let positional-encoding(tokens, dimensions: 4, embeddings: none, method: "sinusoidal", position-values: none,
  base: 10000, offset: 0, embedding-scale: 1, digits: 3, ..style) = {
  render(positional-encoding-scene(tokens, dimensions: dimensions, embeddings: embeddings, method: method,
    position-values: position-values, base: base, offset: offset, embedding-scale: embedding-scale, digits: digits), ..style)
}

#let rotary-encoding-scene(inputs, positions: auto, base: 10000, pairing: "adjacent", digits: 3) = {
  let data = rotary-data(inputs, positions: positions, base: base, pairing: pairing)
  let width = inputs.first().len() * 0.9
  let angle-x = width + 2.5
  let rotation-x = angle-x + data.angles.first().len() * 0.9 + 2.3
  let output-x = rotation-x + 2.5
  let angle-y = -inputs.len() * 0.65 - 2.4
  let part = combine(panel(inputs, "inputs", label: $Q "or" K$, digits: digits),
    panel(data.angles, "angles", at: (angle-x, angle-y), label: $theta_(p,i)$, digits: digits),
    tagged(panel(data.result, "result", at: (output-x, 0), label: $R_p x_p$, digits: digits), ("answers",)),
    scene(edges: (transition("inputs/out", "rotate"), transition("rotate", "result/in"),
      transition("angles/out", "rotate", via: ((rotation-x, angle-y - inputs.len() * 0.325),))), nodes: (
      node("rotate", role: "projection", [Rotate pairs], shape: "rect", at: (rotation-x, -inputs.len() * 0.325), size: (2.4, 0.9)),
      node("formula", $a' = a cos(theta) - b sin(theta) quad b' = a sin(theta) + b cos(theta)$,
        shape: "none", at: ((output-x + width) / 2, angle-y - inputs.len() * 0.65 - 1.5)),
      node("scope", [RoPE rotates projected Q and K; V is unchanged.], shape: "none", at: ((output-x + width) / 2, angle-y - inputs.len() * 0.65 - 2.6)),
    )))
  (..part, data: data)
}

#let rotary-encoding(inputs, positions: auto, base: 10000, pairing: "adjacent", digits: 3, ..style) = {
  render(rotary-encoding-scene(inputs, positions: positions, base: base, pairing: pairing, digits: digits), ..style)
}

#let normalization-scene(inputs, kind: "layer", gain: none, bias: none, epsilon: 0.00001, digits: 3) = {
  let data = normalization-data(inputs, kind: kind, gain: gain, bias: bias, epsilon: epsilon)
  let width = inputs.first().len() * 0.9
  let stats-x = width + 2.5
  let normalized-x = stats-x + if kind == "layer" { 4.8 } else { 2.4 }
  let result-x = normalized-x + width + 2.5
  let part = combine(panel(inputs, "inputs", label: $X$, digits: digits),
    tagged(panel(data.variances.map(x => (x,)), "variance", at: (stats-x, 0),
      label: if kind == "layer" { $sigma^2$ } else { $op("mean")(x^2)$ }, digits: digits), ("answers",)),
    tagged(panel(data.normalized, "normalized", at: (normalized-x, 0), label: $hat(X)$, digits: digits), ("answers",)),
    tagged(panel(data.result, "result", at: (result-x, 0), label: $Y=gamma dot.op hat(X)+beta$, digits: digits), ("answers",)))
  if kind == "layer" {
    part = combine(part, tagged(panel(data.means.map(x => (x,)), "mean", at: (stats-x + 2.4, 0), label: $mu$, digits: digits), ("answers",)))
  }
  part.nodes += (node("formula", if kind == "layer" { $hat(x) = (x-mu) / sqrt(sigma^2 + #sym.epsilon)$ }
    else { $hat(x) = x / sqrt(op("mean")(x^2) + #sym.epsilon)$ }, shape: "none",
    at: ((result-x + width) / 2, -inputs.len() * 0.65 - 1.5)),)
  let gains = data.gain.map(x => value-label(x, digits: digits).body).join(($,$).body)
  let biases = data.bias.map(x => value-label(x, digits: digits).body).join(($,$).body)
  part.nodes += (node("parameters", $gamma = (#gains) quad beta = (#biases) quad #sym.epsilon = #epsilon$,
    shape: "none", at: ((result-x + width) / 2, -inputs.len() * 0.65 - 2.7)),)
  (..part, data: data)
}

#let normalization(inputs, kind: "layer", gain: none, bias: none, epsilon: 0.00001, digits: 3, ..style) = {
  render(normalization-scene(inputs, kind: kind, gain: gain, bias: bias, epsilon: epsilon, digits: digits), ..style)
}

#let feed-forward-calculation-scene(inputs, w1, w2, b1: none, b2: none, activation: "relu", gate-weights: none, gate-bias: none, digits: 3) = {
  let data = feed-forward-data(inputs, w1, w2, b1: b1, b2: b2, activation: activation, gate-weights: gate-weights, gate-bias: gate-bias)
  let hidden-x = inputs.first().len() * 0.9 + 2.6
  let activated-x = hidden-x + data.projected.first().len() * 0.9 + 2.6
  let result-x = activated-x + data.hidden.first().len() * 0.9 + 2.6
  let part = combine(panel(inputs, "inputs", label: $X$, digits: digits),
    tagged(panel(data.projected, "projected", at: (hidden-x, 0), label: $X W_1+b_1$, digits: digits), ("answers",)),
    tagged(panel(data.hidden, "hidden", at: (activated-x, 0), label: if gate-weights == none { [#activation] } else { [Gated #activation] }, digits: digits), ("answers",)),
    tagged(panel(data.result, "result", at: (result-x, 0), label: $H W_2+b_2$, digits: digits), ("answers",)),
    scene(edges: (transition("inputs/out", "projected/in"), transition("projected/out", "hidden/in"), transition("hidden/out", "result/in"))))
  let y = -calc.max(inputs.len(), w1.len(), w2.len()) * 0.65 - 3
  part = combine(part, panel(w1, "weights/expand", at: (hidden-x, y), label: $W_1$, digits: digits),
    panel(w2, "weights/project", at: (result-x, y), label: $W_2$, digits: digits),
    tagged(panel((data.input-bias,), "biases/input", at: (hidden-x, y - w1.len() * 0.65 - 2), label: $b_1$, digits: digits), ("biases",)),
    tagged(panel((data.output-bias,), "biases/output", at: (result-x, y - w2.len() * 0.65 - 2), label: $b_2$, digits: digits), ("biases",)))
  if gate-weights != none {
    part = combine(part, panel(gate-weights, "weights/gate", at: (activated-x, y), label: $W_g$, digits: digits),
      tagged(panel(data.gate, "gate", at: (0, y), label: $G=X W_g+b_g$, digits: digits), ("answers",)),
      tagged(panel((data.gate-bias,), "biases/gate", at: (activated-x, y - gate-weights.len() * 0.65 - 2), label: $b_g$, digits: digits), ("biases",)))
    part.edges += (transition("gate/out", "hidden/in", via: ((data.gate.first().len() * 0.9 + 0.12, y + 1.2),
      (activated-x - 0.8, y + 1.2), (activated-x - 0.8, -inputs.len() * 0.325)), tags: ("gate",)),)
  }
  (..part, data: data)
}

#let feed-forward-calculation(inputs, w1, w2, b1: none, b2: none, activation: "relu", gate-weights: none, gate-bias: none, digits: 3, ..style) = {
  render(feed-forward-calculation-scene(inputs, w1, w2, b1: b1, b2: b2, activation: activation,
    gate-weights: gate-weights, gate-bias: gate-bias, digits: digits), ..style)
}

#let language-model-scene(hidden, weights, vocabulary, bias: none, target: none, digits: 3) = {
  assert(type(vocabulary) == array and vocabulary.len() > 0 and vocabulary.dedup().len() == vocabulary.len(),
    message: "nlpict: language-model vocabulary must be nonempty and unique")
  assert(target == none or target in vocabulary, message: "nlpict: target token must be in vocabulary")
  let index = if target == none { none } else { vocabulary.position(x => x == target) }
  let data = language-model-data(hidden, weights, bias: bias, target: index)
  assert(data.logits.len() == vocabulary.len(), message: "nlpict: vocabulary size must match output weights")
  let weight-x = hidden.len() * 0.9 + 2.5
  let logits-x = weight-x + vocabulary.len() * 0.9 + 2.5
  let probability-x = logits-x + 4.5
  let part = combine(panel((hidden,), "hidden", label: $h_t$, digits: digits),
    panel(weights, "weights", at: (weight-x, 0), label: $W_"vocab"$, column-labels: vocabulary, digits: digits),
    tagged(panel(data.logits.map(x => (x,)), "logits", at: (logits-x, 0), label: $ell$, digits: digits), ("answers",)),
    tagged(panel(data.probabilities.map(x => (x,)), "probabilities", at: (probability-x, 0), label: $p$, digits: digits), ("answers",)),
    scene(nodes: (node("softmax", role: "normalization", [softmax], shape: "rect", at: (logits-x + 2.5, -vocabulary.len() * 0.325), size: (1.7, 0.75)),),
      edges: (transition("hidden/out", "weights/in"), transition("weights/out", "logits/in"),
        transition("logits/out", "softmax"), transition("softmax", "probabilities/in"))))
  for (i, token) in vocabulary.enumerate() {
    part.nodes.push(node("vocabulary/" + str(i), [#token], shape: "none", at: (probability-x + 1.8, -i * 0.65 - 0.325),
      tags: if i == index { ("target",) } else { () }))
  }
  if index != none {
    part.nodes += (node("loss", $L = -ln p_(#index) approx #(calc.round(data.loss, digits: digits))$,
      shape: "none", at: (probability-x, -vocabulary.len() * 0.65 - 1.5), tags: ("answers", "target")),)
    part.nodes = part.nodes.map(n => if matches(n.id, n.tags, ("probabilities/row/" + str(index),)) {
      (..n, tags: (..n.tags, "target"))
    } else { n })
  }
  (..part, data: data)
}

#let language-model-head(hidden, weights, vocabulary, bias: none, target: none, digits: 3, ..style) = {
  render(language-model-scene(hidden, weights, vocabulary, bias: bias, target: target, digits: digits), ..style)
}
