#import "core.typ": numeric
#import "computations.typ": numeric-vector, numeric-matrix, matrix-product, attention-data

#let positive-integer(x) = type(x) == int and x > 0
#let finite-positive(x) = numeric(x) and x > 0 and x < calc.inf
#let affine(inputs, weights, bias: none) = {
  let output = matrix-product(inputs, weights)
  let width = output.first().len()
  let bias = if bias == none { (0,) * width } else { bias }
  assert(numeric-vector(bias) and bias.len() == width, message: "nlpict: affine bias must match output width")
  let result = output.map(row => row.zip(bias).map(((x, b)) => x + b))
  assert(numeric-matrix(result), message: "nlpict: affine result overflowed")
  result
}

// True means blocked. Padding masks keys, not queries; padded loss positions
// must be excluded separately. Prefix positions attend bidirectionally.
#let mask-data(length, kind: "causal", valid-length: auto, prefix-length: 0) = {
  assert(positive-integer(length), message: "nlpict: mask length must be a positive integer")
  assert(kind in ("causal", "padding", "prefix"), message: "nlpict: mask kind must be causal, padding, or prefix")
  let valid = if valid-length == auto { length } else { valid-length }
  assert(positive-integer(valid) and valid <= length, message: "nlpict: valid-length must be between one and mask length")
  assert(type(prefix-length) == int and 0 <= prefix-length and prefix-length <= valid,
    message: "nlpict: prefix-length must be a valid zero-based length")
  range(length).map(i => range(length).map(j => j >= valid or
    (kind != "padding" and j > i and not (kind == "prefix" and i < prefix-length and j < prefix-length))))
}

#let attention-matrix-data(queries, keys, values, causal: false, key-mask: (), mask: none, scale: auto) = {
  assert(numeric-matrix(queries) and numeric-matrix(keys) and numeric-matrix(values),
    message: "nlpict: attention matrices must be finite rectangular numeric matrices")
  assert(type(causal) == bool, message: "nlpict: causal must be a boolean")
  assert(not causal or queries.len() == keys.len(), message: "nlpict: causal attention needs equal query and key lengths")
  assert(mask == none or (type(mask) == array and mask.len() == queries.len()
    and mask.all(row => type(row) == array and row.len() == keys.len() and row.all(x => type(x) == bool))),
    message: "nlpict: attention mask must be a query-by-key boolean matrix")
  let blocked = range(queries.len()).map(i => range(keys.len()).filter(j =>
    (causal and j > i) or (mask != none and mask.at(i).at(j))))
  let rows = queries.enumerate().map(((i, q)) => attention-data(q, keys, values,
    mask: (..key-mask, ..blocked.at(i)).dedup(), scale: scale))
  (queries: queries, keys: keys, values: values, scores: rows.map(r => r.scores),
    weights: rows.map(r => r.weights), result: rows.map(r => r.result),
    mask: rows.map(r => r.scores.map(s => s == -calc.inf)), scale: rows.first().scale)
}

// A head is (wq: ..., wk: ..., wv: ...). Reuse wk/wv to express shared KV
// projections in multi-query or grouped-query attention.
#let multi-head-data(inputs, heads, output-weights, memory: none, causal: false, key-mask: (), mask: none) = {
  assert(numeric-matrix(inputs), message: "nlpict: multi-head inputs must be a finite numeric matrix")
  assert(type(heads) == array and heads.len() > 0 and heads.all(h => type(h) == dictionary
    and ("wq", "wk", "wv").all(k => k in h)), message: "nlpict: each head needs wq, wk, and wv matrices")
  let source = if memory == none { inputs } else { memory }
  assert(numeric-matrix(source), message: "nlpict: cross-attention memory must be a finite numeric matrix")
  let parts = heads.map(h => attention-matrix-data(matrix-product(inputs, h.wq),
    matrix-product(source, h.wk), matrix-product(source, h.wv), causal: causal, key-mask: key-mask, mask: mask))
  let joined = range(inputs.len()).map(i => parts.map(h => h.result.at(i)).flatten())
  (heads: parts, concatenated: joined, result: matrix-product(joined, output-weights),
    inputs: inputs, memory: source, output-weights: output-weights)
}

#let positional-data(length, dimensions, base: 10000, offset: 0) = {
  assert(positive-integer(length) and positive-integer(dimensions), message: "nlpict: position length and dimensions must be positive integers")
  assert(finite-positive(base), message: "nlpict: position base must be finite and positive")
  assert(type(offset) == int and offset >= 0, message: "nlpict: position offset must be a nonnegative integer")
  let positions = range(offset, offset + length)
  let result = positions.map(p => range(dimensions).map(i => {
    let angle = p / calc.pow(base, 2 * calc.floor(i / 2) / dimensions)
    if calc.rem(i, 2) == 0 { calc.sin(angle) } else { calc.cos(angle) }
  }))
  (positions: positions, result: result, base: base, dimensions: dimensions)
}

