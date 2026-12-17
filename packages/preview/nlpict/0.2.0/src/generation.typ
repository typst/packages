#import "core.typ": node, transition, enclosure, scene, combine, render
#import "components.typ": token-row
#import "text-data.typ": valid-tokens
#import "transformer-data.typ": positive-integer

#let teacher-forcing-scene(targets, bos: "<bos>") = {
  assert(valid-tokens(targets) and type(bos) == str and bos != "", message: "nlpict: teacher forcing needs target tokens and a BOS token")
  let inputs = (bos, ..targets.slice(0, -1))
  let upper = token-row(inputs, id: "inputs", at: (0, 0))
  let lower = token-row(targets, id: "targets", at: (0, -3.5))
  let center = upper.width / 2
  let nodes = (
    ..upper.nodes, ..lower.nodes,
    (..node("input-caption", [Decoder inputs: shift targets right by one], at: (center, 0.8), shape: "none"), width-span: (0, upper.width)),
    (..node("decoder", role: "transformer-stack", [Causal decoder · all positions in parallel], at: (center, -2.1), shape: "rect", size: (calc.max(5, upper.width), 1)), width-span: (0, upper.width)),
    (..node("target-caption", [Next-token targets · sum loss over unpadded positions], at: (center, -5.1), shape: "none"), width-span: (0, upper.width)),
  )
  let edges = ()
  for i in range(targets.len()) {
    edges += (transition("inputs/" + str(i), "decoder", tags: ("position/" + str(i),)),
      transition("decoder", "targets/" + str(i), tags: ("position/" + str(i), "loss")))
  }
  (..scene(nodes: nodes, edges: edges), data: (inputs: inputs, targets: targets))
}

#let teacher-forcing(targets, bos: "<bos>", ..style) = render(teacher-forcing-scene(targets, bos: bos), ..style)

