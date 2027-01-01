# nlpict

Educational NLP diagrams for lectures, papers, and technical documentation.
Draw neural networks, recurrent cells, transformers, text annotations, and
numerical calculations with native Typst shapes. Highlight a computation, hide
answers for an exercise, or reveal a diagram step by step.

![Overview of nlpict: neural networks, LSTM gates, span annotations, attention maps, transformer attention, and dependency trees](docs/previews/overview.png)

[Illustrated catalogue](docs/catalogue.pdf) · [API reference](docs/reference.md)

## Quick start

Requires **Typst 0.15.0 or later**.

```typ
#import "@preview/nlpict:0.2.0": *

#network((3, 4, 2),
  layer-labels: ([Input], [Hidden], [Output]))
```

The following examples assume this import. No drawing dependencies or additional
font installation are required.

## Diagrams

| Area | Main helpers |
| --- | --- |
| Neural networks | `network`, `recurrent`, `lstm-cell`, `gru-cell`, `gru-calculation` |
| Text and annotations | `tokenization`, `subword-tokenization`, `span-annotations`, `dependencies` |
| Embeddings and Word2Vec | `embedding-lookup`, `cbow`, `skip-gram` |
| Attention | `qkv-projection`, `attention`, `attention-calculation`, `attention-matrix`, `attention-map`, `attention-mask`, `multi-head-attention`, `multi-head-calculation` |
| Transformers | `transformer`, `transformer-block`, `feed-forward`, `feed-forward-calculation`, `normalization`, `residual-connection`, `transformer-block-calculation` |
| Positions and generation | `positional-encoding`, `rotary-encoding`, `teacher-forcing`, `autoregressive`, `kv-cache`, `language-model-head` |
| Custom figures | `node`, `state`, `anchor`, `transition`, `enclosure`, `diagram` |
| Reusable components | `token-row`, `vector`, `matrix-grid`, `scene`, `combine`, `render` |

Functions ending in `-scene` return composable scene records. Functions ending in
`-data` return numerical results or annotation data without drawing. The
[API reference](docs/reference.md) documents the complete API, parameters,
selectors, and numerical conventions. The [catalogue](docs/catalogue.pdf) pairs
figures with the code that generates them.

## Highlights, exercises, and reveals

Select a node, edge, component prefix, or semantic group. `dim: true` fades
unselected parts:

```typ
#lstm-cell(highlight: "forget", dim: true)
```

Use a dictionary to color several steps in the same diagram:

```typ
#lstm-cell(
  highlight: (
    forget: rgb("875a91"),
    output: rgb("34785c"),
  ),
  dim: true,
)
```

Each accent controls its group's lines, labels, and pale highlight fill. Later
entries win if selectors overlap. Quantitative attention maps retain their color
scale, and masked boundaries remain dashed.

`blank` hides answers while retaining their space, so exercise and solution views
share the same layout:

```typ
#let calculation = normalization-scene(((1, 3), (2, 2)))
#render(calculation, blank: "answers")
#render(calculation)
```

Helpers with a `stage` parameter also preserve layout between reveal steps.
Selector names and available stages are listed in the [reference](docs/reference.md).

## Themes and typography

The default `minimal` theme uses pale grey neurons, thin connections, subtle
rectangular fills, and separate text and mathematical typography. Architecture
networks omit automatic neuron labels and arrowheads; enable them when useful:

```typ
#network((2, 3, 1), show-labels: true, arrows: true)
```

Weights, biases, and explicit labels remain available. Numerical networks show
labels and directions automatically, and weight labels retain their boxes.
Rectangular components grow to fit labels at the requested type size.

Choose `classic` for the v0.1.0 styling:

```typ
#network((2, 3, 1), theme: classic)
```

Use `highlight-color` per diagram, or create a document preset with an immutable
custom theme:

```typ
#let drawing = themed(theme(
  global: (highlight-color: rgb("875a91")),
))
#let network = drawing.network
#network((2, 3, 1), highlight: "layer/1")
```

Themes support global tokens, semantic component overrides, color scales, and
inherited document typography. Explicit styles take precedence; `auto` inherits,
while `none` removes a style. See [theme configuration](docs/reference.md#themes)
for custom fills, fonts, strokes, and compatibility details.

MIT licensed. [Source and issues](https://github.com/mm0097/nlpict) · [License](LICENSE)
