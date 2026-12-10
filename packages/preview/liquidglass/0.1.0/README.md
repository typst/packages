# `liquidglass`

Render refractive Apple Liquid Glass optics and morphing lenses in pure Typst — 100% self-contained in a pure Rust WASM plugin (~529 KB), zero external CLI required, with print-ready **PDF/A-2b** and **PDF/UA-1** compatibility.

Ported from the exact optical model of [liquid-glass-studio](https://github.com/iyinchao/liquid-glass-studio): G² continuous-curvature corners, exact Euclidean SDF, polynomial smooth union (`smin`) multi-shape fusion, Snell's Law bevel refraction, 3-channel RGB chromatic dispersion, CIE LCH Fresnel and dual-lobe directional glare, iOS 27 dark edges, and seamless drop shadows.

## Specimen Lookbook

Six multi-scene exhibition plates compiled natively via 2-Pass refraction (`960 × 540 pt @ 162 PPI`):

| Plate 01 · Architectural Monograph | Plate 02 · Silicon Die Brief |
| :---: | :---: |
| ![Architectural Monograph with floating Liquid Glass navigation chrome][plate-01] | ![Silicon Die Macro with floating Liquid Glass optical inspection loupe][plate-02] |

| Plate 03 · Topographic Relief Atlas | Plate 04 · 2D Vortex Turbulence |
| :---: | :---: |
| ![Topographic Relief Atlas with Apple Maps style floating Liquid Glass controls][plate-03] | ![2D Vortex Turbulence flow field with circular Liquid Glass magnifier lens][plate-04] |

| Plate 05 · Editorial Magazine Spread | Plate 06 · Kinetic Metaball Poster |
| :---: | :---: |
| ![Editorial Magazine Spread combining bare typography with a scoped glass-box hero][plate-05] | ![Kinetic Poster demonstrating pure-vector glass-group smooth-union metaball fusion][plate-06] |

## Quick Start

Following Apple's Liquid Glass design hierarchy, keep body paragraphs, math, and tables directly on the content layer and use `liquid-glass` for compact floating navigation pills, toolbars, circular action buttons, badges, and optical inspection loupes hovering above it.

### Single-Pass Page Backdrop (`#glass-canvas`)

<!-- x-release-please-start-version -->
```typst
#import "@preview/liquidglass:0.1.0": glass-canvas, liquid-glass, presets

#set page(width: 640pt, height: 360pt, margin: 0pt)
#show: glass-canvas(
  background: read("wallpaper.webp", encoding: none),
  fit: "cover",
  ppi: 144, // override for print with: typst compile --input lg-ppi=300
)

// Content layer: crisp vector title & math directly on the backdrop
#place(top + left, dx: 40pt, dy: 58pt)[
  = Liquid Glass
  $ n_1 sin theta_i = n_2 sin theta_t $
]

// Functional layer: floating Liquid Glass navigation pill
#place(bottom + center, dy: -18pt, liquid-glass(
  preset: presets.control,
  radius: 100%,
  inset: (x: 18pt, y: 7pt),
)[
  ◀   03 / 12 · Refraction   ▶
])
```
<!-- x-release-please-end -->

### Scoped Container & Morphing Toolbar (`#glass-box` + `#glass-group`)

<!-- x-release-please-start-version -->
```typst
#import "@preview/liquidglass:0.1.0": glass-box, glass-group, glass-rect, glass-circle

#glass-box(
  width: 296pt,
  height: 256pt,
  radius: 15pt,
  background: read("photo.jpg", encoding: none),
)[
  #place(bottom + center, dy: -22pt, glass-group(
    width: 248pt,
    height: 48pt,
    merge-rate: 0.038,
    blur: 2,
    dispersion: 12,
    tint: rgb(15, 23, 42, 18%),
    shapes: (
      glass-rect(x: 92pt, y: 24pt, width: 174pt, height: 38pt, radius: 100%, inset: 0pt)[
        Photos · Albums · Map
      ],
      glass-circle(x: 208pt, y: 24pt, radius: 19pt, inset: 0pt)[+],
    ),
  ))
]
```
<!-- x-release-please-end -->

### Importing a `liquid-glass-studio` JSON Preset

<!-- x-release-please-start-version -->
```typst
#import "@preview/liquidglass:0.1.0": liquid-glass

#let studio-preset = json("liquid-glass-preset.json")
#liquid-glass(preset: studio-preset)[Styled directly from Liquid Glass Studio]
```
<!-- x-release-please-end -->

### 2-Pass Live Page Content Refraction

To refract arbitrary Typst paragraphs, equations, tables, and vector diagrams behind floating glass without external tools, pass a lexical `loader` closure to `glass-canvas`:

<!-- x-release-please-start-version -->
```typst
#import "@preview/liquidglass:0.1.0": glass-canvas, liquid-glass

#show: glass-canvas(ppi: 144, loader: p => read(p, encoding: none))
```
<!-- x-release-please-end -->

Compile with two standard `typst` invocations:

```sh
typst compile --input lg-pass=bg doc.typ ".lg-bg/page-{p}.png" --ppi 144
typst compile --input lg-bg=".lg-bg/page-{p}.png" doc.typ doc.pdf
```

## Public API

- `glass-canvas(background: none, fit: "cover", ppi: auto, loader: none)` — Page-level show-rule configuring a shared backdrop snapshot (`PNG`, `JPEG`, `WebP`, `gradient.linear`, `gradient.radial`, `color`, or `"checker"` / `"stripes"` / `"half"`) decoded once via `plugin.transition`, plus optional 2-pass `loader`.
- `glass-box(width: auto, height: auto, radius: 0pt, inset: 0pt, background: none, fit: "cover", ppi: auto, body)` — Scoped container backdrop for embedding glass controls inside ordinary documents.
- `liquid-glass(width: auto, height: auto, inset: 16pt, preset: none, ppi: auto, edge: "vector", html-mode: "image", ..optical-params, body)` — Single-shape auto-sizing or fixed-size glass pill, button, badge, or lens. Uses filterless PDF vector G² `<clipPath>` edges by default (`edge: "vector"`) or smooth RGBA raster (`edge: "raster"`), falls back to native Typst `curve` vectors when no backdrop is declared, and marks decorative optics with `pdf.artifact(...)`.
- `glass-group(width: .., height: .., shapes: (), merge-rate: 0.05, preset: none, ppi: auto, ..optical-params)` — Renders polynomial smooth-union (`smin`) liquid fusion across multiple `glass-rect` and `glass-circle` primitives.
- `glass-rect(x: 0pt, y: 0pt, width: 100pt, height: 60pt, radius: 50%, smoothing: 100%, inset: 12pt, body)` — Rounded G² rectangle primitive for `glass-group`.
- `glass-circle(x: 0pt, y: 0pt, radius: 30pt, inset: 8pt, body)` — Circular primitive for `glass-group`.
- `presets` — Built-in optical regimes: `clear`, `control`, `frosted`, `dark-ios27`, and `subtle`.
- `normalize-preset(raw)` — Normalizes a Typst preset dictionary or a `liquid-glass-studio` JSON export envelope (including legacy v1 migrations).
- `default-style` — Complete dictionary of default optical parameters (`radius`, `smoothing`, `blur`, `blur-edge`, `ref-thickness`, `ref-distance`, `ref-factor`, `dispersion`, `tint`, `fresnel-*`, `glare-*`, `dark-edge-*`, `shadow-*`).

## Source & Reproducible WASM Build

Full Rust source (`crates/lg-core`, `crates/lg-wasm`), pinned `Cargo.lock`, unit tests, example lookbooks, and reproducible build scripts (`./scripts/build-wasm.sh`) live at <https://github.com/KaranocaVe/liquid-glass-typst>.

## License

MIT

<!-- x-release-please-start-version -->
[plate-01]: https://raw.githubusercontent.com/KaranocaVe/liquid-glass-typst/v0.1.0/docs/previews/specimen/01-architectural-monograph.jpg
[plate-02]: https://raw.githubusercontent.com/KaranocaVe/liquid-glass-typst/v0.1.0/docs/previews/specimen/02-silicon-die-brief.jpg
[plate-03]: https://raw.githubusercontent.com/KaranocaVe/liquid-glass-typst/v0.1.0/docs/previews/specimen/03-topographic-atlas.jpg
[plate-04]: https://raw.githubusercontent.com/KaranocaVe/liquid-glass-typst/v0.1.0/docs/previews/specimen/04-vortex-turbulence.jpg
[plate-05]: https://raw.githubusercontent.com/KaranocaVe/liquid-glass-typst/v0.1.0/docs/previews/specimen/05-editorial-spread.jpg
[plate-06]: https://raw.githubusercontent.com/KaranocaVe/liquid-glass-typst/v0.1.0/docs/previews/specimen/06-optics-metaball-poster.png
<!-- x-release-please-end -->
