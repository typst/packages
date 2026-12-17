// Public API. Import as a module (`#import "@preview/bamboo:0.1.0" as bb`):
// several names (`filter`, `sort`, `table`) would shadow Typst built-ins if imported with `*`.
#import "frame.typ": is-frame, from-cols, from-rows, names, schema, nrow, col, rows
#import "load.typ": read-csv
#import "verbs.typ": pipe, select, drop, rename, filter, mutate, sort, head, tail, group-by, pivot, unpivot, join, concat, distinct, drop-missing, fill-missing
#import "agg.typ": count, sum, mean, median, quantile, var, sd, min, max, n-unique, first, last, agg
#import "output.typ": table
#import "stats.typ": describe, corr, ols, hist, box-stats
