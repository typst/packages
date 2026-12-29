# Amatl

An academic poster template for [Typst](https://typst.app): a full-width title band, numbered section bars, callout boxes, badges, and tables and captions styled from one color palette.

![Amatl poster](thumbnail.png)

*Amatl* is the Nahuatl word for the bark paper of Mesoamerican codices.

## Usage

```sh
typst init @preview/amatl:0.1.0
```

or, in an existing document:

```typ
#import "@preview/amatl:0.1.0": poster, section, callout, badge

#show: poster.with(
  title: [Title of Your Research Poster],
  subtitle: [One line with the main finding],
  authors: ([*First Author*], [Second Author]),
  affiliation: [Department, University],
  size: "a0",      // "a0", "a1", or (width, height)
  columns: 3,
)

#section[Abstract][
  Lead with the result.
  #callout[*Goal:* the objective in one sentence.]
]

#section[Results #badge[new]][ ... ]
```

## Options

| Argument | Default | Description |
|---|---|---|
| `title`, `subtitle` | | Title band text |
| `authors` | `()` | Array of names, or a single content |
| `affiliation` | `none` | Line under the authors |
| `logo` | `none` | Content on the left of the title band, e.g. `image("logo.png", height: 7cm)` |
| `header-right` | `none` | Content on the right of the title band, e.g. QR codes |
| `size` | `"a0"` | `"a0"`, `"a1"`, or `(width, height)`; text and spacing scale with the page |
| `flipped` | `false` | Landscape |
| `columns` | `3` | Number of columns |
| `palette` | `(:)` | Overrides for the colors in `palettes.navy`: `primary`, `secondary`, `light`, `accent`, `muted`, `rule`, `on-primary`, `on-primary-muted` |
| `font`, `math-font`, `mono-font` | Inter, New Computer Modern Math, DejaVu Sans Mono | Fonts |
| `lang` | `"en"` | Document language |
| `footer` | `none` | Content at the bottom of the page, e.g. references |

`section(title, body, numbered: true)` draws a section with a colored title bar. `callout(body)` highlights a short statement. `badge(body, fill: auto)` adds a small label in the accent color.

The default font is [Inter](https://rsms.me/inter/); install it, or pass another one with `font:`.

## Amatl Pro

Need charts, diagrams or a different look? **[Amatl Pro](https://nezzontli.xyz/shop/amatl-pro/)** builds on this template and keeps the same syntax, so a poster started here moves over by changing one import.

![Three Amatl Pro example posters (physics, biology and computing) and its seven color palettes](docs/pro-preview.png)

| | Amatl (this package) | Amatl Pro |
|---|---|---|
| Price | Free, MIT-0 | USD 14, one-time |
| Color palettes | Navy, with manual overrides | 7 ready-made: navy, burgundy, forest, graphite, terracotta, violet, high contrast |
| Header layouts | Title band | Title band, centered with two logos, minimal |
| Page sizes | A0, A1, custom | A0, A1, A2, 36×48 in, 24×36 in, custom |
| Charts | Bring your own | [Lilaq](https://typst.app/universe/package/lilaq) charts styled from the palette |
| Flow diagrams | Bring your own | One-line pipeline diagrams with [Fletcher](https://typst.app/universe/package/fletcher) |
| QR codes | Manual, via `header-right` | `qr: ((url, [Code]), ...)` in the header |
| Empty space at the bottom of a column | Adjust by hand | `fill-figure` grows a figure to fill the column |
| Bibliography | Manual footer | `references("refs.bib")` in columns |
| Highlighted numbers | | `stat` blocks |
| Global text size | | `text-scale` |
| Examples | This template | 3 complete posters (source and PDF) and a PDF guide |

Get it at [nezzontli.xyz/shop/amatl-pro](https://nezzontli.xyz/shop/amatl-pro/).

## License

MIT No Attribution (MIT-0).
