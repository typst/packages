# melt

**WARNING: This package is still under development. APIs are unstable and may change without notice.**

A [Typst](https://typst.app/) package for introspecting fonts.

`melt` provides low-level access to font information by combining Typst's internal font data with the `skrifa` library through a WebAssembly plugin. It allows you to extract detailed information about fonts directly within your Typst documents.

The name "melt" is a nod to traditional metal typesetting, where font characters (types) were cast from molten metal.

## Usage

First, add the package to your project:

```typst
#import "@preview/melt:0.3.0": *
```

Then, you can use the provided functions to inspect your font files. For example, to get information about a font, load it into the plugin's persistent container and query it by name:

```typst
// Read the font file as raw bytes.
#let font-data = read("your-font.ttf", encoding: none)

// Load it into the plugin's persistent container.
#let fonts = load-fonts((my-font: font-data))

// Query the loaded font by name.
#let info = font-info-at(fonts, "my-font")

// Now you can access the font's properties: the family recognized by
// Typst, and the metrics as seen by Typst's engine.
#info.typst.info.family
#info.typst.metrics.x_height

// Check if the font contains a specific character.
#contains(info, "x".to-unicode())
```

## Example

### Fake Bold

Once you have parsed the fonts used in your document, you can perform more advanced operations. This example demonstrates how to create a "fake bold" effect that adjusts its spacing based on whether the font is monospace.

```typ
#import "@preview/melt:0.3.0": *

// Assume the following fonts exist in an 'assets' folder.
#let fonts = load-fonts((
  monaco: read("assets/Monaco.ttf", encoding: none),
  "Source Han Sans": read("assets/SourceHanSans.ttc", encoding: none),
))

// Create a dictionary to easily look up parsed font info by family name.
#let parsed-fonts = {
  query-fonts(fonts, _ => true)
    .map(match => (lower(match.info.typst.info.family), match.info))
    .to-dict()
}

// A function to create a "fake bold" effect by adding a stroke.
// It intelligently adjusts tracking for non-monospace fonts.
// Original idea: https://github.com/typst/typst/issues/2157#issuecomment-1635393083
#let fakebold(txt, stroke: 1) = {
  context {
    let font-info = parsed-fonts.at(lower(text.font), default: none)
    let is-mono = if font-info != none { font-info.typst.info.is_monospace } else { false }

    text(
      tracking: if is-mono { 0em } else { stroke * 0.001em },
      stroke: (stroke * 0.001em) + text.fill,
      txt,
    )
  }
}

#set text(font: "Source Han Sans", lang: "cn")

#fakebold("Hello, World!", stroke: 20) \
#fakebold("Hello, World!", stroke: 50)

#set text(font: "Monaco")

#fakebold("Hello, World!", stroke: 20)\
#fakebold("Hello, World!", stroke: 50)
```

### Glyph Shapes

Compare with Typst text, notice that this font shall also be available by Typst:

```typ
#import "@preview/melt:0.3.0": *

#set page(
  margin: 10pt,
  width: auto,
  height: auto,
)

#let fonts = load-fonts((font: read("path/to/your/font", encoding: none)))
#let parsed = font-info-at(fonts, "font")

#align(left + top, image(
  bytes(
    glyphs-shapes-at(
      fonts,
      "font",
      ("1".to-unicode(),),
      styles: svg-path-styles(
        fill: blue.transparentize(40%),
        fill-opacity: 50%,
        stroke-width: 0pt,
        scale: 1.0,
      ),
    ).at(0),
  ),
))

#place(left + top, text(
  size: parsed.metrics.em * 1pt,
  fill: yellow.transparentize(50%),
  font: parsed.typst.info.family,
  weight: parsed.typst.info.variant.weight,
  style: parsed.typst.info.variant.style,
  stretch: parsed.typst.info.variant.stretch / 1000 * 100%,
  [1],
))
```

## API Reference

### `load-fonts`

`load-fonts` appends font files to the plugin's persistent linear memory and returns a handle to the named container of loaded fonts. It is the only way to hand font data to the plugin: instead of passing the whole font data on every call, the fonts are parsed once inside the plugin, and the query functions only pass small arguments.

This function is impure: it performs exactly one call through typst's `plugin.transition` API (requires typst >= 0.13), after which typst snapshots the plugin's linear memory and every function taking the returned handle observes the loaded fonts.

Like `fonts-collection-info` of melt 0.2 used to do, every face of a font file is loaded (the bytes of a file are parsed once and shared by all of its faces), so callers don't have to know the faces upfront; the query functions address a face through its collection `index`.

- `fonts`: `dictionary` — a dictionary mapping a name to the font file bytes; a name must not already exist in the container (collisions are reported here, and fonts are never compared: loading the same bytes under different names is the caller's responsibility).
- `previous`: `none`, `dictionary` (optional, default: `none`) — a handle returned by an earlier call of `load-fonts`: the new entries are appended to its container without rebuilding it, and the returned handle observes both the old and the new fonts. Nothing else can be done to the container.
- **Returns**: `dictionary` handle with the following keys:
    - `fonts-count`: `int` — number of loaded font files.
    - `face-counts`: `dictionary` — the number of faces of every loaded font, by name.
    - `module`: the derived plugin module, for direct access.

The names of the loaded fonts can be queried through `font-names(fonts)` (a sorted array).

```typst
#let font-bytes = read("path/to/your/font.ttf", encoding: none)
#let fonts = load-fonts((my-font: font-bytes))
#glyphs-shapes-at(fonts, "my-font", ("1".to-unicode(),), styles: svg-path-styles())
```

Its companion functions take the handle as their first argument and behave exactly like the stateless functions of melt 0.2 did, addressing the font by `name` and the face by `index`:

- `font-names(fonts)`: the sorted array of the names of every loaded font.
- `font-info-at(fonts, name, index: 0)`: font information dictionary, see below.
- `glyphs-info-at(fonts, name, codepoints, index: 0)`: glyph information for the given codepoints, see below.
- `glyphs-shapes-at(fonts, name, codepoints, index: 0, styles: auto)`: glyph shapes for the given codepoints, see below.
- `query-fonts(fonts, filter)`: the faces whose information satisfies `filter`, see below.

_NOTICE_:

- Each distinct container keeps the loaded fonts roughly twice over in typst's process: the linear-memory snapshot plus a pooled warm instance, on top of the font file bytes held by the file cache. In watch mode, unchanged containers and queries are served from memoization and do not re-run the plugin at all.
- The query functions are pure; do not try to mutate the container outside of `load-fonts`.

### `font-info-at`

`font-info-at` returns a dictionary of information of the face at the given collection `index` of the named font.

- `fonts`: `dictionary` — the handle returned by `load-fonts`.
- `name`: `str` — the name the font was loaded with.
- `index`: `int` (optional, default: `0`) — the collection index of the face.
- **Returns**: `dictionary` containing the font information with the following keys:
    - `properties`: A dictionary with the font's names, scripts, and features.
        - `names`: Contains various name strings from the font's `name` table (e.g., `family`, `full-name`, `postscript-name`). _Note: These may differ from what Typst uses. See `typst.info.family` for the name recognized by Typst._ All possible entries can be found [here](https://learn.microsoft.com/en-us/typography/opentype/spec/name#name-ids).
          - Each `name` item is an array of every possible entries matching `name_id`, each entry has a `name`, a `language` and `platform_encoding` field.
        - `scripts`: A list of supported script and language tags from the font's `GSUB` and `GPOS` tables.
          _Note: This might not be the list of the font's intended scripts and languages._
          - It also contains `supported` and `designed` fields, from font's `meta` table, may reflect the font's intended scripts and languages, see [here](https://learn.microsoft.com/en-us/typography/opentype/spec/meta#data-maps) for details.
        - `features`: A list of supported OpenType feature tags.
    - `metrics`: A dictionary with various font metrics.
        - `italic_angle` is in degrees, all rest metrics are in font units.
    - `typst`: A dictionary containing font information and font metrics as seen by Typst's engine. 
        - `info`: This mirrors the Typst's internal `FontInfo` structure, with flags converted to booleans for convenience.
            - `coverage`: Typst's internal representation of Unicode coverage. Use this with the `contains` function to check for character support.
        - `metrics`: A dictionary containing font metrics as seen by Typst's engine.
            - `math`: The metrics from the font's MATH table (as em quantities, with `script_percent_scale_down`/`script_script_percent_scale_down` as `int` and `radical_degree_bottom_raise_percent` divided by 100), or `none` when the font has no MATH table.

Its signature could be explained as follows:
```rust
fn font_info_at(
  fonts: &Registry,
  name: &str,
  index: usize,
) -> Option<FontInfo>

struct FontInfo {
  properties: FontProperties,
  metrics: FontMetrics,
  typst: TypstFontIntrospection,
}

struct FontProperties {
  names: FontNames,
  scripts: FontScripts,
  features: Set<String>,
}

struct FontNames {
  copyright_notice: Vec<FontName>,
  family: Vec<FontName>,
  ... // for details, see opentype reference of `name_id`s.
}

struct FontName {
  name: Option<String>,
  language: Option<String>,
  platform_encoding: PlatformEncoding,
}

struct Scripts {
  scripts: Set<String>,
  languages: Set<String>,
  designed: Set<String>,
  supported: Set<String>,
}

struct FontMetrics {
  em: u16,
  ascender: i16,
  descender: i16,
  line_gap: i16,
  height: i16,
  italic_angle: f32,
}

struct TypstFontIntrospection {
  info: TypstFontInfo,
  metrics: TypstFontMetrics
}

struct TypstFontInfo {
  family: String,
  variant: FontVariant,
  coverage: Coverage,
  is_monospace: bool,
  is_serif: bool,
  is_variable: bool,
  has_math_table: bool,
}

struct TypstFontMetrics {
  units_per_em: float,
  ascender: f64,
  descender: f64,
  x_height: f64,
  cap_height: f64,

  strikethrough: LineMetrics,
  overline: LineMetrics,
  underline: LineMetrics,
  subscript: Option<ScriptMetrics>,
  superscript: Option<ScriptMetrics>,
  math: Option<MathMetrics>,
}
```

### `query-fonts`

`query-fonts` returns the faces of the loaded fonts whose information satisfies `filter`, ordered by name and then by collection index. This is how you query the loaded fonts by their computed metadata, e.g. to filter by `is_monospace` or to find a font by its Typst family name.

- `fonts`: `dictionary` — the handle returned by `load-fonts`.
- `filter`: `function` — a pure function taking a font information dictionary (the same structure as `font-info-at` returns) and returning a `bool`.
- **Returns**: `array` of dictionaries with the keys `name` (the name the font was loaded with), `index` (the collection index of the face) and `info` (the same dictionary as `font-info-at` returns), so the `name` and `index` of a match can be passed back to the other query functions.

```typst
#let fonts = load-fonts((monaco: read("assets/Monaco.ttf", encoding: none)))

// Find monospaced fonts.
#query-fonts(fonts, info => info.typst.info.is_monospace)

// Find a font by its Typst family name.
#query-fonts(fonts, info => info.typst.info.family == "Monaco")
```

### `contains`

Checks if a given codepoint is present in the font's coverage data.

- `parsed-data`: `dictionary` — The font information dictionary from `font-info-at`.
- `codepoint`: `int` — The Unicode codepoint to check.
- **Returns**: `bool` indicating whether the codepoint is covered by the font.

Its signature could be explained as follows:
```rust
fn contains(
  parsed_data: dictionary,
  codepoint: int,
) -> bool
```

### `glyphs-info-at`

`glyphs-info-at` provides detailed glyph information for the given codepoints (all `metrics` are in font `unit`, relation between `em` and `unit` is through `font-info-at(..).typst.metrics.units_per_em`):
  - Glyph ID
  - name
  - Bounding box (`f32` coordinates: fonts with fractional outline coordinates, e.g. CFF, are not truncated to integer font units)
  - Horizontal and vertical advances
  - Side bearings
  - Phantom points (always `none`: skrifa does not expose phantom points, the field is kept for API compatibility)
  - Color glyph detection

Codepoints that have no glyph in the font will be `none` in the result.

- `fonts`: `dictionary` — the handle returned by `load-fonts`.
- `name`: `str` — the name the font was loaded with.
- `codepoints`: `array` — array of valid Unicode codepoints.
- `index`: `int` (optional, default: `0`) — the collection index of the face.
- **Returns**: `array`.

Its signature could be explained as follows:

```rust
fn glyphs_info_at(
  fonts: &Registry,
  name: &str,
  index: usize,
  codepoints: impl Iterator<Item = Option<char>>,
) -> Option<GlyphsInfo>

struct GlyphInfo {
  id: u16,
  // Synthesized names of fonts without a `post`/CFF name entry are excluded.
  name: Option<String>,
  // The bounding box has f32 fields: x_min, y_min, x_max, y_max.
  bbox: Option<BBox>,
  // Always none: skrifa does not expose phantom points.
  phantom_points: Option<PhantomPoints<f32>>,
  y_origin: Option<i16>,
  vertical_advance: Option<u16>,
  horizontal_advance: Option<u16>,
  vertical_side_bearing: Option<i16>,
  horizontal_side_bearing: Option<i16>,

  is_color: bool,
}
```

### `glyphs-shapes-at`

`glyphs-shapes-at` generates an array of SVG string of glyphs in font of given Unicode codepoints, styles will be applied to SVG path.

- `fonts`: `dictionary` — the handle returned by `load-fonts`.
- `name`: `str` — the name the font was loaded with.
- `codepoints`: `array` — The Unicode codepoints to generate shapes for.
- `index`: `int` (optional, default: `0`) — the collection index of the face.
- `styles`: The styles to apply to the SVG path. If `dictionary`, it will be used as is generated by calling of `svg-path-styles`, if `function`, it will be called with the SVG template and metrics as arguments. `auto` will use `svg-path-styles()` as default.
- **Returns**: `array` of SVG shapes, each one of which is a dictionary with two keys: `template` and `metrics`. Codepoints that have no glyph in the font will be `none` in the array.
  - SVG template is a template of string of SVG path, it contains SVG path data, user can use [`oxifmt.strfmt`](https://typst.app/universe/package/oxifmt/) to format it with given styles. The default template has a `viewBox` tightly wrapping the glyph outline, so the whole glyph ink is always visible.
  - Metrics is a dictionary with the following keys: `x_origin`, `y_origin`, `width`, `height`, be careful that the metrics are in font units, not in SVG pixels. `x_origin` and `y_origin` are the coordinates of the `viewBox` origin (top-left corner), `width` and `height` are the size of the glyph outline bounding box. Together they tell where the glyph ink sits relatively to the glyph origin (on the baseline), so you can put the shape back into text flow by `move`.
  
_NOTICE_:

- The `viewBox` tightly wraps the glyph outline ink, so a non-zero `stroke-width` may make the stroke extend beyond the `viewBox` and get clipped at the image border. In that case, adjust the `viewBox` yourself through `styles: function`.
- Only support single codepoint lookup, composite glyph (through variant selector) or Unicode grapheme cluster are not supported yet. Also, shaped glyphs are not supported yet.

Its signature could be explained as follows:

```rust
fn glyphs_shapes_at(
  fonts: &Registry,
  name: &str,
  index: usize,
  codepoints: impl Iterator<Item = Option<char>>,
) -> Option<GlyphsShapes>

struct GlyphShape {
  template: String,
  metrics: SvgMetrics,
}

struct SvgMetrics {
  x_origin: f32,
  y_origin: f32,
  width: f32,
  height: f32,
}
```

### `svg-path-styles`

A utility function for generating dictionary of SVG path styles.

- `scale`: scaling of the whole SVG path.
- `fill`: fill color of the SVG path, currently supports Typst type `str`, `color`, `none`, so if you want to use a gradient, you need to convert it to `str` first.
- `fill-opacity`: fill opacity of the SVG path, shall be `str`, `ratio`, `int`, `float`, in range [0, 1].
- `stroke`: stroke color of the SVG path, currently supports Typst type `str`, `color`, `none`, so if you want to use a gradient, you need to convert it to `str` first.
- `stroke-width`: stroke width of the SVG path, currently supports Typst type `str`, `int`, `float`, `length`, if in `length` it must be a absolute length. Relative length `em` is not supported, if you want to use this, you may need to pass a context function in `styles`.
- `extra`: extra styles of the SVG path.
- **Returns**: `dictionary` of SVG path styles, can be used with `glyphs-shapes-at` function.

## Known Limitations

- Due to Typst's security model, this package cannot access system-installed fonts. You must provide the font file directly by reading it from a local path.

## Build From Source

Require that rust toolchain and `nushell` are installed.

Clone this project:

```sh
git clone https://github.com/RungeCC/melt.git
```

cd into it, then run:

```nu
nu scripts/main.nu release --yes
```

It will release the Typst package `melt` into `release/` directory.

The test suites can be run as follows:

```nu
# The typst-side tests of the wasm plugin, through tinymist test.
# Requires `tinymist` and the font files in the git-ignored `fonts/`
# directory; packages `release/` first.
nu scripts/main.nu test

# The Rust-side test comparing the computed font information against
# typst-library, over the typst-embedded fonts (`typst-assets`) and a
# Google Noto CJK font (`noto-fonts-dl`, downloaded at build time); the
# local `fonts/` directory is included when present.
cargo test
```

For more details, see `scripts/main.nu`.

## TODOs

- [x] Completely move from `ttf-parser` to `skrifa`.
- [x] Support the stateful font container API (`load-fonts`).
- [ ] doc.rs
- [ ] Typst documentation.
- [ ] Bundle some fonts, especially fonts that are also bundled by Typst compiler.
- [ ] Use ICU.

## License

This project is licensed under the MIT License.

# CHANGELOGS

## 0.3.0

### Breaking Changes

- The stateless data-per-call API is removed: the package functions `fonts-collection-info`, `font-info`, `glyphs-info` and `glyphs-shapes` (and the corresponding `wasm_func`s `fonts_collection_info`, `glyphs_infos` and `glyphs_shapes`) are gone. Use the stateful container API instead: `load-fonts` followed by `font-names`, `font-info-at`, `contains`, `glyphs-info-at` and `glyphs-shapes-at`.
- The `ttf-parser` dependency is completely replaced by `skrifa`, and the `typst-library` dependency is removed entirely: the font information (family with style-suffix trimming, variant, flags, coverage) is now computed directly from the skrifa raw tables, mirroring the typst computation (including the font exception table keyed by PostScript name). Behavioral differences: the `phantom_points` field of glyph information is always `none` (skrifa does not expose phantom points), and glyph `name`s no longer include the synthesized names of fonts without a `post`/CFF name table entry.
- Glyph bounding boxes are now `f32` instead of `i16`: the `bbox` of glyph information and the `x_origin`/`y_origin`/`width`/`height` SVG metrics may be fractional for fonts with fractional outline coordinates (e.g. CFF), and are no longer truncated to integer font units.
- The package now requires typst >= 0.15 (`compiler = "0.15.0"`), the first version with the `plugin.transition` API used by the stateful container.

### Fixes

- `font-info`: the typst `coverage` is now the union of the codepoints of every unicode `cmap` subtable (with the ttf-parser per-format listing semantics), matching the typst engine exactly; the skrifa character map previously resolved only a single best subtable, missing codepoints that live in the other subtables (e.g. the Greek lunate sigma of the New Computer Modern fonts).
- `glyphs_shapes` / `glyphs-shapes`: the generated SVG `viewBox` now tightly wraps the glyph outline, fixing clipping of glyph ink extending beyond the glyph origin (negative left side bearing) and wrong widths for fonts with vertical metrics. The template now contains an extra `{x_origin}` placeholder, which is a visible change for `styles: function` users.
- `glyphs_infos` / `glyphs-info`: `horizontal_advance` was wrongly populated with the vertical advance.
- `glyphs-shapes`: codepoints that have no glyph in the font now yield `none` in the result array instead of causing an error.

### Additions

- New `wasm_func` `load_fonts` to append every face of a list of font files to a persistent container in the plugin's linear memory through typst's `plugin.transition` API (requires typst >= 0.13; panics on failure so the transition reliably fails). The container is a map keyed by the names given on the typst side, and new `wasm_func`s `font_names`, `face_counts`, `font_info_at`, `glyphs_info_at` and `glyphs_shapes_at` operate on it.
- New package functions `load-fonts(fonts, previous: none)`, `font-names(fonts)`, `font-info-at(fonts, name, index: 0)`, `glyphs-info-at(fonts, name, codepoints, index: 0)` and `glyphs-shapes-at(fonts, name, codepoints, index: 0, styles: auto)`: the stateful counterpart of the data-per-call API, where `fonts` is a dictionary of font name to font data. The container can be extended by passing a previous handle; name collisions are reported on the typst side, and fonts are never compared. Every face of a file is loaded (like `fonts-collection-info`), the file bytes are parsed once and shared by all of its faces, and the query functions address a face through its collection `index`.
- New package function `query-fonts(fonts, filter)` to query the loaded fonts by their computed metadata: `filter` is a pure `info -> bool` predicate over the font information dictionary (e.g. `info => info.typst.info.is_monospace` or a family name comparison), and the matches are returned as `(name, index, info)` dictionaries ordered by name and collection index.

## 0.2.0

### Lib Side Changes

- New `wasm_func`s `glyphs_infos` to retrieve glyph information for a list of Unicode codepoints.
- New `wasm_func`s `glyphs_shapes` to return a glyph shape information for a list of Unicode codepoints

#### Internal `FontInfo` Changes

- v0.1.0 `metrics` becomes `typst.metrics`, v0.1.0 `typst` becomes `typst.info`
- new entry `metrics` of `info`
- `typst.metrics` no more contains `italic_angle` field.
- `properties.names` contains all possible `name_id`s, and return all possible entries with corresponding `name_id`, each entry has a `language` and `platform_encoding` field.
- `properties.scripts` now contains `designed` and `supported` fields, as arrays of strings, from font's `meta` table.

### Package Side Changes

- New function `glyphs-info(data, index, codepoints)` to retrieve glyph information for a list of Unicode codepoints.
- New function `glyphs-shapes(data, index, codepoints, styles)` for getting array SVG string of glyphs in font of given Unicode codepoints, styles will be applied to SVG path.
- New function `svg-path-styles`, a utility function for generating dictionary of SVG path styles.
- Now `contains` function will check if the codepoint is a valid Unicode codepoint.

### Misc

- Publish script is renamed to `main.nu`
- Subcommand `build` is renamed to `release`, default release path is `release/`
- New subcommand `clean` for cleaning release artifacts
- Flag `--build (-b)` of subcommand `publish` is renamed to `--release (-r)`.
