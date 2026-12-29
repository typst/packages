# CeTZ Feynman Lite

Draw Feynman diagrams with customizable propagators, vertices and momentum arrows
inside a CeTZ canvas.

Requires Typst 0.15.0 or newer and CeTZ 0.5.3.

## Quick start

![Electron self-energy](docs/readme-examples/self-energy.svg)

When working from a source checkout, replace the package import below with
`#import "lib.typ": feynman` in documents at the repository root.

```typst
#import "@preview/cetz:0.5.3"
#import "@preview/cetz-feynman-lite:0.2.0": feynman
#set page(width: auto, height: auto, margin: 8mm)

#cetz.canvas(length: 10mm, {
  feynman(
    ("i", "a", (particle: "fermion",
      momentum: (label: $p$, label-offset: auto))),
    ("a", "b", (particle: "fermion")),
    ("b", "o", (particle: "fermion")),
    ("a", "b", (particle: "photon")),
    incoming: ("i",), outgoing: ("o",),
  )
})
```

## Automatic layout

The self-energy example above needs only the connections and external roles.
The library traces the electron line from the incoming leg to the outgoing leg
and routes the photon above it. It also recognizes regular ladders with two or
four external legs.

Both drawings below use the same four-loop gluon graph (G6), scaled to fit.
With inference enabled, the three rungs line up and the external gluons share
a horizontal axis. The number of intersecting edge pairs drops from 11 to 0.

| Basic placement · `layout: (infer: false)` | Automatic placement · default |
|:---:|:---:|
| ![Four-loop gluon graph with intersecting lines](docs/readme-examples/ladder-basic.svg) | ![Four-loop gluon ladder with three vertical rungs](docs/readme-examples/ladder-inferred.svg) |

Explicit coordinates, edge paths, main lines and external ordering take
precedence. Unrecognized graphs use basic placement. To keep the previous
layout for an existing figure, set `layout: (infer: false)`.

### Momentum labels

Use `momentum: (label: $k_1$, label-offset: auto)` to measure a label at the
current canvas scale and clear its own arrow, including the arrowhead. The
arrow stays in place. The default fixed offset is 0.20 canvas units. For
crowded loops, increase the canvas unit to leave space between adjacent lines.

## Examples

### Gluon loop

![Gluon self-energy loop](docs/readme-examples/gluon-loop.svg)

Curly propagators with two independently routed internal edges.

```typst
#import "@preview/cetz:0.5.3"
#import "@preview/cetz-feynman-lite:0.2.0": feynman
#set page(width: auto, height: auto, margin: 8mm)

#cetz.canvas(length: 10mm, {
  feynman(
    ("i", "a", (particle: "gluon")),
    ("a", "b", (particle: "gluon",
      route: (side: "above", level: 1))),
    ("a", "b", (particle: "gluon",
      route: (side: "below", level: 1))),
    ("b", "o", (particle: "gluon")),
    incoming: ("i",), outgoing: ("o",),
    layout: (main-lines: (("i", "a", "b", "o"),)),
  )
})
```

### A custom interaction vertex

![Colored interaction vertex](docs/readme-examples/custom-vertex.svg)

Set a marker, fill and label without specifying vertex coordinates.

```typst
#import "@preview/cetz:0.5.3"
#import "@preview/cetz-feynman-lite:0.2.0": feynman
#set page(width: auto, height: auto, margin: 8mm)

#cetz.canvas(length: 12mm, {
  feynman(
    ("i", "v", (particle: "fermion")),
    ("v", "o", (particle: "fermion")),
    ("v", "g", (particle: "photon", style: (paint: blue))),
    vertices: (
      (id: "i", role: "incoming"),
      (id: "v", marker: "blob", size: 0.25,
        fill: blue.lighten(85%), stroke: 1pt + blue,
        label: $Gamma$, label-offset: (0, 0.5)),
      (id: "o", role: "outgoing"),
      (id: "g", role: "outgoing"),
    ),
  )
})
```

### Compton scattering: s channel

![Compton s channel](docs/readme-examples/compton-s.svg)

Incoming particles are on the left, outgoing particles on the right. The internal electron carries momentum `p₁ + k₁`.

```typst
#import "@preview/cetz:0.5.3"
#import "@preview/cetz-feynman-lite:0.2.0": feynman
#set page(width: auto, height: auto, margin: 8mm)

#cetz.canvas(length: 10mm, {
  feynman(
    ("i", "a", (particle: "fermion")),
    ("j", "a", (particle: "photon")),
    ("a", "b", (particle: "fermion",
      momentum: (label: $p_1 + k_1$, label-offset: 0.35,
        span: 0.5))),
    ("b", "o", (particle: "fermion")),
    ("b", "g", (particle: "photon")),
    vertices: (
      (id: "i", role: "incoming",
        label: $e^-(p_1)$,
        label-offset: (-0.8, 0)),
      (id: "j", role: "incoming",
        label: $gamma(k_1)$,
        label-offset: (-0.8, 0)),
      (id: "a"), (id: "b"),
      (id: "o", role: "outgoing",
        label: $e^-(p_2)$,
        label-offset: (0.8, 0)),
      (id: "g", role: "outgoing",
        label: $gamma(k_2)$,
        label-offset: (0.8, 0)),
    ),
    layout: (main-lines: (("a", "b"),),
      incoming-order: ("i", "j"),
      outgoing-order: ("o", "g")),
  )
})
```

### Compton scattering: u channel

![Compton u channel](docs/readme-examples/compton-u.svg)

The internal electron carries momentum `p₁ − k₂`. A small `crossing-gap` distinguishes the photon crossing from an interaction vertex.