// Adjacent pairs follow the RoFormer paper. Halves pairs coordinate i with
// i+d/2, matching the alternative storage layout used by many decoder models.
#let rotary-data(inputs, positions: auto, base: 10000, pairing: "adjacent") = {
  assert(numeric-matrix(inputs) and calc.rem(inputs.first().len(), 2) == 0,
    message: "nlpict: rotary inputs need a finite matrix with even width")
  assert(pairing in ("adjacent", "halves"), message: "nlpict: rotary pairing must be adjacent or halves")
  assert(finite-positive(base), message: "nlpict: rotary base must be finite and positive")
  let positions = if positions == auto { range(inputs.len()) } else { positions }
  assert(type(positions) == array and positions.len() == inputs.len() and positions.all(p => numeric(p) and calc.abs(p) < calc.inf),
    message: "nlpict: rotary needs one finite position per input row")
  let d = inputs.first().len()
  let pairs = int(d / 2)
  let angles = positions.map(p => range(pairs).map(i => p / calc.pow(base, 2 * i / d)))
  let result = inputs.enumerate().map(((r, row)) => {
    let output = row
    for i in range(pairs) {
      let a = if pairing == "adjacent" { 2 * i } else { i }
      let b = if pairing == "adjacent" { 2 * i + 1 } else { i + pairs }
      let theta = angles.at(r).at(i)
      output.at(a) = row.at(a) * calc.cos(theta) - row.at(b) * calc.sin(theta)
      output.at(b) = row.at(a) * calc.sin(theta) + row.at(b) * calc.cos(theta)
    }
    output
  })
  assert(numeric-matrix(result), message: "nlpict: rotary result overflowed")
  (inputs: inputs, positions: positions, angles: angles, result: result, pairing: pairing, base: base)
}

#let normalization-data(inputs, kind: "layer", gain: none, bias: none, epsilon: 0.00001) = {
  assert(numeric-matrix(inputs), message: "nlpict: normalization inputs must be a finite numeric matrix")
  assert(kind in ("layer", "rms"), message: "nlpict: normalization kind must be layer or rms")
  assert(finite-positive(epsilon), message: "nlpict: normalization epsilon must be finite and positive")
  let d = inputs.first().len()
  let gain = if gain == none { (1,) * d } else { gain }
  let bias = if bias == none { (0,) * d } else { bias }
  assert(numeric-vector(gain) and numeric-vector(bias) and gain.len() == d and bias.len() == d,
    message: "nlpict: normalization gain and bias must match feature width")
  let means = inputs.map(row => if kind == "layer" { row.sum() / d } else { 0 })
  let variances = inputs.enumerate().map(((i, row)) => row.map(x => calc.pow(x - means.at(i), 2)).sum() / d)
  let denominators = variances.map(v => calc.sqrt(v + epsilon))
  assert(means.all(x => calc.abs(x) < calc.inf) and variances.all(x => calc.abs(x) < calc.inf)
    and denominators.all(finite-positive), message: "nlpict: normalization statistics overflowed")
  let normalized = inputs.enumerate().map(((i, row)) => row.map(x => (x - means.at(i)) / denominators.at(i)))
  let result = normalized.map(row => row.enumerate().map(((j, x)) => x * gain.at(j) + bias.at(j)))
  assert(numeric-matrix(result), message: "nlpict: normalization result overflowed")
  (inputs: inputs, kind: kind, means: means, variances: variances, denominators: denominators,
    normalized: normalized, gain: gain, bias: bias, epsilon: epsilon, result: result)
}

#let activation-value(x, kind) = {
  if kind == "relu" { return calc.max(0, x) }
  if kind == "gelu" { return 0.5 * x * (1 + calc.tanh(calc.sqrt(2 / calc.pi) * (x + 0.044715 * x * x * x))) }
  let sigmoid = if x >= 0 { 1 / (1 + calc.exp(-x)) } else { let e = calc.exp(x); e / (1 + e) }
  x * sigmoid
}

