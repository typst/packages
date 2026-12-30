# nlpict API reference

[Back to the README](../README.md) · [Illustrated catalogue](catalogue.pdf)

The examples below assume nlpict's public definitions have been imported.
See the [README quick start](../README.md#quick-start) for the package import.

## Themes

The v0.2.0 design update covers networks, recurrent cells, transformers, text
representations, matrices, attention maps, generation diagrams, and automata.
The current package version is 0.2.0.

`classic` and `minimal` are exported immutable theme records. Rendering helpers
accept either a record or `theme: "classic"` / `theme: "minimal"`. `minimal` is
the default for all rendering helpers and the base for `theme()`. Use `classic`
to retain the v0.1.0 styling. No drawing or font dependency is introduced.

```typ
#network((3, 4, 2), theme: minimal,
  layer-labels: ([Input], [Hidden], [Output]))
#network((2, 2, 1), theme: "minimal", show-labels: true, arrows: true)
```

Minimal uses solid gray borderless neurons, thin gray connections, transparent
surfaces, and outlined inline weight boxes. Automatic labels and arrows are
omitted in abstract architectures. Weights or biases automatically enable labels
and arrows; explicit `labels` remain visible. `show-labels` and `arrows` override
these choices. Numeric weights and biases are never removed from the calculation.

### Custom themes and precedence

`theme(base: minimal, global: (:), components: (:), scales: (:))` returns a new record. It
merges global keys and each named component separately, retaining the base's
other component properties. Named color scales merge independently in the same
way. Ordinary dictionary spreads are also supported.

```typ
#let course = theme(base: minimal,
  global: (highlight-color: rgb("67547d"), text-size: 13pt),
  components: (
    neuron: (fill: rgb("b3b8bd")),
    "weight-label": (stroke: 0.6pt + rgb("737a80")),
    "network-edge": (arrow: true),
  ),
)
#network((2, 3, 1), theme: course)
```

For base appearance, the first non-`auto` value wins:

1. Explicit record styling, then explicit renderer styling (`fill`, `stroke`, etc.).
2. The theme's component role properties.
3. Global theme properties.
4. Internal defaults.

`auto` inherits. `none` is an intentional absence: `stroke: none` removes a
border, and `fill: none` keeps a surface transparent. It does not fall through to
the theme. For `font`, `math-font`, and `text-size`, `none` means the package
does not impose a setting, allowing document typography to apply.

Highlight/dim are teaching transformations applied after base styling. Highlight
adds a visible outline even to a borderless neuron. In minimal, painted fills
use a pale tint derived from the effective `highlight-color` (15% accent, 85%
white), including per-diagram overrides. `highlight-fill` can explicitly replace
that tint globally or for a component role; `none` removes the selected fill.
`highlight-tint` controls accent strength from `0%` to `100%`; `none` retains
the original fill. Classic retains its original fill unless overridden. Dim fades painted fills and preserves the absence of neuron borders.
Transparent fills remain transparent. These transformations and `blank` do not
change layout. Explicit text styling inside arbitrary label content may override
its surrounding text color.

| Scope | Supported properties |
| --- | --- |
| Global / `diagram` | `font`, `math-font`, `math-style`, `text-size`, `text-fill`, `cell-padding`, `highlight-color`, `dim-text` |
| Node roles | `fill`, `stroke`, `text-fill`, `radius`, `auto-width`, `auto-height`, `cell-padding`, `highlight-fill`, `highlight-tint`, `dim-fill`, `highlight-stroke`, `dim-stroke` |
| Edge roles | `stroke`, `text-fill`, `arrow`, `arrow-length`, `arrow-width`, `label-fill`, `highlight-stroke`, `dim-stroke` |
| Enclosure roles | `fill`, `stroke`, `radius` |
| `neuron` | Also `show-labels` for the network's automatic architecture labels |
| Matrix roles | Also `group-highlight`: outline the selected region once; interior grid lines retain their ordinary stroke |

Shared node/edge properties can be placed in `global` as well. Arrow length and
half-width are numbers in diagram units, matching the original arrow geometry.
Stroke thickness and corner radii use Typst lengths. The reserved renderer roles
are `diagram`, `node`, `edge`, and `enclosure`; `state()` supplies `state`.
Networks supply `neuron`, `layer-caption`, `weight-label`, `network-edge` for
architectures, and `calculation-edge` for numerical views. Geometry does not imply
a role: a circular automaton state never receives neuron styling. Other roles
include `gate`, `operator`, `junction`, `recurrent-cell`, `cell-state`,
`hidden-state`, `token`, `token-block`, `character`, `annotation`, `matrix-cell`,
`mask-blocked`, `attention-cell`, `attention`, `normalization`, `projection`,
`activation`, `feed-forward`, `transformer-stack`, `embedding`, `representation`,
`concatenation`, `pooling`, `prediction`, and `cache`.

Both themes trace the outer boundary of a selected matrix region after all cell
fills and ordinary borders have drawn. Shared grid edges are painted once, so a
neighboring cell cannot cover half of an earlier outline. Adjacent highlighted
cells share one outline rather than
accented interior grid lines. Set `group-highlight: false` on a matrix role to
retain individual cell outlines. Masked attention cells retain dashed borders
even when selected; ordinary boundaries stay solid and quantitative fills retain
their value. Dash phase is continuous along highlighted masked boundaries,
including where masked and unmasked cells meet.

Custom components may provide any role name on `node`, `transition`, or
`enclosure`, and define its properties in `components`:

```typ
#let custom = theme(base: minimal, components: (
  operator: (fill: none, stroke: 0.7pt + black),
))
#diagram((node("sum", $sum$, role: "operator"),), theme: custom)
```

### Quantitative color scales

Attention maps use `scales.attention` with colors `start`, `end`, and `masked`.
The mapping uses fixed [0, 1] bounds and byte-rounded sRGB interpolation, never
per-diagram normalization. Minimal displays numeric swatches from 0 to 1 and a
dashed masked swatch. Values remain visible by default; `show-values: false`
retains their occupied space.

```typ
#let print-theme = theme(base: minimal, scales: (
  attention: (start: white, end: rgb("535d66")),
))
#attention-map(((0, 0.25, 0.75), (0.25, 0, 0.75)), theme: print-theme)
```

Minimal chooses black or white value text from the mapped fill for contrast.
`text` overrides that text color; `contrast: false` instead inherits ordinary
label styling. `mask-stroke` controls the mask's dashed border, and `legend:
auto` renders numeric swatches using the actual palette. A custom `legend` may
be content. Classic preserves its previous palette and text legend.

These encodings provide component-level default fills for attention cells,
ahead of the global node fill. Explicit node/renderer fills and an explicit
`components: ("attention-cell": (fill: ...))` still take precedence.
Highlight and dim retain quantitative fills and contrasting text in minimal;
the selected outline changes. Masking is also visible through dashes in minimal, including
when values are hidden, so it is distinguishable from a numerical zero.

### Document configuration and typography

`themed(value)` returns a dictionary of rendering functions with the theme bound.
Scene constructors and numerical functions retain their original pure API.
Use ordinary local bindings for a whole document or section:

```typ
#let drawing = themed("minimal")
#let network = drawing.network
#let render = drawing.render
#network((2, 3, 1))
#render(matrix-grid(((1, 2), (3, 4))))
// A local choice can override the bound theme.
#network((2, 2), theme: "classic")
```

Direct dictionary calls require parentheses: `(drawing.network)((2, 3))`.
Individual functions also support `network.with(theme: minimal)`. This is lexical
configuration, with no mutable state, contextual lookup, or document-order
dependence. `diagram` is an ordinary function, so `set diagram(...)` is not a
Typst set rule. Metadata is not a settable configuration carrier either.

Minimal uses **DejaVu Sans Mono** for ordinary labels because it is the only
sans-serif bundled in the stock Typst CLI. It needs no system font installation.
Mathematics uses **New Computer Modern Math** with `math-style: "sans"`, selecting
its mathematical sans-serif alphabet. This is an alphabet variant, not a fully
sans-serif replacement font: symbols retain the math font's available designs.
`math-style: "serif"` restores the ordinary mathematical alphabet. A suitable
installed mathematical font can be supplied separately with `math-font`.
See Typst's [font documentation](https://typst.app/docs/reference/text/text/) and
[mathematical variants](https://typst.app/docs/reference/math/variants/).

For proportional document labels, inherit the document's chosen font:

```typ
#set text(font: "DejaVu Sans Mono", size: 13pt)
#network((2, 3, 1), theme: minimal, font: none, text-size: none,
  layer-labels: ([Input], [Hidden], [Output]))
