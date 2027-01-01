# Primaviz

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Typst version 0.13.0 or higher](https://img.shields.io/badge/typst-%3E%3D0.13.0-239dad)](https://github.com/typst/typst)
[![50+ chart types](https://img.shields.io/badge/chart_types-50%2B-orange)](screenshots/)
[![Pure Typst](https://img.shields.io/badge/dependencies-zero-brightgreen)](https://github.com/phiat/primaviz)

A charting library for [Typst](https://github.com/typst/typst) built entirely with native primitives (`rect`, `circle`, `line`, `polygon`, `place`). No external dependencies required.

## Gallery

All 50+ chart types across 8 pages — see [`examples/showcase.typ`](examples/showcase.typ) for the source:

![Showcase: bar, horizontal bar, grouped bar, stacked bar, line, multi-line, area, and stacked area charts](screenshots/showcase/showcase-1.png)
![Showcase: pie, donut, radar, scatter, multi-scatter, bubble, gauge, progress-bar, and circular-progress charts](screenshots/showcase/showcase-2.png)
![Showcase: ring progress, dual-axis, histogram, waterfall, funnel, box-plot, heatmap, and correlation-matrix charts](screenshots/showcase/showcase-3.png)
![Showcase: calendar heatmap, progress bars, sparklines, treemap, sankey, lollipop, horizontal lollipop, and diverging bar charts](screenshots/showcase/showcase-4.png)
![Showcase: slope, bullet, grouped-stacked bar, gantt, waffle, bump, dumbbell, and radial-bar charts](screenshots/showcase/showcase-5.png)
![Showcase: sunburst, metric cards, violin plot, timeline, parliament, chord diagram, and dashboard components (card, table, alert, badge)](screenshots/showcase/showcase-6.png)
![Showcase: golden-ratio φ-scaling demo with bar and line charts at 0.5×, 1×, and 2× base size](screenshots/showcase/showcase-7.png)
![Showcase: full-page word cloud of data visualization vocabulary](screenshots/showcase/showcase-8.png)

## Examples

| File | Description |
|---|---|
| [`examples/demos/`](examples/demos/) | 21 per-chart demo files, each a 2×2 grid (light/dark + variations) |
| [`examples/showcase.typ`](examples/showcase.typ) | Compact 8-page showcase of all chart types (dark theme) |
| [`examples/demo.typ`](examples/demo.typ) | Comprehensive demo with all features, themes, and data loading |

Shared datasets in [`data/`](data/) used by both demo and showcase:
- [`data/sales.json`](data/sales.json) — SaaS startup metrics
- [`data/codebase.json`](data/codebase.json) — Open source project stats
- [`data/league.json`](data/league.json) — Soccer league data
- [`data/rpg.json`](data/rpg.json) — D&D campaign tracker
- [`data/words.json`](data/words.json) — Data visualization vocabulary

```bash
typst compile --root . examples/showcase.typ          # Compile the showcase
typst compile --root . examples/demo.typ              # Compile the comprehensive demo
typst compile --root . examples/demos/demo-bar.typ    # Compile one per-chart demo
```

## Features

- **50+ chart types** for data visualization
- **JSON data input** — load data directly from JSON files
- **Theme system** — golden-ratio proportional scaling from two seeds (`base-size`, `base-gap`), preset themes, custom overrides, and `with-theme()` for document-wide defaults
- **Nice ticks** — D3-style axis tick algorithm produces round, evenly-spaced values; auto-detects decimal precision from step size
- **Smart label placement** — automatic fit detection, font shrinking, and spreading of overlapping labels
- **Layout primitives** — shared utilities for label density, font scaling, and label placement
- **Annotations** — overlay reference lines, bands, labels, content, points, error bars, and rectangles on any Cartesian chart
- **Error bars** — native `errors:` parameter on bar and line charts (symmetric or asymmetric)
- **Outliers** — native `outliers:` field on box-plot boxes
- **Line interpolation** — `line-interpolation:` ("linear", "smooth", "catmull-rom") and `smooth-radius:` (0 to 5, default 0: a "smooth" curve passes through the data points; 1 to 5 draw a moving-average trend; markers, values and error bars always sit on the data) on line and multi-line charts
- **Relative widths** — use `width: 100%` for responsive charts inside containers and grids
- **Dashboard primitives** — `card`, `compact-table`, `alert`, `badge`, `separator`, and `dashboard-layout` for report layouts
- **Customizable** — colors, sizes, labels, legends
- **Pure Typst** — no packages or external tools needed

## Chart Types

### Bar Charts
- `bar-chart` - Vertical bar chart
- `horizontal-bar-chart` - Horizontal bar chart
- `grouped-bar-chart` - Side-by-side grouped bars
- `stacked-bar-chart` - Stacked bar segments
- `grouped-stacked-bar-chart` - Groups of stacked segments side by side
- `lollipop-chart` - Vertical stem + dot (cleaner bar alternative)
- `horizontal-lollipop-chart` - Horizontal stem + dot
- `diverging-bar-chart` - Left/right bars from center axis

### Line & Area Charts
- `line-chart` - Single line with points
- `multi-line-chart` - Multiple series comparison
- `dual-axis-chart` - Two independent Y-axes
- `area-chart` - Filled area under line
- `stacked-area-chart` - Stacked area series

### Circular Charts
- `pie-chart` - Pie chart with legend
- `pie-chart` (donut mode) - Donut/ring chart
- `radar-chart` - Spider/radar chart

### Scatter & Bubble
- `scatter-plot` - X/Y point plotting
- `multi-scatter-plot` - Multi-series scatter
- `bubble-chart` - Scatter with size dimension, smart label deconfliction (inside/outside with leaders)
- `multi-bubble-chart` - Multi-series bubble chart

### Gauges & Progress
- `gauge-chart` - Semi-circular dial gauge
- `progress-bar` - Horizontal progress bar
- `circular-progress` - Ring progress indicator
- `ring-progress` - Concentric fitness rings (Apple Watch style)
- `progress-bars` - Multiple comparison bars, one colour by default (`color: auto` gives each bar its own palette colour)

### Sparklines (inline)
- `sparkline` - Tiny line chart for tables and text
- `sparkbar` - Tiny bar chart
- `sparkdot` - Tiny dot chart

### Heatmaps
- `heatmap` - Grid heatmap with color scale
- `calendar-heatmap` - GitHub-style activity grid
- `correlation-matrix` - Symmetric correlation display

### Statistical
- `histogram` - Auto-binned frequency distribution
- `waterfall-chart` - Bridge/waterfall chart with pos/neg/total segments
- `funnel-chart` - Conversion funnel with percentages, auto external labels for narrow sections (one colour; `color-by-stage: true` for a colour per stage)
- `box-plot` - Box-and-whisker distribution plot
- `treemap` - Nested rectangles for hierarchical data
- `slope-chart` - Two-period comparison with connecting lines
- `bullet-chart` - Compact gauge with qualitative ranges and target
- `bullet-charts` - Multiple bullet charts stacked vertically

### Proportional & Hierarchical
- `waffle-chart` - 10×10 grid of colored squares for proportions (category names sit beside their squares; a legend when they do not fit)
- `sunburst-chart` - Multi-level hierarchical pie with nested rings
- `parliament-chart` - Semicircle dot layout for seat visualization; each party takes one wedge (`fill-order: "rows"` fills the concentric rows instead)

### Comparison & Ranking
- `bump-chart` - Multi-period ranking chart
- `dumbbell-chart` - Before/after dot comparisons with connecting lines
- `radial-bar-chart` - Circular bars radiating from center

### Distribution
- `violin-plot` - Kernel density estimation with mirrored polygon

### Flow & Timeline
- `sankey-chart` - Flow diagram with curved bands between nodes
- `gantt-chart` - Timeline bar chart for project scheduling (one colour, or one per `group`; `color-by-task: true` for a colour per task)
- `timeline-chart` - Vertical event timeline with alternating layout
- `chord-diagram` - Circular flow diagram with chord bands

### Dashboard
- `metric-card` - KPI tile with value, delta, and sparkline
- `metric-row` - Horizontal row of metric cards
- `card` - Themed container with optional title and description
- `compact-table` - Dense data table with header styling and highlight column
- `alert` - Info/warning/error/success notification block with left border accent
- `badge` - Inline colored pill (default/secondary/destructive/outline/success)
- `separator` - Themed horizontal rule
- `dashboard-layout` - Grid layout helper for multi-row dashboard pages
- `word-cloud` - Weighted text layout sized by importance; shrinks to keep every word, one hue pale to full by weight (`color: auto` gives each word its own palette colour)

### Annotations
Overlay extra elements on any cartesian chart (bar, line, area, scatter, bubble, box-plot, histogram, violin, waterfall, dual-axis, ...) via the `annotations:` parameter. All coordinates are in data space.

- `h-line` — horizontal reference line (target, average, threshold)
- `v-line` — vertical reference line
- `h-band` — horizontal shaded region (goal zone, range)
- `label` — text label at a data point
- `content` — place arbitrary Typst content at (x, y); `anchor:` controls positioning (`top-left`, `top`, `center`, `bottom-right`, etc.)
- `point` — circle marker at (x, y) with configurable `radius`, `fill`, `stroke`
- `errorbar` — vertical (default) or horizontal (`orientation: "h"`) error bar with caps
- `rect` — rectangle in data coordinates with `fill`, `stroke`, `opacity`

```typst
#bar-chart(data, annotations: (
  (type: "h-line", value: 160, dash: "dashed", label: "target"),
  (type: "content", x: 2, y: 165, body: [★ best], anchor: "bottom"),
  (type: "errorbar", x: 0, low: 115, high: 125),
))
```

### Error bars (native)

Bar and line charts accept an `errors:` parameter. Axis range auto-extends to cover the error extremes.

```typst
#bar-chart(data, errors: (10, 12, 8, 15))                       // symmetric
#line-chart(data, errors: ((0.5, 0.7), (0.3, 0.4), (1, 2)))     // asymmetric (low, high)
```

### Box-plot outliers

Each box can carry an optional `outliers:` array. Outlier values are drawn as small dots and extend the y-axis range.

```typst
#box-plot((
  labels: ("A", "B"),
  boxes: (
    (min: 20, q1: 35, median: 50, q3: 65, max: 80, outliers: (95, 5)),
    (min: 15, q1: 30, median: 45, q3: 60, max: 75),
  ),
))
```

## Installation

```typst
#import "@preview/primaviz:0.15.0": *
```

## Usage

```typst
#import "@preview/primaviz:0.15.0": *

// Load data from JSON
#let data = json("mydata.json")

// Create a bar chart
#bar-chart(
  (
    labels: ("A", "B", "C", "D"),
    values: (25, 40, 30, 45),
  ),
  width: 300pt,
  height: 200pt,
  title: "My Chart",
)

// Create a pie chart
#pie-chart(
  (
    labels: ("Red", "Blue", "Green"),
    values: (30, 45, 25),
  ),
  size: 150pt,
  donut: true,
)

// Create a radar chart
#radar-chart(
  (
    labels: ("STR", "DEX", "CON", "INT", "WIS", "CHA"),
    series: (
      (name: "Fighter", values: (18, 12, 16, 10, 13, 8)),
      (name: "Wizard", values: (8, 14, 12, 18, 15, 11)),
    ),
  ),
  size: 200pt,
  title: "Character Comparison",
)
```

## Theming

Every chart function accepts an optional `theme` parameter. Themes control colors, font sizes, grid lines, backgrounds, and other visual properties.

### Using a preset theme

```typst
#import "@preview/primaviz:0.15.0": *

#bar-chart(data, theme: themes.dark)
```

### Document-wide theme

Use `with-theme()` to set a default theme for all charts in a block — no need to pass `theme:` to every chart. Explicit per-chart `theme:` parameters still override.

```typst
// Block wrapper
#with-theme(themes.dark)[
  #bar-chart(data)       // uses dark theme
  #pie-chart(data2)      // uses dark theme
  #line-chart(data3, theme: themes.minimal) // explicit override wins
]

// Or as a show rule for the entire document
#show: with-theme.with(themes.dark)
```

### Scaling with seeds

All font sizes and spacing are derived from two seed values via golden-ratio (φ = 1.618) powers. Change the seeds to scale everything proportionally:

```typst
#bar-chart(data, theme: (base-size: 10pt, base-gap: 8pt))  // larger text and spacing
#bar-chart(data, theme: (base-size: 5pt, base-gap: 3pt))   // compact
```

### Custom overrides

Pass a dictionary with only the keys you want to change. Unspecified keys fall back to the active theme (global or default). Partial overrides merge onto the global theme set by `with-theme()`, so `theme: (show-grid: true)` inside a `with-theme(themes.dark)` block gives you dark + grid:

```typst
#bar-chart(data, theme: (show-grid: true, palette: (red, blue, green)))
#bar-chart(data, theme: (tick-digits: 2))  // force 2 decimal places on axis ticks
#bar-chart(data, theme: (category-label-min-size: 7pt))  // smallest type for crowded category labels (6pt, or 5pt on horizontal bar rows, unless set)
```

Category labels are all kept whenever that is possible at a legible size: flat, else tilted 45 degrees or upright (whichever keeps the larger type, down to `category-label-min-size`), and only then thinned evenly (first and last always shown). Horizontal bar and lollipop charts grow their rows with `height: auto`; with a fixed height they shrink the row labels to the floor before thinning.

### Number formatting

`number-format` picks how numbers are printed on axis ticks, value labels and legends: `"auto"` (default), `"si"`, `"comma"`, `"plain"` or `"percent"`. It may also be a function `(value, digits: ..) => str | content`, for locale-aware or exact output; `digits` is the tick precision on axes and `auto` on data labels:

```typst
#let euro(v, digits: auto) = {
  let s = str(calc.round(v, digits: if digits == auto { 2 } else { digits }))
  s.replace(".", ",") + "\u{202F}€"   // 1234,5 €
}
#bar-chart(data, theme: (number-format: euro))
#pie-chart(data, percent-texts: ("12,5 %", "37,5 %", "50 %"))  // ready-made percentage texts, one per slice
```

`percent-format` takes a function of the same shape for the percentages the charts compute: pie legend and slice labels, funnel shares, waffle legend and labels, progress bars and rings. `value` is on a 0 to 100 scale and `digits` is the number of decimals the default format shows:

```typst
#let fr-pct(v, digits: 1) = str(calc.round(v, digits: digits)).replace(".", ",") + "\u{202F}%"
#pie-chart(data, theme: (percent-format: fr-pct))  // 12,5 %
```

`pie-chart` also takes `percent-texts`, one ready-made text per slice, for percentages that have to be rounded to add up to 100.

`number-format` also formats the numbers the charts print on their own: heatmap and correlation cells, the gauge value and scale ends, radial-bar values and scale, the radar scale and axis values, the bubble size legend, sankey node values, parliament legend counts, the `value / max` of rings, and the value on metric cards. A function gets `digits: auto`. The string modes `"si"`, `"comma"`, `"plain"` and `"percent"` round to the decimals the chart uses for that number: one on the gauge, radial bar, sankey and metric card, none on the bubble size legend and parliament counts. `"auto"` keeps each chart's own text, so 1234.5 on a gauge stays `1234.5`. The `format` argument of `metric-card` takes precedence over the theme. A function `percent-format` also formats the delta on metric cards.

### Theme from JSON

Build a theme from a JSON tokens file (e.g., exported from a CSS design system):

```typst
#let tokens = json("tokens.json")
#let my-theme = theme-from-json(tokens.light)
#let my-dark = theme-from-json(tokens.dark)

#show: with-theme.with(my-theme)
```

Expected JSON format: `palette` (array of hex strings), `text-color`, `text-color-light`, `text-color-inverse`, `background` (hex or null), `border-color`, `border-radius` (number in pt).

### Extracting themes from CSS

A pair of helper scripts (Python and TypeScript) convert CSS design-token files (Tailwind, shadcn, etc.) into primaviz themes. They live in the repo but are not shipped with the package — see [CONTRIBUTING.md](https://github.com/phiat/primaviz/blob/v0.15.0/CONTRIBUTING.md#extracting-themes-from-css) for usage.

### Custom theme keys

Themes support passthrough of custom keys not in the default theme. This lets you extend the theme system for your own components:

```typst
#let my-theme = (
  palette: (red, blue, green),
  card-fill: rgb("#f5f5f5"),  // custom key — preserved and accessible
)
#show: with-theme.with(my-theme)
```

### Available presets

| Preset | Description |
|---|---|
| `themes.default` | Tableau 10 color palette, no grid, standard font sizes |
| `themes.minimal` | Lighter axis strokes, grid enabled, regular-weight titles |
| `themes.dark` | Dark background (`#1a1a2e`), vibrant neon palette (cyan, pink, purple, ...) |
| `themes.presentation` | Larger font sizes across the board for slides and projectors |
| `themes.print` | Grayscale palette with grid lines, optimized for black-and-white printing |
| `themes.accessible` | Okabe-Ito colorblind-safe palette |
| `themes.compact` | Smaller fonts, tighter padding for dense dashboard layouts |

## Data Formats

### Simple data (labels + values)
```typst
(
  labels: ("Jan", "Feb", "Mar"),
  values: (100, 150, 120),
)
```

### Multi-series data
```typst
(
  labels: ("Q1", "Q2", "Q3"),
  series: (
    (name: "Product A", values: (100, 120, 140)),
    (name: "Product B", values: (80, 90, 110)),
  ),
)
```

### Content labels

Anywhere a label or series name is accepted, content works as well as a string —
math, markup, or both:

```typst
#stacked-bar-chart((
  labels: ($alpha$, $beta$),
  series: (
    (name: $x$, values: (90, 0)),
    (name: [*y*], values: (10, 100)),
  ),
))
```

### Scatter/bubble data
```typst
(
  x: (1, 2, 3, 4, 5),
  y: (10, 25, 15, 30, 20),
  size: (5, 10, 8, 15, 12),  // for bubble chart
)
```

### Heatmap data
```typst
(
  rows: ("Row1", "Row2", "Row3"),
  cols: ("Col1", "Col2", "Col3"),
  values: (
    (1, 2, 3),
    (4, 5, 6),
    (7, 8, 9),
  ),
)
```

## Data Helpers

The functions below are exported with the charts. The loaders reshape parsed JSON into the formats above. `sort-data`, `top-n`, `aggregate` and `percent-of-total` change a data dictionary before it goes to a chart.

### Loading JSON

Each loader takes the value that `json()` returns and gives back the dictionary a chart takes. Data that already has the target keys is returned as it is. A value that is neither a dictionary nor an array stops the compile with an error that names the loader.

| Loader | Result | Input |
|---|---|---|
| `load-simple` | `(labels, values)` | a dictionary of `label: value` pairs; an array of `(label, value)` pairs; an array of dictionaries with `label` (or `name`, `key`) and `value` (or `val`); an array of numbers, labelled `"0"`, `"1"`, ... |
| `load-series` | `(labels, series)` | a dictionary of dictionaries (outer keys are the labels, inner keys the series names); an array of dictionaries, where `label-key:` names the field with the label (default: the first text field) |
| `load-scatter` | `(x, y)` | an array of dictionaries with `x`, `y` and an optional `label` or `name`; an array of `(x, y)` or `(x, y, label)` arrays |
| `load-bubble` | `(x, y, size)` | an array of dictionaries with `x`, `y`, `size` and an optional `label` or `name`; an array of `(x, y, size)` or `(x, y, size, label)` arrays |
| `load-hierarchy` | `(name, value, children)` | a nested dictionary with a `name`; a flat array of dictionaries with `name`, `value` and `parent` (the name of the parent, or `none` for a root) |

`load-scatter` and `load-bubble` add a `labels` array when the input has labels. `bubble-chart` takes it as `labels:`. `load-hierarchy` gives the tree that `sunburst-chart` takes. A flat array with several roots gets a root named `"root"` that holds their summed value.

```typst
// JSON object {"Jan": 300, "Feb": 303}
#let monthly = load-simple(("Jan": 300, "Feb": 303))
// (labels: ("Jan", "Feb"), values: (300, 303))
#bar-chart(monthly)

// JSON object {"Q1": {"A": 10, "B": 20}, "Q2": {"A": 15, "B": 25}}
#let quarters = load-series(("Q1": ("A": 10, "B": 20), "Q2": ("A": 15, "B": 25)))
// (labels: ("Q1", "Q2"), series: ((name: "A", values: (10, 15)), (name: "B", values: (20, 25))))
#multi-line-chart(quarters)

// JSON array of {"x", "y", "label"} objects
#let points = load-scatter(((x: 1, y: 2, label: "P"), (x: 3, y: 4, label: "Q")))
// (x: (1, 3), y: (2, 4), labels: ("P", "Q"))
#scatter-plot(points)

// JSON array of [x, y, size] arrays
#let bubbles = load-bubble(((1, 2, 5), (3, 4, 8)))
// (x: (1, 3), y: (2, 4), size: (5, 8))
#bubble-chart(bubbles)

// JSON array of {"name", "value", "parent"} objects; a JSON null parent is none in Typst
#let tree = load-hierarchy((
  (name: "All", value: 100, parent: none),
  (name: "A", value: 60, parent: "All"),
  (name: "B", value: 40, parent: "All"),
))
// (name: "All", value: 100, children: ((name: "A", value: 60), (name: "B", value: 40)))
#sunburst-chart(tree)
```

### Sorting, trimming and totals

- `sort-data(data, descending: false)` orders a simple data dictionary by value, smallest first. With `descending: true` the largest comes first.
- `top-n(data, n)` keeps the `n` largest values, largest first.
- `aggregate(data, fn: "sum")` turns multi-series data into simple data by combining the series at each label. `fn` is `"sum"`, `"mean"`, `"max"` or `"min"`; any other value sums.
- `percent-of-total(data)` replaces each value with its share of the total, in percent and rounded to one decimal. Data whose values total 0 is returned unchanged.

```typst
#let sales = (labels: ("Q1", "Q2", "Q3", "Q4"), values: (120, 340, 90, 210))

#let ranked = sort-data(sales, descending: true)
// (labels: ("Q2", "Q4", "Q1", "Q3"), values: (340, 210, 120, 90))
#let best = top-n(sales, 2)
// (labels: ("Q2", "Q4"), values: (340, 210))
#let shares = percent-of-total(sales)
// (labels: ("Q1", "Q2", "Q3", "Q4"), values: (15.8, 44.7, 11.8, 27.6))

#let products = (
  labels: ("Q1", "Q2"),
  series: ((name: "A", values: (10, 20)), (name: "B", values: (30, 40))),
)
#let totals = aggregate(products)
// (labels: ("Q1", "Q2"), values: (40, 60))
#let averages = aggregate(products, fn: "mean")
// (labels: ("Q1", "Q2"), values: (20.0, 30.0))

#bar-chart(best)
```

### Layout and legend helpers

- `page-grid(items, cols: 2, rows: 4, col-gutter: 8pt, row-gutter: 4pt)` places an array of charts in a grid of `cols` by `rows` cells per page and adds a page break between pages. `examples/showcase.typ` uses it.
- `resolve-size(width, height, size)` turns a `width` and a `height` into lengths. Each can be a length, a ratio, a relative length or `auto`. The result is `(width: ..., height: ...)`, clamped to the region `size` that `layout` gives, less the padding of a chart container. Use it when you draw your own chart.
- `draw-gradient-legend(min-val, max-val, palette, theme)` draws a vertical colour bar with the minimum and maximum as labels. `palette` is a palette name such as `"viridis"` or an array of colours, and `theme` is a resolved theme such as `themes.default`. The legend measures text, so call it inside `context`.
- `draw-size-legend(sizes, max-radius, max-value, theme)` draws one reference circle per `(value, label)` pair of `sizes`, for a bubble chart.

## Color Palette

The default theme uses Tableau 10 colors. You can access colors from any theme via the `get-color` function:

```typst
#import "@preview/primaviz:0.15.0": get-color, themes

// Default palette
#get-color(themes.default, 0)  // blue
#get-color(themes.default, 1)  // orange
#get-color(themes.default, 2)  // red

// Or use a theme preset
#get-color(themes.dark, 0)  // cyan
```

## Contributing

For local dev setup, project structure, and helper scripts, see [CONTRIBUTING.md](https://github.com/phiat/primaviz/blob/v0.15.0/CONTRIBUTING.md).

## License

MIT
