#import "@preview/nlpict:0.2.0" as np
#let version = toml("../typst.toml").package.version
#let draw = np.themed(sys.inputs.at("theme", default: "minimal"))

#set document(
  title: "nlpict - Educational NLP diagrams in Typst",
  author: "Jan Michel",
  description: "An executable catalogue of NLP teaching diagrams, highlighting, exercises, and numerical calculations.",
)
#let accent = rgb("333333")
#let ink = rgb("333333")
#let muted = rgb("333333")
#set page(
  paper: "a4",
  margin: (left: 17mm, right: 17mm, top: 17mm, bottom: 18mm),
  header: context if counter(page).get().first() > 1 [
    #text(font: "Helvetica", size: 8pt, weight: "bold", fill: accent)[nlpict]
    #h(1fr)#text(size: 8pt, fill: muted)[Educational NLP diagrams in Typst]
  ],
  footer: context [
    #text(size: 8pt, fill: muted)[Catalogue · #version]
    #h(1fr)#text(
      size: 8pt,
      fill: muted,
    )[#counter(page).display(n => if n < 10 { "0" + str(n) } else { str(n) }) / #counter(page).final().first()]
  ],
)
#set text(font: "Helvetica", size: 10pt, fill: ink)
#set par(justify: false, leading: 0.45em, spacing: 0.7em)
#set heading(numbering: none)
#show heading.where(level: 1): set text(font: "Helvetica", size: 22pt, weight: "bold", fill: ink)
#show heading.where(level: 2): set text(font: "Helvetica", size: 12pt, weight: "bold", fill: ink)
#show raw: set text(font: "Helvetica", size: 8pt)
#set raw(tab-size: 2)

// Each displayed code sample is the exact source evaluated for its figure.
#let api = (
  node: np.node,
  anchor: np.anchor,
  state: np.state,
  transition: np.transition,
  enclosure: np.enclosure,
  diagram: draw.diagram,
  scene: np.scene,
  combine: np.combine,
  render: draw.render,
  token-row: np.token-row,
  vector: np.vector,
  matrix-grid: np.matrix-grid,
  tokenization: draw.tokenization,
  subword-tokenization: draw.subword-tokenization,
  span: np.span,
  span-annotations: draw.span-annotations,
  bio-tags: np.bio-tags,
  bio-spans: np.bio-spans,
  dependencies: draw.dependencies,
  embedding-lookup: draw.embedding-lookup,
  cbow: draw.cbow,
  skip-gram: draw.skip-gram,
  network: draw.network,
  recurrent: draw.recurrent,
  lstm-cell: draw.lstm-cell,
  gru-cell: draw.gru-cell,
  gru-calculation: draw.gru-calculation,
  qkv-projection: draw.qkv-projection,
  attention: draw.attention,
  attention-calculation: draw.attention-calculation,
  transformer: draw.transformer,
  transformer-block: draw.transformer-block,
  multi-head-attention: draw.multi-head-attention,
  multi-head-calculation: draw.multi-head-calculation,
  attention-matrix: draw.attention-matrix,
  attention-mask: draw.attention-mask,
  positional-encoding: draw.positional-encoding,
  rotary-encoding: draw.rotary-encoding,
  feed-forward: draw.feed-forward,
  feed-forward-calculation: draw.feed-forward-calculation,
  normalization: draw.normalization,
  transformer-block-calculation: draw.transformer-block-calculation,
  teacher-forcing: draw.teacher-forcing,
  autoregressive: draw.autoregressive,
  kv-cache: draw.kv-cache,
  language-model-head: draw.language-model-head,
  residual-connection: draw.residual-connection,
  attention-matrix-data: np.attention-matrix-data,
  attention-map: draw.attention-map,
)

#let code(source) = block(width: 100%, fill: rgb("f7f7f7"), radius: 3pt, inset: (x: 8pt, y: 6pt), raw(
  source,
  lang: "typst",
  block: true,
))