```

Choose a proportional sans-serif available in your document in place of that
bundled font. Use `math-font: none` to inherit mathematical typography too.
Classic retains its original behavior: `font` controls both text and math unless
`math-font` is supplied separately. All measurement and rendering share one
typography wrapper: column fitting, unframed node bounds, edge-label clearance,
network caption spacing, matrix column and row headers, offset-label lanes,
NER boxes, and weight-label placement see the same font rules.
Automatic network gaps expand for long captions; explicit `gap` values are
respected. Built-in rectangular components grow in both width and height to fit
the requested type size. Their scene sizes are minimum sizes, and their routes,
anchors, and enclosures move with the expanded bands. Neuron/operator circles
retain their geometric diameter.

Raw custom nodes retain fixed geometry by default. Opt into measured boxes with
`auto-width: true, auto-height: true`. These flags also accept `auto` to follow
the semantic role/theme. Setting either to `false` fixes that dimension; labels
that cannot fit an explicitly fixed box retain the original shrink-to-fit behavior.

```typ
#diagram((node("label", [A longer mathematical description], shape: "rect",
  size: (1.2, 0.7), auto-width: true, auto-height: true),), theme: minimal)
```

A document can opt into fixed component boxes through theme properties:

```typ
#let fixed = theme(base: classic, global: (auto-width: false, auto-height: false))
#render(token-row(("the", "cat", "sleeps")), theme: fixed)
```

Minimal targets light documents. For a dark surface, create a custom theme with
lighter text and connections plus surface-appropriate dim colors. There is no
automatic background detection.
Quantitative attention-map fills are resolved from named color scales at render
time. Their numerical values and masks are unchanged.

### Migration from v0.1.0

Existing calls remain compilable and now use minimal styling by default. To retain
the v0.1.0 appearance, pass `theme: classic` per figure or bind functions from
`themed("classic")` for a document. Custom `theme()` overrides also use minimal
as their base unless `base: classic` is supplied. Set `show-labels: true,
arrows: true` for a labelled minimal architecture. Use `math-style: "serif"` if
you prefer the old mathematical alphabet alongside the new network styling.
Long captions may increase automatic spacing under either theme to avoid overlap.
No numerical algorithms or results have changed. Automatic matrix columns now
include their headers, row labels reserve measured clearance, and source-offset
labels receive additional lanes when needed. NER token/BIO boxes grow with their
labels instead of shrinking the type; explicit `widths` retain fixed widths.
The same measured sizing applies to the other built-in rectangular components,
including dependency tokens. Projective dependency arcs are refitted after token
resizing, and relation labels reserve their measured space clear of the curves.
Matrix outline paint order is corrected in classic as well as minimal.

Both built-in themes have layout and rendered regression checks across the
existing diagram families. Minimal is the default; classic remains an explicit
compatibility option.

## Shared diagram API

All diagrams use the same `node` and `transition` records and the same `diagram`
renderer. Constructors return dictionaries, so ordinary Typst loops, `.with`, and
record spreads can build reusable components without a separate diagram language.

Positions, sizes, bend amounts, waypoints, and label offsets are **numbers in
diagram units**. `(0, 0)` is arbitrary, negative coordinates work, and y increases
upwards. `diagram(unit: 1cm)` sets the physical length of one unit. Text uses Typst
lengths. In classic, plain labels and formulas both use New Computer Modern Math.
See the theme section for separate text and math typography. `unit` changes geometry; `text-size`
controls label size separately.

### `node(id, body, ..options)`

Creates a generic node. `id` is a unique nonempty string. `body` is arbitrary
Typst content, including math and styled text.

| Option | Default | Meaning |
| --- | --- | --- |
| `at` | `(0, 0)` | Center position |
| `shape` | `"circle"` | `"circle"`, `"rect"`, `"none"` for a label, or invisible `"point"` |
| `size` | `(1.2, 1.2)` | Width and height; circles require equal values |
| `fill` | `auto` | Inherit the diagram fill; `none` is transparent |
| `stroke` | `auto` | Inherit the diagram stroke |
| `role` | `"node"` | Semantic theme role; independent of geometric shape |
| `radius` | `auto` | Themed rectangle corner radius |
| `text-fill` | `auto` | Label color override |
| `auto-width`, `auto-height` | `auto` | Follow the semantic role; raw custom nodes default to fixed geometry, built-in component boxes fit their labels |
| `initial` | `false` | Add an incoming arrow from the left |
| `accepting` | `false` | Double ring; circles only |
| `tags` | `()` | Semantic group names for highlighting and exercise blanks |
| `visible` | `true` | Hidden nodes retain their full layout space |

Edges stop at the node boundary. For `shape: "none"`, the renderer measures the
label and leaves space around it. Use `auto-width: true, auto-height: true` for
variable boxes. Fixed shapes retain shrink-to-fit; increase their `size` or enable
automatic dimensions to retain the requested font size.

`anchor(id, at, tags: (), visible: true)` creates an invisible point node. Edges
terminate at its exact coordinates. This is useful for bracket corners and
separate connection points on a token. Anchors have no rendered shape or label,
and their ids and tags participate in highlighting like other nodes.

### `state(id, body: auto, ..options)`

Convenience constructor for automaton states. The body defaults to the id string.
All `node` options are available. Example:
`state("q0", body: $q_0$, initial: true)`.

### `transition(from, to, ..options)`

Creates an edge between node ids. Repeated transitions are allowed, so an NFA can
have several edges between the same pair. Self-transitions become loops.

| Option | Default | Meaning |
| --- | --- | --- |
| `body` | `none` | Edge label |
| `bend` | `0` | Bézier control offset; positive bends left relative to travel |
| `loop` | `"north"` | Self-loop direction: north, south, east, or west |
| `via` | `()` | Polyline waypoints; mutually exclusive with `bend` |
| `label-position` | `0.5` | Straight/Bézier parameter from 0 to 1; routed edges use their middle segment |
| `label-offset` | `(0, 0.28)` | Additional offset from the calculated label position |
| `label-gap` | `none` | Minimum measured clearance from the label anchor along its offset direction; accepts a length such as `3pt` |
| `stroke` | `auto` | Inherit diagram stroke |
| `arrow` | `auto` | Inherit the theme; `true` in classic. Explicit booleans override it |
| `role` | `"edge"` | Semantic theme role |
| `text-fill` | `auto` | Edge label color override |
| `id` | `from + "->" + to` | Stable name for selecting this edge |
| `tags` | `()` | Semantic group names |
| `visible` | `true` | Hidden edges retain their full layout space |

For reciprocal edges, use the same positive bend in both directions to separate
them. Labels have transparent backgrounds by default and sit above their edges.
Use `label-fill` to opt into a label background when needed.
For loops, adjust `label-offset` towards the chosen side when needed.

### `enclosure(from, to, fill: auto, stroke: auto, radius: auto, role: "enclosure")`

Creates a background region with a slightly rounded border. `from` and `to` are
bottom-left and top-right coordinates. Defaults: pale lavender fill and a grey
dashed border in classic; minimal uses an unfilled region. Pass records to `diagram(enclosures: (...,))`. Regions draw behind
all edges and nodes. Use `fill: none` for an unfilled enclosure.

### `diagram(nodes, ..options)`

Renders node and edge records as a single unbreakable block. Bounds include
labels, arrow padding, enclosures, and Bézier control points.

| Option | Default | Meaning |
| --- | --- | --- |
| `edges` | `()` | Transition records |
| `enclosures` | `()` | Background region records |
| `unit` | `1cm` | Physical size of a coordinate unit |
| `theme` | `minimal` | Built-in name or immutable custom theme record |
| `stroke` | `0.55pt + rgb("858b90")` | Global node and edge stroke; semantic roles may override it |
| `fill` | `none` | Global node fill; semantic roles may override it |
| `label-fill` | `none` | Edge label background; transparent by default |
| `text-size` | `11pt` | Label size |
| `font` | `"DejaVu Sans Mono"` | Ordinary label font |
| `math-font` | `"New Computer Modern Math"` | Separate mathematical font; classic follows `font` |
| `math-style` | `"sans"` | Mathematical alphabet: `"serif"` or `"sans"` |
| `text-fill` | `rgb("303438")` | Text color; classic inherits the document |
| `cell-padding` | `0.75em` | Minimum horizontal inset inside automatically sized cells; scales with label size |
| `highlight` | `()` | Selector string/array, or a dictionary mapping selectors to colors |
| `highlight-color` | `rgb("286b80")` | Accent for selected outlines, labels, and arrows |
| `dim` | `false` | Fade unselected parts when a highlight is present |
| `blank` | `()` | Hide selected label content while retaining shapes and dimensions |

The table gives effective minimal defaults. Styling arguments default to `auto`
in the function signature and resolve through semantic role and global theme
properties. Explicit arguments override the theme.

The renderer checks duplicate ids and unknown endpoints. Placement is explicit:
there is no automatic graph layout or collision avoidance. Use `bend`, `via`,
and label offsets to resolve crossings in custom diagrams. Passing a `.with`
preset makes styling reusable across diagrams.

```typ
#let course-diagram = diagram.with(
  stroke: 0.8pt + rgb("2c2a29"),
  fill: rgb("f3f1ec"),
  text-size: 14pt,
)
```

## Highlighting and teaching views

Every rendering helper accepts `highlight`, `highlight-color`, `dim`, and `blank`.
For a single accent, `highlight` accepts a string or array of strings. For
multiple accents, pass a dictionary mapping selectors to colors. A selector
matches an exact id, a slash-separated id prefix, or a semantic tag. Highlighting changes colour and
stroke, and does not move or resize components. Blank answers use hidden content
with the original measurements, so exercise and solution figures align.

```typ
#lstm-cell(highlight: "forget", dim: true)
#network((2, 2, 1), weights: (((3, 1), (1, 2)), ((2, 1),)),
  highlight: "weights/0/0/1", dim: true)
