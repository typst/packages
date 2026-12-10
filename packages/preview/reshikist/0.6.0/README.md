# reshikist

A [Typst](https://typst.app/) WASM plugin that renders [ReShiki](https://reshiki.com/)-compatible chemical structure drawings (ReShiki RSK, ChemDraw CDXML, MOL, SMILES, RXN, RSMI) as SVG during document compilation.

## Authors
Initially created by Abraham Mendoza at the Institute of Molecular Science (ICMol), University of Valencia (Spain) based on the [ReShiki](https://github.com/Ameyanagi/ReShiki) 0.16.0 codebase by Ryuichi Shimogawa.

## Features

- **File-based renderer** — `#chemistry-image` and `#chem-image` for drawing files
- **Dedicated string renderers** — `#smiles-image` and `#rsmi-image` for inline structure strings
- **Multi-format input** — `.rsk` (native), SMILES, MOL, CDXML, RXN, RSMI
- **Live text by default** — SVG `<text>` elements stay selectable and searchable
- **Outlined text mode** — optionally convert text to paths for guaranteed portability
- **Custom font loading** — load your own TrueType/OpenType fonts into the WASM renderer (v0.6.0+ includes bundled Liberation Sans and ReShikiSymbols as automatic fallback; custom fonts can be added for specific needs)
- **Background options** — canvas, transparent, or custom solid color
- **Graceful error handling** — malformed inputs return `none` instead of halting compilation
- **Label replacement** — replace placeholder text (`##key##`) in rendered SVGs with compound numbers or arbitrary labels via a dictionary

## Recommended use

The recommended way to use reshikist is to create a custom wrapper that handles file paths correctly and configures your fonts and compound dictionary once:

```typst
// OPTIONAL! -- Declare a compound dictionary to replace labels in your artwork
#let your_compound_dictionary = (
  substrate: (main: "1", Bu: "a", Ph: "b"),
  product: (main: "2", Bu: "a", Ph: "b"),
  reagent: "3",
)
// ------------------------------------------------

#import "@preview/reshikist:0.6.0": *
#let chem-image(data, ..args) = { // Custom wrapper for proper path resolution
  let resolved = if type(data) == str {
    let (is-path, _) = _detect-path(data)
    if is-path { path(data) } else { data }
  } else { data }
  chemistry-image(resolved, ..args)
}

#let chem-image = chem-image.with( // Configure defaults once
  format: "auto",
  width: auto,
  height: auto,
  background: "canvas",
  outline-text: false,
  fonts: (path("fonts/font1.ttf"), path("fonts/font2.ttf")), // paths to font files

// OPTIONAL! -- Only when a compound dictionary has been declared above (remove if this functionality is not used)
  cmpd-dict: your_compound_dictionary, // declare before with let or import
  main-key: "main", // key in the dictionary for compound family numbers, see above (i.e. "1" in a family that contains 1a, 1b, 1c, etc..)
  separator: "##", // wrapper for labels to be substituted in the artwork (i.e. "##substrate.Ph##")
// ------------------------------------------------

)

// Now use chem-image throughout your document with any suitable arguments
#chem-image("molecule.rsk", width: 30%)
#chem-image("reaction.cdxml", width: 50%)
```

**Why this pattern?**
- **`path()` resolution**: Ensures file paths resolve in your document's context, not the package's
- **Font configuration**: Fonts are provided automatically via bundled Liberation Sans; custom fonts can be loaded for specific typefaces
- **Compound dictionary**: Set up label replacement once for all drawings
- **Consistent defaults**: All your chemical drawings use the same styling

**Example compound dictionary:**
```typst
#let your_compound_dictionary = (
  RAE: (main: "1", Cp: "a"),
  RBpin: (main: "2", bicy: "k"),
  NHPI: "12",
)
```

## Quick start (pre-built binary)

1. Download `reshikist.wasm` from the [latest release](https://gitlab.com/amlab-icmol2/typst/reshikist/-/releases).
2. Copy `typst-package/lib.typ` into your project (or reference it directly).
3. Import the wrapper and render:

```typst
#import "@preview/reshikist:0.6.0": chem-image, smiles-image, rsmi-image

// Configure fonts once (required for text rendering)
#let chem-image = chem-image.with(fonts: ("fonts/Arial.ttf",))

// Native ReShiki file — path auto-detected
#chem-image("pyrrole.rsk", width: 30%)

// SMILES string — inline
#smiles-image("c1ccccc1", width: 25%)

// Reaction SMILES
#rsmi-image("CCO.O=C=O>>CCOC(=O)O", width: 40%)
```

## Installation in an existing Typst project

For instructions on installing reshikist locally (copying the files into your project,
installing as a `@local` package, or using it in the Typst web app), see the
[project README on GitHub](https://github.com/amlab-icmol/reshikist#installation-in-an-existing-typst-project).

The repository also includes a `scripts/reshiki-fonts` companion script that scans your
project for font files and generates a ready-to-import Typst configuration file — see the
GitHub README for details.

### File paths and package sandboxing

When using **reshikist as an installed package** (e.g., from Typst Universe or `@local`), Typst's sandboxing rules prevent the package from reading files relative to your project using plain strings.

**On Typst 0.15.0+**, pass file paths as [`path()`](https://typst.app/docs/reference/foundations/path/) values so they resolve in your document's context:

```typst
// From Typst Universe — use path() for files
#import "@preview/reshikist:0.6.0": chemistry-image, smiles-image
#chemistry-image(path("molecule.rsk"))
#smiles-image("c1ccccc1", fonts: (path("fonts/ChemDraw.ttf"),))
```

**On Typst 0.14.2 and earlier**, the `path` type does not exist. Pass bytes directly:

```typst
#import "@preview/reshikist:0.6.0": smiles-image
#smiles-image("c1ccccc1", fonts: (read("fonts/ChemDraw.ttf", encoding: none),))
```

When using **local files directly** (copied into your project or referenced by relative path), plain string paths work fine because they resolve relative to the same file.

## Usage reference

### `chem-image(data, ..options)`

Render from any supported chemical format.

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `data` | `bytes`, `str`, or `path` | — | Raw file contents, a file path, or an inline structure string |
| `format` | `str` | `"auto"` | `"rsk"`, `"smiles"`, `"mol"`, `"cdxml"`, `"rxn"`, `"rsmi"` |
| `width`, `height` | `auto` or `length` | `auto` | Image sizing |
| `background` | `"canvas"`, `"transparent"`, or `color` | `"canvas"` | Background mode |
| `outline-text` | `bool` | `false` | Convert text to SVG paths |
| `fonts` | `array` of `str`, `path`, or `bytes` | `()` | Font paths or raw font bytes |
| `style` | `str`, `bytes`, or `none` | `none` | Drawing style override: preset name, JSON string, or CDS bytes |
| `cmpd-dict` | `dictionary` or `none` | `none` | Dictionary for placeholder → value replacement in SVG text |
| `main-key` | `str` | `"main"` | Key used for the main label when `cmpd-dict` values are nested dictionaries |
| `separator` | `str` | `"##"` | Delimiter that wraps placeholder keys in the SVG |

### Three entry points

- **`chemistry-image`** — low-level file renderer. String inputs are **always**
  treated as file paths. Use with explicit `path()` values when reshikist is
  installed as a package.
- **`chem-image`** — convenience wrapper that auto-wraps detected string file
  paths in `path()`. Works transparently when `lib.typ` is copied locally into
  your project. From an installed package, define your own wrapper in your
  document (see caveat below).
- **`smiles-image` / `rsmi-image`** — dedicated functions for inline structure
  strings. These are the correct entry points for SMILES and reaction SMILES.

**Supported file formats:** `"rsk"`, `"mol"`, `"cdxml"`, `"rxn"`, `"auto"`.
**Supported string formats:** `"smiles"` (via `smiles-image`), `"rsmi"` (via `rsmi-image`).

**Input types:**

```typst
// File path as string — chem-image auto-wraps in path() when lib.typ is local
#chem-image("molecule.rsk", width: 30%)

// File path via path() — chemistry-image, explicit, always works
#chemistry-image(path("molecule.rsk"), width: 30%)

// Inline SMILES string — use the dedicated function
#smiles-image("c1ccccc1", width: 25%)

// Raw bytes with explicit format
#chemistry-image(read("molecule.mol", encoding: none), format: "mol", width: 25%)

// CDXML file
#chem-image("drawing.cdxml", width: 25%)

// Reaction SMILES — use the dedicated function
#rsmi-image("CCO.O=C=O>>CCOC(=O)O", width: 40%)
```

### Label replacement in rendered SVGs

Both `chemistry-image` and `chem-image` can perform string-level replacements on the SVG text after rendering. This is useful when your chemical drawing source file (e.g. CDXML or RSK) contains placeholder text objects that should be replaced with compound numbers, reagent labels, or other dynamic text.

**How it works:** After the WASM plugin produces the SVG, the wrapper converts it to a string, scans for placeholders wrapped in the chosen `separator`, and replaces them with the corresponding values from `cmpd-dict`. The result is converted back to bytes and passed to `#image()`.

**Dictionary structure:**
- Flat values: `"RAE": "1"` replaces `##RAE##` with `1`.
- Nested dictionaries: `"RBpin": (main: "2", Cp: "a,b")` replaces `##RBpin##` with `2` and `##RBpin.Cp##` with `a,b`.

**Example:**

```typst
#import "@preview/reshikist:0.6.0": chemistry-image

#let cmpd = (
  RAE: (
    main: "1",
    Cp: "a",
  ),
  RBpin: (
    main: "2",
    bicy: "k",
  ),
  NHPI_DA: "12",
)

// Any ##RAE##, ##RBpin.bicy##, etc. inside the .cdxml text will be replaced
#chemistry-image("reaction.cdxml", width: 50%, cmpd-dict: cmpd)
```

Documents that do not define a compound dictionary are unaffected — the replacement logic is skipped when `cmpd-dict` is `none` (the default).

### `chem-image` convenience wrapper caveat

`chem-image` wraps detected string paths with `path()` inside its function body. When that
function body lives in an **installed package**, the `path()` call resolves relative to the
package root — not your project. This means string file paths will not work from a package.

**Recommended workarounds for package use:**
1. Use `chemistry-image` with explicit `path()` values:
   ```typst
   #chemistry-image(path("molecule.rsk"))
   ```
2. Define your own wrapper in your document (the `chimage` pattern):
   ```typst
   #let chem-image(data, ..args) = {
     let resolved = if type(data) == str {
       let (is-path, _) = _detect-path(data)
       if is-path { path(data) } else { data }
     } else { data }
     chemistry-image(resolved, ..args)
   }
   ```
3. Copy `lib.typ` + `reshikist.wasm` directly into your project.

### Global configuration with `.with()`

Set defaults once at the top of your document so you don't repeat them on every call.

**Short example (local file copy — works with plain strings):**

```typst
#import "@preview/reshikist:0.6.0": chem-image, smiles-image

// Configure file renderer once
#let chem-image = chem-image.with(outline-text: true, fonts: ("fonts/ChemDraw.ttf",))

== All drawings below use the configured defaults
#chem-image("pyrrole.rsk", width: 30%)
#smiles-image("c1ccccc1", width: 25%)
```

**Long example (installed package — use path() for fonts):**

```typst
#import "@preview/reshikist:0.6.0": chemistry-image, smiles-image

#let chemistry-image = chemistry-image.with(
  format: "auto",
  width: auto,
  height: auto,
  background: "canvas",
  outline-text: true,
  fonts: (
    path("fonts/Primary.ttf"),
    path("fonts/Fallback.ttf"),
  ),
)

// Every call below inherits the settings above
#chemistry-image(path("pyrrole.rsk"))
#smiles-image("c1ccccc1", width: 25%)
```

> **Future-proof:** When new parameters are added to `chem-image`, they automatically become configurable via `.with()` without requiring any changes to your document's setup code.

### Deprecated (`rsk-image`, `rsk-transparent`)

`rsk-image(data, ..options)` and `rsk-transparent(data, ..args)` are kept for backward compatibility, but they are now thin wrappers around `chemistry-image`:

- `rsk-image(data, ..args)` → `chemistry-image(data, format: "rsk", ..args)`
- `rsk-transparent(data, ..args)` → `chemistry-image(data, format: "rsk", background: "transparent", ..args)`

They are deprecated; prefer `#chemistry-image` or `#chem-image` directly.

### Drawing styles

Override the appearance of chemical drawings with journal presets, inline JSON, or ChemDraw CDS stationeries.

#### Preset names (built-in ReShiki's journal styles)

```typst
// ACS / JACS (default ReShiki style — no need to specify)
#chem-image("molecule.rsk", width: 30%, style: "jacs")

// Nature (Helvetica, 6 pt labels, smaller dimensions)
#chem-image("molecule.rsk", width: 30%, style: "nature")

// RSC guidance
#chem-image("molecule.rsk", width: 30%, style: "rsc")

// Angewandte Chemie
#chem-image("molecule.rsk", width: 30%, style: "angewandte")

// SYNLETT / SYNTHESIS
#chem-image("molecule.rsk", width: 30%, style: "synthesis")

// ACS Document 1996 (ChemDraw bundled stationery)
#chem-image("molecule.rsk", width: 30%, style: "acs1996")

// Presentation (larger labels, bright colours)
#chem-image("molecule.rsk", width: 30%, style: "presentation")
```

#### Inline JSON style

Pass a JSON-serialized `DrawingStyle` object as a string. Override any subset of dimensions, fonts, or line widths:

```text
// Typst code
#chem-image("molecule.rsk", width: 30%,
  style: "{\"name\":\"Custom\",\"bond_length_pt\":20.0,\"font_size_pt\":14.0,\"line_width_pt\":0.8}")
```

JSON style files (`.reshiki-style`) can also be read and passed directly:

```typst
#let my-style = read("my-style.reshiki-style")
#chem-image("molecule.rsk", width: 30%, style: my-style)
```

#### ChemDraw CDS stationeries

Load a ChemDraw CDS/CDXML stationery file as raw bytes to apply its bond length, font size, and line width:

```typst
#let acs-cds = read("ACS Document 1996.cds", encoding: none)
#chem-image("molecule.rsk", width: 30%, style: acs-cds)
```

### Background modes

```typst
// Default canvas background
#chem-image("molecule.rsk")

// Transparent background
#chem-image("molecule.rsk", background: "transparent")

// Custom solid color
#chem-image("molecule.rsk", background: rgb(240, 248, 255))
```

### Outlined text

When `outline-text: true`, text is converted to SVG `<path>` elements. This removes any font dependency at view time — the SVG looks identical everywhere, but text is no longer selectable.

```typst
// Live text (default): SVG contains <text> elements
#chem-image("molecule.rsk", width: 30%)

// Outlined text: SVG contains <path> elements instead
#chem-image("molecule.rsk", width: 30%, outline-text: true)
```

Use outlined text when:
- You need pixel-perfect portability across viewers
- The target viewer may not have the required fonts
- You are generating final PDF/PNG assets and don't need text searchability

### Custom fonts (required for rendering)

**The WASM plugin includes bundled Liberation Sans and ReShikiSymbols** for automatic text fallback. You can additionally load your own fonts to match specific journal requirements or to support non-Latin labels. Without additional fonts, chemical drawings render correctly with the bundled fallback.

Load TrueType or OpenType font files into the WASM renderer before drawing. The fonts persist in the plugin instance for the duration of the Typst compilation.

```typst
// Local use — chem-image auto-wraps strings in path()
#chem-image("molecule.rsk", fonts: ("fonts/ChemDraw.ttf",), width: 30%)

// Installed package — use explicit path() for font files
#chemistry-image(path("molecule.rsk"), fonts: (path("fonts/ChemDraw.ttf"),), width: 30%)

// Multiple fonts (fallback order)
#chem-image("molecule.rsk", fonts: ("fonts/Primary.ttf", "fonts/Fallback.ttf"), width: 30%)
```

It is often more convenient to configure fonts once with `.with()`:

```typst
#let chemistry-image = chemistry-image.with(fonts: (path("fonts/ChemDraw.ttf"),))
#chemistry-image(path("molecule.rsk"), width: 30%)
```

**Recommended fonts for chemical drawings:**
- **Arial / Liberation Sans** — standard sans-serif for atom labels
- **Helvetica** — alternative sans-serif
- **Times New Roman / Liberation Serif** — for specific journal requirements

The font files are read as raw bytes via `read(path, encoding: none)` and registered in ReShiki's global font database. If the drawing specifies a `font-family` that matches a loaded font, the renderer uses it. Without any loaded fonts, the bundled Liberation Sans provides automatic fallback for Latin text. For specific typefaces (Helvetica, Times, etc.) or non-Latin labels, load custom fonts.

> **Note:** The bundled fonts cover most common use cases. Custom fonts are only needed when the drawing specifies a font family other than Arial/Helvetica, or when you need specific glyph coverage.

> **Note:** When `reshikist` is imported as a package, plain string font paths resolve relative to the *package* rather than your project. Use `path("fonts/")` so the path resolves in your document's context.

### Discovering fonts automatically

Instead of listing every font file manually, you can use the `scripts/reshiki-fonts`
companion script in the repository to scan your project for fonts and generate a
ready-to-import Typst configuration file. See the
[GitHub README](https://github.com/amlab-icmol/reshikist#discovering-fonts-automatically)
for usage instructions.

### Calling the plugin directly (no wrapper)

If you prefer to bypass the wrapper:

```typst
#let reshiki = plugin("reshikist.wasm")

// Load a font manually
#let _ = reshiki.add_font(read("font.ttf", encoding: none))

// Render .rsk with options
#let data = read("molecule.rsk", encoding: none)
#let opts = cbor.encode((outline-text: true, background: "transparent"))
#let svg_bytes = reshiki.render_rsk_with_options(data, opts)
#image(svg_bytes, format: "svg", width: 50%)

// Render from SMILES
#let smiles = bytes("c1ccccc1")
#let svg = reshiki.render_from_format(smiles, bytes("smiles"))
#image(svg, format: "svg", width: 25%)
```

Plugin exports:
- `add_font(data: bytes) → bytes` — load a font, returns face count or empty on error
- `render_rsk(data: bytes) → bytes` — render `.rsk` with defaults
- `render_rsk_with_options(data: bytes, opts: bytes) → bytes` — render `.rsk` with options
- `render_from_format(data: bytes, format: bytes) → bytes` — import from any format, render to SVG
- `render_from_format_with_options(data, format, opts) → bytes` — same with options

### Error handling

If an input cannot be parsed or rendered, the plugin returns empty bytes. The wrapper returns `none` — **your Typst compilation continues** instead of halting. Check your output for missing images if a drawing fails to render.

## Building from source

Prerequisites:
- [Rust](https://rustup.rs/) with the `wasm32-unknown-unknown` target
- [Typst](https://typst.app/) CLI (≥ 0.8.0)

```bash
# Clone the repository
git clone https://gitlab.com/amlab-icmol2/typst/reshikist.git
cd reshikist

# Install the WASM target if not already present
rustup target add wasm32-unknown-unknown

# Build the WASM plugin
./build.sh

# The plugin is produced at ./reshikist.wasm
# Test it:
cd examples
typst compile example.typ --format pdf example-output.pdf
```

## How it works

1. **Rust WASM plugin** (`reshikist.wasm`) exposes functions via `wasm-minimal-protocol`:
   - `add_font(data)` → registers a TTF/OTF font in the global fontdb
   - `render_rsk(data)` → SVG bytes with default options
   - `render_rsk_with_options(data, opts)` → SVG bytes with background/font overrides
   - `render_from_format(data, format)` → import SMILES/MOL/CDXML/RXN/RSMI, then render to SVG
   - `render_from_format_with_options(data, format, opts)` → same with options

2. **ReShiki's `reshiki-io` crate** handles format parsing and molecule preparation. For non-native formats, it runs the full import pipeline: parse → sanitize → perceive stereo → generate 2D layout → produce a `Document`.

3. **ReShiki's `reshiki-model` crate** generates `Primitive`s (bonds, atoms, arrows, text) and serializes them to SVG.

4. **Typst wrapper** loads the plugin, passes bytes, and wraps the returned SVG in `#image()`.

## Project structure

| Path | Purpose |
|------|---------|
| `vendor/ReShiki/` | Vendored ReShiki source (needed for local patches) |
| `vendor/web-time-stub/` | Stub `web-time` with a monotonic `Instant` for `wasm32-unknown-unknown` |
| `vendor/ReShiki/crates/reshikist/` | Rust plugin crate |
| `typst-package/lib.typ` | Typst wrapper (plugin load + error handling) |
| `typst-package/typst.toml` | Package manifest for `typst.app/universe` |
| `examples/` | Sample files (`.rsk`, `.mol`, `.cdxml`, SMILES strings) and example document |

## WASM compatibility

- `wasm32-unknown-unknown` target (no WASI imports)
- Only imports the two `wasm_minimal_protocol_*` host functions required by Typst
- The real `web-time` crate (which depends on `wasm-bindgen` / JS APIs) is replaced with a local stub that provides a monotonic `Instant` without JS bindings

## Binary size

The release WASM is ~17 MB. This includes image codecs, the full ReShiki model/chemistry
stack, and the multi-format import pipeline. **No fonts are embedded** as of v0.6.0 —
fonts must be supplied by the user at compile time. For distribution it is built with:
- `opt-level = "z"`
- `lto = "fat"`
- `codegen-units = 1`
- `strip = true`
- `wasm-opt -O1` post-processing

## Upgrading ReShiki

ReShiki is vendored as a direct copy under `vendor/ReShiki/` (not a submodule, because we apply local patches). To upgrade:

```bash
# Remove old vendored source
rm -rf vendor/ReShiki

# Fetch new release
git clone --depth 1 https://github.com/Ameyanagi/ReShiki.git vendor/ReShiki
rm -rf vendor/ReShiki/.git

# Re-apply local patches:
# 1. Add "crates/reshikist" to the [workspace] members list in vendor/ReShiki/Cargo.toml
# 2. Add web-time = { path = "../web-time-stub" } to the [patch.crates-io] section

./build.sh
```

## License

MIT OR Apache-2.0 (matching ReShiki).
