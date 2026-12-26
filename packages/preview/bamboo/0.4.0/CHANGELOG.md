# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 0.4.0 - 2026-12-26

### Added

- `ols-table` shows several `ols` fits side by side, as papers do: standard errors in brackets, significance stars, the number of rows and R², with headers, term labels, star levels and the note adjustable.
- `table` takes `labels`, the header text or content for a column, e.g. `labels: (price: [Price (€)], r2: $R^2$)`, without renaming the column.
- `table` can put a data bar beside its value instead of behind it: `bars: (units: (align: left))`, or `right`, `start` or `end`, with an optional `fill`.
- `ols` takes text and boolean columns as predictors, with a term for each category but the first, e.g. `ols(plots, "growth", "feed")`; `levels` choose which comes first.
- `pairwise` compares every pair of groups after an `anova`, with t-tests whose p-values allow for the number of comparisons (Holm's method, Bonferroni's or none) and confidence intervals.
- `ols` gives confidence intervals: `ci-low` and `ci-high` columns at the end of its `summary`, at `level` (default 0.95). A table of the whole summary is two columns wider; `select` the columns to keep it as it was.
- `p-value` writes p-values as papers do: `p-value(0.188)` in running text gives *p* = 0.188, or *p* < 0.001 for very small ones, and `format: (p-value: p-value())` formats a table column the same way, without the *p*.
- `fit` fits a curve by least squares, e.g. `fit(t, "y ~ a * exp(-b * x)", start: (a: 1, b: 0.1))`: the parameters with standard errors, p-values and confidence intervals, and `predict` for the curve's values, e.g. to plot it. It fails with an explanation when the search doesn't settle on a fit.
- The manual has a "Which function do I need?" chapter: functions by task, and how to choose a statistical test.
- An example report, linked from the README: from a messy CSV export to a finished two-page PDF.

### Fixed

- `t-test` works for much larger values and says when they are too large to compare, instead of failing with an unclear error or giving a p-value of 1; it also gives the right degrees of freedom for very small values.

## 0.3.0 - 2026-12-19

### Added

- `complete` adds the missing combinations of columns' values, as tidyr's `complete`, e.g. a row for every region and month with `fill: (units: 0)`, so lines and grouped bars line up; values can be given, e.g. `month: range(1, 13)`.
- `separate` splits a text column into several by a separator or regex, e.g. "Smith, John" into `last` and `first`, with `extra` for surplus pieces and `convert` to read numbers.
- `table` draws data bars behind the values of number columns (`bars: ("units",)`, negative values in red) and adds sparkline columns, each a small line chart of a row's values (`sparklines: (trend: ("Q1", "Q2", "Q3", "Q4"))`); `sparkline(values)` draws one anywhere, e.g. in running text.
- More spreadsheet-style `table` options: colour scales (`scale`, sequential, diverging or any gradient, per column or over several with `scale-range`), icons (`icons`, arrows by sign or traffic-light dots by thirds), spanning column headers (`header-groups`), group subtotals (`subtotals`), merged repeated values (`merge`), whole-row fills (`row-fill`) and banding (`striped`), and top and bottom n values (`top`, `bottom`).
- `number` and `percent` write negative numbers in accounting brackets with `negative: "parens"`, and colour them with `negative-fill`.
- `anova` (one-way analysis of variance) and `corr-test` (whether two columns are correlated, Pearson's with a confidence interval, or Spearman's), matching SciPy.
- `split` divides a frame into one frame per group, as `(key, frame)` pairs, e.g. for one plot series per group.
- `period` gives a date's year, quarter, month, ISO week or day as text that sorts in time order, to group by.
- `each` applies one aggregation or column operation to several columns, e.g. `group-by(t, "region", ..each(("a", "b"), mean))`.
- `select` and `drop` take `types` and `matches` to pick columns by type or name.
- `read-csv` takes `skip` (lines before the header), `comment` (a character starting lines to ignore), `header: false` and `names`.
- Aggregations `weighted-mean(col, weights)` and `mode(col)`.
- `describe` takes `by:` for statistics per group; `corr` takes `method: "spearman"`.
- `value-counts` takes `normalize: true` for shares; `distinct` takes `keep: "last"`.
- Column operations `cummin`, `cummax`, `cumprod`, `row-number`, `interpolate`, `qcut`, `clip` and `ewm`.
- Column operations `row-sum` and `row-mean` (across columns, row by row), `share`, `zscore`, `rescale` and `rebase` (an index against the first value).
- Aggregations `se`, `iqr`, `skew`, `kurtosis`, `ci-low` and `ci-high` (a confidence interval for the mean) and `cagr` (compound growth per row).
- `t-test` (one-sample, or two groups with Welch's or the pooled test) and `chisq-test` (independence of two columns, with Yates' correction for 2 × 2 tables unless `correction: false`), matching SciPy.
- A Charts chapter in the manual: lines with a moving average, one line per group (rebased), bars by category, grouped and stacked bars from `pivot`, means with confidence-interval error bars, a scatter with an `ols` line, histograms and box plots, all with Lilaq.
- A Recipes section in the manual: JSON data, text and date formulas, categories from conditions, shares of a group, the top row of each group.

### Changed

Several checks are stricter, so a few inputs that 0.2.0 accepted now fail with an explanation (for example a mistyped formula on an empty frame, `total: sum` without calling it, or `na: "NA"`), and error texts have changed.

- A formula that uses a name that is no column now fails with a bamboo error naming it, suggesting a close column (`qtty` → `qty`, `region` → `Region`) and listing the columns; it also explains `w-score` (one name to Typst) and columns whose names a formula can't use. "No column named" errors suggest close names too. The check runs even on an empty frame, where a mistyped formula used to give no rows and no error.
- Clearer errors for common slips: an aggregation or column operation given without calling it (`total: sum`) or given a frame (`sum(t, "x")`), `by:` in `group-by`, an array of names that should be spread, a format maker given uncalled (`format: (x: number)`), CSV text passed to `read-csv`, and `na: "NA"`. Errors now show the value that was wrong (a `mutate` value, a row count, a quantile), the rows where a column mixes types, which rename clashes, and close names for a `schema` typo.
- A formula with an operator Typst doesn't have (`&&`, `||`, `!`, `%`, `**`, `^`, `? :`) or `<` right before a name (`price<10`, a label to Typst) fails with what to write instead; `round`, `AND`, `null`, `nan` and `len` get tips, and a filter that assigns (`price = 2`) is told to compare with `==`. "Did you mean" also catches two swapped letters (`prcie`).
- `read-csv`: a row with the wrong number of fields is reported by its row number with a hint (an extra delimiter or an unclosed quote), and errors quote names and values as `"x"` rather than `` `x` ``.

### Fixed

- `var`, `sd` and `describe`'s sd give exactly 0 for equal values such as `(0.1, 0.1, 0.1)`, where float rounding in their mean used to leave a tiny spread.
- `ols` p-values are more precise with very many degrees of freedom (millions of rows), where they could be off in the seventh digit.
- The README's link to the manual (#2): the PDF is attached to each release, and the link now points there.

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