```

`highlight-color` controls highlighted outlines, text, arrows, and minimal's
pale surface tint. Set it directly on a diagram or in a document theme:

```typ
#network((2, 3, 1), highlight: "layer/1", highlight-color: rgb("875a91"))

#let drawing = themed(theme(global: (highlight-color: rgb("875a91"))))
#let network = drawing.network
#network((2, 3, 1), highlight: "layer/1")
// A local accent overrides the document accent, including its surface tint.
#network((2, 3, 1), highlight: "layer/1", highlight-color: rgb("34785c"))
```

For an independent fill, use `theme(global: (highlight-fill: rgb("fff1cc")))`
or a component-specific `highlight-fill`. Transparent components remain
transparent. Quantitative attention cells retain their scale colors regardless
of the highlight accent, fill, or tint strength.

For two steps at once, use a selector-to-color dictionary. Define the palette
once to reuse the same step colors across slides:

```typ
#let steps = (first: rgb("875a91"), second: rgb("34785c"))
#lstm-cell(
  highlight: (forget: steps.first, output: steps.second),
  dim: true,
)
#network((2, 3, 2, 1), highlight: (
  "layer/1": steps.first,
  "layer/2": steps.second,
))
```

These are example colors; substitute your slide palette. Each color controls
that group's lines, labels, and minimal surface tint. Dictionary values may
also be `auto` to use the effective `highlight-color`. If selectors overlap,
the later dictionary entry wins. Adjacent matrix regions keep their distinct
outlines; a shared boundary uses the later group's color and is painted once.
Masked boundaries stay dashed. `dim: true` fades parts outside the union of
all groups, while an empty dictionary leaves the diagram at normal contrast.
The original string/array form remains supported. `blank` and staged visibility
retain their usual layout behavior.

Useful selectors:

| Diagram | Selector | Selects |
| --- | --- | --- |
| Custom diagram | A node id or transition id | An individual node or edge |
| Custom diagram | A shared `tags` entry | Several related parts |
| MLP | `neuron/L/I` | Neuron I of layer L |
| MLP | `layer/L` | All neurons in a layer |
| MLP | `weights/L/T/S` | Weight from source S to target T in connection layer L, including its inline box and both edge segments |
| LSTM | `forget`, `update`, `output` | A computation path |
| LSTM | `f`, `i`, `g`, `o`, `tanh`, `cat` | An individual gate or operation; `i` and `g` exist in the expanded view |
| Matrix | `M/row/R`, `M/col/C` | A row or column of component M |
| Matrix | `M/row/R/col/C` | An individual cell |
| Vector | `v/I` or `v/entry/I` | Entry I of component v |
| Attention | `item/I` | Token I, its key, score, weight, value, product, contribution, and associated edges |

Indices are zero-based. Selectors that do not match anything have no effect.
`dim: true` with an empty selection leaves the whole diagram at normal contrast.
Enclosure backgrounds keep their original appearance when the enclosed parts dim.
Custom label content with its own explicit text styles can override the renderer's
text colour. For typical math and plain labels, the highlight colour applies.

## Reusable NLP components

Components return **scene records**, so they can be composed before rendering:

```typ
#render(combine(
  token-row(("the", "cat", "sleeps"), id: "tokens", at: (0, 2)),
  matrix-grid(((1, 0), (0, 1), (1, 1)), id: "K", label: $K$),
  vector((0.4, 0.2, 0.4), id: "alpha", at: (5, 0), label: $alpha$),
), highlight: ("tokens/1", "K/row/1", "alpha/1"), dim: true)
```

For components, `at` is the **top-left corner**. Rows run downwards, columns
rightwards. This differs from a raw `node`, whose `at` is its centre. Numbers are
rendered as math; words remain upright. Classic uses transparent fills and a
shared math font. Minimal uses subtle fills and separate text/math typography.
Component titles are unframed labels with ids ending in `/title`.

- `token-row(tokens, id: "tokens", at: (0, 0), cell-size: (1.6, 0.7), gap: 0.25)`:
  a horizontal token sequence with ids `tokens/0`, `tokens/1`, and so on.
- `matrix-grid(values, id: "matrix", at: (0, 0), cell-size: (0.9, 0.65),
  row-labels: none, column-labels: none, row-gap: 0, column-gap: 0,
  label: none, digits: 3, auto-width: auto)`: a rectangular matrix with independently selectable
  cells, rows, and columns. `values` is a nonempty array of equal-length arrays.
  Optional header arrays must match the row or column count.
- `vector(values, id: "vector", at: (0, 0), orientation: "column",
  cell-size: (0.9, 0.65), row-gap: 0, column-gap: 0, label: none, digits: 3, auto-width: auto)`:
  a row or column vector with entry ids `vector/0`, `vector/1`, etc. The shared
  `vector/entry` tag selects values without selecting its title.
- `scene(nodes: (), edges: (), enclosures: (), ..extra)`: a scene record with
  optional extra metadata. Component records also expose numeric minimum `width`
  and `height` for their cell bodies; these exclude titles and external headers.
- `combine(..parts)`: merge scene records into one scene. Extra metadata is not
  carried over; use unique component ids when composing.
- `render(part, ..style)`: render a scene using the same options as `diagram`.

Matrix and vector widths grow automatically to fit rendered values and column
headers, with at
least `0.75em` padding on each side, measured inside the highlighted border.
Override this with, for example, `cell-padding: 1em` on `render`, `attention`,
`embedding-lookup`, or the other diagram helpers. `cell-size` supplies the minimum
width and height. Row labels also contribute to row height; column headings and
titles reserve vertical clearance above the table. Each column accommodates its widest entry, including minus signs and
decimal places. At render time, occupied column bands expand and connected blocks,
arrows, and enclosures move with them; existing gaps are preserved. Aligned grids
share column spacing. Measurements use the diagram's `font`, `text-size`, and
`unit`, before highlighting, hiding answers, or applying stage visibility, so all
teaching variants keep the same geometry. Use `auto-width: false` on a matrix or
vector to retain fixed cell widths.

Use the normal `node` and `transition` constructors to add custom annotations and
connections to a scene. All scene nodes remain ordinary inspectable dictionaries.

## Text structure

These helpers visualize supplied tokenizations and annotations. They do not run
a tokenizer, named-entity recognizer, or parser. Every helper accepts the shared
highlight, dimming, font, and exercise-blank options. Their scene variants expose
the annotations in `.data` for inspection and composition.

### Source characters and tokenization

```typ
#tokenization("We can't wait.", ("We", "ca", "n't", "wait", "."),
  highlight: "token/2",
)
```

`tokenization(source, tokens, offsets: auto, show-offsets: true,
char-width: 0.42, ..style)` shows source characters, token boundaries, alignment
arrows, the resulting tokens, and optional half-open source ranges. Dots mark
whitespace. Offset labels use separate lanes when they need more horizontal
space. `char-width` must be at least 0.3 diagram units.

Offsets are **zero-based Unicode grapheme-cluster indices**, matching the
character grid: combining accents and joined emoji occupy one position. Convert
external offsets to this unit before passing them. With `offsets: auto`, token
strings must match the source in sequence; only whitespace may be skipped.
For normalized token labels, supply an explicit source range for each token:

```typ
#tokenization("unhappy", ("un", "##happy"),
  offsets: ((0, 2), (2, 7)),
)
```

Explicit ranges must be nonempty, ordered, non-overlapping, and within the
source. They must cover all non-whitespace characters. The displayed token can
differ from the source substring, as with a continuation marker.

`tokenization-data(source, tokens, offsets: auto)` returns `characters`,
`tokens`, `offsets`, and `source-pieces` (the actual substrings).
`tokenization-scene` accepts the rendering helper's data/layout arguments and
returns a scene. `show-offsets: false` hides range labels while retaining their
layout space.

Select `token/I` to highlight a token's source characters, bracket, alignment
arrow, token box, and range together. `source/I` selects a source character,
`whitespace` selects whitespace cells, and `tokens/I`, `offsets/I`, and
`alignment/I` select individual outputs. `blank: "offsets"` makes an offset
exercise; `blank: "tokens"` hides only the token labels.

### Word-to-subword alignment

```typ
#subword-tokenization(("unhappiness", "helps"),
  (("un", "##happi", "##ness"), ("help", "##s")),
  highlight: "word/0", dim: true,
)
```

`subword-tokenization(words, pieces, show-indices: true, ..style)` displays one
word row and its corresponding subword pieces. Supply one nonempty piece array
per word. Piece strings and markers are preserved literally, so illustrative
WordPiece, SentencePiece, or byte-level BPE labels can be displayed. The helper
does not validate a model's vocabulary or infer splits from the word spelling.

`subword-data(words, pieces)` returns `words`, `pieces`, `flat-pieces`,
`word-indices` (the parent word for each flat piece), and `ranges` (half-open
piece-index ranges per word). `subword-scene` returns the composable scene.

`word/I` selects a word and all its pieces and connections; `pieces/J` selects
one flat piece; `piece/I/J` selects piece J within word I; `indices/J` and
`alignment/J` select its index and connection. `blank: "pieces"` leaves empty
subword boxes for an exercise. Hidden indices retain their layout space.

### Spans and BIO annotations

```typ
#span-annotations(
  ("Ada", "Lovelace", "worked", "in", "London", "."),
  (span(0, 2, "PER", id: "person"), span(4, 5, "LOC", id: "place")),
  highlight: "spans/person",
)
```

`span(start, end, label, id: none)` describes a nonempty **half-open token range**.
These indices count tokens, whereas the tokenization helper's offsets count
source graphemes. Labels and optional ids are nonempty strings.

`span-annotations(tokens, spans, bio: auto, widths: auto, gap: 0.3, ..style)`
draws token boxes, span brackets, and labels. Flat spans receive a derived strict
BIO/IOB2 row. Nested or overlapping spans occupy separate bracket lanes; their
single BIO row is omitted automatically. `bio: true` requires non-overlapping
spans, and `bio: false` always omits that row. Inner spans occupy lower lanes
than enclosing spans. Empty span arrays are supported.

`bio-tags(tokens, spans)` derives strict BIO tags from non-overlapping spans.
`bio-spans(tags)` performs the inverse and rejects an I-tag that does not
continue the same entity. Consecutive B-tags remain separate entities even when
they share a label. To visualize an existing BIO sequence, pass `bio-spans(tags)`
to `span-annotations`.

`span-data(tokens, spans, bio: auto)` returns `spans` with resolved ids and
bracket lanes, `bio` (or `none`), the `lanes` count, and `flat`. Span dictionaries
with `start`, `end`, `label`, and optional `id` fields are also accepted.
`span-scene` returns the scene. `widths` can specify one positive diagram-unit
width per token; otherwise widths are measured at render time from the actual
word and BIO labels, with `cell-padding` on both sides. Token/BIO pairs share a
width, long labels grow the boxes, and span brackets follow the resized tokens.
Box heights and BIO row positions also grow when needed to preserve the requested
font size. Explicit `widths` retain fixed widths and the existing shrink-to-fit
behavior when a label cannot fit.

Select `spans/ID` to highlight an annotation, its tokens, and its BIO labels;
default ids are the original span array indices. `token/I` selects an individual
token and its BIO label. `blank: "bio"` leaves empty tagging cells, while
`blank: "span-labels"` hides entity class labels and retains the brackets.

### Dependency trees

```typ
#dependencies(
  ("She", "enjoys", "natural", "language", "processing", "."),
  (1, none, 3, 4, 1, 1),
  ("nsubj", "root", "amod", "compound", "obj", "punct"),
  pos: ("PRON", "VERB", "ADJ", "NOUN", "NOUN", "PUNCT"),
  highlight: "arc/4",
)
```

`dependencies(tokens, heads, relations, pos: none, widths: auto,
gap: 0.45, arc-rise: 0.55, ..style)` draws arrows **from head to dependent** above
the token row, with optional POS labels below it. Heads are zero-based token
indices; `none` denotes the single root. The arrays must describe a connected,
acyclic, single-head tree with exactly one root. No parser or annotation scheme
is assumed beyond this tree format.

Separate connection points, nested arch heights, and a relation-label placement
pass keep projective arcs nested and seek clear label positions. Non-projective
crossings are preserved. Token boxes use measured widths and heights by default,
without reducing their label font. Ports follow the resized boxes; projective
arches retain nesting and relation labels are fitted to their actual text bounds.
`gap`, explicit token `widths`, and `arc-rise` provide
layout control for denser trees or larger text. Layout does not change the
supplied heads or relation labels.

`dependency-data(tokens, heads, relations)` returns `root`, `heads`, `relations`,
non-root `arcs`, `crossing-pairs`, and `projective`. Crossing pairs identify edges
by their dependent indices and include crossings with the artificial root edge.
`dependency-scene` accepts the rendering helper's data/layout arguments and
returns the scene.

`arc/D` selects the incoming dependency of token D, its endpoint words, and their
POS labels. `token/I` selects a token and its incident edges. `pos/I` selects a
POS label. `relations` selects relation edges and their labels; `blank: "relations"`
hides labels while retaining the arrows and source tokens. `blank: "pos"` makes
a POS-label exercise.

## Embedding lookup

```typ
#embedding-lookup(
  ("the", "cat", "sleeps"),
  ((0.1, 0.2), (0.8, -0.3), (0.2, 0.7)),
  "cat",
)
```

`embedding-lookup(vocabulary, embeddings, token, digits: 3, highlight: auto,
..style)` draws a one-hot vector, an embedding table labelled by vocabulary
entry, and the selected row as an output vector. The default highlight follows
the selected entry and lookup path. Set `highlight: ()` to remove it, or supply
your own selection. `blank: "result/entry"` creates an exercise with empty output
cells and exactly the solution's dimensions.

`embedding-data(vocabulary, embeddings, token)` returns `index`, `one-hot`,
`result`, `rows`, and `dimensions`. Vocabulary entries must be unique strings,
the token must occur in the vocabulary, and the embedding table must contain one
finite numeric row per entry. `embedding-scene(..., digits: 3)` returns the same
diagram as a scene with the computed information in `.data`, for composition or
inspection. No tokenizer or trained embedding model is implied; supply the
vocabulary and values you want to teach.

Useful component ids are `token`, `one-hot`, `table`, `result`, and `formula`.
The lookup connections have ids `select`, `select-row`, and `lookup`, all
selectable together with the `lookup` tag.

## CBOW and skip-gram

```typ
#cbow(("the", "sleeps"), "cat")
#skip-gram("cat", ("the", "sleeps"))
```

`cbow(context-words, target, embeddings: none, pooling: "mean",
output-weights: none, vocabulary: none, digits: 3, ..style)` shows context words,
their shared input embeddings, a pooling operation, and a prediction of the
center word. Supply one embedding vector per context word to calculate the
hidden vector; `pooling` can be `"mean"` or `"sum"`. Repeated context words remain
separate occurrences and participate in pooling separately.

`skip-gram(center, context-words, embedding: none, output-weights: none,
vocabulary: none, digits: 3, ..style)` shows the center embedding and prediction
of each context target. There is **one shared output distribution**, reused for
every target. Repeated targets remain separate training pairs; the diagram does
not create a separate output matrix for each position.

Both helpers work symbolically without numeric vectors. To calculate vocabulary
probabilities, provide numeric vectors plus `output-weights` and `vocabulary`:

```typ
#cbow(("the", "sleeps"), "cat",
  embeddings: ((1, 0), (0, 2)),
  output-weights: ((1, 0, -1), (0, 1, 1)),
  vocabulary: ("the", "cat", "sleeps"),
  highlight: ("pool", "hidden", "target"),
)
```

The output matrix has shape **embedding dimension × vocabulary size**. The
helpers compute `logits = h W_out` and `p = softmax(logits)`, without a bias or
nonlinear hidden activation. These views illustrate the full-softmax model;
negative sampling is a different objective and is not represented here. The
output vocabulary must contain the displayed training target(s).

`cbow-data(embeddings, pooling: "mean", output-weights: none)` returns `hidden`,
`logits`, `probabilities`, `pooling`, and the context `count`.
`skip-gram-data(embedding, output-weights: none)` returns `hidden`, `logits`, and
`probabilities`. Without output weights, the latter two fields are `none`.
`cbow-scene` and `skip-gram-scene` accept their rendering helper's data arguments
and return composable scenes with these calculations in `.data`; symbolic scenes
have `.data` set to `none`.

Useful selectors:

- CBOW: `context/I` selects a context word, its embedding, and its path to the
  pool; `pool` selects pooling; `hidden` selects the pooled vector; `target`
  selects the target word or its vocabulary probability.
- Skip-gram: `center`, `hidden`, and `decoder` select the shared computation;
  `pair/I` selects a context target and its connection, plus its probability and
  vocabulary label when numerical outputs are present.
- Both: `output-weights/row/R/col/C` selects an output weight;
  `probabilities/I` selects a probability. Use `blank: ("hidden/entry",
  "probabilities/entry")` for an exercise with empty numeric output cells.

## Query, key, and value projections

```typ
#let inputs = ((1, 0), (0, 1), (1, 1))
#let wq = ((1, 1), (0, 1))
#let wk = ((1, 0), (1, 1))
#let wv = ((1, 0), (0, 2))

