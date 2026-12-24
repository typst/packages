# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 0.2.0 - 2026-12-14

### Added

- Formulas: `filter` and `mutate` take Typst code over column names, as a string or raw text, e.g. `mutate(total: "price * qty")`. When a value a formula uses is missing, `mutate` gives `none` and `filter` leaves the row out. Formulas run about twice as fast as functions.
- `expr(formula, name: value, …)` passes named values from the document into a formula, e.g. ``expr(`price * rate`, rate: 1.2)``.
- Column operations for `mutate`: `cumsum`, `lag`, `lead`, `diff`, `pct-change`, `rank`, `rolling` (any aggregation over a moving window), `fill-forward`, `fill-backward` and `cut` (numbers into labelled bins).
- `mutate` takes aggregations, giving their value on every row, e.g. `total: sum("units")`; with `by:`, aggregations and column operations work per group.
- `replace` swaps values for others; `value-counts` counts the rows of each distinct value, most common first.
- `join` pairs keys with different names: `on: (id: "customer")`.
- `levels` gives a column an order for its values (ordered categories), which `sort`, `group-by` and `pivot` follow (and `value-counts` within equal counts); `cut` sets its bins as levels.
- `read-csv` options: `trim` (whitespace around values and names), `thousands` (a digit-group separator such as `","`), `decimal` (e.g. `","` for `"1.234,5"`) and `date-format` (e.g. `"[day]/[month]/[year]"`), in both engines.
- `cov` gives sample covariances, laid out as `corr`.
- `ols` reports two-sided p-values in its summary.
- `table` takes `totals` (a bold row of aggregations), `group` (heading rows wherever a column's value changes) and `highlight` (cell fills by value); `number` (decimals, thousands separator, decimal mark, prefix, suffix) and `percent` (decimals, thousands separator, decimal mark) format numbers.
- `pivot` takes `totals: true` (a Total column and row, aggregated over the original rows) and `normalize` (`"all"`, `"rows"` or `"columns"`) for shares.
- `head` and `tail` take `by:` to keep the first or last rows of each group.

### Changed

- Frames carry their column levels, so a frame with levels no longer equals the same columns built with `from-cols`.
- `ols` summaries have an extra `p-value` column.
- `mutate(by: …)` now groups rows, so it no longer makes a column named `by`; rename a column to `by` afterwards instead.

## 0.1.0 - 2026-12-03

### Added

- Frames: `from-cols`, `from-rows`, `is-frame`, `names`, `schema`, `nrow`, `col`, `rows`.
- `read-csv` loads a CSV file with typed columns, using the Rust plugin or a pure-Typst engine that gives identical results (except that malformed CSV stops with Typst's own `csv()` error).
- Verbs that work directly or as `pipe` steps: `select`, `drop`, `rename`, `filter`, `mutate`, `sort` (with a direction per key), `head`, `tail`, `group-by` and `join` (inner, left, full, semi, anti).
- Aggregations for `group-by`: `count`, `sum`, `mean`, `median`, `quantile`, `var`, `sd`, `min`, `max`, `n-unique`, `first`, `last` and custom `agg`.
- `pivot` spreads long data into a wide table, filling each cell with an aggregation.
- `unpivot` turns columns into rows, and `concat` stacks frames with the same columns.
- Cleaning: `drop-missing`, `fill-missing` and `distinct`.
- Statistics: `describe` (summary per column), `corr` (Pearson correlations), `ols` (least-squares regression with standard errors and R²).
- Plot helpers: `hist` counts values into bins for `lq.bar`, and `box-stats` computes box-plot statistics in the form `lq.boxplot` accepts.
- Output: `table` renders a frame with Typst's `table()` (`digits:` shows fixed decimals); `col(t, ("x", "y"), missing: float.nan)` hands columns to plotting packages such as Lilaq.
- Rust plugin that parses CSV into typed columns (int, float, bool, date, datetime, str),
  with configurable missing-value tokens and per-column type overrides.
