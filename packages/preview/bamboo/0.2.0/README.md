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

<!-- no-run: the package check compiles README examples, and sales.csv is the reader's own file -->
```typ no-run
#import "@preview/bamboo:0.2.0" as bb

#let sales = bb.read-csv(path("sales.csv"))

#let summary = bb.pipe(sales,
  bb.filter("not returned"),
  bb.group-by("region", units: bb.sum("units"), orders: bb.count()),
  bb.sort("units", desc: true),
)

#bb.table(summary)
```

Use `path("...")` so the file is found in your project. Import the package as a module
(`as bb`): several functions share names with Typst built-ins such as `filter` and `table`.

What it covers:

- **Loading:** `read-csv` detects int, float, bool, date, datetime and text columns, with
  missing values as `none`, and can trim spaces, read thousands separators and decimal
  commas (`"1.234,5"`) and dates in other formats (`"[day]/[month]/[year]"`). `from-cols`
  and `from-rows` build frames from Typst values.
- **Formulas:** `filter` and `mutate` take Typst code over column names, such as
  `bb.mutate(t, total: "price * qty")` or ``bb.filter(t, `region == "North"`)``. When a
  value a formula uses is missing, `mutate` gives `none` and `filter` leaves the row out.
  Formulas run about twice as fast as functions.
- **Transforming:** `select`, `drop`, `rename`, `filter`, `mutate`, `sort`, `head`, `tail`,
  `group-by` with 13 aggregations, `pivot` (with totals and shares), `unpivot` and `join` (inner, left, full, semi,
  anti; keys may have different names). Every verb works directly or as a step in `pipe`;
  `concat(a, b, …)` stacks frames.
- **Column operations:** `mutate` takes running totals, previous and next values, differences,
  percentage changes, ranks, moving averages, bins (`cut`) and forward or backward fills, such as
  `prev: bb.lag("units")`, and aggregations such as `total: bb.sum("units")`. With
  `by: "region"` they work per group.
- **Cleaning:** `drop-missing`, `fill-missing`, `replace`, `value-counts` and `distinct`.
- **Ordered categories:** `levels(t, size: ("S", "M", "L"))` makes sorting, grouping and
  pivoting follow that order (and `value-counts` within equal counts); `cut` bins get one automatically.
- **Statistics:** `describe`, `corr`, `cov` and `ols` (least squares with standard errors,
  p-values and R²).
- **Output:** `table` renders a frame, with number formats (`number(thousands: ",")`,
  `percent()`), a totals row, group headings and highlighted cells; `col`, `hist` and
  `box-stats` feed [Lilaq](https://typst.app/universe/package/lilaq) plots.

Every operation takes time roughly proportional to the number of rows. At 100,000 rows, loading
takes under a second, most operations 0.2 to 0.8 seconds, and `corr` of five columns
about 1.5 seconds.

## Documentation

The [manual](docs/manual.pdf) documents every function with examples (on GitHub, download it from the [latest release](https://github.com/Alpha9463/bamboo/releases/latest/download/manual.pdf)). See the [changelog](CHANGELOG.md) for what changed in each version.

## Development

See [CONTRIBUTING.md](https://github.com/Alpha9463/bamboo/blob/v0.2.0/CONTRIBUTING.md) for setup, the test workflow, and commit and branch rules.

## License

[MIT](LICENSE)