#qkv-projection(inputs, wq, wk, wv,
  tokens: ("the", "cat", "sleeps"),
  cell: ("Q", 2, 1),
)
```

`qkv-projection(inputs, wq, wk, wv, tokens: none, cell: ("Q", 0, 0),
digits: 3, highlight: auto, ..style)` displays the three matrix calculations
`Q = X W^Q`, `K = X W^K`, and `V = X W^V`, repeating the same input X for each.
Each input row is one token. If X has shape n × d, the Q/K weights have shape
d × d_k and the V weights have shape d × d_v. Query and key dimensions must match;
value dimension may differ. These are bias-free projections.

`cell` selects a projected output cell using **zero-based** indices: matrix name
(`"Q"`, `"K"`, or `"V"`), token row, output column. Its input row, weight column,
and output cell are highlighted together, and the dot product is expanded with
actual numbers. Other lanes show the general projection equation. `cell: none`
shows general formulas without a default highlight. `highlight` can override the
automatic selection.

`qkv-data(inputs, wq, wk, wv)` returns `queries`, `keys`, `values`, `tokens`
(the token count), `input-dimensions`, `key-dimensions`, and `value-dimensions`.
`qkv-scene` accepts the rendering helper's data arguments and returns the scene
with these computed matrices in `.data`.

Useful ids and tags:

- `inputs/Q/row/R` selects an input row in the query lane; use `inputs/K` or
  `inputs/V` for the other lanes. `inputs` selects all three input copies.
- `weights/Q/col/C` selects a query weight column; replace Q with K or V as needed.
- `Q/row/R/col/C` selects one projected value, with equivalent K and V ids.
- `projection/Q` selects the entire query lane. `calculation/Q` selects its
  arithmetic explanation.
- `token/R` selects the input and projected row for token R across all lanes.

Use `blank: ("Q/row", "K/row", "V/row", "calculation")` for a projection worksheet.
Blanks retain the solution's layout and cell sizes.

## Attention calculations by hand

```typ
#let inputs = ((1, 0), (0, 1), (1, 1))
#let wq = ((1, 1), (0, 1))
#let wk = ((1, 0), (1, 1))
#let wv = ((1, 0), (0, 2))
#attention-calculation(inputs, wq, wk, wv,
  tokens: ("the", "cat", "sleeps"),
  query-index: 2,
  key-index: 1,
)
```

`attention-calculation(inputs, wq, wk, wv, tokens: none, query-index: 0,
key-index: 0, mask: (), scale: auto, digits: 3, highlight: auto, ..style)`
computes the projections first, then shows attention for the chosen query row.
Below the full numerical attention diagram, it expands the chosen query–key dot
product and scaling, the softmax fraction, and the weighted value contribution.
The default highlight follows that query and key through the calculation.

Softmax is shown using the stable identity
`exp(s_i - m) / sum_j exp(s_j - m)`, where m is the largest unmasked score.
Masked denominator terms are zero. A selected masked key shows its negative
infinity score and zero contribution directly. `mask` and `scale` have the same
meaning as in `attention` below.

All calculations retain full precision; only displayed values are rounded.
Expanded formulas use approximate equality when values have been rounded. The
worked score and softmax steps retain three extra decimal places before final
contributions are rounded to `digits`. Keep full precision on a calculator before
rounding the final answer.

`attention-calculation-scene` accepts the same data arguments and returns the
scene. Its `.data` contains the existing attention results plus `.projections`
(the Q/K/V data), `.query-index`, and `.key-index`.

All ordinary attention selectors apply. `calculation/score`,
`calculation/weight`, and `calculation/contribution` select individual worked
steps. To make a worksheet, use `blank: ("scores/entry", "weights/entry",
"contributions/row", "result/entry", "calculation")`.

## Single-query attention

```typ
#attention(
  (1, 0),                         // query
  ((1, 0), (0, 1), (1, 1)),       // keys
  ((2, 0), (0, 2), (2, 2)),       // values
  tokens: ("the", "cat", "sleeps"),
  highlight: ("query", "item/1"),
  dim: true,
)
```

`attention(query, keys, values, tokens: none, mask: (), scale: auto,
stage: "result", digits: 3, ..style)` calculates and draws scaled dot products,
softmax probabilities, per-token weighted value vectors, and their sum. The
default scale is `1 / sqrt(query.len())`; `scale: 1` gives unscaled dot products.
Keys must match the query's dimension. There must be one equal-length value row
per key; value dimension may differ from key dimension.

`mask` contains the **zero-based indices to exclude**, e.g. `mask: (2,)`.
Masked scores display negative infinity, masked probabilities are exactly zero,
and their weighted value vectors are zero. At least one key must remain unmasked.
Softmax subtracts the maximum allowed score before exponentiation.

The numerical data is computed at full precision; `digits` only rounds displayed
numbers. The figure is a small teaching example, not a trained attention model.

`stage` can be `"inputs"`, `"scores"`, `"weights"`, or `"result"`. Every stage
uses the same scene and bounds, reserving space for the subsequent calculations.
Use these stages on successive slides. `blank: ("scores/entry", "weights/entry",
"contributions/row", "result/entry")` leaves calculation cells empty for an
exercise while retaining their borders.

`attention-data(query, keys, values, mask: (), scale: auto)` returns `scores`
(including masked negative infinities), `weights`, `contributions`, `result`,
and the applied `scale`. `attention-scene` accepts the rendering helper's data
arguments, returns its scene, and exposes the same calculations in `.data`.

Component ids are `query`, `tokens`, `keys`, `scores`, `weights`, `values`,
`product`, `contributions`, `sum`, and `result`. Row-wise edge ids are `key/I`,
`score/I`, `normalize/I`, `apply/I`, `multiply/I`, `contribution/I`, and `sum/I`;
the final output edge is `output`. Use `item/I` to follow one input token across
all the corresponding rows and connections. The shared query and final result
remain independently selectable.

## Dense networks

```typ
#network((2, 2, 1),
  weights: (((3, 1), (1, 2)), ((2, 1),)),
  biases: ((1, -2), (-0.5,)),
  layer-labels: ([Input], [Hidden], [Output]),
)
```

`network(layers, ..options)` generates a fully connected network. `layers` is an
array of at least two positive integer neuron counts. Classic shows directed
edges; minimal architecture views omit arrowheads unless requested.

| Option | Default | Meaning |
| --- | --- | --- |
| `weights` | `none` | `[connection-layer][target][source]` matrices |
| `biases` | `none` | `[non-input-layer][target]` vectors, shown inside nodes |
| `labels` | `none` | Content arrays per layer, overriding generated node labels |
| `layer-labels` | `none` | One caption per layer |
| `gap` | `auto` | Starts at `(4, 2.3)`; widens labelled networks when boxes need more room |
| `diameter` | `1.6` | Neuron diameter |
| `weight-style` | `"inline"` | Small weight boxes integrated into edges; `"plain"` uses unboxed labels |
| `weight-placement` | `"auto"` | Measure and stagger labels; `"fixed"` places every weight at 35% |
| `theme` | `minimal` | Built-in name or custom theme record |
| `show-labels` | `auto` | Follow the theme for architecture labels; supplied labels or numerical parameters enable them |
| `arrows` | `auto` | Follow the architecture/calculation edge role; a boolean explicitly chooses arrowheads |

Remaining named arguments go to `diagram`. In classic, without explicit labels
or biases, neurons show zero-based x/h/y indices. Weight labels use measured bounds to avoid
each other and neurons, and favour positions with fewer crossing edges. Inline
boxes sit directly on their edges; each edge stops at its box and continues from
the opposite side. Boxes have transparent fills. Automatic spacing can widen
layers to make room; an explicit `gap: (x, y)` stays fixed. Placement is a greedy
search, so tightly constrained gaps or very large labels can still exhaust the
available space. Dense networks can also have other edges crossing a weight box.
Use `weight-style: "plain"` for unboxed labels, or `weight-placement: "fixed"` to
disable staggering. This helper targets small teaching networks; for large
layers, construct a schematic with `node` and
`transition` instead of drawing every connection.

## Recurrent networks

```typ
#recurrent((
  (input: $x_1$,),
  (input: $x_2$, hidden: $h_1$, memory: $c_1$),
  (input: $x_3$, hidden: $h_2$, memory: $c_2$, output: $y$),
), cell: [LSTM], memory: true)
```

`recurrent(steps, cell: [RNN], memory: false, gap: 3.2, ..style)` draws a sequence
of cell boxes. Each step is a dictionary:

- `input`: optional content below the cell; omitted or `none` hides it.
- `output`: optional content above the cell; omitted or `none` hides it.
- `hidden`: label on the incoming hidden-state edge, starting with the second step.
- `memory`: label on the incoming cell-state edge, when `memory: true`.

Default state labels are h/c with the incoming edge index, starting at 1.
`cell` changes the label inside every box. `memory: true` adds a separate routed
cell-state edge. `gap` must exceed the minimum cell width of 1.6 units. Remaining
named arguments go to `diagram`. Each call is a fresh diagram; no global counters
or mutable document state are used. `recurrent-scene` returns the same layout as a
composable scene. Hidden and memory labels reserve measured space above their
channels; `hidden` and `memory` select those connection groups.

## LSTM cell internals

```typ
#lstm-cell()
#lstm-cell(detail: "compact", cell-fill: none)
```

`lstm-cell(detail: "expanded", gate-fill: auto, operation-fill: auto,
cell-fill: auto, ..style)` draws a standard LSTM without peephole
connections. It includes concatenation of the previous hidden state and current
input, a forget gate, input gate, candidate, output gate, and explicit cell-state
and hidden-state paths inside a dashed enclosure.

The expanded view implements
`c_t = f_t ⊙ c_(t-1) + i_t ⊙ g_t` and `h_t = o_t ⊙ tanh(c_t)`.
The compact view combines the input gate and candidate product into one update
block. Both views retain the output tanh. The upper output is the same h_t as the
right output; a separate prediction head is not implied. Remaining named
arguments go to `diagram`, except `enclosures` which is supplied by this helper.

`lstm-scene` accepts the cell's layout arguments and returns a composable scene.
Gate outputs reserve measured label clearance, and the gate boxes and operation
lanes leave room for subscripts without label backgrounds.

## GRU cells

```typ
#gru-cell(highlight: "reset-path", dim: true)
#gru-cell(highlight: "update-path", dim: true)
```

`gru-cell(stage: "result", gate-fill: auto, operation-fill: auto,
cell-fill: auto, ..style)` draws the reset gate, update gate, candidate
construction, and weighted blend into the next hidden state. Repeated x/h input
labels refer to the same input and previous state, reused by different branches.
The old state receives z and the candidate receives 1 − z.

The calculation follows [PyTorch's reset-after GRU equations](https://docs.pytorch.org/docs/stable/generated/torch.nn.GRU.html):
the reset gate scales the recurrent candidate affine term, including its bias.
This placement differs from the reset-before formulation in the original GRU.
The diagram and calculator consistently use reset-after.

The diagram abbreviates the packed affine terms as `a = x W_i + b_i` and
`b = h_previous W_h + b_h`, split into reset, update, and candidate chunks:

```text
r = sigmoid(a_r + b_r)
z = sigmoid(a_z + b_z)
n = tanh(a_n + r ⊙ b_n)
h = z ⊙ h_previous + (1 − z) ⊙ n
```

`stage` can be `"gates"`, `"candidate"`, or `"result"`. Hidden later parts retain
their geometry across stages. Shared `highlight`, `dim`, and `blank` options work
as in other diagrams. The symbolic view includes no numerical parameters.

```typ
#gru-calculation((1,), (0.5,),
  ((1, -1, 2),),        // input weights: input dimension × 3H
  ((0.5, 1, -1),),     // recurrent weights: H × 3H
  input-bias: (0, 0, 0.1),
  hidden-bias: (0, 0, 0.2),
)
```

`gru-calculation(x, previous, input-weights, hidden-weights, input-bias: none,
hidden-bias: none, stage: "result", digits: 3, ..style)` calculates one GRU step,
inserts gate/candidate/output values, and adds parameter and affine-result tables.
Use small vectors for hand exercises. Display rounding does not affect the
calculation. Omitted bias vectors are zeros.

The matrices use this package's row-vector convention: input weights have shape
input dimension × 3H, recurrent weights H × 3H, and each bias has 3H entries.
Packed columns are **all reset coordinates, then all update coordinates, then
all candidate coordinates**. Transpose PyTorch's `weight_ih` and `weight_hh`
before supplying them; bias order is unchanged. The standalone Typst package
does not require PyTorch.

`gru-data` takes the calculator's numerical arguments and returns `reset`,
`update`, `candidate`, `retained`, `proposed`, and `result`; it also includes `x`,
`previous`, both weight/bias arrays, and the packed `input-affine` and
`hidden-affine` vectors. The sigmoid calculation remains stable for large gate
preactivations.

`gru-scene(data: none, stage: "result", digits: 3, gate-fill: auto,
operation-fill: auto, cell-fill: auto)` returns the composable cell scene.
Pass a `gru-data` result for numerical values or leave `data: none` for symbols.
The record retains the supplied calculations in `.data`.

Useful selectors:

- `reset-path`, `update-path`, `candidate-path`, and `blend` select computation paths.
- `reset`, `update`, `candidate`, and `result` select individual value boxes/titles.
- `reset-gate`, `update-gate`, `complement`, `reset-product`, `retain`, `propose`,
  and `mix` select individual operations.
- `parameters` selects the parameter tables; `affine` selects the calculated
  affine tables. Matrix cell selectors work within these components.
- `blank: "answers"` hides numerical gate, candidate, output, and affine answers,
  keeping inputs, parameters, symbols, and equations visible for an exercise.

## Transformers

The transformer helpers use the shared theme and typography, transparent labels, automatically
sized numeric cells, and selectors as the earlier diagrams. All architecture
views are created from dimensions and model options; no coordinates are needed.

```typ
#transformer(highlight: "cross-attention")
```

`transformer(kind: "encoder-decoder", encoder-layers: 6, decoder-layers: 6,
model-size: 512, heads: 8, kv-heads: auto, ff-size: 2048, norm: "post",
normalization: "layer", position: "sinusoidal", ..style)` draws an overview.
`kind` can also be `"encoder-only"` or `"decoder-only"`. `position` accepts
`"sinusoidal"`, `"learned"`, `"rotary"`, or `"none"`. Additive position vectors are
added at the embeddings; RoPE is identified as a Q/K rotation inside attention.
The original post-norm sinusoidal configuration shows the square-root embedding
scale. Pre-norm stacks show their final normalization outside the block.

```typ
#transformer(kind: "decoder-only", norm: "pre",
  normalization: "rms", position: "rotary")
