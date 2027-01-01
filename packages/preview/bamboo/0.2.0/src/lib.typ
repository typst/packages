// Public API. Import as a module (`#import "@preview/bamboo:0.2.0" as bb`):
// several names (`filter`, `sort`, `table`) would shadow Typst built-ins if imported with `*`.
#import "frame.typ": is-frame, from-cols, from-rows, names, schema, nrow, col, rows
#import "load.typ": read-csv
#import "verbs.typ": pipe, select, drop, rename, levels, filter, mutate, sort, head, tail, group-by, pivot, unpivot, join, concat, distinct, drop-missing, fill-missing, replace, value-counts
#import "window.typ": cumsum, lag, lead, diff, pct-change, rank, rolling, fill-forward, fill-backward, cut
#import "formula.typ": expr
#import "agg.typ": count, sum, mean, median, quantile, var, sd, min, max, n-unique, first, last, agg
#import "output.typ": table, number, percent
#import "stats.typ": describe, corr, cov, ols, hist, box-stats
