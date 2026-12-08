# nlpict

**NLP pictures for teaching.** Draw tokens, embeddings, networks, and transformers
in Typst. Supply the data; the helpers place the components, arrows, and labels.
Highlight a computation, hide answers for an exercise, or reveal a calculation
step by step.

[Illustrated catalogue](docs/catalogue.pdf) · [API reference](docs/reference.md) · [Runnable examples](examples/)

## Quick start

Requires **Typst 0.15.0+**. Import the package, then call a diagram helper:

```typ
#import "@preview/nlpict:0.1.0": *

#lstm-cell(highlight: "forget", dim: true)
```

The same `highlight`, `dim`, and `blank` controls work across diagram families.
Exercise and solution views keep the same layout. Numerical helpers also work
through embeddings, Word2Vec, Q/K/V projections, attention, and transformer
calculations by hand.

## Examples

| Text structure | Embedding lookup |
| --- | --- |
| ![Dependency tree with one relation highlighted](docs/previews/dependencies.png) | ![Embedding lookup with the selected token and matrix row highlighted](docs/previews/embeddings.png) |

| LSTM gates | Attention by hand |
| --- | --- |
| ![LSTM cell with the forget path highlighted](docs/previews/lstm.png) | ![Worked attention calculation with intermediate values](docs/previews/attention.png) |

| Transformers | Highlights and exercises |
| --- | --- |
| ![Encoder-decoder transformer with cross-attention highlighted](docs/previews/transformer.png) | ![A matrix with a highlighted row and a matching exercise view](docs/previews/teaching.png) |

Also includes finite automata, weighted MLPs, RNNs, GRUs, tokenization, subwords,
spans/BIO tags, CBOW, skip-gram, attention masks, positions/RoPE, normalization,
feed-forward layers, generation, and KV caches.

All diagrams use native Typst vector shapes and a consistent math font, with
transparent annotations and no drawing dependencies.

## API overview

Diagram helpers render immediately. Functions ending in `-scene` return reusable
scene records; `-data` functions return calculations or annotations without drawing.
The [API reference](docs/reference.md) documents parameters, defaults, and selectors.