```

`transformer-block(kind: "encoder", norm: "post", normalization: "layer",
heads: 8, kv-heads: auto, model-size: 512, ff-size: 2048, activation: "relu",
dropout: false, stage: "result", ..style)` expands one block. Choose `"decoder"`
for causal self-attention plus encoder cross-attention, or `"decoder-only"` for
causal self-attention without the encoder branch. The feed-forward activation
can be `"relu"`, `"gelu"`, or `"swiglu"`. `dropout: true` marks training-time
dropout on each sublayer output. Normalization is `"layer"` or `"rms"`.

```typ
#transformer-block(kind: "decoder", highlight: "cross-attention")
```

Sublayer residuals branch before the operation and join its addition. Pre-norm
normalizes the sublayer input; post-norm normalizes the sum. Use the selectors
`attention`, `cross-attention`, `feed-forward`, `normalization`, and `residual`.
Stages `"inputs"`, `"attention"`, `"cross-attention"`, `"feed-forward"`, and
`"result"` retain identical bounds. `transformer-scene` and
`transformer-block-scene` expose these layouts as records.

### Full attention matrices and masks

```typ
#attention-matrix(((1, 0), (0, 1)), ((1, 0), (0, 1)),
  ((2, 0), (0, 2)), causal: true, highlight: "query/1")
