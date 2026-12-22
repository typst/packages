# DocDes

DocDes is an A4 template for game design documents. It combines game loops,
behavior trees, tile maps, timelines, and data plots with numbered figures,
tables, and equations. Individual components also work in existing documents.

**[Download the English manual (PDF)](docs/manual.en.pdf)**

The manual pairs diagrams with their Typst source. The package import
`"@preview/docdes:1.0.0"` replaces `"lib.typ"` in the listings. Examples that
read CSV files or images require separate assets.

## Preview

![A game loop, a combat behavior tree, a frame timeline, four growth curves, and a density plot showing the probability of each Strength value at levels 89–99.](docs/preview.png)

![Two views of the same 8 × 8 map, with terrain alone on the left and mechs and enemies overlaid on the right.](docs/map2d.png)

## Project setup

With `@preview/docdes:1.0.0` available, the following commands create a local
project and generate `design/main.pdf` with Typst 0.15.0 or later.

```sh
typst init @preview/docdes:1.0.0 design
typst compile design/main.typ
```

The starter project uses only built-in fonts. Its three pages contain a cover,
a linked table of contents, and a gameplay chapter with a loop and a route table.
Body page numbers start at 01.

## Document configuration

`docdes.with` sets the document layout. The following example applies the
English layout to a single chapter. The `game-loop` component connects nodes
in order and closes the path automatically.

```typ
#import "@preview/docdes:1.0.0": docdes, game-loop, node

#let serif = "Libertinus Serif"
#show: docdes.with(
  title: "Game Design",
  author: "Design Team",
  lang: "en",
  font-en: serif,
  font-zh: serif,
  font-date: serif,
  font-page: serif,
  font-chapter: serif,
)

= Core gameplay

#game-loop(
  node("plan", [Plan route], kind: ":goal"),
  node("travel", [Travel]),
  node("collect", [Collect ore], kind: ":reward"),
  node("return", [Return to base]),
  caption: [Expedition cycle.],
)
```

| Setting | Effect |
| --- | --- |
| `title`, `author` | Set document metadata and the title and byline used by `cover()`. |
| `date` | `auto` shows the compilation date in the header. A `datetime` fixes the date. `none` hides it. |
| `lang` | Selects Chinese (`"zh"`, the library default) or English (`"en"`, the starter setting) for generated labels. |
| `font-en`, `font-zh` | Set the Latin and Chinese fonts. Chinese text requires a font with Chinese glyphs, such as `"LXGW WenKai Lite"` for `font-zh`. |
| `font-date`, `font-page`, `font-chapter`, `font-code` | Set the fonts for dates, page numbers, chapter numbers, and code. |
| `margin` | Sets page margins. The default is `(x: 22mm, top: 32mm, bottom: 25mm)`. |
| `contents-gap` | Sets the vertical spacing between section entries in the table of contents. The default is `4mm`. |

## Components

`cover()` and `contents()` each start a separate page before the first chapter.
Both are optional. The default contents depth includes chapters and sections.

| Component | Purpose |
| --- | --- |
| `flowchart`, `game-loop` | Directed graphs and loops built from `node`, `edge`, and `branch` |
| `behavior-tree` | Decision trees built from `selector`, `sequence`, `condition`, `action`, and `subtree` |
| `map2d` | Tile maps with layered terrain and units |
| `table-des`, `segmented-scale` | Data tables, CSV input, and discrete value scales |
| `timeline` | Discrete or continuous time axes with `track`, `interval`, and `event` |
| `formula`, `plot-des` | Equations, line charts, and scatter plots |
| `heatmap-des`, `density-des` | Heatmaps and probability distributions |
| `diagram`, `eyebrow` | A figure wrapper for custom content and a short section label, respectively |

The template exports the colors `ink`, `muted`, `rule`, `accent`, `amber`,
`klein-blue`, `chapter-red`, and `glacier-gray` for custom diagrams and text.
