# Third-Party Notices

This file records the third-party material in the `typst-publish` artifact scope.
It is generated from the release component contract and is intentionally limited to this artifact.
The wrapper and Merman-authored code remain under the project license; each component below keeps its own terms.

## Artifact scope

- ID: `typst-publish`
- Description: The Typst WASM publish profile with Cytoscape, Dagre, Shoal, and wasm-minimal-protocol, excluding ELK and RaTeX.
- Components: `cose-base-v1`, `cose-base-v2`, `cytoscape`, `cytoscape-cose-bilkent`, `cytoscape-fcose`, `d3-hierarchy`, `d3-path`, `d3-sankey`, `d3-shape`, `dagre`, `dompurify`, `fmin`, `graphlib`, `layout-base-v1`, `layout-base-v2`, `mermaid`, `non-layered-tidy-tree-layout`, `rough-rs`, `roughjs`, `roxmltree-ego-tree`, `sanitize-url`, `unicode-linebreak`, `venn-js`, `zenuml-core`, `wasm-minimal-protocol`

## Components

### cose-base 1.x

Manatee contains Rust translations and adaptations of CoSE layout behavior from this baseline.

- Version: `1.0.3`
- Source: https://github.com/iVis-at-Bilkent/cose-base.git @ `914bfe712991534af1d8b795d6f262687edc2563`
- Source path: `.`
- Relationship: `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/manatee`
- Legal file: `THIRD_PARTY_LICENSES/cose-base-v1/LICENSE`

### cose-base 2.x

Manatee contains Rust translations and adaptations of the newer CoSE base behavior from this baseline.

- Version: `2.2.0`
- Source: https://github.com/iVis-at-Bilkent/cose-base.git @ `37f07ed2b8803211ec6c74110574cc47c156a136`
- Source path: `.`
- Relationship: `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/manatee`
- Legal file: `THIRD_PARTY_LICENSES/cose-base-v2/LICENSE`

### Cytoscape.js

Architecture layout and styling use source-backed Cytoscape behavior and defaults.

- Version: `3.34.4`
- Source: https://github.com/cytoscape/cytoscape.js.git @ `e394aa858b0699a67be8f9ab426823ae1aae7813`
- Source path: `.`
- Relationship: `behavior-reference`, `translated`
- License: `MIT`
- Local evidence: `crates/manatee`, `crates/merman-render-graph/src/architecture/renderer/fcose.rs`, `crates/merman-render-graph/src/architecture/renderer/metrics.rs`, `crates/merman-render-graph/src/architecture/renderer/mod.rs`
- Legal file: `THIRD_PARTY_LICENSES/cytoscape/LICENSE`

### cytoscape.js-cose-bilkent

Manatee includes source-backed CoSE-Bilkent layout behavior translated to Rust.

- Version: `4.1.0`
- Source: https://github.com/iVis-at-Bilkent/cytoscape.js-cose-bilkent.git @ `999090a8438b4f14788d636ef4fd7a5355e29e8c`
- Source path: `.`
- Relationship: `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/manatee`
- Legal file: `THIRD_PARTY_LICENSES/cytoscape-cose-bilkent/LICENSE`

### cytoscape.js-fcose

The headless Architecture layout is a modified Rust implementation of FCoSE behavior.

- Version: `2.2.0`
- Source: https://github.com/iVis-at-Bilkent/cytoscape.js-fcose.git @ `78afcf96512a409abc903699277ad616c02dfad9`
- Source path: `.`
- Relationship: `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/manatee`, `crates/merman-render-graph/src/architecture/renderer/fcose.rs`
- Legal file: `THIRD_PARTY_LICENSES/cytoscape-fcose/LICENSE`

### d3-hierarchy

The Treemap layout translates D3 hierarchy traversal, squarify, dice, and slice algorithms in Rust with operation work accounting.

