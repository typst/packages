# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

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