```

`attention-matrix(queries, keys, values, causal: false, key-mask: (), mask: none,
query-tokens: none, key-tokens: none, scale: auto, stage: "result", digits: 3,
..style)` calculates every query row. Q and K must have the same feature width;
K and V must have the same number of rows. Different query and key lengths
support cross-attention. `causal: true` requires equal lengths.

`key-mask` contains blocked zero-based key indices. `mask` is an optional
query-by-key boolean matrix where **true blocks** the pair. Both masks and the
causal mask are combined before row-wise softmax. Every query needs at least one
unmasked key. The default scaling is `1/sqrt(d_k)`; a custom `scale` must be
positive. `attention-matrix-data` returns `queries`, `keys`, `values`, `scores`
(after masking, including negative infinity), `weights`, `result`, `mask`, and
`scale`. `attention-matrix-scene` adds the composable layout.

`query/I` follows a query row through Q, scores, weights, and results. `key/J`
follows a K/V row and the corresponding score/weight columns. `masked` selects
blocked pairs. `blank: "answers"` hides weights and results. Stages are
`"inputs"`, `"scores"`, `"weights"`, and `"result"`.

```typ
#attention-mask(4, kind: "prefix", prefix-length: 2, highlight: "blocked")
```

`mask-data(length, kind: "causal", valid-length: auto, prefix-length: 0)` returns
a square boolean mask. Kinds are `"causal"`, `"padding"`, and `"prefix"`.
`valid-length` masks padded keys. A prefix mask lets its initial `prefix-length`
positions attend bidirectionally; continuation positions remain causal.
Padded query/loss positions must be excluded separately.
`attention-mask` renders an additive mask using 0 and negative infinity; it also
accepts `tokens: none` and rendering styles. `attention-mask-scene` returns its
scene, with the boolean mask in `.data`. Select `blocked` or `allowed`.

`attention-map(weights, query-tokens: none, key-tokens: none, mask: none,
show-values: true, digits: 3, ..style)` draws an attention heatmap with a legible
light-to-blue scale, optional numbers, and grey masked cells. Values must lie in
[0, 1]; supplied masked entries must be zero. Hiding values retains their widths.
`attention-map-scene` exposes the layout and `.data`. Its selectors are `query/I`,
`key/J`, `masked`, and `weights`. Pass `.weights` and `.mask` from
`attention-matrix-data` to visualize a calculation directly.

### Multi-head, multi-query, and grouped-query attention

```typ
#multi-head-attention(heads: 4, kv-heads: 2, model-size: 8,
  highlight: "kv-group/0")
