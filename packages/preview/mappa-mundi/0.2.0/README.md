# mappa-mundi

Render **offline vector maps** in [Typst](https://typst.app) documents from a local [PMTiles](https://protomaps.com/docs/pmtiles) file!
Draw GeoJSON overlays (RFC 7946) on your maps for sights and routes.

```typst
#import "@preview/mappa-mundi:0.2.0": map

#map(
  source: read("region.pmtiles", encoding: none),   // local basemap extract
  bbox: (10.662, 53.848, 10.712, 53.880),
  width: 10cm,
  geojson: read("overlay.geojson", encoding: none),
)
```

> **Documentation**
>
> The [manual](https://github.com/hoppjan/typst-mappa-mundi/blob/v0.2.0/docs/manual.pdf)
> ([source](https://github.com/hoppjan/typst-mappa-mundi/blob/v0.2.0/docs/manual.typ))
> documents every feature with rendered examples: a getting-started guide, all
> `#map` parameters, GeoJSON styling, themes, and the CLI reference.

## Getting started

You need a PMTiles file of the region and the package.

1. Install the `pmtiles` CLI from the
   [go-pmtiles releases](https://github.com/protomaps/go-pmtiles/releases) or your favorite package repository, then cut your region (see the
   [Protomaps guide](https://docs.protomaps.com/guide/getting-started)):
   ```sh
   pmtiles extract https://build.protomaps.com/20261203.pmtiles region.pmtiles \
     --bbox=minlon,minlat,maxlon,maxlat
   ```
   Pre-cut regions are also available from
   [maps.protomaps.com/builds](https://maps.protomaps.com/builds/) or
   [source.coop/protomaps/openstreetmap](https://source.coop/protomaps/openstreetmap),
   or tile your own Geofabrik `.osm.pbf` with
   [tilemaker](https://github.com/systemed/tilemaker).
   Keep the cut small (a city or district) so compiles stay fast.
2. Make the package importable: copy the contents of the repository's
   `typst/` folder into your Typst package directory as
   `local/mappa-mundi/0.2.0` (macOS: `~/Library/Application Support/typst/packages/local/mappa-mundi/0.2.0`)
   — or copy `typst/map.typ` and `typst/mappa.wasm` into a `mappa` folder in
   your project and import `"mappa/map.typ"`.

## The CLI

The `mappa-mundi` CLI renders the same maps as standalone SVGs — install it
with `cargo install --git https://github.com/hoppjan/typst-mappa-mundi` and
pre-render once, embedding the SVG statically (also the fastest route on
typst.app).

## Themes

The default theme is the Protomaps "light" look. The other flavors ship as
ready-to-use themes in [`themes/`](https://github.com/hoppjan/typst-mappa-mundi/tree/v0.2.0/themes):
`dark.toml`, `white.toml`, `grayscale.toml`, `black.toml` and
`grayscale-print.toml` (a black-and-white laser-print style) — use them via
`style-toml: read("themes/dark.toml", encoding: none)` or
`--style themes/dark.toml`.

| Light | Dark | White | Grayscale | Black |
|---|---|---|---|---|
| ![Lübeck in the light theme: pale gray land, bright blue water, white roads](https://github.com/hoppjan/typst-mappa-mundi/raw/v0.2.0/gallery/themes-light.png) | ![Lübeck in the dark theme: near-black land, muted blue water, light gray labels](https://github.com/hoppjan/typst-mappa-mundi/raw/v0.2.0/gallery/themes-dark.png) | ![Lübeck in the white data-viz theme: white land, pale gray water and roads](https://github.com/hoppjan/typst-mappa-mundi/raw/v0.2.0/gallery/themes-white.png) | ![Lübeck in the grayscale data-viz theme: gray land, gray-blue water, dark labels](https://github.com/hoppjan/typst-mappa-mundi/raw/v0.2.0/gallery/themes-grayscale.png) | ![Lübeck in the black data-viz theme: black land, dark gray water, light gray labels](https://github.com/hoppjan/typst-mappa-mundi/raw/v0.2.0/gallery/themes-black.png) |

## Gallery

Two GeoJSON examples, both rendered live at compile time from the Lübeck extract:

| [UNESCO old town](https://github.com/hoppjan/typst-mappa-mundi/blob/v0.2.0/gallery/geojson-unesco.typ) | [Bus line 1](https://github.com/hoppjan/typst-mappa-mundi/blob/v0.2.0/gallery/geojson-bus.typ) |
|---|---|
| ![The three historic parts of Lübeck's old town island](https://github.com/hoppjan/typst-mappa-mundi/raw/v0.2.0/gallery/geojson-unesco.png) | ![Bus line 1 with its stops](https://github.com/hoppjan/typst-mappa-mundi/raw/v0.2.0/gallery/geojson-bus.png) |

## Credits

The map engine's **MVT decoder** was originally implemented by [Importantus](https://github.com/Importantus) with the help of **Claude** — this project is built on that foundation. Thank you! PMTiles archive reading is delegated to the maintained, fuzz-tested [`pmtiles`](https://github.com/stadiamaps/pmtiles-rs) crate (gzip and brotli archives). Labels are set in **DejaVu Sans Mono** (embedded in the bundled plugin; replaceable via `label-font`).

## License

MIT — see [`LICENSE`](LICENSE). The label font (DejaVu Sans Mono by default, embedded in the plugin, replaceable via `label-font`) is distributed under the Apache-2.0 license (see [`LICENSE-DejaVu`](LICENSE-DejaVu)).
Map data rendered from OpenStreetMap is `© OpenStreetMap contributors, Open Database Licence (ODbL)`.
