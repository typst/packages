# jsdraw

Write figures in **JavaScript** right inside a **Typst** document. They are drawn with **CeTZ**, or as a
single **SVG** image for heavy figures, and their labels are **native Typst** content (document fonts and math).

The idea is to let an AI write figures in JS, where it is far more reliable than in CeTZ, and leave the
typography to Typst. [`AI_GUIDE.md`](https://github.com/caccapuzz-klipper/Jsdraw_typst/blob/14619cd3ba2a86c99742dfd456dc8f724eb759f6/AI_GUIDE.md)
is the specification to paste into the prompt.

````typ
#import "@preview/jsdraw:0.3.0": jsdraw

#jsdraw(unit: 2cm, ```js
circle(0, 0, 1, { width: 1 });
for (let k = 0; k < 12; k++) {
  const a = rad(k * 30);
  line(0, 0, Math.cos(a), Math.sin(a), { stroke: "#1f77b4" });
}
label("$theta = pi/6$", 1.1, 0.6, { anchor: "west" });
```)
````

- **Self-contained**: the JS engine (QuickJS-ng compiled to WebAssembly) ships inside the package
  (`plugin/jsdraw.wasm`, 1.1 MB). The only other dependency is CeTZ 0.5.3, which Typst downloads automatically.
- **Deterministic**: no I/O, no real time, and `Math.random` is seeded. Builds are reproducible and Typst's
  memoization works.
- **Two equivalent backends**: CeTZ (native CeTZ primitives) and SVG (one vector image, 4–9× faster with
  thousands of primitives). `render: "auto"` picks one for you. The two backends are checked pixel by pixel.
- **Readable errors**: JS exceptions and invalid arguments become Typst errors with the message, line and
  column in the figure's code.
- **High-level helpers** for AI-written figures: shapes return their anchors (`a.east`, `b.north`, …), and
  `arrow`, `drawVector`, `arcArrow`, `axes`, `plot`, `parametric`, `dimension`, `box` and `placeRightOf`
  remove hand-written coordinate arithmetic.

Requires Typst ≥ 0.15.0. Tested with Typst 0.15.1 and CeTZ 0.5.3.

---

## Installation

From Typst Universe:

```typ
#import "@preview/jsdraw:0.3.0": jsdraw, jsdraw-show
```

The `.wasm` file is prebuilt: no other tool is needed to use the package.

### Local install (development)

On Windows, from PowerShell in the project folder:

```powershell
powershell -ExecutionPolicy Bypass -File install-local.ps1
```

This copies the package to `%APPDATA%\typst\packages\local\jsdraw\<version>` (Typst's local package
folder on Windows; on Linux it is `~/.local/share/typst/packages/local`, on macOS
`~/Library/Application Support/typst/packages/local`). Then import it as `@local/jsdraw:<version>`.
On any system, `python tools/package.py` builds the package folder in `dist/preview/jsdraw/<version>/`;
compile with `typst compile --package-path dist ...` to use it as `@preview/jsdraw:<version>` (see
[Publishing](#publishing)).

---

## Typst API

### `jsdraw(code, ..options)`

| parameter | type | default | meaning |
|---|---|---|---|
| `code` | `str` or raw block | — | the figure's JS code |
| `data` | any | `none` | Typst values exposed to JS as the global variable `input` |
| `render` | `"auto"` `"cetz"` `"svg"` | `"auto"` | backend; `auto` = SVG above `threshold` primitives |
| `unit` | length | `1cm` | length of one abstract unit (relative lengths work too, e.g. `1.5em`) |
| `seed` | int or str | `1` | seed of `Math.random` / `random()` |
| `scope` | dictionary | `(:)` | extra names available in the labels' markup |
| `threshold` | int | `200` | primitive count above which `auto` uses SVG |
| `max-steps` | int | `5000` | execution limit (1 step ≈ 10,000 JS operations, ≈ 2 ms) against infinite loops |
| `memory-mb` | int | `512` | memory limit of the JS engine |
| `debug` | bool | `false` | shows statistics, the backend used and `console.log` output under the figure |

`data` accepts numbers, strings, booleans, arrays and dictionaries. Absolute lengths arrive in pt, angles
in degrees, ratios as numbers (`50%` → `0.5`) and colors as `"#rrggbb"` strings. Content and functions
give a clear error.

````typ
#let measures = (values: (3.1, 4.6, 8.9), color: rgb("#2a9d8f"), width: 8mm)
#jsdraw(data: measures, ```js
input.values.forEach((v, i) => rect(i, 0, 0.8, v / 3, { fill: input.color }));
```)
````

### ```` ```jsdraw ```` blocks with a show rule

````typ
#set text(font: "New Computer Modern")
#show: jsdraw-show                    // or jsdraw-show.with(unit: 5mm, render: "svg")

```jsdraw
circle(0, 0, 1, { fill: "gold" });
label("$pi r^2$", 0, 0);
```
````

It accepts the same options as `jsdraw` (except `code`). Raw blocks use a monospaced font, so
`jsdraw-show` restores, for the labels, the font and size active where it is applied (put it after your
`set text` rules), or pass them explicitly with `font:` and `size:`.

### Lower-level functions

- `jsdraw-eval(code, data:, seed:, max-steps:, memory-mb:, lines:)` → the decoded figure (`styles`,
  `cmds`, `labels`, `bbox`, `count`, `logs`) without drawing it. Useful for tests and debugging.
  With `lines: "outer"` (or `"inner"`) it also returns `lines` and `label_lines`: for every command and
  label, the line of the figure code that drew it ("outer": the outermost call, e.g. the call of a helper
  function; "inner": the line inside the helper).
- `jsdraw(..., pick: (from: a, to: b, depth: "outer"))` → for editors (click on a shape → line of code):
  draws with CeTZ and hides, while keeping their space, the shapes and labels not drawn by lines `a..=b`.
  The figure always keeps the same size, so an editor can find the line of a shape by bisection.
  Without `pick` nothing changes.
- Editor marker: every figure with geometry contains an invisible `metadata`, placed exactly at
  `(bbox.x0, bbox.y0)`, with `jsdraw`, `code`, `src`, `data`, `seed`, `max-steps`, `memory-mb`, `unit-pt`
  and `bbox`. An editor can use it to go from a click on a shape to its line of code without recompiling
  the document. It changes nothing in the drawing; `--input jsdraw-marker=0` removes it.
- `run-js(code, data:, prelude:, opts:)` → runs any JS and returns the value of the last expression
  converted to Typst values (the bare engine, without the drawing shim).

---

## JavaScript API

Coordinates are in abstract units (× `unit`), **the y axis points up**, angles are in **degrees**,
counter-clockwise. Stroke widths and dash lengths are in **pt** and are not affected by `scale()`. The figure
is cropped to the bounding box of what is drawn (labels included).

### Primitives

| function | notes |
|---|---|
| `line(x1, y1, x2, y2, opts?)` | |
| `polyline(points, opts?)` / `polygon(points, opts?)` | `points` = `[[x, y], ...]` or `[{x, y}, ...]`; polygon is closed |
| `rect(x, y, w, h, opts?)` | `(x, y)` = **bottom-left** corner |
| `circle(cx, cy, r, opts?)` | |
| `ellipse(cx, cy, rx, ry, opts?)` | |
| `arc(cx, cy, r, start, end, opts?)` | degrees; `end < start` = clockwise; `opts.mode`: `"open"` (default), `"pie"`, `"chord"` |
| `bezier(x0, y0, cx, cy, x1, y1, opts?)` | quadratic |
| `bezier(x0, y0, c1x, c1y, c2x, c2y, x1, y1, opts?)` | cubic |
| `path(opts?)` | chainable builder: `.moveTo(x, y)`, `.lineTo(x, y)`, `.quadTo(cx, cy, x, y)`, `.curveTo(c1x, c1y, c2x, c2y, x, y)`, `.arc(cx, cy, r, start, end)`, `.close()`; several `moveTo` = several subpaths |

Point forms: `line(p1, p2, opts?)`, `rect([x, y], w, h, opts?)`, `circle([cx, cy], r, opts?)`,
`ellipse([cx, cy], rx, ry, opts?)`, `label(text, [x, y], opts?)`.

Every primitive (and `group()`) **returns its geometry**: the bounding box of what it drew, in the same
coordinate frame as its arguments (so it stays consistent with later calls inside `translate`/`rotate`),
with anchors as `[x, y]` points:

```js
const a = rect(0, 0, 2.5, 1.5);
a.x, a.y, a.w, a.h, a.x0, a.y0, a.x1, a.y1, a.cx, a.cy
a.center, a.north, a.south, a.east, a.west, a.ne, a.nw, a.se, a.sw, a.n, a.s, a.e
```

`a.w` is the width, so the west anchor is only `a.west`. The `path()` builder exposes the same properties
(updated as the path grows). Passing a shape where a point is expected (`arrow(a, b)`) is an error that
suggests the anchor to use.

### Style

Every primitive takes an `opts` object; `style(opts)` sets the default style (saved by `push`/`pop`).

| key | values | default |
|---|---|---|
| `stroke` | color or `null` | black |
| `width` | pt | `1` |
| `fill` | color or `null` | `null` |
| `dash` | `"solid"`, `"dotted"`, `"densely-dotted"`, `"loosely-dotted"`, `"dashed"`, `"densely-dashed"`, `"loosely-dashed"`, `"dash-dotted"`, `"densely-dash-dotted"`, `"loosely-dash-dotted"` (the same as Typst) or an array in pt `[4, 2]` | solid |
| `opacity`, `strokeOpacity`, `fillOpacity` | 0…1 | 1 |
| `cap` | `"butt"`, `"round"`, `"square"` | `"butt"` |
| `join` | `"miter"`, `"round"`, `"bevel"` | `"miter"` |
| `fillRule` | `"nonzero"`, `"evenodd"` | `"nonzero"` |

Colors: `"#rgb"`, `"#rgba"`, `"#rrggbb"`, `"#rrggbbaa"`, CSS names (`"steelblue"`; note: these are CSS
colors, not Typst's), `"rgb(...)"`, `"rgba(...)"`, `"hsl(...)"`, `"hsla(...)"`, `[r, g, b]`, `[r, g, b, a]`.
Unknown keys are errors.

`opacity` fades a whole object uniformly, including the composite helpers: an arrow's shaft and head
(no darker overlap where they meet), the labels of `box` and `dimension`, the ticks, labels and grid of `axes`.

### Gradients

Usable wherever a color is accepted for `fill` or `stroke`:

```js
linearGradient(stops, { angle })                    // degrees: 0 = left to right, 90 = bottom to top
radialGradient(stops, { center: [cx, cy], radius })  // defaults: center [0.5, 0.5], radius 0.5
// stops: ["red", "white", "blue"] (evenly spaced) or [["red", 0], ["white", 0.3], ["blue", 1]]
rect(0, 0, 4, 1, { fill: linearGradient(["#7c4732", "#f0bfa6", "#693926"]) });
circle(0, 0, 1, { fill: radialGradient(["white", "navy"], { center: [0.3, 0.7] }) });
```

As in Typst/CeTZ, positions are relative to each shape's own bounding box (0…1, here with y up), in the
figure's orientation: rotating a shape does not rotate its gradient, and the angle of linear gradients is
corrected for the shape's aspect ratio, as Typst does. From Typst:
`gradient.linear(..., angle: 90deg)` (top to bottom) = `linearGradient(..., { angle: -90 })`.
`opacity` applies to gradients too. Colors are interpolated as in Typst (Oklab); in the SVG backend the
gradient is sampled by Typst itself (64 samples plus the exact stops).

### Transforms

`push()`, `pop()`, `translate(x, y)`, `rotate(deg)`, `rotate(deg, cx, cy)`, `scale(s)`, `scale(sx, sy)`,
`group(() => { ... })` (push/pop around a function; returns the bounding box of its content).

Transforms are applied in JS, so the backends receive final coordinates. Rectangles, circles, ellipses and
arcs stay native primitives when the transform allows it (translations and axis-aligned scales; for circles
and arcs also rotations and uniform scales); otherwise they become Bézier paths.

### Labels

```js
label(typstMarkup, x, y, { anchor, size, color, angle, dx, dy, opacity })
label(typstMarkup, [x, y], opts?)
```

- The string is **Typst markup**, evaluated by Typst with `eval` (not rendered by JS): `"$theta_1$"`,
  `"*bold*"`, `"$integral_0^1 f(x) dif x$"`. Names in `scope` are available in the markup.
- `anchor`: the point of the label that sits at `(x, y)`. CeTZ anchors (`"center"`, `"north"`,
  `"south-east"`, `"base"`, `"mid"`, ...), short forms (`"n"`, `"se"`, ...) or placement words
  (`"above"`, `"below-right"`, ...; `"above"` = label above the point = anchor `"south"`).
- `size` in pt (default: the document's text size), `color`, `angle` in degrees.
- `dx`, `dy`: a small offset in units (applied before transforms), to combine with placement words:
  `label("$F$", b.east, { anchor: "west", dx: 0.1 })`.
- `opacity` 0…1; without `color` the text becomes black at that opacity.
- Transforms move a label but do not rotate it (use `angle`). Labels are always drawn above the geometry,
  in both backends.
- Unbalanced `$` and unbalanced brackets in math are reported at the JS line.

### High-level API

Composite functions written only in `js/shim.js` on top of the primitives: same pixel output in both
backends, same determinism, no rebuild of the `.wasm`. They are designed above all for AI-written code,
since they remove hand-written arithmetic on coordinates, sines and cosines. They all return the geometry of
what they draw and accept the style options.

| function | notes |
|---|---|
| `polar(r, deg, origin?)` | point at distance `r` and angle `deg` from `origin` (default `[0, 0]`) |
| `mid(p1, p2, t?)` | point at fraction `t` (default 0.5) of `p1 → p2` |
| `perp(p1, p2, d, t?)` | like `mid`, moved by `d` along the **left** normal of `p1 → p2` |
| `vadd`, `vsub`, `vmul`, `vlen`, `vnorm`, `vdist` | vector algebra on `[x, y]` |
| `arrow(x1, y1, x2, y2, opts?)` / `arrow(p1, p2, opts?)` | filled head, oriented automatically; `head`: `"end"` (default), `"start"`, `"both"`, `"none"`; head shape as `headSize` (units, 0.18) + `headAngle` (half-angle, degrees, 25), or `headLen` (units) + `headW` (units, half-width) |
| `drawVector(p1, p2, opts?)` / `drawVector(x1, y1, x2, y2, opts?)` | `arrow` with `headLen: 0.25`, `headW: 0.08` by default: `drawVector(pZ, pO, { width: 1.5, headLen: 0.25, headW: 0.08, opacity: 0.4 })` |
| `arcArrow(cx, cy, r, start, end, opts?)` | arc with a head along the direction of travel (`end > start` = counter-clockwise); same options as `arrow` |
| `axes(xMin, xMax, yMin, yMax, opts?)` | axes with arrows, crossing at 0 (or at the nearest end of the range); `xStep`/`yStep` (default automatic, `false` = no ticks), `tickSize`, `tickLabels`, `labelSize`, `grid` (`true` or a style), `xLabel`/`yLabel`, `headSize` |
| `dimension(p1, p2, text, opts?)` | technical dimension line: extension lines, double arrow, centred label; `offset` (signed, 0.4), `extension`, `gap`, `headSize`, `headAngle`, `labelOpts` |
| `plot(f, xMin, xMax, opts?)` | samples `f` (`samples`, 200); `NaN`, `±Infinity`, `null`, `undefined` leave a gap (asymptotes of `tan`, `1/x`); `yMinClip`/`yMaxClip` cut the curve, interpolating the edge |
| `parametric(f, tMin, tMax, opts?)` | `f(t)` returns `[x, y]`; `samples`, `closed` |
| `box(text, x, y, opts?)` / `box(text, [x, y], opts?)` | rectangle (bottom-left corner) with a centred label; `w` (2), `h` (1), `labelOpts`, rectangle style |
| `placeRightOf(shape, w?, h?, opts?)`, `placeLeftOf`, `placeAbove`, `placeBelow` | bottom-left `[x, y]` for a `w × h` block (default 2 × 1) next to `shape`; `gap` (0.5), `align`: `"center"`, `"start"`, `"end"` |

```js
const s = box("Sensor", 0, 0);
const f = box("Filter", placeRightOf(s, { gap: 1.5 }));
arrow(s.east, f.west);
label("$v(t)$", mid(s.east, f.west), { anchor: "above", dy: 0.05 });
axes(-1, 6, -2, 2, { tickLabels: true, xLabel: "$x$", yLabel: "$y$" });
plot((x) => Math.tan(x), -1, 6, { samples: 400, yMinClip: -2, yMaxClip: 2 });
```

A complete example: [`tests/visual/alto-livello.typ`](https://github.com/caccapuzz-klipper/Jsdraw_typst/blob/14619cd3ba2a86c99742dfd456dc8f724eb759f6/tests/visual/alto-livello.typ).

### Utilities, data, determinism

- `rad(d)`, `deg(r)`, `lerp(a, b, t)`, `clamp(v, min, max)`, `range(n)` / `range(a, b, step)`, `linspace(a, b, n)`.
- `random()`, `random(max)`, `random(min, max)`; `Math.random()` uses the same seeded generator too
  (mulberry32, seeded by `seed:`).
- `input`: the value of `data:`.
- `console.log(...)` (also `warn`, `error`, `info`): shown with `debug: true`.
- Not available: `Date` (throws), `performance`, I/O, modules, timers.

---

## Rendering

- **CeTZ backend**: every command becomes the equivalent CeTZ primitive (`line`, `rect`, `circle`, `arc`,
  `bezier`, `merge-path`); labels use `content`.
- **SVG backend**: all the geometry becomes one SVG image (`image` from bytes); labels stay Typst content.
  To guarantee the same size and positions as the CeTZ backend, the image and the labels are laid out by a
  minimal CeTZ canvas (one image + N labels): the image covers exactly the geometry's bounding box, computed
  with CeTZ's own rule (exact curve extrema), and the labels go through the same `content` call as in the
  CeTZ backend. Rectangles, ellipses and arcs are emitted with CeTZ's starting point and direction, so even
  dash patterns match.
- **Verified equivalence**: `tests/compare_backends.py` compiles every figure with both backends and
  compares the PNGs (after a 1 px blur that ignores anti-aliasing): 0.000–0.001% difference on all test
  documents; a 1 px shift is about 1% and is detected.
- In PDF both backends are vector graphics.
- Gradients: native Typst gradients in the CeTZ backend; `<linearGradient>`/`<radialGradient>` with the same
  boxes and angle correction in the SVG backend. Measured difference: a few levels out of 255; up to ~10
  levels for radial gradients on very elongated rotated shapes (a slightly different halo).

## Errors

JS exceptions become Typst errors with the type, message, line and column in the figure code, and the
source line:

```
error: assertion failed: jsdraw: JavaScript TypeError: circle: 'r' must be a finite number, got "a"
  at line 2, column 1:  circle(0, 0, 'a')
```

Checked: argument types and counts, non-finite numbers (NaN, Infinity), colors, gradients (stops, offsets,
options), unknown options and anchors, `pop()` without `push()`, `lineTo` before `moveTo`, empty arcs,
unbalanced `$` in labels, use of `Date`, infinite loops (`max-steps`) and memory (`memory-mb`),
non-convertible `data`.

Known limits: the `assertion failed:` prefix is imposed by Typst (there is no way to raise a custom error
without it). For an infinite loop QuickJS reports line 1 instead of the loop's line. A Typst syntax error in
a label's markup that escapes the JS checks (e.g. `"#foo("`) is reported inside `src/common.typ`, not at
the JS line. Line numbers are relative to the figure's code block.

## Performance

Each measurement is a `typst compile` in a fresh process (median of 3), PDF output, Typst 0.15.1 on
Windows 11 (Intel CPU, Family 6 Model 186). Details and script:
[`bench/`](https://github.com/caccapuzz-klipper/Jsdraw_typst/blob/14619cd3ba2a86c99742dfd456dc8f724eb759f6/bench/RESULTS.md).

| document | time |
|---|---:|
| empty document | 50 ms |
| import of CeTZ 0.5.3 | 76 ms |
| import of jsdraw (plugin + CeTZ) | 85 ms |
| JS engine: `run-js("1")` | 99 ms |
| JS engine + shim, empty figure | 135 ms |

| workload | primitives | JS engine only | cetz backend | svg backend |
|---|---:|---:|---:|---:|
| lines | 10 | 0.14 s | 0.13 s | 0.15 s |
| lines | 1,000 | 0.20 s | 0.75 s | 0.25 s |
| lines | 10,000 | 0.76 s | 9.17 s | 1.05 s |
| mixed (per-primitive options, push/pop) | 10 | 0.14 s | 0.14 s | 0.16 s |
| mixed | 1,000 | 0.35 s | 1.01 s | 0.42 s |
| mixed | 10,000 | 2.18 s | 12.12 s | 2.69 s |

The fixed cost of the plugin (loading the wasm + creating the engine) is about 50 ms, plus ~35 ms for the
shim. Above a few dozen primitives SVG is faster, hence the default threshold of 200 for `auto`. Tip for
large figures: set the style with `style()` instead of passing an options object to every primitive
(≈ 50 µs vs ≈ 130 µs per primitive in the JS engine).

## Tests

```sh
python tests/run_tests.py
```

(needs Python 3 with Pillow). Three groups:

- `visual`: `tests/visual/*.typ` and `examples/*.typ` compared with the reference PNGs in `tests/ref/`
  (`--update` regenerates them);
- `errors`: each `tests/errors/*.typ` must fail with the message written on its first line `// expect:`;
- `backends`: CeTZ/SVG equivalence of all figures.

Benchmark: `python bench/run_bench.py [--runs 3]` (writes `bench/RESULTS.md`).

## Rebuilding the engine (WSL/Linux)

Only needed when `wasm/src/lib.rs` changes. The shim `js/shim.js` is read by Typst and needs no rebuild.
Compiling QuickJS (C) to WebAssembly uses wasi-sdk, which is easiest on Linux/WSL:

```powershell
wsl -d Ubuntu-24.04 -- bash -l wasm/setup-wsl.sh
```

```powershell
wsl -d Ubuntu-24.04 -- bash -l wasm/build.sh
```

`setup-wsl.sh` (once) installs wasi-sdk, binaryen (`wasm-opt`) and `wasi-stub` into `~/.jsdraw-tools`, and
adds the Rust target `wasm32-wasip1`. `build.sh` compiles (rquickjs 0.15, wasm-minimal-protocol 0.2.1),
replaces the WASI imports with stubs and optimizes, writing `plugin/jsdraw.wasm`. The sources are in the
[repository](https://github.com/caccapuzz-klipper/Jsdraw_typst/tree/14619cd3ba2a86c99742dfd456dc8f724eb759f6/wasm).

## Publishing

`python tools/package.py` copies only the files the package needs (`typst.toml`, `lib.typ`, `src/`, `js/`,
`plugin/`, `README.md`, `LICENSE`, `LICENSES/`) to `dist/preview/jsdraw/<version>/`, checks that nothing in them
refers to excluded files and, when `typst` is on the PATH, compiles a test document against that folder
(`--package-path dist`). That folder is what goes into `packages/preview/jsdraw/<version>/` of
[typst/packages](https://github.com/typst/packages).

## Structure

```
lib.typ                 public API: jsdraw, jsdraw-show, jsdraw-eval, run-js
src/engine.typ          plugin adapter, error formatting
src/common.typ          data conversion, styles, labels
src/backend-cetz.typ    CeTZ backend
src/backend-svg.typ     SVG backend
js/shim.js              JS drawing API (primitives, style, transforms, PRNG, labels, high-level helpers)
plugin/jsdraw.wasm      compiled QuickJS-ng engine (shipped in the package)
wasm/                   Rust source of the plugin and build scripts
tools/package.py        builds the publishable package folder
examples/               fan, function plot, fractal, figure from data
tests/                  visual, error and backend-equivalence tests
bench/                  benchmarks
AI_GUIDE.md             JS API specification for AI prompts
```

## License

jsdraw's own code (Typst, JavaScript and Rust sources) is under the MIT license, see `LICENSE`.

`plugin/jsdraw.wasm` also contains third-party code, compiled into the binary; their licenses are in
`LICENSES/`:

| component | license | file |
|---|---|---|
| QuickJS-ng (JS engine, C) | MIT | `LICENSES/quickjs-ng-LICENSE` |
| rquickjs, rquickjs-core, rquickjs-sys (Rust bindings) | MIT | `LICENSES/rquickjs-LICENSE` |
| hashbrown | MIT OR Apache-2.0 (used under MIT) | `LICENSES/hashbrown-LICENSE` |
| allocator-api2 | MIT OR Apache-2.0 (used under MIT) | `LICENSES/allocator-api2-LICENSE` |
| equivalent | Apache-2.0 OR MIT (used under MIT) | `LICENSES/equivalent-LICENSE` |
| foldhash | Zlib | `LICENSES/foldhash-LICENSE` |
| wasm-minimal-protocol (generated glue code) | Unlicense | `LICENSES/wasm-minimal-protocol-LICENSE` |

CeTZ (LGPL-3.0-or-later) is not included: Typst downloads it from Typst Universe as a dependency.
