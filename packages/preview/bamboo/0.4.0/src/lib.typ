// Public API. Import as a module (`#import "@preview/bamboo:0.4.0" as bb`):
// several names (`filter`, `sort`, `table`) would shadow Typst built-ins if imported with `*`.
#import "frame.typ": is-frame, from-cols, from-rows, names, schema, nrow, col, rows
#import "load.typ": read-csv
#import "verbs.typ": pipe, select, drop, rename, levels, filter, mutate, sort, head, tail, group-by, split, pivot, unpivot, join, concat, distinct, drop-missing, fill-missing, replace, value-counts, complete, separate
#import "window.typ": cumsum, cummin, cummax, cumprod, row-number, lag, lead, diff, pct-change, rank, rolling, ewm, fill-forward, fill-backward, interpolate, clip, cut, qcut, period, each, row-sum, row-mean, share, zscore, rescale, rebase
#import "formula.typ": expr
#import "agg.typ": count, sum, mean, weighted-mean, median, mode, quantile, var, sd, se, iqr, skew, kurtosis, ci-low, ci-high, cagr, min, max, n-unique, first, last, agg
#import "output.typ": table, ols-table, number, percent, p-value, sparkline
#import "stats.typ": describe, corr, cov, ols, t-test, chisq-test, anova, pairwise, corr-test, hist, box-stats
#import "fit.typ": fit