#let picture(key, height: 5cm) = {
  let source = read("examples/" + key + ".typ").trim()
  let drawing = eval(source, mode: "markup", scope: api)
  context layout(bounds => {
    let size = measure(drawing)
    let factor = calc.min(1, bounds.width / size.width, height / size.height)
    [#metadata((
      sample: key,
      scale: factor,
      font-size: 11 * factor,
      width: size.width * factor / 1cm,
      height: size.height * factor / 1cm,
    ))<catalogue-example>]
    block(width: bounds.width, align(center, scale(x: factor * 100%, y: factor * 100%, reflow: true, box(
      width: size.width,
      height: size.height,
      drawing,
    ))))
  })
}

#let example(key, height: 5cm, show-code: true) = block(breakable: false, {
  if show-code {
    code(read("examples/" + key + ".typ").trim())
    v(3pt)
  }
  picture(key, height: height)
  v(5pt)
})

#let note(body) = block(width: 100%, inset: (left: 8pt, top: 3pt, bottom: 3pt), stroke: (left: 2pt + accent), text(
  size: 9pt,
  fill: muted,
  body,
))

#let chapter(id, title, intro) = {
  pagebreak()
  [#heading(level: 1, title)#label(id)]
  intro
  v(4pt)
}

#heading(level: 1, text(size: 54pt, fill: accent)[nlpict]) <start>
#text(font: "Helvetica", size: 20pt)[Educational NLP diagrams in Typst]
#v(5pt)
#text(size: 9pt, fill: muted)[Executable catalogue · version #version · November 2026 · Jan Michel]

Write tokens, matrices, dependency heads, or layer sizes. The teaching helpers
place the diagram for you. Select the part to explain, reveal a calculation, or
leave answers blank for an exercise.

#example("quickstart", height: 8.4cm)

#heading(level: 2)[One visual language for teaching]
#grid(
  columns: (1fr, 1fr),
  column-gutter: 12pt,
  row-gutter: 6pt,
  [#link(<controls>)[Highlight, dim, blank, compose]], [#link(<text>)[Text and annotations]],
  [#link(<representations>)[Embeddings and Word2Vec]], [#link(<networks>)[Networks and recurrent cells]],
  [#link(<qkv>)[Q/K/V and attention]], [#link(<transformer-overview>)[Transformers and their components]],
  [#link(<generation>)[Training, generation, and caching]], [#link(<custom>)[Custom diagrams and data helpers]],
)
#v(8pt)
#note[Native Typst vectors, theme-controlled text and math typography, transparent annotations, and no
  external drawing dependency. Every figure in this catalogue is generated by its
  displayed code. Parameters and annotations are supplied by the author.]

#chapter("controls", "One teaching API", [
  The same selectors work across diagram families. Use an id, a component prefix,
  or a semantic group such as `reset-path` or `item/1`.
])
#grid(
  columns: (1fr, 1fr),
  column-gutter: 12pt,
  [#heading(level: 2)[Focus attention]
    #example("highlight", height: 3.3cm)],
  [#heading(level: 2)[Leave an answer blank]
    #example("blank", height: 3.3cm)],
)
#heading(level: 2)[Reusable components]
#example("pieces-components", height: 3.6cm)
#table(
  columns: (auto, 1fr),
  inset: (x: 6pt, y: 5pt),
  stroke: 0.4pt + rgb("d9dde0"),
  [*Option*], [*What changes*],
  [`highlight: "K/row/1"`], [Colour and outline of the selected row.],
  [`dim: true`], [Unselected parts fade while the selected part stays legible.],
  [`blank: "K/row/1"`], [Answer text disappears; borders and spacing stay in place.],
  [`highlight-color: rgb("c31f39")`], [One accent override, shared by nodes, labels, and arrows.],
  [`font`, `text-size`, `unit`], [Control diagram typography and geometry.],
  [`cell-padding: 1em`], [Increase the space around numeric values; the default is `0.75em` per side.],
)
#note[All indices are zero-based. `K/row/1/col/2` selects one matrix cell;
  `K/col/2` selects a column. Numerical vectors also expose `vector/entry/I`.
  Numeric columns grow to fit their values, including signs and decimal places.
  Highlights and blanks preserve the layout.]

