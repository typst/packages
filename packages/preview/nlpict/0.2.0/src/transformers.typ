#import "core.typ": node, anchor, transition, enclosure, scene, combine, render
#import "components.typ": token-row
#import "transformer-components.typ": tagged, reveal, panel
#import "transformer-data.typ": positive-integer, transformer-block-data

#let block-label(kind, heads, kv, activation, dropout) = {
  let body = if kind == "attention" { [Multi-head \ self-attention] }
    else if kind == "masked" { [Masked multi-head \ self-attention] }
    else if kind == "cross-attention" { [Multi-head \ cross-attention] }
    else if activation == "swiglu" { [SwiGLU feed-forward] } else { [#activation feed-forward] }
  if kind in ("attention", "masked", "cross-attention") { body = [#body \ #heads query / #kv KV heads] }
  if dropout { body = [#body \ Dropout during training] }
  body
}

#let transformer-block-scene(kind: "encoder", norm: "post", normalization: "layer", heads: 8,
  kv-heads: auto, model-size: 512, ff-size: 2048, activation: "relu", dropout: false, stage: "result") = {
  assert(kind in ("encoder", "decoder", "decoder-only"), message: "nlpict: block kind must be encoder, decoder, or decoder-only")
  assert(norm in ("pre", "post") and normalization in ("layer", "rms"), message: "nlpict: invalid block normalization")
  let kv = if kv-heads == auto { heads } else { kv-heads }
  assert(positive-integer(heads) and positive-integer(kv) and calc.rem(heads, kv) == 0
    and positive-integer(model-size) and calc.rem(model-size, heads) == 0 and positive-integer(ff-size),
    message: "nlpict: invalid transformer dimensions or head grouping")
  assert(activation in ("relu", "gelu", "swiglu"), message: "nlpict: block activation must be relu, gelu, or swiglu")
  let kinds = if kind == "decoder" { ("masked", "cross-attention", "feed-forward") }
    else { (if kind == "encoder" { "attention" } else { "masked" }, "feed-forward") }
  let norm-label = if normalization == "layer" { [LayerNorm] } else { [RMSNorm] }
  let nodes = (node("inputs", $X in RR^(n times #model-size)$, shape: "none", at: (0, 0)),)
  let edges = ()
  let previous = "inputs"
  for (i, operation) in kinds.enumerate() {
    let id = if operation == "masked" { "attention" } else { operation }
    let base = i * 5.3
    let step = if id == "attention" { 1 } else if id == "cross-attention" { 2 } else { 3 }
    let branch-y = base + 0.3
    let operation-y = base + if norm == "pre" { 2.7 } else { 1.3 }
    let norm-y = base + if norm == "pre" { 1.3 } else { 4.1 }
    let sum-y = base + if norm == "pre" { 4.1 } else { 2.7 }
    let tags = (id, "sublayer/" + str(i))
    let part = scene(nodes: (
      anchor(id + "/input", (0, branch-y), tags: tags),
      node(id + "/operation", role: if operation == "feed-forward" { "feed-forward" } else { "attention" }, block-label(operation, heads, kv, activation, dropout),
        at: (0, operation-y), shape: "rect", size: (4.8, if dropout { 1.9 } else { 1.6 }), tags: tags),
      node(id + "/norm", role: "normalization", norm-label, at: (0, norm-y), shape: "rect", size: (3.2, 0.7), tags: (..tags, "normalization")),
      node(id + "/add", role: "operator", $+$, at: (0, sum-y), size: (0.65, 0.65), tags: (..tags, "residual")),
      anchor(id + "/out", (0, base + 4.9), tags: tags),
    ), edges: (
      transition(previous, id + "/input", arrow: false, tags: tags),
      transition(id + "/input", id + if norm == "pre" { "/norm" } else { "/operation" }, tags: tags),
      transition(id + "/norm", id + if norm == "pre" { "/operation" } else { "/out" }, tags: tags),
      transition(id + "/operation", id + "/add", tags: tags),
      transition(id + "/add", id + if norm == "pre" { "/out" } else { "/norm" }, tags: tags),
      transition(id + "/input", id + "/add", via: ((-3.5, branch-y), (-3.5, sum-y)), tags: (..tags, "residual")),
    ))
    nodes += tagged(part, (), step: step).nodes
    edges += tagged(part, (), step: step).edges
    if operation == "cross-attention" {
      nodes.push((..node("memory", role: "hidden-state", $H_"enc"$, shape: "rect", size: (2.3, 0.8), at: (5.3, operation-y), tags: ("cross-attention", "memory")), step: 2))
      edges.push((..transition("memory", id + "/operation", body: $K,V$, label-gap: 3pt, tags: ("cross-attention", "memory")), step: 2))
    }
    previous = id + "/out"
  }
  let top = kinds.len() * 5.3
  nodes += (
    (..node("result", $Y in RR^(n times #model-size)$, at: (0, top + 0.8), shape: "none"), step: 4),
    node("caption", [#kind · #(norm)-norm · #normalization normalization], shape: "none", at: (0, -1.1)),
    node("ff-dimensions", $d_"model" = #model-size quad d_"ff" = #ff-size$, shape: "none", at: (0, -2)),
  )
  edges += ((..transition(previous, "result"), step: 4),)
  reveal(scene(nodes: nodes, edges: edges,
    enclosures: (enclosure((-4.2, -0.5), (3.1, top + 0.1)),)),
    stage, ("inputs", "attention", "cross-attention", "feed-forward", "result"))
}

#let transformer-block(kind: "encoder", norm: "post", normalization: "layer", heads: 8,
  kv-heads: auto, model-size: 512, ff-size: 2048, activation: "relu", dropout: false, stage: "result", ..style) = {
  render(transformer-block-scene(kind: kind, norm: norm, normalization: normalization, heads: heads,
    kv-heads: kv-heads, model-size: model-size, ff-size: ff-size, activation: activation, dropout: dropout, stage: stage), ..style)
}

#let transformer-scene(kind: "encoder-decoder", encoder-layers: 6, decoder-layers: 6, model-size: 512,
  heads: 8, kv-heads: auto, ff-size: 2048, norm: "post", normalization: "layer", position: "sinusoidal") = {
  assert(kind in ("encoder-decoder", "encoder-only", "decoder-only"), message: "nlpict: transformer kind must be encoder-decoder, encoder-only, or decoder-only")
  assert(positive-integer(encoder-layers) and positive-integer(decoder-layers), message: "nlpict: transformer layer counts must be positive")
  assert(position in ("sinusoidal", "learned", "rotary", "none"), message: "nlpict: invalid transformer position method")
  // Reuse the detailed block's validation for head and dimension options.
  let validated = transformer-block-scene(norm: norm, normalization: normalization, heads: heads, kv-heads: kv-heads, model-size: model-size, ff-size: ff-size)
  let nodes = ()
  let edges = ()
  let towers = if kind == "encoder-decoder" { ("encoder", "decoder") }
    else { (if kind == "encoder-only" { "encoder" } else { "decoder" },) }
  for (lane, tower) in towers.enumerate() {
    let x = lane * 9
    let id = tower
    let count = if tower == "encoder" { encoder-layers } else { decoder-layers }
    let input = if tower == "encoder" { [Source tokens] } else if kind == "encoder-decoder" { [Targets shifted right] } else { [Prompt / previous tokens] }
    nodes += (
      node(id + "/tokens", role: "token-block", input, at: (x, 0), shape: "rect", size: (4, 0.8), tags: (tower, "inputs")),
      node(id + "/embedding", role: "embedding", if norm == "post" and position == "sinusoidal" { $sqrt(d_"model") E$ } else { [Token embeddings] },
        at: (x, 1.6), shape: "rect", size: (4, 0.8), tags: (tower, "embeddings")),
      node(id + "/stack", role: "transformer-stack", if tower == "encoder" { [Encoder block \ #count layers] }
        else if kind == "encoder-decoder" { [Decoder block \ #count layers · cross-attention] }
        else { [Causal decoder block \ #count layers] }, at: (x, 5.2), shape: "rect", size: (4.5, 1.7), tags: (tower, "stack", "attention")),
      node(id + "/dimensions", $n times #model-size$, at: (x, 6.5), shape: "none", tags: (tower,)),
    )
    edges += (transition(id + "/tokens", id + "/embedding", tags: (tower, "embeddings")),)
    let previous = id + "/embedding"
    if position in ("sinusoidal", "learned") {
      nodes += (
        node(id + "/add-position", role: "operator", $+$, at: (x, 3.2), size: (0.65, 0.65), tags: (tower, "positions")),
        node(id + "/position", role: "embedding", if position == "learned" { [Learned positions] } else { [Sinusoidal positions] },
          at: (x - 3.1, 3.2), shape: "rect", size: (2.7, 0.8), tags: (tower, "positions")),
      )
      edges += (transition(previous, id + "/add-position", tags: (tower, "positions")),
        transition(id + "/position", id + "/add-position", tags: (tower, "positions")))
      previous = id + "/add-position"
    } else if position == "rotary" {
      nodes.push(node(id + "/position", role: "embedding", [RoPE on Q/K \ inside each attention layer], at: (x - 3.7, 3.2), shape: "none", tags: (tower, "positions")))
    }
    edges.push(transition(previous, id + "/stack", tags: (tower, "stack")))
    previous = id + "/stack"
    if norm == "pre" {
      nodes.push(node(id + "/final-norm", role: "normalization", if normalization == "layer" { [Final LayerNorm] } else { [Final RMSNorm] },
        at: (x, 7.7), shape: "rect", size: (4, 0.7), tags: (tower, "normalization")))
      edges.push(transition(previous, id + "/final-norm", tags: (tower, "normalization")))
      previous = id + "/final-norm"
    }
    if tower == "encoder" {
      nodes.push(node("memory", role: "hidden-state", $H_"enc"$, at: (x, 9.3), shape: "none", tags: ("encoder", "memory")))
      edges.push(transition(previous, "memory", tags: ("encoder", "memory")))
    } else {
      nodes += (
        node("lm-head", role: "projection", [Vocabulary projection], at: (x, 9.3), shape: "rect", size: (4, 0.8), tags: ("decoder", "lm-head")),
        node("softmax", role: "normalization", [Softmax], at: (x, 10.9), shape: "rect", size: (4, 0.8), tags: ("decoder", "lm-head")),
        node("predictions", [Next-token probabilities], at: (x, 12.5), shape: "none", tags: ("decoder", "lm-head")),
      )
      edges += (transition(previous, "lm-head", tags: ("decoder", "lm-head")),
        transition("lm-head", "softmax", tags: ("decoder", "lm-head")), transition("softmax", "predictions", tags: ("decoder", "lm-head")))
    }
  }
  if kind == "encoder-decoder" {
    edges.push(transition("memory", "decoder/stack", body: $K,V$, via: ((4.6, 9.3), (4.6, 5.2)),
      label-offset: (0.7, 0), label-gap: 3pt, tags: ("cross-attention", "memory")))
  }
  nodes.push(node("configuration", $#heads "heads" quad d_"model" = #model-size quad d_"ff" = #ff-size$,
    shape: "none", at: ((towers.len() - 1) * 4.5, -1.4)))
  scene(nodes: nodes, edges: edges)
}

#let transformer(kind: "encoder-decoder", encoder-layers: 6, decoder-layers: 6, model-size: 512,
  heads: 8, kv-heads: auto, ff-size: 2048, norm: "post", normalization: "layer", position: "sinusoidal", ..style) = {
  render(transformer-scene(kind: kind, encoder-layers: encoder-layers, decoder-layers: decoder-layers, model-size: model-size,
    heads: heads, kv-heads: kv-heads, ff-size: ff-size, norm: norm, normalization: normalization, position: position), ..style)
}

#let feed-forward-scene(model-size: 512, hidden-size: 2048, activation: "relu", gated: false) = {
  assert(positive-integer(model-size) and positive-integer(hidden-size), message: "nlpict: feed-forward dimensions must be positive")
  assert(activation in ("relu", "gelu", "silu"), message: "nlpict: activation must be relu, gelu, or silu")
  let nodes = (
    node("inputs", $X in RR^(n times #model-size)$, shape: "none", at: (0, 0)),
    node("expand", role: "projection", $X W_1+b_1$, shape: "rect", size: (2.4, 0.9), at: (3.7, 0)),
    node("activation", role: "activation", [#activation], shape: "rect", size: (2, 0.9), at: (7, if gated { -2.2 } else { 0 })),
    node("project", role: "projection", $H W_2+b_2$, shape: "rect", size: (2.4, 0.9), at: (if gated { 13 } else { 10.3 }, 0)),
    node("result", $Y in RR^(n times #model-size)$, shape: "none", at: (if gated { 17 } else { 14 }, 0)),
    node("hidden-size", $d_"ff" = #hidden-size$, shape: "none", at: (5.3, 1.3)),
    node("shared", [The same weights are applied independently at every token position.], shape: "none", at: (7, -3.8)),
  )
  let edges = (transition("inputs", "expand"), transition("project", "result"))
  if gated {
    nodes += (node("gate", role: "gate", $G=X W_g+b_g$, shape: "rect", size: (2.4, 0.9), at: (3.7, -2.2), tags: ("gate",)),
      node("product", role: "operator", $times$, at: (9.5, 0), size: (0.65, 0.65), tags: ("gate",)))
    edges += (transition("inputs", "gate", tags: ("gate",)), transition("gate", "activation", tags: ("gate",)),
      transition("activation", "product", via: ((9.5, -2.2),), tags: ("gate",)),
      transition("expand", "product"), transition("product", "project"))
  } else { edges += (transition("expand", "activation"), transition("activation", "project")) }
  scene(nodes: nodes, edges: edges)
}

#let feed-forward(model-size: 512, hidden-size: 2048, activation: "relu", gated: false, ..style) = {
  render(feed-forward-scene(model-size: model-size, hidden-size: hidden-size, activation: activation, gated: gated), ..style)
}

#let residual-scene(body: $F(X)$) = scene(nodes: (
  node("inputs", $X$, shape: "none", at: (0, 0)), anchor("branch", (1.5, 0)),
  node("sublayer", role: "feed-forward", body, shape: "rect", at: (4, 0), size: (3, 1)),
  node("add", role: "operator", $+$, at: (7, 0), size: (0.65, 0.65), tags: ("residual",)),
  node("result", $X+F(X)$, shape: "none", at: (9, 0)),
), edges: (
  transition("inputs", "branch", arrow: false), transition("branch", "sublayer"), transition("sublayer", "add"),
  transition("branch", "add", body: $X$, via: ((1.5, 2), (7, 2)), label-gap: 3pt, tags: ("residual",)),
  transition("add", "result"),
))

#let residual-connection(body: $F(X)$, ..style) = render(residual-scene(body: body), ..style)

#let transformer-block-calculation-scene(inputs, heads, output-weights, w1, w2, configuration: (:), digits: 3) = {
  assert(type(configuration) == dictionary, message: "nlpict: block configuration must be a dictionary")
  let data = transformer-block-data(inputs, heads, output-weights, w1, w2, ..configuration)
  let rows = (("attention", data.self-attention),)
  if data.cross-attention != none { rows += (("cross-attention", data.cross-attention),) }
  rows += (("feed-forward", data.feed-forward),)
  let width = inputs.first().len() * 0.9
  let result = scene()
  for (i, (name, row)) in rows.enumerate() {
    let top = -i * (inputs.len() * 0.65 + 3.6)
    let input-panel = panel(row.input, name + "/inputs", at: (0, top), label: [#name input], digits: digits)
    if i > 0 { input-panel = tagged(input-panel, ("answers",)) }
    result = combine(result,
      input-panel,
      tagged(panel(row.update.result, name + "/update", at: (width + 3, top),
        label: if data.norm == "pre" { [Sublayer(Norm(X))] } else { [Sublayer(X)] }, digits: digits), ("answers", name)),
      tagged(panel(row.result, name + "/result", at: (2 * (width + 3), top),
        label: if data.norm == "pre" { $X+F(op("Norm")(X))$ } else { $op("Norm")(X+F(X))$ }, digits: digits), ("answers", name)))
    result.edges += (transition(name + "/inputs/out", name + "/update/in", tags: (name,)),
      transition(name + "/update/out", name + "/result/in", tags: (name,)))
  }
  (..result, data: data)
}

#let transformer-block-calculation(inputs, heads, output-weights, w1, w2, configuration: (:), digits: 3, ..style) = {
  render(transformer-block-calculation-scene(inputs, heads, output-weights, w1, w2, configuration: configuration, digits: digits), ..style)
}