```

`multi-head-attention(heads: 4, kv-heads: auto, model-size: 512, kind: "self",
causal: false, stage: "result", ..style)` shows Q projections, shared K/V
projections, attention heads, concatenation, and the output projection.
`kind: "cross"` changes the Q and K/V sources to decoder and encoder states.
Query heads must be a positive multiple of KV heads, and `model-size` must be
divisible by query heads. `kv-heads: auto` uses one K/V projection per query head;
`kv-heads: 1` is MQA; intermediate counts express GQA.
`head/I`, `kv-group/G`, `projections`, `concat`, and `projection` are selectors.
Stages are `"inputs"`, `"heads"`, `"concat"`, and `"result"`.
`multi-head-scene` returns the record.

```typ
#let a = (wq: ((1,), (0,)), wk: ((1,), (0,)), wv: ((1,), (0,)))
#let b = (wq: ((0,), (1,)), wk: ((0,), (1,)), wv: ((0,), (1,)))
#multi-head-calculation(((1, 0), (0, 1)), (a, b), ((1, 0), (0, 1)))
```

`multi-head-data(inputs, heads, output-weights, memory: none, causal: false,
key-mask: (), mask: none)` accepts head records containing `wq`, `wk`, and `wv`.
All matrices use the row-vector convention. `memory` supplies K/V inputs for
cross-attention. Reuse `wk` and `wv` in head records to express KV sharing.
Head outputs concatenate in record order, then multiply by `output-weights`.
The record exposes `heads`, `concatenated`, `result`, `inputs`, `memory`, and
`output-weights`. `multi-head-calculation` adds `digits: 3` and rendering styles;
`multi-head-calculation-scene` exposes its numeric panels. `answers` selects
computed head outputs, concatenation, and results.

### Additive and rotary positions

```typ
#positional-encoding(("the", "cat"), dimensions: 2,
  embeddings: ((1, 0), (0, 1)), highlight: "positions")
