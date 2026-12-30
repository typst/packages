#import "core.typ": node, transition, scene, combine, render
#import "components.typ": vector, matrix-grid
#import "computations.typ": cbow-data, skip-gram-data, numeric-matrix

#let words(values) = type(values) == array and values.len() > 0 and values.all(x => type(x) == str and x != "")
#let check-output(vocabulary, weights) = {
  if weights == none {
    assert(vocabulary == none, message: "nlpict: vocabulary requires output-weights")
  } else {
    assert(words(vocabulary) and vocabulary.dedup().len() == vocabulary.len(),
      message: "nlpict: output vocabulary must contain unique words")
    assert(numeric-matrix(weights) and weights.first().len() == vocabulary.len(),
      message: "nlpict: output vocabulary size must match output weight columns")
  }
}

#let head(hidden-last, head-x, middle, data, weights, vocabulary, digits) = {
  let result = scene(nodes: (
    node("decoder", $op("softmax")(h W_"out")$, at: (head-x, middle),
      shape: "rect", size: (3.2, 0.9), role: "prediction"),
  ), edges: (transition(hidden-last, "decoder", id: "predict"),))
  if weights == none { return result }
  let w = 0.9
  let h = 0.65
  let weight-width = vocabulary.len() * w
  let weight-y = calc.max(2.5, middle + 2 + weights.len() * h)
  result = combine(result, matrix-grid(weights, id: "output-weights",
    at: (head-x - weight-width / 2, weight-y), cell-size: (w, h),
    column-labels: vocabulary, label: $W_"out"$, digits: digits))
  let last = "output-weights/row/" + str(weights.len() - 1) + "/col/" + str(calc.floor(vocabulary.len() / 2))
  result.edges.push(transition(last, "decoder", id: "decode-weights", tags: ("output-weights",)))
  let probability-x = head-x + 4.1
  let probability-top = middle + (vocabulary.len() - 1) * 0.95 / 2 + h / 2
  result = combine(result, vector(data.probabilities, id: "probabilities", at: (probability-x, probability-top),
    row-gap: 0.3, cell-size: (w, h), label: $p$, digits: digits))
  for (i, word) in vocabulary.enumerate() {
    let id = "probabilities/word/" + str(i)
    result.nodes.push(node(id, [#word], shape: "none", at: (probability-x - 1.05, probability-top - i * 0.95 - h / 2)))
    result.edges += (
      transition("decoder", id, id: "decode/" + str(i)),
      transition(id, "probabilities/" + str(i), id: "probability/" + str(i)),
    )
  }
  (..result, probability-x: probability-x, probability-top: probability-top)
}

#let cbow-scene(context-words, target, embeddings: none, pooling: "mean", output-weights: none,
  vocabulary: none, digits: 3) = {
  assert(words(context-words) and type(target) == str and target != "", message: "nlpict: CBOW needs context words and a target word")
  assert(pooling in ("mean", "sum"), message: "nlpict: CBOW pooling must be mean or sum")
  check-output(vocabulary, output-weights)
  assert(output-weights == none or embeddings != none, message: "nlpict: output weights require numeric context embeddings")
  let data = if embeddings == none { none } else { cbow-data(embeddings, pooling: pooling, output-weights: output-weights) }
  assert(embeddings == none or embeddings.len() == context-words.len(), message: "nlpict: one embedding per context word required")
  assert(vocabulary == none or target in vocabulary, message: "nlpict: CBOW target must occur in output vocabulary")
  let d = if data == none { 2 } else { data.hidden.len() }
  let width = if data == none { 2 } else { d * 0.9 }
  let middle = -(context-words.len() - 1) * 1.5 / 2 - 0.35
  let pool-x = 3 + width + 1.3
  let hidden-x = pool-x + 1.2
  let head-x = hidden-x + width + 2.3
  let result = scene(nodes: (
    node("context/title", [Context], shape: "none", at: (0.9, 0.7)),
    node("embeddings/title", [Shared input embeddings], shape: "none", at: (3 + width / 2, 1.3)),
    node("pool", if pooling == "mean" { $op("mean")$ } else { $sum$ },
      at: (pool-x, middle), role: "pooling", size: (1.1, 1.1)),
    node("pool/formula", if pooling == "mean" { $h = 1 / #(context-words.len()) sum_i e_(c_i)$ } else { $h = sum_i e_(c_i)$ },
      at: (pool-x + 1, -context-words.len() * 1.5 - 0.7), shape: "none"),
  ))
  let result = result
  for (i, word) in context-words.enumerate() {
    let y = -i * 1.5
    let group = "context/" + str(i)
    result.nodes.push(node(group, [#word], shape: "rect", size: (1.8, 0.7),
      at: (0.9, y - 0.35), role: "token"))
    let id = "embeddings/" + str(i)
    let part = if data == none {
      scene(nodes: (node(id + "/0", $e_(c_#i)$, at: (3 + width / 2, y - 0.35),
        shape: "rect", size: (width, 0.7), role: "representation"),))
    } else { vector(embeddings.at(i), id: id, at: (3, y), orientation: "row", cell-size: (0.9, 0.7), digits: digits) }
    let part = (..part, nodes: part.nodes.map(n => (..n, tags: (..n.tags, group))))
    result = combine(result, part)
    result.edges += (
      transition(group, id + "/0", id: "lookup/" + str(i), tags: (group,)),
      transition(id + "/" + str(if data == none { 0 } else { d - 1 }), "pool", id: "pool/" + str(i), tags: (group,)),
    )
  }
  if data == none {
    result.nodes.push(node("hidden/0", $h$, at: (hidden-x + width / 2, middle),
      shape: "rect", size: (width, 0.7), role: "representation"))
  } else {
    result = combine(result, vector(data.hidden, id: "hidden", at: (hidden-x, middle + 0.35),
      orientation: "row", cell-size: (0.9, 0.7), label: $h$, digits: digits))
  }
  result.edges.push(transition("pool", "hidden/0", id: "pooled"))
  let last = "hidden/" + str(if data == none { 0 } else { d - 1 })
  result = combine(result, head(last, head-x, middle, data, output-weights, vocabulary, digits))
  if vocabulary == none {
    result.nodes.push(node("target", [#target], at: (head-x + 4, middle), shape: "rect", size: (1.8, 0.7), role: "token"))
    result.edges.push(transition("decoder", "target", id: "target-edge"))
  } else {
    let index = vocabulary.position(word => word == target)
    result.nodes = result.nodes.map(n => if n.id in ("probabilities/" + str(index), "probabilities/word/" + str(index)) {
      (..n, tags: (..n.tags, "target"))
    } else { n })
  }
  (..result, data: data)
}

#let cbow(context-words, target, embeddings: none, pooling: "mean", output-weights: none, vocabulary: none, digits: 3, ..style) = {
  render(cbow-scene(context-words, target, embeddings: embeddings, pooling: pooling,
    output-weights: output-weights, vocabulary: vocabulary, digits: digits), ..style)
}

#let skip-gram-scene(center, context-words, embedding: none, output-weights: none, vocabulary: none, digits: 3) = {
  assert(type(center) == str and center != "" and words(context-words), message: "nlpict: skip-gram needs a center word and context words")
  check-output(vocabulary, output-weights)
  assert(output-weights == none or embedding != none, message: "nlpict: output weights require a numeric center embedding")
  assert(vocabulary == none or context-words.all(word => word in vocabulary), message: "nlpict: every context word must occur in output vocabulary")
  let data = if embedding == none { none } else { skip-gram-data(embedding, output-weights: output-weights) }
  let width = if data == none { 2 } else { embedding.len() * 0.9 }
  let middle = -(context-words.len() - 1) * 1.2 / 2 - 0.35
  let head-x = 3 + width + 2.3
  let result = scene(nodes: (
    node("center", [#center], at: (0.9, middle), shape: "rect", size: (1.8, 0.7), role: "token"),
    node("center/title", [Center word], at: (0.9, middle + 0.9), shape: "none"),
  ), edges: (transition("center", "hidden/0", id: "lookup"),))
  let result = result
  if data == none {
    result.nodes.push(node("hidden/0", $h = e_(w_t)$, at: (3 + width / 2, middle),
      shape: "rect", size: (width, 0.7), role: "representation"))
  } else {
    result = combine(result, vector(embedding, id: "hidden", at: (3, middle + 0.35),
      orientation: "row", cell-size: (0.9, 0.7), label: $h = e_(w_t)$, digits: digits))
  }
  let decoded = head("hidden/" + str(if data == none { 0 } else { embedding.len() - 1 }),
    head-x, middle, data, output-weights, vocabulary, digits)
  let target-x = if vocabulary == none { head-x + 4.5 } else { decoded.probability-x + 3.6 }
  result = combine(result, decoded)
  result.nodes.push(node("context/title", [Context targets], at: (target-x, 0.7), shape: "none"))
  for (i, word) in context-words.enumerate() {
    let group = "pair/" + str(i)
    let id = "context/" + str(i)
    result.nodes.push(node(id, [#word], at: (target-x, -i * 1.2 - 0.35),
      shape: "rect", size: (1.8, 0.7), role: "token", tags: (group,)))
    let from = if vocabulary == none { "decoder" } else { "probabilities/" + str(vocabulary.position(w => w == word)) }
    if vocabulary != none {
      let word-id = "probabilities/word/" + str(vocabulary.position(w => w == word))
      result.nodes = result.nodes.map(n => if n.id in (from, word-id) { (..n, tags: (..n.tags, group)) } else { n })
    }
    result.edges.push(transition(from, id, id: group, tags: (group,)))
  }
  result.nodes.push(node("objective", $sum_i log p(c_i | w_t)$,
    at: (head-x + 1, -context-words.len() * 1.2 - 0.8), shape: "none"))
  (..result, data: data)
}

#let skip-gram(center, context-words, embedding: none, output-weights: none, vocabulary: none, digits: 3, ..style) = {
  render(skip-gram-scene(center, context-words, embedding: embedding, output-weights: output-weights,
    vocabulary: vocabulary, digits: digits), ..style)
}
