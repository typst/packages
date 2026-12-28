# fearless-booktabs

Publication-quality tables in the style of the LaTeX package [booktabs](https://ctan.org/pkg/booktabs) by Simon Fear: heavy rules at the top and bottom, light rules in between, carefully chosen spacing and no vertical rules. Write tables by hand, or typeset them directly from **CSV** and **Excel** files, and reuse their design with **templates**.

- [Cookbook](docs/cookbook.pdf): compact recipes and an overview of all commands with their LaTeX equivalents ([source](docs/cookbook.typ))
- [Manual](docs/manual.pdf): detailed documentation of every option ([source](docs/manual.typ))
- [Example files](docs/data) used below

## Building a table

A table is a sequence of cells with rules in between. A row is complete as soon as all its columns are filled, so there is no `&` and no `\\`.

```typ
#import "@preview/fearless-booktabs:0.1.0": *

#booktabs(
  columns: "lrr",
  toprule(),
  [], multicolumn(2, "c")[Program],
  cmidrule(2, 3, trim: "lr"),
  [Subject], [Semesters], [Income (€)],
  midrule(),
  [Computer Science], [2],  [12.75],
  [Economics],        [14], [10.00],
  addlinespace(),
  [Mathematics],      [4],  [11.40],
  bottomrule(),
)
```

<img src="docs/images/basic.png" alt="Table with a column group, partial rule and additional space" width="300">

`columns` takes a LaTeX-like string: `l`, `c`, `r` for columns as wide as their content, `p{3cm}` (top), `m{3cm}` (middle) and `b{3cm}` (bottom) for a fixed width, `X` for the remaining width, and `@{}` for no padding at the table edge. A letter sets the alignment of wrapped text: `pc{3cm}`, `pr{3cm}`, `pj{3cm}` (justified), `X{c}`.

These elements may appear between the cells:

| Element | Purpose |
|---|---|
| `toprule()`, `midrule()`, `bottomrule()` | rules across the full width |
| `cmidrule(2, 3, trim: "lr")`, `morecmidrules()` | partial rules, optionally trimmed |
| `addlinespace()`, `specialrule(1pt, 2pt, 3pt)` | extra space, rule with custom spacing |
| `endrow()` | end a row early |
| `rowcolor(color)` | color the current row |
| `multicolumn(2, "c")[..]` | cell spanning several columns |
| `cellalign("r")[..]`, `cellvalign("horizon")[..]` | align a single cell |

Options such as `align`, `valign`, `rule-color` or `heavy-rule-width` control the look of the whole table. `row-colors` and `col-colors` color rows and columns selected by number, array, `"even"`, `"odd"`, `"all"` or a function, e.g. `row-colors: ((1, aqua), ("even", luma(240)))`.

The result is an ordinary Typst `table`, so it works in a `figure`. Put `#show: breakable-tables` at the start of the document if long tables in figures should break across pages.

## Reading CSV files

A package cannot open the files of your document. Read the file yourself and pass its contents on. Delimiter (`,` `;` tab `|`) and number columns are detected automatically, and the first row becomes the header.

[`degrees.csv`](docs/data/degrees.csv):

```csv
No.;Subject;Duration (semesters);Income (€);Remark
1;Computer Science;2;12,75;compulsory
2;Microsystems Engineering;6;8,20;elective
3;Economics;14;10,00;minor
4;Mathematics;4;11,40;compulsory
```

```typ no-run
#booktabs-csv(
  read("degrees.csv"),
  cols: (2, 4, 3),    // select and reorder columns
  header-bold: true,
)
```

<img src="docs/images/csv.png" alt="Three selected columns of the CSV file" width="434">

Frequently used options:

| Option | Effect |
|---|---|
| `delimiter: ";"`, `quote: "'"` | set the delimiter and the quotation mark |
| `cols: (2, -1)`, `rows: (1, 3)`, `skip: 2` | select columns and rows, skip leading lines |
| `header: 2` | number of header rows (`0` = none) |
| `bold-rows: (-1,)`, `bold-cols: (1,)` | bold rows and columns |
| `midrule-on-change: 1`, `midrule-after: (3, 5)` | rules between groups of rows |
| `parse: false`, `plain-cols: (2,)` | do not evaluate markup in cells |

Cells containing Typst markup such as `$x^2$` or `*bold*` are evaluated. For full control, `read-table` returns the rows as content for your own `booktabs(..)` call, and `parse-csv` returns them as plain strings.

## Reading Excel files

`booktabs-xlsx` works the same way, but needs the file as bytes (`encoding: none`):

```typ no-run
#booktabs-xlsx(
  read("degrees.xlsx", encoding: none),
  sheet: "Data",          // name or number
  cols: (2, 3, 4),
  decimals: ((4, 2),),    // two decimal places in column 4
  decimal-comma: true,
)
```

<img src="docs/images/excel.png" alt="Table read from an Excel sheet" width="415">

Two backends are available:

- `backend: "spreet"` (default) reads the raw values of xlsx, xls, xlsb and ods files. Format numbers with `decimals`, `scientific` and `decimal-comma`.
- `backend: "rexllent"` reads xlsx files with the number formats from Excel. With `style: true` it also takes over fill colors, alignment and fonts.

`read-xlsx` returns the rows for your own table, `xlsx-sheets` the names of all sheets.

## Templates

Define the design and structure of a table once and use it for any number of tables and data sources. A template can contain every option of `booktabs`, `booktabs-csv` and `booktabs-xlsx`. In addition, `head-before`, `head` and `foot` add rows above, instead of or below the data, either fixed or computed from it:

```typ no-run
#let report = booktabs-template(
  cols: (2, 3),
  align: ("l", "r"),
  header-bold: true,
  row-colors: (("even", luma(240)),),
)

#let report-total = booktabs-template(
  report,  // extend another template
  head-before: (
    multicolumn(2, "c")[*Degree programs*],
    cmidrule(1, 2, trim: "lr"),
  ),
  foot: (rows, text) => (
    midrule(),
    [Total], [#text.map(r => int(r.at(1))).sum()],
  ),
)

#booktabs-csv(read("degrees.csv"), template: report-total)
```

<img src="docs/images/template.png" alt="Table with group heading, striped rows and computed total" width="348">

The same template works for Excel files. Arguments of the call override the template, and `template: (report, other)` combines several templates.

## Notes

- Requires Typst 0.13.0 or later. The packages [spreet](https://typst.app/universe/package/spreet) and [rexllent](https://typst.app/universe/package/rexllent) are downloaded automatically.
- Cells spanning several rows (`rowspan`) and vertical rules are not supported.
- The package [booktabs](https://typst.app/universe/package/booktabs) is an independent project that styles regular `table` calls instead.

Licensed under the [MIT License](LICENSE).