- Version: `3.1.2`
- Source: https://github.com/d3/d3-hierarchy.git @ `7bea49efdc1093b28a8d60d2f8717d8a17803564`
- Source path: `src`
- Relationship: `modified`, `translated`
- License: `ISC`
- Local evidence: `crates/merman-render-charts/src/treemap/layout.rs`
- Legal file: `THIRD_PARTY_LICENSES/d3-hierarchy/LICENSE`

### d3-path

The Pie SVG renderer translates D3 path rounding and arc serialization, including the 3.1.1 correction for rounded coincident endpoints of large arcs.

- Version: `3.1.1`
- Source: https://github.com/d3/d3-path.git @ `b9ab34592535861e44ce9db03de4db2c2c9c866a`
- Source path: `src/path.js`
- Relationship: `modified`, `translated`
- License: `ISC`
- Local evidence: `crates/merman-render-charts/src/pie/geometry.rs`, `crates/merman-render-core/src/svg_edge_parity/path_numbers.rs`, `crates/merman-render/src/svg/parity/util.rs`
- Legal file: `THIRD_PARTY_LICENSES/d3-path/LICENSE`

### d3-sankey

The Sankey layout translates D3's link alignment, relaxation, and collision resolution in Rust.

- Version: `0.12.3`
- Source: https://github.com/d3/d3-sankey.git @ `bb7233ea0004669878d922e55fe83084ef3cb555`
- Source path: `src/sankey.js`
- Relationship: `modified`, `translated`
- License: `BSD-3-Clause`
- Local evidence: `crates/merman-render-charts/src/sankey/layout.rs`
- Legal file: `THIRD_PARTY_LICENSES/d3-sankey/LICENSE`

### d3-shape

The SVG parity layer translates D3 curve algorithms, including basis, natural, step, cardinal, bump, and Catmull-Rom variants. The current reference graph uses d3-shape 3.2.1, whose curve source is unchanged from this translation baseline.

- Version: `3.2.0`
- Source: https://github.com/d3/d3-shape.git @ `8ec82658454750cfa29efb1e0ea514e3dd9b2297`
- Source path: `src/curve`
- Relationship: `modified`, `translated`
- License: `ISC`
- Local evidence: `crates/merman-render-charts/src/pie/geometry.rs`, `crates/merman-render-core/src/svg_edge_parity/curve.rs`
- Legal file: `THIRD_PARTY_LICENSES/d3-shape/LICENSE`

### Dagre

Dugong is a modified Rust translation of Dagre's directed graph layout pipeline.

- Version: `2.0.2`
- Source: https://github.com/dagrejs/dagre.git @ `ba986662394f8f3ed608717194e5958f3386ce01`
- Source path: `lib`
- Relationship: `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/dugong`
- Legal file: `THIRD_PARTY_LICENSES/dagre/LICENSE`

### DOMPurify

Merman selects DOMPurify's Apache-2.0 option for generated sanitizer defaults; the exact upstream Apache-2.0 license file is preserved.

- Version: `3.5.1`
- Source: https://github.com/cure53/DOMPurify.git @ `64db587148c15e3c7be227f360e0c6d2f139e536`
- Source path: `.`
- Relationship: `generated`, `translated`
- License: `(Apache-2.0 OR MPL-2.0)`
- Local evidence: `crates/merman-markup/src/generated/dompurify_defaults.rs`
- Legal file: `THIRD_PARTY_LICENSES/dompurify/LICENSE`

### fmin

The Venn layout kernel translates the fmin Nelder-Mead and conjugate-gradient optimization behavior.

- Version: `0.0.4`
- Source: https://github.com/benfred/fmin.git @ `6b155c9f4a6ecf73ea5d71666da8e5dcd418b18b`
- Source path: `.`
- Relationship: `modified`, `translated`
- License: `BSD-3-Clause`
- Local evidence: `crates/merman-render-charts/src/venn/solver.rs`
- Legal file: `THIRD_PARTY_LICENSES/fmin/LICENSE`

### Graphlib

dugong-graphlib is a modified Rust translation of the graph model used by Dagre.

