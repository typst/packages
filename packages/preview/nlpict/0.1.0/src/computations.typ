#import "core.typ": numeric

#let numeric-vector(values) = (
  type(values) == array and values.len() > 0
  and values.all(x => numeric(x) and calc.abs(x) < calc.inf)
)

#let numeric-matrix(values) = (
  type(values) == array and values.len() > 0
  and values.all(numeric-vector) and values.all(row => row.len() == values.first().len())
)

#let embedding-data(vocabulary, embeddings, token) = {
  assert(type(vocabulary) == array and vocabulary.len() > 0 and vocabulary.all(t => type(t) == str),
    message: "nlpict: vocabulary must be a nonempty string array")
  assert(vocabulary.dedup().len() == vocabulary.len(), message: "nlpict: vocabulary entries must be unique")
  assert(numeric-matrix(embeddings) and embeddings.len() == vocabulary.len(),
    message: "nlpict: embeddings must have one equal-length numeric row per vocabulary entry")
  assert(token in vocabulary, message: "nlpict: token is not in the vocabulary")
  let index = vocabulary.position(t => t == token)
  (index: index, one-hot: range(vocabulary.len()).map(i => if i == index { 1 } else { 0 }),
    result: embeddings.at(index), rows: vocabulary.len(), dimensions: embeddings.first().len())
}

#let attention-data(query, keys, values, mask: (), scale: auto) = {
  assert(numeric-vector(query), message: "nlpict: query must be a finite numeric vector")
  assert(numeric-matrix(keys) and keys.first().len() == query.len(),
    message: "nlpict: key dimensions must match query")
  assert(numeric-matrix(values) and values.len() == keys.len(),
    message: "nlpict: one equal-length numeric value vector per key required")
  assert(type(mask) == array and mask.all(i => type(i) == int and i >= 0 and i < keys.len()),
    message: "nlpict: mask must contain valid zero-based key indices")
  assert(mask.dedup().len() < keys.len(), message: "nlpict: attention cannot mask every key")
  let factor = if scale == auto { 1 / calc.sqrt(query.len()) } else { scale }
  assert(numeric(factor) and factor > 0 and factor < calc.inf,
    message: "nlpict: attention scale must be finite and positive")
  let scores = keys.map(key => query.zip(key).map(((q, k)) => q * k).sum() * factor)
  assert(scores.all(s => calc.abs(s) < calc.inf), message: "nlpict: attention scores overflowed")
  let allowed = scores.enumerate().filter(((i, score)) => i not in mask).map(((i, score)) => score)
  let maximum = calc.max(..allowed)
  let exponentials = scores.enumerate().map(((i, s)) => if i in mask { 0 } else { calc.exp(s - maximum) })
  let total = exponentials.sum()
  let weights = exponentials.map(e => e / total)
  let contributions = values.enumerate().map(((i, value)) => value.map(v => weights.at(i) * v))
  let result = range(values.first().len()).map(d => contributions.map(row => row.at(d)).sum())
  assert(result.all(x => calc.abs(x) < calc.inf), message: "nlpict: attention result overflowed")
  (scores: scores.enumerate().map(((i, s)) => if i in mask { -calc.inf } else { s }),
    weights: weights, contributions: contributions, result: result, scale: factor)
}

// Row-vector convention throughout: X[n,d] W[d,p] -> Y[n,p].
#let matrix-product(left, right) = {
  assert(numeric-matrix(left) and numeric-matrix(right),
    message: "nlpict: matrix multiplication requires finite rectangular numeric matrices")
  assert(left.first().len() == right.len(), message: "nlpict: matrix multiplication dimensions do not match")
  let result = left.map(row => range(right.first().len()).map(c =>
    row.enumerate().map(((k, value)) => value * right.at(k).at(c)).sum()))
  assert(result.all(row => row.all(x => calc.abs(x) < calc.inf)),
    message: "nlpict: matrix multiplication overflowed")
  result
}

#let word2vec-output(hidden, output-weights) = {
  if output-weights == none { return (hidden: hidden, logits: none, probabilities: none) }
  assert(numeric-matrix(output-weights) and output-weights.len() == hidden.len(),
    message: "nlpict: output weights must have shape [embedding dimension][vocabulary size]")
  let logits = matrix-product((hidden,), output-weights).first()
  let maximum = calc.max(..logits)
  let exponentials = logits.map(x => calc.exp(x - maximum))
  let total = exponentials.sum()
  (hidden: hidden, logits: logits, probabilities: exponentials.map(x => x / total))
}

#let cbow-data(embeddings, pooling: "mean", output-weights: none) = {
  assert(numeric-matrix(embeddings), message: "nlpict: CBOW needs equal-length finite numeric context embeddings")
  assert(pooling in ("mean", "sum"), message: "nlpict: CBOW pooling must be mean or sum")
  let divisor = if pooling == "mean" { embeddings.len() } else { 1 }
  let hidden = range(embeddings.first().len()).map(d => embeddings.map(row => row.at(d) / divisor).sum())
  assert(hidden.all(x => calc.abs(x) < calc.inf), message: "nlpict: CBOW pooling overflowed")
  (..word2vec-output(hidden, output-weights), pooling: pooling, count: embeddings.len())
}

#let skip-gram-data(embedding, output-weights: none) = {
  assert(numeric-vector(embedding), message: "nlpict: skip-gram needs a finite numeric center embedding")
  word2vec-output(embedding, output-weights)
}

#let qkv-data(inputs, wq, wk, wv) = {
  assert(numeric-matrix(inputs), message: "nlpict: inputs must be a finite numeric token matrix")
  let d = inputs.first().len()
  assert((wq, wk, wv).all(w => numeric-matrix(w) and w.len() == d),
    message: "nlpict: each Q/K/V weight matrix must have one row per input dimension")
  assert(wq.first().len() == wk.first().len(), message: "nlpict: projected query and key dimensions must match")
  (queries: matrix-product(inputs, wq), keys: matrix-product(inputs, wk), values: matrix-product(inputs, wv),
    tokens: inputs.len(), input-dimensions: d, key-dimensions: wq.first().len(), value-dimensions: wv.first().len())
}