#chapter("text", "Text becomes structure", [
  Show exactly where tokens came from, then align words with their subword pieces.
  Both figures are laid out from the supplied segmentation.
])
#heading(level: 2)[Character boundaries and source offsets]
#example("tokenization", height: 5.5cm)
#note[Offsets are half-open Unicode grapheme ranges. For normalized labels such as
  `##happy`, pass `offsets: ((0, 2), (2, 7))` explicitly. The helper checks source coverage.]
#heading(level: 2)[One word, several pieces]
#example("subwords", height: 5.5cm)
#note[`word/0` follows the word, its pieces, and their connections.
  Use `blank: "pieces"` to turn the same layout into an exercise.]

#chapter("annotations", "Spans, nested entities, and BIO", [
  Describe annotations as half-open token ranges. Brackets and BIO labels follow
  from those ranges; no token coordinates are needed.
])
#example("spans", height: 3.4cm)
#example("spans-exercise", height: 3.4cm)
#heading(level: 2)[Nested spans get separate lanes]
#example("nested", height: 3.2cm)
#note[A single BIO row cannot encode nested entities, so the helper omits it for
  overlapping spans. `bio-tags` and `bio-spans` convert flat annotations in both directions.]

#chapter("syntax", "Dependency structure from heads", [
  Supply one head and relation per token. The helper assigns connection points,
  keeps projective arcs nested, and finds space for their labels.
])
#example("dependencies", height: 7.6cm)
#note[`none` marks the single root. Arrows run from head to dependent.
  Non-projective crossings are preserved; invalid roots and cycles are rejected.]
#heading(level: 2)[One option creates a relation exercise]
#example("dependencies-exercise", height: 4.4cm)

#chapter("representations", "From words to representations", [
  Embedding lookup selects a row. CBOW combines context embeddings; skip-gram
  reuses one centre embedding to predict context words.
])
#heading(level: 2)[Select an embedding]
#example("embedding", height: 5.4cm)
#heading(level: 2)[Context predicts centre]
#example("cbow", height: 4.7cm)
#heading(level: 2)[Centre predicts context]
#example("skipgram", height: 4.5cm)
#note[Use `blank: "result/entry"` for embedding answers. The symbolic Word2Vec views
  need only words; provide numerical embeddings and an output matrix when needed.]

#chapter("word2vec", "Word2Vec with actual numbers", [
  The same helpers pool vectors, apply shared output weights, and calculate a
  full-softmax vocabulary distribution. Display rounding does not alter the calculation.
])
#heading(level: 2)[CBOW: mean pooling and prediction]
#example("cbow-numeric", height: 6.5cm)
#heading(level: 2)[Skip-gram: one shared output distribution]
#example("skipgram-numeric", height: 6.2cm)
#note[Output weights use embedding-dimension rows and vocabulary columns.
  `pooling: "sum"` changes CBOW pooling. `blank: ("hidden/entry", "probabilities/entry")`
  leaves numerical answers empty. These figures represent full softmax.]

#chapter("networks", "Dense networks without coordinate work", [
  Layer sizes define the neurons and connections. Add weights and biases, then
  select a neuron or an individual weight path.
])
#example("weighted", height: 5.5cm)
#heading(level: 2)[15 neurons and 48 connections from one call]
#example("large", height: 9.0cm)
#note[Weights are indexed by connection layer, target neuron, then source neuron.
  Inline weight boxes sit on their edges. Automatic spacing widens crowded labelled
  layers. Other edges can still cross weight boxes in dense networks.]