```

`positional-data(length, dimensions, base: 10000, offset: 0)` returns `positions`,
`result`, `base`, and `dimensions` for the standard sine/cosine encoding.
`positional-encoding(tokens, dimensions: 4, embeddings: none,
method: "sinusoidal", position-values: none, base: 10000, offset: 0,
embedding-scale: 1, digits: 3, ..style)` shows embeddings, positions, and their sum.
For `method: "learned"`, supply `position-values` or leave them symbolic. Numeric
results require both numeric embeddings and numeric positions. `embedding-scale`
multiplies the embeddings before addition; use `calc.sqrt(d)` for the original
transformer's scaling. `positional-encoding-scene` exposes `.data` and the scene.

```typ
#rotary-encoding(((1, 0), (1, 0)), positions: (0, 1))
```

`rotary-data(inputs, positions: auto, base: 10000, pairing: "adjacent")` requires
an even feature width and returns `inputs`, `positions`, `angles`, `result`,
`pairing`, and `base`. Default positions start at zero. `pairing: "adjacent"`
pairs consecutive coordinates; `"halves"` pairs coordinate i with i+d/2.
`rotary-encoding` adds `digits: 3` and styles; `rotary-encoding-scene` returns the
scene. Apply the same pairing and base to projected Q and K. V is unchanged.
These helpers implement basic RoPE without model-specific frequency rescaling.

### Feed-forward layers, residuals, and normalization

```typ
#feed-forward(activation: "silu", gated: true, highlight: "gate")
#residual-connection(highlight: "residual")
```

`feed-forward(model-size: 512, hidden-size: 2048, activation: "relu",
gated: false, ..style)` diagrams expansion, activation, and output projection.
The same weights act independently at every position. `gated: true` adds a
separate activated gate; `activation: "silu"` gives SwiGLU. Other activations are
`"relu"` and `"gelu"`. `feed-forward-scene` returns the schematic.
`residual-connection(body: $F(X)$, ..style)` shows the bypass and addition;
`residual-scene` returns it. `residual-data(inputs, updates)` adds two identically
shaped numeric token matrices and exposes `inputs`, `updates`, and `result`.

```typ
#feed-forward-calculation(((1, -2),),
  ((1, 2, -1), (0, 1, 1)), ((1, 0), (0, 1), (1, 1)),
  b1: (0, 1, 2), b2: (2, -1))
```

`feed-forward-data(inputs, w1, w2, b1: none, b2: none, activation: "relu",
gate-weights: none, gate-bias: none)` exposes `projected`, `gate`, `activated`,
`hidden`, `result`, and the input/output/gate bias vectors. W1 has shape d×f;
W2 has shape f×p. The optional gate matrix also has shape d×f. The gated formula
is `(X W1+b1) * activation(X Wg+bg)`, followed by W2 and b2. Omitted biases are
zero. GELU uses the standard tanh approximation; SiLU uses a stable sigmoid.
`feed-forward-calculation` adds `digits: 3` and styles;
`feed-forward-calculation-scene` exposes its panels. `answers` hides computed
values while retaining supplied weights and biases.

```typ
#normalization(((1, 3), (2, 2)), kind: "layer",
  gain: (2, 1), bias: (0, 0.5), highlight: "normalized")
```

`normalization-data(inputs, kind: "layer", gain: none, bias: none,
epsilon: 0.00001)` works over the features of each token row, using population
variance. `kind: "rms"` divides by the root mean square without centering.
Default gain is one and default bias is zero. The record exposes `means`
(centering offsets, zero for RMSNorm), `variances` (mean squares for RMSNorm),
`denominators`, `normalized`, `result`, `gain`, `bias`, and `epsilon`.
`normalization` adds `digits: 3` and styles; `normalization-scene` returns the
layout. The diagram displays the actual affine parameters and epsilon.
`blank: "answers"` hides computed statistics, normalized values, and results.

### Whole-block numerical calculations

`transformer-block-data(inputs, heads, output-weights, w1, w2, norm: "pre",
normalization: "layer", normalizations: (), epsilon: 0.00001, causal: false,
key-mask: (), memory: none, cross-heads: none, cross-output-weights: none,
memory-mask: (), b1: none, b2: none, activation: "relu", gate-weights: none,
gate-bias: none)` composes the attention, residual, normalization, and FFN
calculations. It exposes `self-attention`, optional `cross-attention`,
`feed-forward`, `result`, and `norm`; each sublayer contains its input, numerical
update, residual sum, normalization data, and result. These are deterministic
evaluation-mode calculations with no dropout.

For a decoder's cross-attention, supply `memory`, `cross-heads`, and
`cross-output-weights` together. Self-attention and memory key masks are separate.
`normalizations` can contain one `(gain: ..., bias: ...)` record per sublayer:
two for encoder/decoder-only blocks or three for decoder blocks.

```typ
#let h = (wq: ((1,), (0,)), wk: ((1,), (0,)), wv: ((1, 0), (0, 1)))
#let id = ((1, 0), (0, 1))
#transformer-block-calculation(((1, 3), (3, 1)), (h,), id, id, id,
  configuration: (norm: "pre", causal: true), blank: "answers")
```

`transformer-block-calculation` accepts the five positional data arguments,
`configuration: (:)` for the numerical options above, `digits: 3`, and styles.
`transformer-block-calculation-scene` returns its panels and `.data`.
Its `answers` group also hides intermediate inputs derived by preceding
sublayers, so a worksheet does not reveal earlier answers in a later row.

### Training, generation, caching, and the vocabulary head

```typ
#teacher-forcing(("the", "cat", "sat", "<eos>"))
#autoregressive(("the", "cat"), ("sat", "down"), highlight: "feedback")
```

`teacher-forcing(targets, bos: "<bos>", ..style)` aligns shifted decoder inputs
with next-token targets. Include an EOS token yourself when required. Its scene
constructor, `teacher-forcing-scene`, exposes `.data.inputs` and `.data.targets`.
`autoregressive(prompt, generated, strategy: "greedy", ..style)` draws the chosen
continuation and feeds each selected token into the next prefix. `strategy`
accepts `"greedy"`, `"sampling"`, or `"beam"` and labels the supplied hypothesis;
it does not run a model, sample, or perform beam search.
`autoregressive-scene` exposes this layout and token data. Select `feedback`,
`generated`, or `step/I`.

```typ
#kv-cache(("the", "cat"), phase: "decode", kv-heads: 2,
  head-size: 64, highlight: "cached")
```

`kv-cache(tokens, phase: "decode", kv-heads: 2, head-size: 64, layer: 0, ..style)`
shows one layer's cache. During `"prefill"`, tokens are the full prompt. During
`"decode"`, tokens are the **past context**, excluding the new token being
projected; the cache length increases by one. K/V shapes omit the batch axis and
use `(KV heads, positions, head size)`, so they reflect MHA/GQA/MQA sharing.
Old queries and hidden states are not part of this K/V cache. `kv-cache-scene`
exposes `.data.cache-shape`, `.data.phase`, and `.data.layer`. Select `query`,
`new`, `cached`, or `append`.

```typ
#language-model-head((1, 0), ((1, 0, -1), (0, 1, 1)),
  ("cat", "sat", "down"), target: "cat", highlight: "target")
```

`language-model-data(hidden, weights, bias: none, target: none)` projects one
hidden vector onto vocabulary logits and returns `logits`, `probabilities`,
`prediction`, and optional `loss`. `target` here is a zero-based vocabulary index;
the rendering helper `language-model-head(hidden, weights, vocabulary,
bias: none, target: none, digits: 3, ..style)` instead takes the target token.
It displays a stable negative-log-probability loss, even if the target's rounded
probability is zero. `language-model-scene` returns the panels and data.
`answers` selects computed logits, probabilities, and loss; `target` selects the
chosen target. To demonstrate tied embeddings, supply the transpose of the lookup
embedding matrix as the vocabulary weights.

The numerical conventions follow the original [Transformer](https://arxiv.org/abs/1706.03762),
[RoFormer](https://arxiv.org/abs/2104.09864), [RMSNorm](https://arxiv.org/abs/1910.07467),
[GLU variants](https://arxiv.org/abs/2002.05202), and [GQA](https://arxiv.org/abs/2305.13245)
papers. Architecture views intentionally describe the supplied configuration;
they do not load pretrained models.

## Examples

The [illustrated catalogue](catalogue.pdf) demonstrates every diagram family,
highlights, exercise blanks, and numerical calculations. Its
[source](catalogue.typ) evaluates the exact snippets displayed beneath each
heading. It uses Helvetica for headings and descriptions outside the diagrams,
with theme-controlled typography inside them. No other drawing package
is required.

Compile the catalogue directly from this repository's root directory:

```sh
typst compile --root . docs/catalogue.typ docs/catalogue.pdf
```

The [figure snippets](examples/) supply the catalogue. The README uses one
[overview image](previews/overview.png), built from [its source](overview.typ).
Copy a snippet into a document after importing nlpict.
Development guidance and checks are available in the [source repository](https://github.com/mm0097/nlpict).
