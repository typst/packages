// fearless-booktabs: tables in the style of LaTeX booktabs.
// Package entrypoint; re-exports the public functions only.

#import "src/rules.typ": (
  toprule, midrule, bottomrule, cmidrule, morecmidrules, specialrule,
  addlinespace, endrow, rowcolor, multicolumn, cellalign, cellvalign,
)
#import "src/core.typ": booktabs
#import "src/template.typ": booktabs-template
#import "src/data.typ": parse-csv, read-table, booktabs-csv
#import "src/excel.typ": xlsx-sheets, read-xlsx, booktabs-xlsx
#import "src/figure.typ": breakable-tables