#chapter("recurrent", "Recurrent models, folded into helpers", [
  Describe time steps once. Use the same renderer for vanilla RNN or LSTM sequences,
  then open a cell to explain its internal computation.
])
#example("recurrent", height: 4.0cm)
#text(size: 9pt, fill: muted)[For a vanilla RNN, use `cell: [RNN]` and `memory: false`.
  Omitting intermediate outputs gives a many-to-one view.]
#heading(level: 2)[Expanded LSTM: follow the forget path]
#example("lstm", height: 8.4cm)
#note[Cell-state labels reserve their rendered height above the memory channel.
  Gate outputs have separate lanes; transparent labels do not cover their arrows.]

#chapter("lstm-compact", "A compact LSTM, with room to read", [
  The input gate and candidate can be grouped into one update. Every other
  connection retains its meaning, including the cell and hidden-state branches.
])
#example("lstm-compact", height: 9.5cm)
#note[Highlight `update`, `forget`, or `output`. The cell and hidden channels remain
  separate; `i_t`, `g_t`, and `o_t` use the same math font as the rest of the figure.]

#chapter("gru", "GRU: gates, candidate, and state update", [
  This numerical view uses the reset-after convention documented by PyTorch.
  The symbolic version is simply `gru-cell()`; the same highlight groups apply.
])
#example("gru", height: 17.2cm)
#note[`reset-path`, `update-path`, `candidate-path`, and `blend` select computation
  paths. `blank: "answers"` hides calculated cells. `stage: "gates"`, `"candidate"`,
  and `"result"` reveal the cell without moving it. Weight columns are packed r, z, n;
  PyTorch's stored weight matrices must be transposed for this row-vector API.]

#chapter("qkv", "Q, K, and V by matrix multiplication", [
  One input matrix and three projection matrices generate all three views.
  Selecting an output cell highlights its input row and weight column and expands
  the corresponding dot product.
])
#example("qkv", height: 16.0cm)
#note[`cell: ("V", 1, 0)` changes the selected projection.
  `blank: ("Q/row", "K/row", "V/row", "calculation")` creates a worksheet.
  Query and key dimensions must match; value dimension may differ.]

#chapter("calculation", "Follow attention from the inputs", [
  Choose a query and a key. Projections, scores, softmax weights, value products,
  and the final sum are calculated from the supplied inputs and weights.
])
#example("attention", height: 13.8cm)
#note[The worked score and softmax carry extra decimal places before final rounding.
  `blank: ("scores/entry", "weights/entry", "contributions/row", "result/entry", "calculation")`
  creates an exercise with the same geometry. The `*-data` helpers expose the full-precision results.]

#chapter("reveals", "Reveal a step, or mask a position", [
  When Q/K/V values are already known, call `attention` directly. Stage changes
  retain the same bounds, so successive slide views stay aligned.
])
#heading(level: 2)[Show the scores first]
#example("stage", height: 7.0cm)
#text(size: 9pt, fill: muted)[Available stages: `"inputs"`, `"scores"`, `"weights"`, `"result"`.]
#heading(level: 2)[Exclude a key before normalization]
#example("mask", height: 7.0cm)
#note[`mask: (2,)` excludes key 2: its score is negative infinity, its probability is
  zero, and its contribution is zero. `item/2` follows that token across the entire calculation.]

#chapter("custom", "The escape hatch: custom figures", [
  High-level teaching helpers handle the common layouts. For an arbitrary automaton
  or a new composition, the underlying nodes and edges remain available.
])
#example("automaton", height: 3.7cm)
#note[This lower-level example deliberately positions its two states. Routing and
  arrow clipping are still handled by the library. Regular NLP helpers above need no state coordinates.]
#heading(level: 2)[Compose once, reuse with new values]
#example("compose", height: 3.6cm)
#text(size: 9pt, fill: muted)[`combine` merges scene records before `render` draws them.
  Use unique component ids. Wrap a composition in a Typst function to reuse its few placement choices.]