- Version: `2.2.4`
- Source: https://github.com/dagrejs/graphlib.git @ `380d5efa1f4ab0904539f046bdba583d14ac2add`
- Source path: `lib`
- Relationship: `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/dugong-graphlib`
- Legal file: `THIRD_PARTY_LICENSES/graphlib/LICENSE`

### layout-base 1.x

Manatee translates shared layout-base geometry, graph, and force-layout primitives from this baseline.

- Version: `1.0.2`
- Source: https://github.com/iVis-at-Bilkent/layout-base.git @ `836898aa4a88e2794774997d7128b383108a3d5a`
- Source path: `.`
- Relationship: `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/manatee`
- Legal file: `THIRD_PARTY_LICENSES/layout-base-v1/LICENSE`

### layout-base 2.x

Manatee also follows the newer layout-base behavior selected by the FCoSE dependency graph.

- Version: `2.0.1`
- Source: https://github.com/iVis-at-Bilkent/layout-base.git @ `3f7549940feef31416cc35ef8256282ebc4d1ecd`
- Source path: `.`
- Relationship: `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/manatee`
- Legal file: `THIRD_PARTY_LICENSES/layout-base-v2/LICENSE`

### Mermaid

Merman independently implements Mermaid-compatible behavior while translating selected algorithms, generating defaults, copying architecture icon data, and retaining upstream fixtures and snapshots.

- Version: `12.4.1`
- Source: https://github.com/mermaid-js/mermaid.git @ `9667c1be1b0735890aa3d2663b4bc3a9cd5be613`
- Source path: `packages/mermaid`
- Relationship: `behavior-reference`, `copied`, `fixtures`, `generated`, `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/merman-core/src`, `crates/merman-core-flow/src`, `crates/merman-core-graph/src`, `crates/merman-core-preprocess/src`, `crates/merman-core-sequence/src`, `crates/merman-core-structured/src`, `crates/merman-model/src`, `crates/merman-markup/src`, `crates/merman-render/src`, `crates/merman-render-charts/src`, `crates/merman-render-core/src`, `crates/merman-render-flow/src`, `crates/merman-render-graph/src`, `crates/merman-render-sequence/src`, `crates/merman-render-structured/src`, `fixtures`
- Legal file: `THIRD_PARTY_LICENSES/mermaid/LICENSE`

### non-layered-tidy-tree-layout

Merman's Mindmap tidy-tree layout is a modified Rust translation of the non-layered tidy-tree contour and threading algorithm bundled by Mermaid's tidy-tree adapter.

- Version: `2.0.2`
- Source: https://github.com/stetrevor/non-layered-tidy-tree-layout.git @ `63852fb7646eb079ce0e1976044d54545de273e8`
- Source path: `src`
- Relationship: `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/merman-render-graph/src/mindmap/tidy_tree.rs`
- Legal file: `THIRD_PARTY_LICENSES/non-layered-tidy-tree-layout/LICENSE`

### rough-rs roughr

roughr-merman is a modified in-tree fork of the rough-rs roughr crate.

- Version: `0.12.0`
- Source: https://github.com/orhanbalci/rough-rs.git @ `b1c2d96c944da4e74275aa09892be14e2d54445a`
- Source path: `roughr`
- Relationship: `copied`, `modified`
- License: `MIT`
- Local evidence: `crates/roughr`
- Legal file: `THIRD_PARTY_LICENSES/rough-rs/LICENSE`

### Rough.js

The roughr fork aligns its randomization and drawing-operation semantics with Rough.js as used by Mermaid.

- Version: `4.6.6`
- Source: https://github.com/pshihn/rough.git @ `56a2762171b1294d643501e8d14f120db6b27bd7`
- Source path: `src`
- Relationship: `behavior-reference`, `translated`
- License: `MIT`
- Local evidence: `crates/roughr`
- Legal file: `THIRD_PARTY_LICENSES/roughjs/LICENSE`

### ego-tree code in roxmltree