#let feed-forward-data(inputs, w1, w2, b1: none, b2: none, activation: "relu", gate-weights: none, gate-bias: none) = {
  assert(activation in ("relu", "gelu", "silu"), message: "nlpict: activation must be relu, gelu, or silu")
  assert(gate-weights != none or gate-bias == none, message: "nlpict: gate-bias requires gate-weights")
  let projected = affine(inputs, w1, bias: b1)
  let gate = if gate-weights == none { none } else { affine(inputs, gate-weights, bias: gate-bias) }
  assert(gate == none or gate.first().len() == projected.first().len(), message: "nlpict: feed-forward gate width must match hidden width")
  let activated = (if gate == none { projected } else { gate }).map(row => row.map(x => activation-value(x, activation)))
  let hidden = if gate == none { activated } else {
    projected.zip(activated).map(((row, act)) => row.zip(act).map(((a, b)) => a * b))
  }
  (inputs: inputs, projected: projected, gate: gate, activated: activated, hidden: hidden,
    result: affine(hidden, w2, bias: b2), activation: activation,
    input-bias: if b1 == none { (0,) * projected.first().len() } else { b1 },
    output-bias: if b2 == none { (0,) * w2.first().len() } else { b2 },
    gate-bias: if gate == none { none } else if gate-bias == none { (0,) * gate.first().len() } else { gate-bias })
}

#let residual-data(inputs, updates) = {
  assert(numeric-matrix(inputs) and numeric-matrix(updates) and inputs.len() == updates.len()
    and inputs.first().len() == updates.first().len(), message: "nlpict: residual arrays must have identical finite shapes")
  let result = inputs.zip(updates).map(((a, b)) => a.zip(b).map(((x, y)) => x + y))
  assert(numeric-matrix(result), message: "nlpict: residual result overflowed")
  (inputs: inputs, updates: updates, result: result)
}

// A deterministic evaluation-mode block: dropout is deliberately omitted.
// Decoder blocks add cross-attention when cross-heads and memory are supplied.
#let transformer-block-data(inputs, heads, output-weights, w1, w2, norm: "pre", normalization: "layer",
  normalizations: (), epsilon: 0.00001, causal: false, key-mask: (),
  memory: none, cross-heads: none, cross-output-weights: none, memory-mask: (),
  b1: none, b2: none, activation: "relu", gate-weights: none, gate-bias: none) = {
  assert(norm in ("pre", "post"), message: "nlpict: block norm must be pre or post")
  assert((cross-heads == none and cross-output-weights == none) or
    (cross-heads != none and cross-output-weights != none and memory != none),
    message: "nlpict: decoder cross-attention requires memory, cross-heads, and cross-output-weights")
  let count = if cross-heads == none { 2 } else { 3 }
  assert(type(normalizations) == array and (normalizations.len() == 0 or normalizations.len() == count)
    and normalizations.all(n => type(n) == dictionary), message: "nlpict: one normalization record per sublayer required")
  let sublayer(value, run, index) = {
    let options = if normalizations.len() == 0 { (:) } else { normalizations.at(index) }
    let before = if norm == "pre" { normalization-data(value, kind: normalization, epsilon: epsilon, ..options) } else { none }
    let update = run(if before == none { value } else { before.result })
    let residual = residual-data(value, update.result)
    let after = if norm == "post" { normalization-data(residual.result, kind: normalization, epsilon: epsilon, ..options) } else { none }
    (input: value, update: update, residual: residual, normalization: if before == none { after } else { before },
      result: if after == none { residual.result } else { after.result })
  }
  let self-attention = sublayer(inputs, x => multi-head-data(x, heads, output-weights, causal: causal, key-mask: key-mask), 0)
  let cross = if cross-heads == none { none } else { sublayer(self-attention.result,
    x => multi-head-data(x, cross-heads, cross-output-weights, memory: memory, key-mask: memory-mask), 1) }
  let feed-forward = sublayer(if cross == none { self-attention.result } else { cross.result },
    x => feed-forward-data(x, w1, w2, b1: b1, b2: b2, activation: activation, gate-weights: gate-weights, gate-bias: gate-bias), count - 1)
  (self-attention: self-attention, cross-attention: cross, feed-forward: feed-forward, result: feed-forward.result, norm: norm)
}

#let language-model-data(hidden, weights, bias: none, target: none) = {
  assert(numeric-vector(hidden), message: "nlpict: language-model hidden state must be a finite vector")
  let logits = affine((hidden,), weights, bias: bias).first()
  let maximum = calc.max(..logits)
  let exponents = logits.map(x => calc.exp(x - maximum))
  let log-total = calc.ln(exponents.sum())
  assert(target == none or (type(target) == int and target >= 0 and target < logits.len()),
    message: "nlpict: language-model target must be a valid vocabulary index")
  (hidden: hidden, logits: logits, probabilities: exponents.map(x => x / exponents.sum()), target: target,
    prediction: logits.position(x => x == maximum), loss: if target == none { none } else { maximum - logits.at(target) + log-total })
}