#v(4pt)
#table(
  columns: (1fr, 1fr),
  inset: 5pt,
  stroke: 0.4pt + rgb("d9dde0"),
  [*Inspect the numbers*], [*Build on the scenes*],
  [`embedding-data`, `cbow-data`, `skip-gram-data`], [`embedding-scene`, `cbow-scene`, `skip-gram-scene`],
  [`qkv-data`, `attention-data`, `gru-data`], [`qkv-scene`, `attention-scene`, `gru-scene`],
  [`tokenization-data`, `span-data`, `dependency-data`], [`tokenization-scene`, `span-scene`, `dependency-scene`],
)
#v(4pt)
#text(size: 8pt, fill: muted)[Further details: package `README.md`; runnable snippets in
  `docs/examples/`. GRU convention reference:
  #link("https://docs.pytorch.org/docs/stable/generated/torch.nn.GRU.html")[PyTorch GRU documentation].]

#chapter("transformer-overview", "The transformer, from tokens to predictions", [
  The encoder supplies memory; decoder queries attend to it through a separate
  cross-attention path. Layer counts describe a stack without placing its blocks manually.
])
#example("transformer-overview", height: 14.3cm)
#note[This is an overview of the original post-norm encoder--decoder architecture.
  `encoder-layers`, `decoder-layers`, `heads`, `model-size`, and `ff-size` change its
  labels. The detailed blocks and numerical examples follow.]

#chapter("transformer-families", "Encoder-only and decoder-only models", [
  Choose the model family and its position and normalization conventions. The
  decoder-only example uses a final RMSNorm and applies RoPE inside attention.
])
#grid(
  columns: (1fr, 1fr),
  column-gutter: 16pt,
  [#heading(level: 2)[Bidirectional encoder]
    #example("transformer-encoder", height: 12.2cm)],
  [#heading(level: 2)[Causal decoder]
    #example("transformer-decoder-only", height: 12.2cm)],
)
#note[Encoder-only models return contextual token representations for a task head.
  Decoder-only models project hidden states onto the vocabulary. Additive position
  vectors enter at the embeddings; RoPE rotates Q/K within each attention layer.]

#chapter("transformer-blocks", "Residuals and normalization order", [
  Pre-norm and post-norm are different computations. Every bypass branches before
  its sublayer and joins the addition; normalization stays on the correct path.
])
#grid(
  columns: (1fr, 1fr),
  column-gutter: 16pt,
  [#heading(level: 2)[Post-norm encoder]
    #example("block-post", height: 11.8cm)],
  [#heading(level: 2)[Pre-norm causal block]
    #example("block-pre", height: 11.8cm)],
)
#heading(level: 2)[Explain the bypass once]
#example("residual", height: 3.4cm)
#note[`residual`, `normalization`, `attention`, and `feed-forward` select paths or
  sublayers. Pre-norm stacks have a final normalization outside the individual block.]

#chapter("decoder-block", "A decoder has a second attention source", [
  Causal self-attention sees the decoder sequence. Cross-attention uses decoder
  queries with keys and values from encoder memory; it is not a second causal self-attention layer.
])
#example("block-decoder", height: 17.2cm)
#note[Use `stage: "inputs"`, `"attention"`, `"cross-attention"`, `"feed-forward"`,
  or `"result"` to reveal the block without moving it. Optional
  `dropout: true` marks dropout on each sublayer output during training.]

#chapter("multi-head", "Parallel heads and shared keys and values", [
  Query heads remain separate. `kv-heads` controls how many distinct K/V
  projections are shared: ordinary MHA, grouped-query attention, or one shared KV head.
])
#example("multi-head", height: 10.1cm)
#heading(level: 2)[Concatenate actual head results, then project]
#example("multi-head-numeric", height: 6.2cm)
#note[`kv-group/0` follows a shared K/V projection and its associated query heads.
  In calculations, reuse the same `wk` and `wv` matrices in multiple head records
  to represent sharing. `head/0`, `concat`, and `output-weights` are reusable selectors.]