Both roxmltree releases identify their tree structure as derived from ego-tree under ISC. This notice supplements the roxmltree crate licenses listed in the Rust dependency report.

- Version: `roxmltree 0.20.0 and 0.21.2`
- Source: https://github.com/RazrFalcon/roxmltree @ `b04f75f6a0d17c6248de3eb1b1013bf1bbac44ae`
- Source path: `src/lib.rs`
- Relationship: `linked`
- License: `ISC`
- Local evidence: `Cargo.lock`, `crates/merman-render/Cargo.toml`, `crates/merman-render-core/Cargo.toml`, `crates/merman-render-graph/Cargo.toml`, `vendor/usvg/Cargo.toml`
- Legal file: `THIRD_PARTY_LICENSES/roxmltree-ego-tree/LICENSE-ISC`

### sanitize-url

Merman's URL sanitization behavior is a source-backed Rust translation of sanitize-url.

- Version: `7.1.2`
- Source: https://github.com/braintree/sanitize-url.git @ `206cb8b942b10dad28dd3d31db3bf39e3fcdd7aa`
- Source path: `src`
- Relationship: `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/merman-markup/src/url.rs`
- Legal file: `THIRD_PARTY_LICENSES/sanitize-url/LICENSE`

### unicode-linebreak

merman-unicode-linebreak is an Apache-2.0 fork of unicode-linebreak 0.1.5, preserving its published Unicode 15.0 generated tables and extending character iteration for cooperative cancellation. UPSTREAM.json records the exact v0.1.5 Git revision and crates.io archive SHA-256 3b09c83c3c29d37506a3e260c08c03743a6bb66a9cd432c6934ab501a190571f.

- Version: `0.1.5`
- Source: https://github.com/axelf4/unicode-linebreak @ `829adeed3c07ed160c1c721b61806eb902a4c1f0`
- Source path: `.`
- Relationship: `copied`, `modified`
- License: `Apache-2.0`
- Local evidence: `crates/merman-unicode-linebreak`
- Legal file: `THIRD_PARTY_LICENSES/unicode-linebreak/LICENSE`

### @upsetjs/venn.js

The Venn family uses a modified Rust translation of the venn.js geometry and layout kernel.

- Version: `2.0.0`
- Source: https://github.com/upsetjs/venn.js.git @ `350c835aab4a92a7570963c28f725cf9f6e5f258`
- Source path: `src`
- Relationship: `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/merman-render-charts/src/venn/solver.rs`, `crates/merman-render-charts/src/venn/theme/css_binding.rs`
- Legal file: `THIRD_PARTY_LICENSES/venn-js/LICENSE`

### ZenUML Core

Merman's ZenUML grammar, model, renderer, emoji/icon data, and behavior probes follow the admitted ZenUML Core 3.50.1 source baseline.

- Version: `3.50.1`
- Source: https://github.com/mermaid-js/zenuml-core.git @ `38404ccc14243ed54ab45b804b2eb6f2ca73af36`
- Source path: `.`
- Relationship: `behavior-reference`, `copied`, `modified`, `translated`
- License: `MIT`
- Local evidence: `crates/merman-core-sequence/src/zenuml`, `crates/merman-render-sequence/assets/zenuml`, `crates/merman-render-sequence/src/zenuml`
- Legal file: `THIRD_PARTY_LICENSES/zenuml-core/LICENSE`

### wasm-minimal-protocol

The Typst WASM transport links wasm-minimal-protocol; its upstream license file is the Unlicense text.

- Version: `0.2.1`
- Source: https://github.com/typst-community/wasm-minimal-protocol.git @ `b595eb790d9926dd91afc37d98c2e1fd3102cb2a`
- Source path: `crates/macro`
- Relationship: `linked`
- License: `Unlicense`
- Local evidence: `Cargo.lock`, `crates/merman-typst-plugin`
- Legal file: `THIRD_PARTY_LICENSES/wasm-minimal-protocol/LICENSE`
