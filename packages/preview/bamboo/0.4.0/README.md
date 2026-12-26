# bamboo

**B**ring **A**ny **M**essy **B**unch **O**f **O**bservations.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./thumbnail-dark.svg">
  <img src="./thumbnail-light.svg" alt="The word bamboo above a table of sales grouped by region, with the number of orders, total units and average price for each region">
</picture>

Typed data frames for Typst: load CSV data with real types, filter, sort, group and join it,
then hand the result to `table()` or [Lilaq](https://typst.app/universe/package/lilaq) plots.
CSV parsing and curve fitting run in a small Rust (WebAssembly) plugin, which also works in the
typst.app web editor; everything else is plain Typst.

## Usage

<!-- no-run: the package check compiles README examples, and sales.csv is the reader's own file -->
```typ no-run
#import "@preview/bamboo:0.4.0" as bb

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
  commas (`"1.234,5"`) and dates in other formats (`"[day]/[month]/[year]"`), and skip
  title lines, comment lines or a missing header. `from-cols` and `from-rows` build frames
  from Typst values, such as JSON records.
- **Formulas:** `filter` and `mutate` take Typst code over column names, such as
  `bb.mutate(t, total: "price * qty")` or ``bb.filter(t, `region == "North"`)``. When a
  value a formula uses is missing, `mutate` gives `none` and `filter` leaves the row out.
  Formulas run about twice as fast as functions.
- **Transforming:** `select` and `drop` (by name, type or pattern), `rename`, `filter`,
  `mutate`, `sort`, `head`, `tail`, `group-by` with 22 aggregations (`each` applies one to
  many columns), `split` (one frame per group), `pivot` (with totals and shares), `unpivot`,
  `complete` (adds missing combinations, such as months without sales) and `join` (inner,
  left, full, semi, anti; keys may have different names). Every verb
  works directly or as a step in `pipe`; `concat(a, b, …)` stacks frames.
- **Column operations:** `mutate` takes running totals, minimums, maximums and products,
  row numbers, previous and next values, differences, percentage changes, ranks, moving and
  exponential averages, bins (`cut`, `qcut`), calendar periods (`period`), shares, z-scores,
  rescaling, indexes against a base (`rebase`), sums and means across columns (`row-sum`),
  clipping, interpolation and forward or backward fills, such as `prev: bb.lag("units")`, and
  aggregations such as `total: bb.sum("units")`. With `by: "region"` they work per group.
- **Cleaning:** `drop-missing`, `fill-missing`, `replace`, `separate` (one text column into
  several), `value-counts` and `distinct`.
- **Ordered categories:** `levels(t, size: ("S", "M", "L"))` makes sorting, grouping and
  pivoting follow that order (and `value-counts` within equal counts); `cut` bins get one automatically.
- **Statistics:** `describe` (also per group), `corr` (Pearson or Spearman), `cov`, `ols`
  (least squares on number and text columns, with standard errors, p-values and R²;
  `ols-table` shows models side by side), `fit` (curves such as `"y ~ a * exp(-b * x)"`), `t-test`, `anova`, `pairwise` comparisons, `chisq-test` and `corr-test`
  (with p-values and confidence intervals), and aggregations for standard errors, confidence
  intervals, skewness, kurtosis and growth rates.
- **Output:** `table` renders a frame, with number formats (`number(thousands: ",")`,
  `percent()`, `p-value()`, accounting brackets and red negatives), column labels, totals and
  subtotals, group headings, merged cells, spanning column headers, and spreadsheet-style
  formatting: highlighted cells, colour scales, icons, top and bottom values, striped rows, data
  bars and sparklines (`sparkline` also works in running text); `col`, `split`, `hist` and
  `box-stats` feed [Lilaq](https://typst.app/universe/package/lilaq) plots; the manual's Charts
  chapter shows lines, grouped and stacked bars, error bars, fitted lines and more.

Every operation takes time roughly proportional to the number of rows. At 100,000 rows, loading
takes under a second, most operations 0.2 to 0.8 seconds, and `corr` of five columns
about 1.5 seconds.

## Example

[This two-page report](https://github.com/Alpha9463/bamboo/blob/v0.4.0/examples/report.pdf) starts from
a messy CSV export (title lines, decimal commas, duplicates, mixed spellings and units) and ends with
tables, charts and regression results; the numbers in its text are worked out from the data too.
See its [source](https://github.com/Alpha9463/bamboo/blob/v0.4.0/examples/report.typ) and
[data](https://github.com/Alpha9463/bamboo/blob/v0.4.0/examples/bamboo-trial.csv) (made up).

## Documentation

The [manual](https://github.com/Alpha9463/bamboo/releases/latest/download/manual.pdf) (PDF) documents every function with examples. See the [changelog](CHANGELOG.md) for what changed in each version.

## Development

See [CONTRIBUTING.md](https://github.com/Alpha9463/bamboo/blob/v0.4.0/CONTRIBUTING.md) for setup, the test workflow, and commit and branch rules.

## License

[MIT](LICENSE)