#chapter("attention-matrices", "Compute attention for every query", [
  Each row of the score matrix is normalized independently. The mask is applied
  before softmax; the result has one vector for each query, rather than one for the whole sequence.
])
#example("attention-matrix", height: 8.5cm)
#note[`query/1` follows a query through Q, the score row, its attention weights,
  and its output. `key/0` follows a key/value row and the corresponding score and
  weight columns. Use `blank: "answers"` for the weights and outputs, or reveal
  `"inputs"`, `"scores"`, `"weights"`, and `"result"` in stages.]
#heading(level: 2)[Show the attention pattern]
#example("attention-map", height: 4.9cm)
#v(8pt)
#code("#attention-matrix(Q, K, V, key-mask: (2,), mask: custom-mask)")
#text(size: 9pt, fill: muted)[Here `Q`, `K`, and `V` are your numeric matrices.
  `custom-mask` is a query-by-key boolean matrix: `true` blocks the pair. An entire
  query row may not be masked. Different query and memory lengths support cross-attention.]

#chapter("attention-masks", "Causal, padding, and prefix masks", [
  Zero keeps a score; negative infinity blocks it before softmax. Mask rows are
  queries and columns are keys. Padding masks prevent reading padded keys.
])
#grid(
  columns: (1fr, 1fr),
  column-gutter: 16pt,
  [#heading(level: 2)[Causal]
    #example("causal-mask", height: 4.7cm)],
  [#heading(level: 2)[Padding]
    #example("padding-mask", height: 4.7cm)],
)
#heading(level: 2)[A bidirectional prefix, then causal continuation]
#example("prefix-mask", height: 6cm)
#note[`mask-data` produces the boolean matrix used by `attention-matrix`.
  Padding masks keys; padded query/loss positions need to be ignored separately.
  `blocked` and `allowed` are semantic groups, independent of the mask kind.]

#chapter("positions", "Add position information to embeddings", [
  Sinusoidal values are calculated from positions and dimensions. Learned
  positions are supplied parameters; the helper does not invent learned values.
])
#heading(level: 2)[Fixed sinusoids]
#example("positions", height: 5.6cm)
#heading(level: 2)[Learned position rows]
#example("positions-learned", height: 5.6cm)
#note[`offset` selects the first position. `embedding-scale` defaults to 1;
  use `calc.sqrt(d)` when demonstrating the original transformer's embedding scaling.
  `blank: "answers"` hides only the sum, keeping both inputs visible.]

#chapter("rotary", "RoPE rotates pairs in projected Q and K", [
  The same input pair at different positions rotates through different angles.
  Positions determine the angles; the rotation preserves the norm of each pair.
])
#example("rope", height: 11.2cm)
#note[`rotary-data` returns angles and rotated values at full precision.
  `pairing: "adjacent"` pairs consecutive coordinates; `"halves"` pairs coordinate
  i with i+d/2. Use the same convention for Q and K. RoPE is not added to token
  embeddings and does not rotate V. The base is configurable.]

#chapter("feed-forward", "Position-wise feed-forward layers", [
  Attention mixes information across positions. The feed-forward network
  transforms each token independently, using the same parameters at every position.
])
#heading(level: 2)[Expand, activate, project]
#example("ffn", height: 4.8cm)
#heading(level: 2)[SwiGLU: a separate activated gate]
#example("swiglu", height: 5.8cm)
#note[The gated path implements `SiLU(X W_g + b_g)` multiplied elementwise with
  the expansion `X W_1 + b_1`, followed by the output projection.
  `gate` highlights the additional projection, activation, and product.]

