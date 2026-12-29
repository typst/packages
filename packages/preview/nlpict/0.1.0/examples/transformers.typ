#import "@preview/nlpict:0.1.0": *
#set text(font: "Helvetica")
#set page(width: auto, height: auto, margin: 1cm)
= Transformer Overview
#transformer(highlight: "cross-attention")

#pagebreak()
= Transformer Encoder
#transformer(kind: "encoder-only", position: "learned", unit: 8mm)

#pagebreak()
= Transformer Decoder Only
#transformer(kind: "decoder-only", norm: "pre",
  normalization: "rms", position: "rotary", unit: 8mm)

#pagebreak()
= Block Post
#transformer-block(kind: "encoder", norm: "post",
  highlight: "residual", unit: 8mm)

#pagebreak()
= Block Pre
#transformer-block(kind: "decoder-only", norm: "pre",
  normalization: "rms", activation: "swiglu", unit: 8mm)

#pagebreak()
= Block Decoder
#transformer-block(kind: "decoder", norm: "post",
  highlight: "cross-attention", unit: 9mm)

#pagebreak()
= Multi Head
#multi-head-attention(heads: 4, kv-heads: 2,
  model-size: 8, highlight: "kv-group/0", unit: 9mm)

#pagebreak()
= Multi Head Numeric
#let a = (wq: ((1,), (0,)), wk: ((1,), (0,)), wv: ((1,), (0,)))
#let b = (wq: ((0,), (1,)), wk: ((0,), (1,)), wv: ((0,), (1,)))
#multi-head-calculation(((1, 0), (0, 1)), (a, b),
  ((1, 0), (0, 1)), highlight: "head/0")

#pagebreak()
= Attention Matrix
#attention-matrix(
  ((1, 0), (0, 1)),  // Q
  ((1, 0), (0, 1)),  // K
  ((2, 0), (0, 2)),  // V
  causal: true, highlight: "query/1",
)

#pagebreak()
= Causal Mask
#attention-mask(3, kind: "causal", highlight: "blocked")

#pagebreak()
= Padding Mask
#attention-mask(3, kind: "padding",
  valid-length: 2, highlight: "blocked")

#pagebreak()
= Prefix Mask
#attention-mask(4, kind: "prefix",
  prefix-length: 2, highlight: "allowed")

#pagebreak()
= Positions
#positional-encoding(("the", "cat"), dimensions: 2,
  embeddings: ((1, 0), (0, 1)), highlight: "positions")

#pagebreak()
= Positions Learned
#positional-encoding(("the", "cat"), dimensions: 2,
  embeddings: ((1, 0), (0, 1)), method: "learned",
  position-values: ((0.1, -0.2), (0.3, 0.1)))

#pagebreak()
= Rope
#rotary-encoding(((1, 0), (1, 0), (1, 0)),
  positions: (0, 1, 2), highlight: "result")

#pagebreak()
= Ffn
#feed-forward(model-size: 512, hidden-size: 2048)

#pagebreak()
= Swiglu
#feed-forward(model-size: 512, hidden-size: 1360,
  activation: "silu", gated: true, highlight: "gate")

#pagebreak()
= Ffn Numeric
#feed-forward-calculation(((1, -2),),
  ((1, 2, -1), (0, 1, 1)),
  ((1, 0), (0, 1), (1, 1)),
  b1: (0, 1, 2), b2: (2, -1), highlight: "hidden")

#pagebreak()
= Layer Norm
#normalization(((1, 3), (2, 2)), kind: "layer",
  gain: (2, 1), bias: (0, 0.5), highlight: "normalized")

#pagebreak()
= Rms Norm
#normalization(((1, 3), (2, 2)), kind: "rms",
  highlight: "result")

#pagebreak()
= Block Numeric
#let a = (wq: ((1,), (0,)), wk: ((1,), (0,)), wv: ((1,), (0,)))
#let b = (wq: ((0,), (1,)), wk: ((0,), (1,)), wv: ((0,), (1,)))
#let id = ((1, 0), (0, 1))
#transformer-block-calculation(((1, 3), (3, 1)), (a, b),
  id, id, id, configuration: (norm: "pre", causal: true),
  highlight: "attention")

#pagebreak()
= Teacher Forcing
#teacher-forcing(("the", "cat", "sat", "<eos>"))

#pagebreak()
= Generation
#autoregressive(("the", "cat"), ("sat", "down"),
  highlight: "feedback")

#pagebreak()
= Kv Prefill
#kv-cache(("the", "cat"), phase: "prefill",
  kv-heads: 2, head-size: 64, highlight: "new")

#pagebreak()
= Kv Decode
#kv-cache(("the", "cat"), phase: "decode",
  kv-heads: 2, head-size: 64, highlight: "cached")

#pagebreak()
= Lm Head
#language-model-head((1, 0),
  ((1, 0, -1), (0, 1, 1)), ("cat", "sat", "down"),
  target: "cat", highlight: "target")

#pagebreak()
= Residual
#residual-connection(highlight: "residual")

#pagebreak()
= Attention map
#let a = attention-matrix-data(((1, 0), (0, 1)),
  ((1, 0), (0, 1)), ((2, 0), (0, 2)), causal: true)
#attention-map(a.weights, mask: a.mask,
  query-tokens: ("the", "cat"), key-tokens: ("the", "cat"),
  highlight: "query/1")
