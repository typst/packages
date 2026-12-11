# bamboo

**B**ring **A**ny **M**essy **B**unch **O**f **O**bservations.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./thumbnail-dark.svg">
  <img src="./thumbnail-light.svg" alt="The word bamboo above a table of sales grouped by region, with the number of orders, total units and average price for each region">
</picture>

Typed data frames for Typst: load CSV data with real types, filter, sort, group and join it,
then hand the result to `table()` or [Lilaq](https://typst.app/universe/package/lilaq) plots.
CSV parsing runs in a small Rust (WebAssembly) plugin, which also works in the typst.app
web editor; everything else is plain Typst.

## Usage

```typ
#import "@preview/bamboo:0.1.0" as bb

#let sales = bb.read-csv(path("sales.csv"))

#let summary = bb.pipe(sales,
  bb.filter(r => not r.returned),
  bb.group-by("region", units: bb.sum("units"), orders: bb.count()),
  bb.sort("units", desc: true),
)

#bb.table(summary)
```

Use `path("...")` so the file is found in your project. Import the package as a module
(`as bb`): several functions share names with Typst built-ins such as `filter` and `table`.

What it covers:

- **Loading:** `read-csv` detects int, float, bool, date, datetime and text columns, with
  missing values as `none`. `from-cols` and `from-rows` build frames from Typst values.
- **Transforming:** `select`, `drop`, `rename`, `filter`, `mutate`, `sort`, `head`, `tail`,
  `group-by` with 13 aggregations, `pivot`, `unpivot` and `join` (inner, left, full, semi,
  anti). Every verb works directly or as a step in `pipe`; `concat(a, b, …)` stacks frames.
- **Cleaning:** `drop-missing`, `fill-missing` and `distinct`.
- **Statistics:** `describe`, `corr` and `ols` (least squares with standard errors and R²).
- **Output:** `table` renders a frame (`digits: 2` for fixed decimals); `col`, `hist` and `box-stats` feed
  [Lilaq](https://typst.app/universe/package/lilaq) plots.

Every operation takes time roughly proportional to the number of rows. At 100,000 rows, loading
takes under a second, most operations 0.2 to 0.8 seconds, and `corr` of five columns
about 1.5 seconds.

## Documentation

The [manual](docs/manual.pdf) documents every function with examples (on GitHub, download it from the [latest release](https://github.com/Alpha9463/bamboo/releases/latest/download/manual.pdf)). See the [changelog](CHANGELOG.md) for what changed in each version.

## Development

See [CONTRIBUTING.md](https://github.com/Alpha9463/bamboo/blob/v0.1.0/CONTRIBUTING.md) for setup, the test workflow, and commit and branch rules.

## License

[MIT](LICENSE)