#chapter("feed-forward-numbers", "Feed-forward calculations with parameters", [
  Supply the input, both weight matrices, and optional biases. Intermediate
  projections, activations, and final values are computed from the same call.
])
#example("ffn-numeric", height: 13.2cm)
#note[`activation` accepts `"relu"`, `"gelu"`, or `"silu"`. GELU uses its tanh
  approximation. For SwiGLU, pass `activation: "silu"` and `gate-weights` (plus
  optional `gate-bias`). `blank: "answers"` preserves all supplied parameters.]

#chapter("normalization", "Normalize features within each token", [
  LayerNorm centers each row and uses its population variance. RMSNorm scales
  by the root mean square without centering. Neither normalizes across the sequence.
])
#heading(level: 2)[LayerNorm, including affine parameters]
#example("layer-norm", height: 6.8cm)
#heading(level: 2)[RMSNorm]
#example("rms-norm", height: 6.8cm)
#note[The displayed gain, bias, and epsilon are the actual calculation inputs.
  A constant row remains finite because epsilon is added inside the square root.
  `normalized`, `result`, `mean`, and `variance` can be highlighted individually.]

#chapter("block-calculation", "Calculate an entire transformer block", [
  The numerical helper composes attention, residual additions, normalization,
  and the feed-forward network. All arithmetic uses full precision; only labels are rounded.
])
#example("block-numeric", height: 12.8cm)
#note[`configuration` forwards numerical options such as `norm`, `normalization`,
  `causal`, biases, and gate weights. Supply `memory`, `cross-heads`, and
  `cross-output-weights` for a decoder block with cross-attention.
  Calculations are deterministic evaluation-mode examples without dropout.
  `blank: "answers"` turns the same scene into a worksheet.]

#chapter("generation", "Training inputs and sequential generation", [
  Teacher forcing shifts known targets right and computes their losses in parallel.
  Autoregressive generation extends the prefix with each selected output token.
])
#heading(level: 2)[Teacher forcing]
#example("teacher-forcing", height: 6.2cm)
#heading(level: 2)[Generate and feed back]
#example("generation", height: 7cm)
#note[The generation diagram uses your supplied token choices. `strategy` labels
  the illustrated greedy, sampling, or beam-selected path; this drawing helper does
  not run a model or perform a search. `feedback` isolates the appended-token path.]

#chapter("kv-cache", "Prefill once, then append keys and values", [
  Every attention layer has its own cache. Prefill processes the full prompt;
  a decode step projects the newest token and reuses keys and values from earlier positions.
])
#heading(level: 2)[Prefill]
#example("kv-prefill", height: 7.4cm)
#heading(level: 2)[One decode step]
#example("kv-decode", height: 7.4cm)
#note[Shapes omit the batch axis and show `(KV heads, cached positions, head size)`.
  `kv-heads` reflects MHA/GQA/MQA sharing. Old queries and hidden states are not part
  of this K/V cache. The shown context length increases by one during decode.]

#chapter("language-model", "From hidden state to next-token loss", [
  The vocabulary projection produces logits. Softmax converts them into a
  distribution; a supplied target selects its negative log probability.
])
#example("lm-head", height: 10.5cm)
#note[`language-model-data` computes a stable log-sum-exp loss even when a target's
  displayed probability rounds to zero. `target` follows its probability and loss;
  `blank: "answers"` hides computed logits, probabilities, and loss.]
#v(10pt)
#text(size: 9pt, fill: muted)[Calculation conventions follow
  #link("https://arxiv.org/abs/1706.03762")[Attention Is All You Need],
  #link("https://arxiv.org/abs/2104.09864")[RoFormer],
  #link("https://arxiv.org/abs/1910.07467")[RMSNorm],
  #link("https://arxiv.org/abs/2002.05202")[GLU Variants], and
  #link("https://arxiv.org/abs/2305.13245")[GQA]. Diagrams are generated natively by nlpict.]