```typst
#import "@preview/cetz:0.5.3"
#import "@preview/cetz-feynman-lite:0.2.0": feynman
#set page(width: auto, height: auto, margin: 8mm)

#cetz.canvas(length: 10mm, {
  feynman(
    ("i", "a", (particle: "fermion")),
    ("j", "b", (particle: "photon",
      route: (side: "below", level: 1))),
    ("a", "b", (particle: "fermion",
      momentum: (label: $p_1 - k_2$, label-offset: 0.35,
        span: 0.5))),
    ("b", "o", (particle: "fermion")),
    ("a", "g", (particle: "photon",
      route: (side: "below", level: 1))),
    vertices: (
      (id: "i", role: "incoming",
        label: $e^-(p_1)$,
        label-offset: (-0.8, 0)),
      (id: "j", role: "incoming",
        label: $gamma(k_1)$,
        label-offset: (-0.8, 0)),
      (id: "a"),
      (id: "b"),
      (id: "o", role: "outgoing",
        label: $e^-(p_2)$,
        label-offset: (0.8, 0)),
      (id: "g", role: "outgoing",
        label: $gamma(k_2)$,
        label-offset: (0.8, 0)),
    ),
    layout: (main-lines: (("i", "a", "b", "o"),),
      incoming-order: ("i", "j"),
      outgoing-order: ("o", "g")),
    crossing-gap: 0.12,
  )
})
```

The two Compton diagrams give the s- and u-channel tree-level contributions.
The examples illustrate drawing conventions.
[Browse the example sources](docs/readme-examples/README.md).

## Documentation

- [User guide source](docs/quickstart.typ): code and diagrams side by side, followed by the API reference.
- [API chapter source](docs/api-reference.typ): vertex, edge, style, momentum and layout fields.
- [Compton s-channel example](docs/snippets/compton.typ).
- [Compton u-channel example](docs/snippets/compton-u.typ).

- [PDF user guide and API reference](docs/manual.pdf).

## Public API

| Definition | Purpose |
|---|---|
| `feynman(..args, crossing-gap: 0)` | Return drawing elements for a CeTZ canvas. |
| `diagram-data(..connections, vertices: (), edges: (), incoming: (), outgoing: (), registry: styles, layout: (:))` | Normalize and lay out a graph; return vertices, edges, positions and routes. |
| `draw-diagram(result, crossing-gap: 0)` | Draw previously prepared graph data. |
| `render(result, unit: 9mm, crossing-gap: 0)` | Render graph data in a standalone canvas. |
| `styles` | Built-in scalar, fermion, photon, gluon, ghost and double presets. |
| `register-style(registry, name, definition)` | Return a registry with a new named preset. |

Edges accept local style overrides, labels, independent momentum arrows, bends,
Bézier control points and self-loop options. Vertices accept markers, size, fill,
stroke and labels; coordinates are optional. Layout supports main lines, external
ordering and external spacing.

Coordinates and offsets use canvas units. Line widths use Typst lengths.
Arrow direction and momentum direction are independent.

## Limits

Layout is deterministic and rule-based. It does not guarantee label avoidance
or optimal placement for arbitrary graphs. Crossing gaps currently apply only to
arrowless wave/wave intersections. The library does not compute amplitudes,
generate all diagrams of a theory, or validate physical conservation laws.

## Multiloop tests

The [source repository](https://github.com/ZhouRui-xzit/Cetz-Feynman-Lite) includes 18 diagrams spanning two to four loops. The
comparison uses the same edges and external roles in both modes, with all
manual layout hints removed.

| Theory | Two loops | Three loops | Four loops |
|---|---:|---:|---:|
| QED | 6 | 1 | 1 |
| QCD | 4 | 1 | 1 |
| Scalar φ⁴ | 1 | 1 | 1 |
| Yukawa | 0 | 1 | 0 |

Inference changed 14 layouts. Across the set, **35 intersecting edge pairs
fell to 5**. The remaining five are intentional photon crossings in E2, E5
and B2. We count each pair of centerlines without a shared endpoint once,
sampling curves in 96 segments and ignoring wave and coil oscillations.

The momentum gallery marks 46 independent loop momenta. Tests verify that
removing the marked edges leaves a spanning tree in each graph and that
every measured label clears its own arrow. E1, E6, Y1 and S3 use larger
canvas units to fit the labels.

From the repository root, render the comparisons and reproduce the counts.

```sh
mkdir -p output
typst compile --root . examples/multiloop-auto.typ output/multiloop-auto.pdf
typst compile --root . examples/momentum-loops.typ output/momentum-loops.pdf
python3 scripts/layout_metrics.py
```

For a single graph, add `--input case=G6` to the first compile command.
Add `--input infer=false` to see its basic layout.

### Compile time

```sh
typst compile --root . tests/multiloop-bench.typ output/multiloop-bench.pdf
```

On macOS arm64 with Typst 0.15.1, the median time to compile all 18 diagrams
fell from **5.14 s** at `4d235f5` (CeTZ 0.5.2) to **1.66 s** (CeTZ 0.5.3),
a **3.09×** speedup. Both runs used the same benchmark and graph data, one
warm-up each and five timed CLI runs each in alternating order. This local
measurement includes layout changes, rendering and the CeTZ update.

## Local development

Run `python3 scripts/check.py` or `./scripts/check.ps1` to compile all test
documents, check rejected inputs and render example PDFs and PNGs in `output/`.
Regenerate the README illustrations with `python3 scripts/readme_examples.py`.

Run `python3 scripts/release.py` (Python 3.11+) to build and validate a local
submission. The manual uses tidy 0.4.3. The generated package path is recorded
in `output/latest-release.txt`.

## License

[MIT](LICENSE). See [CHANGELOG](CHANGELOG.md) for release notes.