| Area | Public functions | Purpose |
| --- | --- | --- |
| [Primitives](docs/reference.md#shared-diagram-api) | `node`, `anchor`, `state`, `transition`, `enclosure` | Define custom nodes, connection points, edges, and background regions. |
| [Rendering and composition](docs/reference.md#reusable-nlp-components) | `diagram`, `scene`, `combine`, `render` | Render primitives, collect scene records, and combine reusable components. |
| [Tokens and arrays](docs/reference.md#reusable-nlp-components) | `token-row`, `vector`, `matrix-grid` | Build token rows and labelled vectors or matrices with automatically sized numeric columns. |
| [Tokenization](docs/reference.md#source-characters-and-tokenization) | `tokenization`, `tokenization-scene`, `tokenization-data` | Align tokens with source characters and offsets. |
| [Subwords](docs/reference.md#word-to-subword-alignment) | `subword-tokenization`, `subword-scene`, `subword-data` | Align word pieces with their source words. |
| [Spans and BIO](docs/reference.md#spans-and-bio-annotations) | `span`, `span-annotations`, `span-scene`, `span-data`, `bio-tags`, `bio-spans` | Define and draw spans, allocate nested annotation lanes, and convert BIO tags. |
| [Dependencies](docs/reference.md#dependency-trees) | `dependencies`, `dependency-scene`, `dependency-data` | Draw dependency arcs, relation labels, and optional POS tags. |
| [Embeddings](docs/reference.md#embedding-lookup) | `embedding-lookup`, `embedding-scene`, `embedding-data` | Show one-hot lookup, the selected matrix row, and its dense vector. |
| [Word2Vec](docs/reference.md#cbow-and-skip-gram) | `cbow`, `cbow-scene`, `cbow-data`, `skip-gram`, `skip-gram-scene`, `skip-gram-data` | Show context pooling and word prediction, symbolically or numerically. |
| [Q/K/V projections](docs/reference.md#query-key-and-value-projections) | `qkv-projection`, `qkv-scene`, `qkv-data` | Project input vectors through query, key, and value weights. |
| [Single-query attention](docs/reference.md#single-query-attention) | `attention`, `attention-scene`, `attention-data` | Calculate scores, softmax weights, and the weighted output. |
| [Worked attention](docs/reference.md#attention-calculations-by-hand) | `attention-calculation`, `attention-calculation-scene` | Trace projections and attention with selected arithmetic steps and staged reveals. |
| [Dense networks](docs/reference.md#dense-networks) | `network` | Draw MLPs with neuron labels, biases, and inline weights. |
| [Recurrent networks](docs/reference.md#recurrent-networks) | `recurrent`, `recurrent-scene` | Unroll recurrent steps with optional cell-state connections. |
| [LSTM cells](docs/reference.md#lstm-cell-internals) | `lstm-cell`, `lstm-scene` | Draw expanded or compact gate paths. |
| [GRU cells](docs/reference.md#gru-cells) | `gru-cell`, `gru-scene`, `gru-data`, `gru-calculation` | Draw gates or work through a numerical recurrent step. |
| [Transformer architectures](docs/reference.md#transformers) | `transformer`, `transformer-scene`, `transformer-block`, `transformer-block-scene` | Show encoder/decoder stacks, block internals, and normalization order. |
| [Attention matrices and maps](docs/reference.md#full-attention-matrices-and-masks) | `attention-matrix`, `attention-matrix-scene`, `attention-matrix-data`, `attention-map`, `attention-map-scene` | Calculate full attention and display token-to-token heatmaps. |
| [Masks](docs/reference.md#full-attention-matrices-and-masks) | `attention-mask`, `attention-mask-scene`, `mask-data` | Show causal, padding, prefix, or custom visibility masks. |
| [Attention heads](docs/reference.md#multi-head-multi-query-and-grouped-query-attention) | `multi-head-attention`, `multi-head-scene`, `multi-head-data`, `multi-head-calculation`, `multi-head-calculation-scene` | Explain MHA/GQA/MQA and calculate head concatenation and output projection. |
| [Positions](docs/reference.md#additive-and-rotary-positions) | `positional-encoding`, `positional-encoding-scene`, `positional-data`, `rotary-encoding`, `rotary-encoding-scene`, `rotary-data` | Show learned or sinusoidal positions and rotary Q/K transformations. |
| [Feed-forward layers](docs/reference.md#feed-forward-layers-residuals-and-normalization) | `feed-forward`, `feed-forward-scene`, `feed-forward-data`, `feed-forward-calculation`, `feed-forward-calculation-scene` | Draw or calculate position-wise FFNs, including SwiGLU. |
| [Normalization](docs/reference.md#feed-forward-layers-residuals-and-normalization) | `normalization`, `normalization-scene`, `normalization-data` | Calculate LayerNorm or RMSNorm with optional gain and bias. |
| [Residuals](docs/reference.md#feed-forward-layers-residuals-and-normalization) | `residual-connection`, `residual-scene`, `residual-data` | Explain the bypass path and residual addition. |
| [Whole-block calculations](docs/reference.md#whole-block-numerical-calculations) | `transformer-block-calculation`, `transformer-block-calculation-scene`, `transformer-block-data` | Trace numerical attention, normalization, residuals, and feed-forward results. |
| [Training and generation](docs/reference.md#training-generation-caching-and-the-vocabulary-head) | `teacher-forcing`, `teacher-forcing-scene`, `autoregressive`, `autoregressive-scene` | Align training inputs and targets or illustrate supplied generation steps. |
| [KV caches](docs/reference.md#training-generation-caching-and-the-vocabulary-head) | `kv-cache`, `kv-cache-scene` | Show prefill and decode cache updates and shapes. |
| [Vocabulary head](docs/reference.md#training-generation-caching-and-the-vocabulary-head) | `language-model-head`, `language-model-scene`, `language-model-data` | Project hidden states onto vocabulary logits, probabilities, and optional loss. |

## Documentation

- [Illustrated catalogue](docs/catalogue.pdf): figures and the exact code that generates them.
- [API reference](docs/reference.md): functions, parameters, selectors, and numerical conventions.
- [Runnable galleries](examples/) and [catalogue snippets](docs/examples/): starting points for your own materials.

The catalogue uses Helvetica for headings and descriptions outside diagrams;
everything inside diagrams uses Typst's bundled New Computer Modern Math.

MIT licensed. See [LICENSE](LICENSE).