#let autoregressive-scene(prompt, generated, strategy: "greedy") = {
  assert(valid-tokens(prompt) and valid-tokens(generated), message: "nlpict: generation needs prompt and generated token arrays")
  assert(strategy in ("greedy", "sampling", "beam"), message: "nlpict: strategy must be greedy, sampling, or beam")
  let width = (prompt.len() + generated.len() - 1) * 1.85 - 0.25
  let decoder-x = width + 3
  let output-x = decoder-x + 3
  let result = scene()
  for (i, token) in generated.enumerate() {
    let y = -i * 3
    let prefix = (..prompt, ..generated.slice(0, i))
    let row = token-row(prefix, id: "step/" + str(i) + "/prefix", at: (0, y))
    let decoder = "step/" + str(i) + "/decoder"
    let output = "step/" + str(i) + "/token"
    let last = "step/" + str(i) + "/prefix/" + str(prefix.len() - 1)
    result = combine(result, row)
    result.nodes += (
      node(decoder, role: "transformer-stack", [Causal decoder], at: (decoder-x, y - 0.35), shape: "rect", size: (2.5, 0.8), tags: ("step/" + str(i),)),
      node(output, role: "token-block", [#token], at: (output-x, y - 0.35), shape: "rect", size: (1.6, 0.8), tags: ("step/" + str(i), "generated")),
      node("step/" + str(i) + "/caption", [Step #(i + 1)], at: (-1.3, y - 0.35), shape: "none"),
    )
    result.edges += (transition(last, decoder, tags: ("step/" + str(i),)),
      transition(decoder, output, tags: ("step/" + str(i), "generated")))
    if i > 0 {
      result.edges += (transition("step/" + str(i - 1) + "/token", last,
        via: ((output-x + 1.5, y + 1.5), (row.width - 0.8, y + 1.5)),
        tags: ("feedback", "step/" + str(i))),)
    }
  }
  result.nodes.push(node("strategy", [#strategy decoding · each selected token extends the next prefix],
    shape: "none", at: ((output-x + 1.6) / 2, -generated.len() * 3 + 1)))
  (..result, data: (prompt: prompt, generated: generated, strategy: strategy))
}

#let autoregressive(prompt, generated, strategy: "greedy", ..style) = {
  render(autoregressive-scene(prompt, generated, strategy: strategy), ..style)
}

#let kv-cache-scene(tokens, phase: "decode", kv-heads: 2, head-size: 64, layer: 0) = {
  assert(valid-tokens(tokens), message: "nlpict: KV cache needs context tokens")
  assert(phase in ("prefill", "decode"), message: "nlpict: cache phase must be prefill or decode")
  assert(positive-integer(kv-heads) and positive-integer(head-size) and type(layer) == int and layer >= 0,
    message: "nlpict: invalid KV cache dimensions or layer")
  let decode = phase == "decode"
  let length = tokens.len()
  let total = length + if decode { 1 } else { 0 }
  let nodes = (
    node("inputs", role: "token-block", if decode { [Newest \ token only] } else { [Full prompt] }, at: (0, 0), shape: "rect", size: (2.5, 1), tags: ("new",)),
    node("query", role: "projection", if decode { $q_t$ } else { $Q_"prompt"$ }, at: (3.5, 1.4), shape: "rect", size: (2, 0.9), tags: ("query", "new")),
    node("new-key", role: "projection", if decode { $k_t$ } else { $K_"prompt"$ }, at: (3.5, 0), shape: "rect", size: (2, 0.9), tags: ("new",)),
    node("new-value", role: "projection", if decode { $v_t$ } else { $V_"prompt"$ }, at: (3.5, -1.4), shape: "rect", size: (2, 0.9), tags: ("new",)),
    (..node("cached-keys", role: "cache", $K_"past"$, at: (7, 1), shape: "rect", size: (2.4, 0.9), tags: ("cached",)), visible: decode),
    (..node("cached-values", role: "cache", $V_"past"$, at: (7, -2.7), shape: "rect", size: (2.4, 0.9), tags: ("cached",)), visible: decode),
    node("keys", role: "cache", if decode { $[K_"past"; k_t]$ } else { [Write K cache] }, at: (10.5, 0), shape: "rect", size: (2.5, 0.9), tags: ("append", "cached")),
    node("values", role: "cache", if decode { $[V_"past"; v_t]$ } else { [Write V cache] }, at: (10.5, -1.4), shape: "rect", size: (2.5, 0.9), tags: ("append", "cached")),
    node("attention", role: "attention", if decode { [One-query \ attention] } else { [Causal prompt \ attention] }, at: (14, -0.5), shape: "rect", size: (2.5, 1.2)),
    node("result", if decode { $z_t$ } else { $Z_"prompt"$ }, at: (17, -0.5), shape: "none"),
    node("layer", [Layer #layer · #phase], at: (7, 2.4), shape: "none"),
    node("shape", $K,V: (#kv-heads, #total, #head-size)$, at: (8, -3.7), shape: "none", tags: ("cached",)),
    node("note", if decode { [Reuse old K/V; append one new row. \ Past queries and outputs are not cached here.] }
      else { [Build one K/V cache per layer from the prompt. \ The following decode steps reuse it.] },
      at: (8, -4.8), shape: "none"),
  )
  let edges = (
    transition("inputs", "query", tags: ("new", "query")), transition("inputs", "new-key", tags: ("new",)),
    transition("inputs", "new-value", tags: ("new",)), transition("new-key", "keys", tags: ("new", "append")),
    transition("new-value", "values", tags: ("new", "append")),
    (..transition("cached-keys", "keys", tags: ("cached", "append")), visible: decode),
    (..transition("cached-values", "values", tags: ("cached", "append")), visible: decode),
    transition("query", "attention", via: ((3.5, 3.1), (14, 3.1)), tags: ("query",)),
    transition("keys", "attention", tags: ("cached",)), transition("values", "attention", tags: ("cached",)),
    transition("attention", "result"),
  )
  (..scene(nodes: nodes, edges: edges), data: (phase: phase, cache-shape: (kv-heads, total, head-size), layer: layer))
}

#let kv-cache(tokens, phase: "decode", kv-heads: 2, head-size: 64, layer: 0, ..style) = {
  render(kv-cache-scene(tokens, phase: phase, kv-heads: kv-heads, head-size: head-size, layer: layer), ..style)
}
