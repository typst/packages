// Manual for fearless-booktabs.
// All examples are actually executed while compiling. The example files are in `data/`.

#import "@preview/fearless-booktabs:0.1.0" as btp
#import "@preview/fearless-booktabs:0.1.0": *

#set document(title: "fearless-booktabs – Manual", author: "Koetsen")
#set page(paper: "a4", margin: (x: 2.3cm, y: 2.4cm), numbering: "1", number-align: center)
#set text(font: "Libertinus Serif", size: 10.5pt, lang: "en")
#set par(justify: true, leading: 0.62em)
#set heading(numbering: "1.1")
#show heading: set block(above: 1.5em, below: 0.9em)
#show heading.where(level: 1): set text(size: 15pt)
#show heading.where(level: 2): set text(size: 12pt)
#show raw: set text(font: "DejaVu Sans Mono", size: 0.82em)
#show raw.where(block: true): set block(breakable: false)
#show link: set text(fill: rgb("#1d4ed8"))

// ---------------------------------------------------------------------------
// Helpers for this manual
// ---------------------------------------------------------------------------
#let rd(p, ..a) = read("data/" + p, ..a)
#let scope = dictionary(btp) + (read: rd)

#let fmt-box(body, title: none, fill: luma(248), sticky: false) = block(
  width: 100%, fill: fill, stroke: 0.5pt + luma(205), radius: 3pt, inset: (x: 9pt, y: 7pt), breakable: false, sticky: sticky,
  {
    if title != none { text(size: 8pt, fill: luma(110), weight: "bold", upper(title)); parbreak() }
    body
  },
)

/// File contents as seen in an editor.
#let file(name, title: auto) = fmt-box(
  sticky: true,
  title: if title == auto { "File " + name } else { title },
  raw(rd(name), block: true),
)

/// Typst code and its result.
#let example(code, files: ()) = {
  let src = code.text
  v(0.4em)
  block(breakable: false, width: 100%, {
    for d in files { file(d); v(-0.2em) }
    fmt-box(title: "Typst code", raw(src, lang: "typ", block: true))
    v(-0.5em)
    fmt-box(title: "Result", fill: white, eval(src, mode: "markup", scope: scope))
  })
  v(0.3em)
}

/// Mock-up of an Excel sheet view, built from a CSV file.
#let excel-view(name, sheet: "Sheet1", delimiter: ";") = {
  let rows = btp.parse-csv(rd(name), delimiter: delimiter)
  let ncol = rows.first().len()
  let num = regex("^[0-9]+([.,][0-9]+)?$")
  let gray = luma(236)
  fmt-box(title: "View in Excel (mock-up)", fill: white, {
    set text(font: "DejaVu Sans", size: 8.5pt)
    table(
      columns: (auto,) * (ncol + 1),
      stroke: 0.5pt + luma(190),
      inset: (x: 6pt, y: 3.5pt),
      fill: (x, y) => if x == 0 or y == 0 { gray },
      align: (x, y) => if x == 0 or y == 0 { center } else { left },
      [], ..range(ncol).map(i => [#str.from-unicode(65 + i)]),
      ..rows.enumerate().map(((i, r)) => (
        [#(i + 1)],
        ..r.map(c => table.cell(align: if c.match(num) != none { right } else { left }, c)),
      )).flatten(),
    )
    v(2pt)
    box(fill: luma(250), stroke: 0.5pt + luma(190), inset: (x: 8pt, y: 3pt), radius: (bottom: 3pt))[#sheet]
  })
}

// ---------------------------------------------------------------------------
// Title
// ---------------------------------------------------------------------------
#align(center)[
  #v(1.5cm)
  #text(size: 26pt, weight: "bold")[fearless-booktabs]
  #v(0.2em)
  #text(size: 13pt)[LaTeX-`booktabs`-style tables for Typst]
  #v(0.2em)
  #text(size: 10pt, fill: luma(90))[Version 0.1.0 · with CSV/Excel import, row/column colors and templates]
]
#v(1cm)

#{
  set text(size: 9pt)
  set par(leading: 0.5em)
  outline(depth: 2, indent: 1.2em)
}
#pagebreak()

// ---------------------------------------------------------------------------
= Overview

`fearless-booktabs` typesets tables according to the typographic rules of Simon
Fear's LaTeX package `booktabs`: no vertical rules, no double rules, but heavy
rules at the top and bottom, light rules inside the table, and carefully chosen
space above and below every rule. The commands are named like their
`booktabs` counterparts (`toprule`, `midrule`, `cmidrule`, `bottomrule`,
`addlinespace`, ...) but adapted to Typst syntax.

The package adds three extensions that LaTeX `booktabs` does not have:

+ *Data from files.* Tables can be typeset directly from CSV files (with a free
  choice of delimiter). You select with numbers which columns are taken over.
  Formulas and formatting inside cells are evaluated as Typst markup. Excel
  files are read directly, using the Typst packages _spreet_ and _rexllent_
  (see @excel).
+ *Colors.* Any rows and columns can be given a background color
  (see @colors).
+ *Templates.* The structure and look of a table are defined once and reused for
  any number of tables and data files (see @templates).

== Simon Fear's guidelines

The package is a style guide as much as a toolbox. Fear recommends:

+ Never, ever use vertical rules.
+ Never use double rules.
+ Put the units in the column heading, not in the body of the table.
+ Always precede a decimal point by a digit (0.1, not .1).
+ Do not use "ditto" signs to repeat a previous value; repeat the value or leave
  the cell blank.

The package enforces the first one: a `|` in the column specification produces
an error message. Double rules are possible (see @double-rules) but not recommended.
The other guidelines concern the content and are up to you.

#fmt-box(title: "A note on the name", fill: rgb("#fff8e1"))[
  Typst Universe already contains a different package called `booktabs`
  (different author, different approach: it styles ordinary `table` calls via a
  `show` rule). `fearless-booktabs` is independent of it and instead reproduces the
  LaTeX way of writing tables (rows with rule commands in between).
]

// ---------------------------------------------------------------------------
= Installation and import

Import the package from Typst Universe; Typst downloads it on the first
compilation:

```typ
#import "@preview/fearless-booktabs:0.1.0": *
```

Importing with `*` provides these names: `booktabs`, `toprule`, `midrule`,
`bottomrule`, `cmidrule`, `morecmidrules`, `specialrule`, `addlinespace`,
`endrow`, `rowcolor`, `multicolumn`, `cellalign`, `cellvalign`, `parse-csv`,
`read-table`, `booktabs-csv`, `xlsx-sheets`, `read-xlsx`, `booktabs-xlsx`,
`booktabs-template`, `breakable-tables`.
To avoid name clashes, import with `as`:
`#import "@preview/fearless-booktabs:0.1.0" as bt` and write `bt.booktabs(..)`.

The examples in this manual assume the import and do not show it every time.
The example files are in the folder `docs/data` of the package repository; some of
them use decimal commas on purpose, as they are common in many European exports.

#fmt-box(title: "Requirements", fill: rgb("#fff8e1"))[
  - Typst *0.13* or newer.
  - On import, `fearless-booktabs` loads the Typst packages `@preview/spreet:0.2.0`
    and `@preview/rexllent:0.4.1` (for the Excel import, see @excel). Typst
    fetches them automatically from Typst Universe on the first compilation; an
    internet connection is needed once, afterwards they are cached. This also
    applies if you only use CSV files or no files at all.
]

// ---------------------------------------------------------------------------
= Quick start <quick-start>

The first example from the LaTeX documentation (study program, duration,
income), first in LaTeX, then in Typst:

```latex
\begin{tabular}{lrr}
\toprule
\multicolumn{2}{c}{Program}\\ \cmidrule{1-2}
Subject & Duration & Income (\euro{})\\
\midrule
CS   & 2 & 12.75 \\
MST  & 6 & 8.20 \\
Econ & 14 & 10.00\\
\bottomrule
\end{tabular}
```

#example(```typ
#booktabs(
  columns: "lrr",
  toprule(),
  multicolumn(2, "c")[Program], endrow(),
  cmidrule(1, 2),
  [Subject], [Duration], [Income (€)],
  midrule(),
  [CS],   [2],  [12.75],
  [MST],  [6],  [8.20],
  [Econ], [14], [10.00],
  bottomrule(),
)
```)

The most important differences from LaTeX:

- Cells are content blocks `[...]` separated by commas. There is no `&` and no
  `\\`: a row is complete as soon as as many cells are given as the table has
  columns.
- A row with fewer cells (here the "Program" row) is ended with `endrow()`.
  Missing cells are filled with empty ones. This is not necessary before a
  rule; rules end an unfinished row by themselves.
- All commands are ordinary Typst functions with parentheses, even without
  arguments (`toprule()`).

== Command overview

The complete overview of all commands and options with their LaTeX equivalents
is part of the _Cookbook_ (`cookbook.pdf`), next to compact ready-to-use examples.

#let overview = (
  (`\begin{tabular}{@{}lrr@{}}`, `booktabs(columns: "@{}lrr@{}", ..)`, [table with column specification]),
  (`\toprule`, `toprule()`, [heavy rule at the top]),
  (`\midrule`, `midrule()`, [light rule across the full width]),
  (`\bottomrule`, `bottomrule()`, [heavy rule at the bottom]),
  (`\cmidrule(lr){2-3}`, `cmidrule(2, 3, trim: "lr")`, [partial rule over columns 2 to 3, also `cmidrule("2-3")`]),
  (`\morecmidrules`, `morecmidrules()`, [new row of partial rules]),
  (`\addlinespace[2pt]`, `addlinespace(2pt)`, [additional vertical space]),
  (`\specialrule{1pt}{2pt}{3pt}`, `specialrule(1pt, 2pt, 3pt)`, [rule with exactly specified spacing]),
  (`\toprule[3pt]`, `toprule(3pt)`, [change the rule width; also for `midrule` etc.]),
  (`\multicolumn{2}{c}{Text}`, `multicolumn(2, "c")[Text]`, [cell spanning several columns]),
  (`\multicolumn{1}{c}{Text}`, `cellalign("c")[Text]`, [align a single cell (also `"l"`, `"r"`, `"j"`)]),
  (`>{\centering}p{3cm}`, `pc{3cm}`, [column of fixed width, centered (also `pr`, `pj`)]),
  (`m{3cm}`, `m{3cm}`, [column of fixed width, vertically centered (`b{3cm}` = bottom)]),
  (`\raisebox`, `valign: horizon`, [center cell content vertically, see @valign]),
  (`\\`, `endrow()`, [end a row early]),
  (`\arrayrulecolor{..}`, `rule-color: ..`, [rule color]),
  (`\rowcolor{..}`, `rowcolor(..)`, [color a row (colortbl)]),
  (`\columncolor{..}`, `col-colors: ..`, [color columns (colortbl)]),
)

#btp.booktabs(
  columns: "@{}p{4.4cm}p{5.8cm}p{5.4cm}@{}",
  trim-outer: true,
  toprule(),
  [LaTeX], [fearless-booktabs], [Meaning],
  midrule(),
  ..overview.flatten(),
  bottomrule(),
  header-rows: 1,
)

// ---------------------------------------------------------------------------
= Column specification <column-spec>

The `columns` parameter accepts the LaTeX notation as a string:

#btp.booktabs(
  columns: "@{}lp{9.8cm}@{}",
  toprule(),
  [Character], [Meaning],
  midrule(),
  [`l`, `c`, `r`], [column left-aligned, centered, right-aligned (width according to content)],
  [`p{3cm}`], [column of fixed width, text is wrapped, left-aligned],
  [`pc{3cm}`, `pr{3cm}`, `pj{3cm}`], [like `p`, but centered, right-aligned or justified (`pl` = left), see @alignment],
  [`m{3cm}`, `b{3cm}`], [like `p`, but vertically centered (`horizon`) or bottom-aligned; also `mc{..}`, `br{..}` etc., see @valign],
  [`X`], [column filling the remaining space (`1fr`), left-aligned; `X{c}`, `X{r}`, `X{j}` choose the alignment],
  [`@{}`], [at the beginning or end: no inner padding at the table edge],
  [`|`], [*error*: vertical rules are not provided],
  bottomrule(),
)

The specification `"@{}lrr@{}"` therefore corresponds to the LaTeX original: the
rules end flush with the text margin. Alternatively, `columns` can be a number
(`3`) or a Typst array (`(auto, 1fr, 2cm)`); then you determine the alignment
with `align:` (one alignment or an array with one entry per column) and the edge
padding with `trim-outer: true`.

#example(```typ
#booktabs(
  columns: "@{}lp{5cm}r@{}",
  toprule(),
  [No.], [Description], [Price (€)],
  midrule(),
  [1], [A long text that is wrapped automatically in the middle column.], [4.90],
  [2], [Short.], [12.00],
  bottomrule(),
)
```)

// ---------------------------------------------------------------------------
= Alignment of cell content <alignment>

You set the horizontal alignment of the content on four levels. From the most
general to the most specific, where the more specific one wins:

+ in the *column specification* (`columns`), e.g. `pc{4cm}`,
+ with the *`align`* parameter for all columns,
+ with *`row-aligns`* for individual rows,
+ for a *single cell* with `cellalign(..)`, `multicolumn(..)` or
  `table.cell(align: ..)`.

The values are `"l"` (left), `"c"` (centered), `"r"` (right) and `"j"`
(justified); everywhere except in the column specification, Typst alignments such
as `left`, `center` or `right` are allowed as well. The alignment applies to every
line of the cell text, so it also works for multi-line cells.

== In the column specification

For columns of fixed width (`p{..}`, `X`), a letter determines the alignment of
the wrapped text. For `p` it comes before the brace, for `X` inside the braces:

#btp.booktabs(
  columns: "@{}p{5.6cm}p{10.6cm}@{}",
  trim-outer: true,
  toprule(), [Specification], [Meaning], midrule(),
  [`l`, `c`, `r`], [width according to content; left, centered, right],
  [`p{3cm}`, `pl{3cm}`], [fixed width, left-aligned (ragged right)],
  [`pc{3cm}`], [fixed width, centered],
  [`pr{3cm}`], [fixed width, right-aligned],
  [`pj{3cm}`], [fixed width, justified],
  [`X`, `X{c}`, `X{r}`, `X{j}`], [remaining width (`1fr`); left, centered, right, justified],
  bottomrule(),
)

All four alignments side by side, with the same multi-line text:

#example(```typ
#let long-text = [A longer text that is wrapped over several lines in the cell and therefore shows well how the alignment works.]
#booktabs(
  columns: "@{}p{3.2cm}pc{3.2cm}pr{3.2cm}pj{3.2cm}@{}",
  toprule(),
  [left], [centered], [right], [justified],
  midrule(),
  long-text, long-text, long-text, long-text,
  bottomrule(),
)
```)

*Justified* text (`j`) fills every line up to the column edge; the last line stays
left-aligned. So that the word spaces do not become too large, hyphenation and
language should be set (`#set text(lang: "en", hyphenate: true)`).

== With the align parameter <align-param>

`align` overrides the alignment from the column specification. You give one
alignment for all columns or an array with one entry per column (if it is shorter,
the last entry applies to the remaining columns). This is particularly useful if
`columns` is not a string, or with `booktabs-csv`/`booktabs-xlsx`, where the column
specification is generated automatically:

#example(```typ
#booktabs-csv(read("degrees.csv"), cols: (2, 5, 4), align: ("l", "c", "r"))
```)

== Individual rows: row-aligns <row-aligns>

Like `row-colors`, `row-aligns` expects an array of pairs `(selection, alignment)`;
the selection works as for colors (number, array, `"even"`, `"odd"`, function,
see @colors). A centered header row is a typical use:

#example(```typ
#booktabs(
  columns: "lrr",
  row-aligns: ((1, "c"),),
  toprule(),
  [Subject], [Duration], [Income (€)],
  midrule(),
  [CS],  [2], [12.75],
  [MST], [6], [8.20],
  bottomrule(),
)
```)

== Individual cells: cellalign <cellalign>

`cellalign(alignment)[content]` aligns a single cell and overrules column and row.
`multicolumn(n, alignment)[..]` does the same for a cell spanning _n_ columns; with
`n = 1` it is equivalent.

#example(```typ
#let long-text = [A longer text that is wrapped over several lines in the cell and therefore shows well how the alignment works.]
#booktabs(
  columns: "lp{4.5cm}p{4.5cm}",
  toprule(),
  [Row], [Default], [Aligned individually],
  midrule(),
  [a], long-text, cellalign("r")[#long-text],
  [b], long-text, cellalign("j")[#long-text],
  bottomrule(),
)
```)

== Vertical alignment: horizon <valign>

By default the content sits at the *top* of the cell (`top`). If one cell of a row
is multi-line, the single-line neighboring cells therefore often look displaced.
With vertical alignment the content sits *midway between the top and the bottom
edge of the cell* (`horizon`) or at the bottom (`bottom`), analogous to Typst's
`align: horizon`.

The values are `"top"`, `"horizon"` and `"bottom"` (shortcuts: `"t"`, `"m"` or
`"h"`, `"b"`) as well as the Typst constants `top`, `horizon` and `bottom`. Here
too there are several levels:

#btp.booktabs(
  columns: "@{}p{5.2cm}p{11cm}@{}",
  trim-outer: true,
  toprule(), [Level], [Specification], midrule(),
  [whole table], [`valign: "horizon"` for all columns or an array per column, e.g. `valign: ("top", "horizon", "bottom")`],
  [column specification], [`m{3cm}` (centered) and `b{3cm}` (bottom) instead of `p{3cm}`; with letters for the horizontal alignment: `mc{3cm}`, `mj{3cm}`, `br{3cm}` etc.],
  [individual rows], [`row-valigns: ((2, "horizon"),)`; the selection works as for `row-colors`],
  [individual cells], [`cellvalign("horizon")[content]`, or together with the horizontal alignment `cellalign("c", valign: "horizon")[content]`, `multicolumn(2, "c", valign: "horizon")[..]`],
  bottomrule(),
)

A cell wins over a row, a row over a column. Vertical and horizontal alignment do
not influence each other: `align: "c"` and `valign: "horizon"` can be combined
freely. A combined Typst alignment such as `align: center + horizon` works as well.

The same table with `valign: "horizon"`:

#example(```typ
#let long-text = [A longer text that is wrapped over several lines in the cell.]
#booktabs(
  columns: "lp{3.5cm}r",
  valign: "horizon",
  toprule(),
  [Name], [Description], [Value],
  midrule(),
  [Anna], long-text, [12],
  [Ben],  [Short.],  [13],
  bottomrule(),
)
```)

Different alignment per column, once with an array and once with `m{..}` and `b{..}`
in the column specification:

#example(```typ
#let long-text = [A longer text that is wrapped over several lines in the cell.]
#booktabs(
  columns: "lp{3.5cm}rr",
  valign: ("top", "horizon", "bottom", "horizon"),
  toprule(),
  [Name], [Description], [bottom], [centered],
  midrule(),
  [Anna], long-text, [12], [3],
  bottomrule(),
)

#booktabs(
  columns: "lmc{3.5cm}b{2cm}",
  toprule(),
  [Name], [Description], [bottom],
  midrule(),
  [Anna], long-text, [12],
  bottomrule(),
)
```)

A single row or cell:

#example(```typ
#let long-text = [A longer text that is wrapped over several lines in the cell.]
#booktabs(
  columns: "lp{3.5cm}r",
  row-valigns: ((2, "horizon"),),
  toprule(),
  [Name], [Description], [Value],
  midrule(),
  [Anna], long-text, [12],                                  // row 2: centered
  [Ben],  long-text, cellalign("r", valign: "bottom")[13],  // cell: right, bottom
  bottomrule(),
)
```)

All alignment parameters (`align`, `row-aligns`, `valign`, `row-valigns`) also apply
to `booktabs-csv` and `booktabs-xlsx`.

// ---------------------------------------------------------------------------
= Rules and spacing

== toprule, midrule, bottomrule <full-rules>

The three commands go wherever LaTeX allows `\hline`: `toprule()` at the very
beginning, `midrule()` between rows, `bottomrule()` at the end. The rule is heavy
at the top and bottom and light in the middle. The width can be changed per
rule, either as the first argument or as a named one:

#example(```typ
#booktabs(
  columns: "lr",
  toprule(3pt),
  [Head], [Value],
  midrule(width: 1.5pt),
  [a], [1],
  [b], [2],
  bottomrule(3pt),
)
```)

Every rule also accepts `color:` and `trim:` (see below).

== cmidrule: partial rules <cmidrule>

`cmidrule(a, b)` draws a rule across columns _a_ to _b_. As in `booktabs`, it
should not take up the full column width so that neighboring partial rules do
not touch. That is what `trim:` is for:

- `trim: "l"` trims on the left, `trim: "r"` on the right, `trim: "lr"` on both
  sides, each by `cmidrule-kern` (default `0.5em`).
- `trim: (l: 0.75em, r: 0.25em)` trims by exactly the given lengths; `true`
  stands for the default value. This corresponds to `\cmidrule(r{.75em}l){..}`.

Several `cmidrule`s in a row lie at the same height (as in LaTeX).

#example(```typ
#booktabs(
  columns: "@{}lcccc@{}",
  toprule(),
  [], multicolumn(2, "c")[Group A], multicolumn(2, "c")[Group B], endrow(),
  cmidrule(2, 3, trim: "r"), cmidrule(4, 5, trim: "l"),
  [Name], [x], [y], [x], [y],
  midrule(),
  [a], [1], [2], [3], [4],
  [b], [5], [6], [7], [8],
  bottomrule(),
)
```)

== multicolumn and endrow <multicolumn>

`multicolumn(n, align)[content]` joins _n_ columns. `align` is `"l"`, `"c"`,
`"r"` or a Typst alignment such as `center`. You can also use
`table.cell(colspan: 2)[..]` directly. Cells spanning several rows (`rowspan`)
are not supported.

`endrow()` ends a row even if not all columns are filled yet (like `\\`). Two
`endrow()` in a row produce an empty row.

== addlinespace and specialrule <addlinespace>

`addlinespace()` inserts additional space (default `default-add-space` =
`0.5em`), e.g. before a totals row. Between ordinary rows this is better than an
empty row. Next to a rule it replaces the rule's default spacing with exactly
the given value. `addlinespace(1em)` sets a custom value.

`specialrule(width, above, below)` draws a rule with exactly these spacings; all
three arguments are mandatory. Whoever needs this often has not understood the
guidelines above.

#example(```typ
#booktabs(
  columns: "lr",
  toprule(),
  [Item], [Amount (€)],
  midrule(),
  [Material], [120.00],
  [Labour],   [340.00],
  addlinespace(),
  [Total],    [460.00],
  specialrule(1pt, 3pt, 6pt),
  [incl. 19 % VAT], [547.40],
  bottomrule(),
)
```)

== Double rules <double-rules>

The `booktabs` documentation advises against them, and the package does not make
it convenient. It is possible nevertheless: two rules in a row (`midrule(),
midrule()`) are separated by `double-rule-sep`; for partial rules,
`morecmidrules()` separates two rows by `cmidrule-sep`.

#example(```typ
#booktabs(
  columns: "lcc",
  toprule(),
  [Head], [A], [B],
  cmidrule(2, 3, trim: "lr"), morecmidrules(), cmidrule(2, 3, trim: "lr"),
  [1], [2], [3],
  midrule(), midrule(),
  [Total], [2], [3],
  bottomrule(),
)
```)

== Spacing rules <spacing>

The spacing follows the logic of `booktabs`:

- Above a rule there is `above-rule-sep`, below it `below-rule-sep`. `toprule`
  has `above-top-sep` (0) above it, `bottomrule` has `below-bottom-sep` (0)
  below it.
- If two ordinary rules follow each other directly, exactly `double-rule-sep`
  separates them; the other spacings are dropped.
- `addlinespace` and `specialrule` suppress the default spacing of the
  neighboring rule and apply their own. If two such elements follow each other,
  both spacings add up.
- As in LaTeX, rules actually occupy height; their thickness is part of the
  layout.

// ---------------------------------------------------------------------------
= Fine-tuning with parameters <parameters>

All measures of the table can be changed with named arguments of `booktabs`. The
names follow those of LaTeX `booktabs`.

#let params = (
  ([`columns`], [`"l"`], [column specification, see above]),
  ([`align`], [`auto`], [alignment per column; overrides the column specification. Allowed: `"l"`, `"c"`, `"r"`, `"j"` (justified) or Typst alignments, single or as an array (see @alignment)]),
  ([`colsep`], [`6pt`], [padding left and right in every cell (`\tabcolsep`)]),
  ([`row-padding`], [`(top: 0.2em, bottom: 0.4em)`], [space above and below the cell text; a single length applies to both sides]),
  ([`trim-outer`], [`false`], [no inner padding at the left and right table edge (like `@{}`)]),
  ([`heavy-rule-width`], [`0.08em`], [thickness of `toprule` and `bottomrule` (`\heavyrulewidth`)]),
  ([`light-rule-width`], [`0.05em`], [thickness of `midrule` (`\lightrulewidth`)]),
  ([`cmidrule-width`], [`0.03em`], [thickness of `cmidrule` (`\cmidrulewidth`)]),
  ([`above-rule-sep`], [`0.17em`], [space above a rule (`\aboverulesep`, 0.4 ex)]),
  ([`below-rule-sep`], [`0.28em`], [space below a rule (`\belowrulesep`, 0.65 ex)]),
  ([`above-top-sep`], [`0pt`], [space above `toprule` (`\abovetopsep`)]),
  ([`below-bottom-sep`], [`0pt`], [space below `bottomrule` (`\belowbottomsep`)]),
  ([`cmidrule-sep`], [`2pt`], [space between two rows of `cmidrule`s (`\cmidrulesep`)]),
  ([`cmidrule-kern`], [`0.5em`], [default trimming for `trim` (`\cmidrulekern`)]),
  ([`double-rule-sep`], [`2pt`], [space between two directly consecutive rules (`\doublerulesep`)]),
  ([`default-add-space`], [`0.5em`], [default height of `addlinespace` (`\defaultaddspace`)]),
  ([`rule-color`], [`auto`], [rule color; `auto` = text color (`\arrayrulecolor`)]),
  ([`row-colors`], [`()`], [row colors, see @colors]),
  ([`col-colors`], [`()`], [column colors, see @colors]),
  ([`row-aligns`], [`()`], [alignment of individual rows, see @alignment]),
  ([`valign`], [`auto`], [vertical alignment per column: `"top"` (default), `"horizon"` (centered), `"bottom"`; single or as an array (see @valign)]),
  ([`row-valigns`], [`()`], [vertical alignment of individual rows, see @valign]),
  ([`header-rows`], [`0`], [number of header rows that are repeated at page breaks]),
  ([`template`], [`none`], [template from `booktabs-template(..)` or an array of templates; explicit arguments take precedence (see @templates)]),
)

#btp.booktabs(
  columns: "@{}p{3.4cm}p{4.3cm}p{8.5cm}@{}",
  trim-outer: true,
  toprule(),
  [Parameter], [Default], [Meaning],
  midrule(),
  ..params.flatten(),
  bottomrule(),
  header-rows: 1,
)

All other named arguments are passed on unchanged to Typst's `table` (e.g.
`column-gutter: 8pt`). For templates there is the option `table-args` for this.

#fmt-box(title: "Units", fill: rgb("#fff8e1"))[
  Typst has no `ex` unit. The default values are therefore converted to `em`
  (1 ex ≈ 0.43 em). Because text sits differently in its line in Typst than in
  LaTeX, the defaults for `row-padding` are also chosen so that row and rule
  spacing match the look of `booktabs`.
]

*Your own presets* are created with `.with(..)`, without changing anything in
the package:

```typ
#let my-table = booktabs.with(
  heavy-rule-width: 1.2pt, light-rule-width: 0.6pt, trim-outer: true,
)
#my-table(columns: "lrr", toprule(), [a], [b], [c], bottomrule())
```

// ---------------------------------------------------------------------------
= Colors <colors>

Rows, columns and individual cells can be given a background color. The color
also runs through the spacing between rows and rules, so no white stripes appear.

== Rows and columns by number: row-colors and col-colors <row-colors>

Both parameters expect an array of pairs `(selection, color)`. Counting starts at
1; for rows, all data rows count (including the header row), rules do not.

#let sel = (
  ([`2`], [exactly this row/column; negative numbers count from the end (`-1` = last)]),
  ([`(2, 4, 5)`], [several rows/columns]),
  ([`range(2, 6)`], [range 2 to 5 (Typst's `range` excludes the end)]),
  ([`"even"`, `"odd"`], [every second row/column (zebra pattern)]),
  ([`"all"`], [all of them]),
  ([`i => i > 1`], [a function returning `true`/`false` for every index]),
)
#btp.booktabs(
  columns: "@{}p{3.4cm}p{12.8cm}@{}",
  trim-outer: true,
  toprule(), [Selection], [matches], midrule(),
  ..sel.flatten(),
  bottomrule(),
)

If several entries match, the last one wins. Use `none` as the color to cancel a
coloring again.

#example(```typ
#booktabs(
  columns: "lrrr",
  row-colors: ((1, rgb("#dbeafe")), (3, rgb("#fef3c7"))),
  col-colors: ((4, luma(235)),),
  toprule(),
  [Name], [Q1], [Q2], [Q3],
  midrule(),
  [Anna], [12], [15], [11],
  [Ben],  [9],  [14], [16],
  [Cara], [20], [18], [22],
  bottomrule(),
)
```)

Zebra pattern without the header row:

#example(```typ
#booktabs(
  columns: "lr",
  row-colors: (("even", luma(240)), (1, none)),
  toprule(),
  [Month], [Revenue (€)],
  midrule(),
  [January], [1200], [February], [1350], [March], [1100], [April], [1500],
  bottomrule(),
)
```)

== Single rows and cells: rowcolor and fill <rowcolor>

`rowcolor(color)` colors the row it is placed in (like `\rowcolor` from
colortbl). A single cell is colored with Typst's own `table.cell(fill: ..)`.

#example(```typ
#booktabs(
  columns: "lrr",
  toprule(),
  rowcolor(luma(225)), [*Item*], [*Planned*], [*Actual*],
  midrule(),
  [Rent],        [800], [800],
  [Electricity], [60], table.cell(fill: red.lighten(60%))[95],
  [Internet],    [40], table.cell(fill: green.lighten(60%))[35],
  bottomrule(),
)
```)

== Precedence and rule color <precedence>

For a cell the following applies, from highest to lowest: `table.cell(fill: ..)`
before `rowcolor(..)` before `row-colors` before `col-colors`. A row color
therefore covers a column color, and a cell color covers both.

`rule-color: color` sets the rule color for the whole table; individual rules
accept `color:` (`midrule(color: red)`). Without a value, the current text color
is used.

// ---------------------------------------------------------------------------
= Data from files <data>

== Basic principle

Typst does not allow a package to open files of your document: paths are always
resolved relative to the file they appear in. You therefore read the file in
your document yourself with `read("file.csv")` and pass the text on to
`booktabs-csv` or `read-table` (you read Excel files with
`read("file.xlsx", encoding: none)` as bytes). The path is relative to your `.typ`
file; the examples of this manual assume that the files are next to the document.

There are three levels, depending on how much control you need:

#btp.booktabs(
  columns: "@{}p{3.6cm}p{12.6cm}@{}",
  trim-outer: true,
  toprule(), [Function], [Purpose], midrule(),
  [`booktabs-csv(..)`], [Typesets the complete table: `toprule`, header row(s), `midrule`, data, `bottomrule`. The fastest way.],
  [`read-table(..)`], [Returns the rows as an array of contents that you insert into `booktabs(..)` yourself (e.g. with your own subheadings).],
  [`parse-csv(..)`], [Returns the rows as an array of strings, without evaluating anything.],
  [`booktabs-xlsx(..)`], [Like `booktabs-csv`, but from an Excel file (@excel).],
  [`read-xlsx(..)`], [Like `read-table`, but from an Excel file.],
  bottomrule(),
)

== CSV: comma-separated with quotation marks <csv>

The file before reading:

#file("degrees-comma.csv")

Since the decimal comma inside a number is itself a comma, these values are
enclosed in quotation marks. They are removed when reading. The code:

#example(```typ
#booktabs-csv(read("degrees-comma.csv"))
```)

Without further settings: the first row is the header row, the delimiter is
detected automatically, columns containing only numbers are set right-aligned,
all others left-aligned.

== Delimiter: delimiter <delimiter>

`delimiter: auto` detects `,` `;` tab and `|`. You can specify any character (or
several characters). This is necessary if the automatic detection is not enough
or you want to be completely sure.

*Semicolon* (how the German version of Excel saves "CSV"):

#file("degrees.csv")

#example(```typ
#booktabs-csv(read("degrees.csv"), delimiter: ";")
```)

*Tab:*

#file("grades.tsv", title: "File grades.tsv (columns separated by tabs)")

#example(```typ
#booktabs-csv(read("grades.tsv"), delimiter: "\t")
```)

*Quotation mark as delimiter:* Some programs export files in which the character
`"` separates the fields:

#file("materials.txt")

Here `"` must be given as the delimiter. Quoting is then switched off
automatically, otherwise `"` would have two meanings:

#example(```typ
#booktabs-csv(read("materials.txt"), delimiter: "\"")
```)

The character that *encloses fields* (default `"`) is set with `quote:`, e.g.
`quote: "'"`; `quote: none` switches enclosing off. Enclosed fields may contain
delimiters and line breaks; a doubled quotation mark `""` stands for a single
one.

== Selecting columns: cols <cols>

With `cols` you state in numbers which columns of the file are taken over. `1` is
the first column. The order of the numbers determines the order in the table,
and negative numbers count from the end (`-1` = last column).

The file has five columns (No., Subject, Duration, Income, Remark). We take over
only Subject (2), Duration (3) and Income (4):

#example(```typ
#booktabs-csv(read("degrees.csv"), cols: (2, 3, 4))
```)

Reordering columns and putting the last column first:

#example(```typ
#booktabs-csv(read("degrees.csv"), cols: (-1, 2, 4))
```)

== Selecting and skipping rows: rows, skip, header <rows>

- `skip: n` skips the first _n_ rows of the file, e.g. comment lines written by a
  measuring program. All further settings (`rows`, `header`) refer to the rows
  after that.
- `rows: (1, 3, -1)` takes over only these rows (1 = first after `skip`).
- `header: n` determines how many rows form the header (default 1, `0` = no
  header). The header rows are repeated on following pages (can be switched off
  with `repeat-header: false`).

A file with two comment lines at the beginning:

#file("comments.csv")

The two comment lines are skipped (`skip: 2`) and only Sample, Temperature and
Status are taken over (`cols`). The numbers with a decimal point remain
unchanged:

#example(```typ
#booktabs-csv(read("comments.csv"), skip: 2, cols: (1, 2, 4))
```)

== Making the header and rows bold <bold-rows>

With `header-bold: true`, the header rows (`header`, by default the first row) are
set in *bold* while reading. This works for `booktabs-csv` and `booktabs-xlsx`.
With `bold-rows` you can additionally set any rows in bold. Counting starts at 1
at the first row read (after `skip` and `rows`); the selection works as for
`row-colors`: a number (negative numbers count from the end), an array, `"even"`,
`"odd"`, `"all"` or a function. `bold-rows` is also available for `read-table`
and `read-xlsx`.

#example(```typ
#booktabs-csv(read("degrees.csv"), cols: (2, 3, 4), header-bold: true)
```)

Header and additionally the last row in bold:

#example(```typ
#booktabs-csv(
  read("degrees.csv"),
  cols: (2, 3, 4),
  header-bold: true,
  bold-rows: (-1,),
)
```)

Without a header (`header: 0`), `bold-rows: (1,)` sets the first row in bold.
Formulas inside a bold cell keep Typst's maths font; bold applies to the
surrounding text there. With the Excel option `style: true`, `rexllent` takes bold
from Excel anyway; `header-bold` then adds to it.

== Making columns bold <bold-cols>

With `bold-cols` you set one or more columns in bold. Counting starts at 1 at the
first column read (after `cols`); the selection works as for `bold-rows`: a number
(negative numbers count from the end), an array, `"even"`, `"odd"`, `"all"` or a
function. `bold-cols` is available for `booktabs-csv`, `booktabs-xlsx`,
`read-table` and `read-xlsx` and can be combined with `bold-rows` and `header-bold`.

#file("measurements.csv")

#example(```typ
#booktabs-csv(read("measurements.csv"), delimiter: ";", bold-cols: (2,))
```)

== Rules between groups of rows <group-rules>

By default only the header is followed by a `midrule()`. With `midrule-after` you
decide after which rows an additional `midrule()` is inserted while reading. Rows
are counted from 1 as for `bold-rows`; the header row is row 1. Allowed are a number,
an array, `"odd"`, `"even"` or a function `(row, texts) => bool` which receives the
row number and the cells of the row as text. No extra rule is ever placed after the
header (it has one anyway) or after the last row (the `bottomrule` is there).

#example(```typ
#booktabs-csv(read("measurements.csv"), delimiter: ";", midrule-after: (3, 5))
```)

For grouped data `midrule-on-change` is more convenient: the number names a
column (counted after `cols`), and whenever its value changes from one row to the next, a `midrule()`
follows.

#example(```typ
#booktabs-csv(
  read("measurements.csv"),
  delimiter: ";",
  midrule-on-change: 1,
  bold-cols: (2,),
  header-bold: true,
)
```)

Both options can be combined, work for `booktabs-csv` and `booktabs-xlsx`, and
can be part of a template.

== Formulas and formatting in cells <formulas>

Cells that contain recognizable *Typst markup* are evaluated: mathematical
formulas in `$...$`, *bold* (`*..*`) or _italic_ (`_.._`) text, raw text in
backticks, and `#` followed by a common function or module name, a number or a
bracket (`#super[2]`, `#sym.alpha`). They work as if you had written them in
`[...]`. All other cells are typeset as plain text, character by character:
`~`, `--`, `@name`, `<name>` or a URL have no special meaning there.

The file (semicolon as the delimiter so that commas in formulas do not interfere):

#file("formulas.csv")

#example(```typ
#booktabs-csv(read("formulas.csv"), columns: "lcr")
```)

If a formula itself contains the delimiter, such as a comma in $f(x, y)$, the
field must be enclosed in quotation marks, or you choose a different delimiter:

#file("formulas-comma.csv")

#example(```typ
#booktabs-csv(read("formulas-comma.csv"), columns: "lll")
```)

Notes on the evaluation:

- *Special characters.* A single `$`, `*`, `_` or `#` in an otherwise plain cell
  is harmless and appears as is (`5 $`, `#N/A`). Only in a cell that is evaluated
  because of other markup does a character without a counterpart cause an error
  (`$x$ costs 5 $`). Write `\$` there or switch evaluation off (`parse: false`
  for the whole table, `plain-cols: (2, 5)` for individual columns, counted
  after `cols`).
- *List markers.* Cells that begin with `1.`, `-`, `+`, `/` or `=` followed by a
  space (e.g. "1. Semester") are not interpreted as a list or heading but typeset
  as text.
- *Your own names.* With `scope: (my-function: f)` you can use your own functions
  or variables in the cells (`#my-function[..]`). This also enables Typst
  functions that are not recognized by default.
- *Another format.* `parse` also accepts a function `str => content`. This makes
  it possible, for example, to read LaTeX mathematics via the `mitex` package:
  `parse: s => mi(s)`.

== Building your own tables from data: read-table <read-table>

`read-table` returns the rows as an array. You can insert them into
`booktabs(..)` and place your own rules, subheadings or colors in between. With
`..rows.flatten()` all cells are inserted at once.

#example(```typ
#let z = read-table(read("degrees.csv"), delimiter: ";", cols: (2, 3, 4, 5))
#booktabs(
  columns: "lrrl",
  row-colors: ((2, luma(238)),),
  toprule(),
  ..z.first(),                    // header row
  midrule(),
  ..z.slice(1, 3).flatten(),      // first two data rows
  addlinespace(),
  ..z.slice(3).flatten(),         // the rest
  bottomrule(),
)
```)

In contrast to `booktabs-csv`, nothing is predefined here: you determine the
column specification, rules and header row yourself. `read-table` has the same
reading parameters as `booktabs-csv` (`delimiter`, `quote`, `cols`, `rows`,
`skip`, `parse`, `scope`, `plain-cols`, `bold-rows`, `bold-cols`).

== Excel files <excel>

`fearless-booktabs` reads Excel files directly, with the functions `booktabs-xlsx`
(complete table) and `read-xlsx` (rows as an array). Behind them are two Typst
packages from Typst Universe, between which you choose with `backend:`:

#btp.booktabs(
  columns: "@{}p{3.1cm}p{6.4cm}p{6.7cm}@{}",
  trim-outer: true,
  toprule(), [], [`backend: "spreet"` (default)], [`backend: "rexllent"`], midrule(),
  [Package], [`@preview/spreet:0.2.0`], [`@preview/rexllent:0.4.1`],
  [File formats], [xlsx, xls, xlsb, ods], [xlsx only],
  [Cell values], [raw values (`8.2`), independent of the number format in Excel], [with `formatted: true` (default) as Excel displays them (`8.20`)],
  [Colors, font, alignment], [not available], [taken from Excel with `style: true`],
  [Merged cells], [resolved (empty cells)], [resolved: content in the first cell],
  [Decimals, scientific notation, decimal comma], [`decimals`, `scientific`, `decimal-comma`], [the same options, but only without `style`; by default the digits come from Excel],
  [Formulas in cells, `cols`, `skip`, `plain-cols`], [yes], [yes (with `style: true` rexllent evaluates the cells, see below)],
  bottomrule(),
  header-rows: 1,
)

#fmt-box(title: "Important", fill: rgb("#fff8e1"))[
  An Excel file is a binary format. Therefore read it with
  `read("file.xlsx", encoding: none)` (without `encoding: none` you get the error
  "file is not valid UTF-8"). On the first compilation Typst downloads the two
  packages from the internet (see Requirements above).
]

The example is the file `degrees.xlsx`. The sheet "Data" looks like this in Excel
(the "Income" column is formatted with two decimal places); a second sheet
"Formulas" contains texts with Typst formulas:

#excel-view("degrees.csv", sheet: "Data")

=== Sheets and columns <sheets>

`sheet:` selects the sheet by name (`"Data"`) or number (`1` = first sheet,
default). The names of all sheets are returned by `xlsx-sheets(data)`. The column
numbers for `cols` (`1` = column A, `2` = column B, ...), `rows`, `skip` and
`header` work exactly as for CSV files (see above).

#example(```typ
#let data = read("degrees.xlsx", encoding: none)
Sheets: #xlsx-sheets(data).join(", ")
#booktabs-xlsx(data, sheet: "Data", cols: (2, 3, 4))
```)

Excel displays "8,20", but `spreet` returns the stored raw value `8.2`. With
`decimals` you set the number of decimal places per column (an array of pairs
`(column, digits)`), and `decimal-comma: true` turns the point into a comma. Both
only act on cells that contain a number. Colors can be set as for CSV tables:

#example(```typ
#booktabs-xlsx(
  read("degrees.xlsx", encoding: none),
  sheet: "Data",
  cols: (2, 3, 4),
  decimals: ((4, 2),),
  decimal-comma: true,
  col-colors: ((3, rgb("#dbeafe")),),
)
```)

For measured values in *scientific notation* use `scientific`, also an array of
pairs `(column, digits)`; the digits apply to the mantissa. `2100` becomes
`2,10E+03` and `4.11e-12` becomes `4,11E-12` (the exponent always has a sign and
at least two digits). The decimal comma follows `decimal-comma`. Instead of a
column number you may give `"all"` for all columns:

#example(```typ
#booktabs-xlsx(
  read("degrees.xlsx", encoding: none),
  sheet: "Data",
  cols: (2, 3, 4),
  scientific: ((4, 2),),
  decimal-comma: true,
)
```)

The second sheet contains Typst formulas as text. They are evaluated as for CSV
files:

#example(```typ
#booktabs-xlsx(read("degrees.xlsx", encoding: none), sheet: "Formulas", columns: "ll")
```)

=== The rexllent backend <rexllent>

`rexllent` reads only `.xlsx` files, but it also knows the formatting of the
cells. With `formatted: true` (default), numbers are output as Excel displays
them, so the digits (`8.20`) are right even without `decimals`. The decimal point
is kept (rexllent has no German number format); `decimal-comma: true` turns it
into a comma:

#example(```typ
#booktabs-xlsx(
  read("degrees.xlsx", encoding: none),
  backend: "rexllent", sheet: "Data", cols: (2, 3, 4),
  decimal-comma: true,
)
```)

With `style: true` you additionally take over the *fill colors, alignments and
font styles* from Excel (bold, italic, size, color). The file
`degrees-styled.xlsx` has a bold header row with gray background, a row with
yellow background, and centered values in the "Duration" column:

#example(```typ
#booktabs-xlsx(
  read("degrees-styled.xlsx", encoding: none),
  backend: "rexllent", style: true, cols: (2, 3, 4),
)
```)

The Excel formatting takes precedence over `row-colors`/`col-colors` here: it
corresponds to a cell color set with `table.cell(fill: ..)`. Note with
`style: true`:

- The cells are then evaluated by `rexllent` (Typst markup and formulas work, but
  `scope`, `plain-cols`, `decimals`, `scientific` and `decimal-comma` have no effect).
  `parse: false` switches the evaluation off.
- Merged cells are resolved: the content is in the first cell, the others remain
  empty (there is no `rowspan`/`colspan` here).
- Excel font sizes are taken over as well; they can differ from the document
  text.

=== More functions and parameters <more-excel>

`read-xlsx(..)` returns the rows as an array of contents, exactly like
`read-table` for CSV, and can be inserted into `booktabs(..)` with
`..rows.flatten()`:

#example(```typ
#let z = read-xlsx(read("degrees.xlsx", encoding: none), sheet: "Data", cols: (2, 5), rows: (1, 2, 4))
#booktabs(columns: "ll", toprule(), ..z.first(), midrule(), ..z.slice(1).flatten(), bottomrule())
```)

#btp.booktabs(
  columns: "@{}p{3.6cm}p{12.6cm}@{}",
  trim-outer: true,
  toprule(), [Parameter], [Meaning], midrule(),
  [`sheet`], [sheet name or number (`1` = first sheet, default)],
  [`backend`], [`"spreet"` (default) or `"rexllent"`],
  [`cols`, `rows`, `skip`, `header`], [as for CSV: select columns/rows by number, skip rows, set header rows],
  [`parse`, `scope`, `plain-cols`], [evaluation of the cells as Typst markup (as for CSV); `plain-cols` counts after `cols`],
  [`decimals`], [array of pairs `(column, digits)`, e.g. `((4, 2),)`; column numbers are those of the file, as for `cols`],
  [`decimal-comma`], [replace the decimal point in numbers by a comma],
  [`scientific`], [array of pairs `(column, digits)` or `("all", digits)`; set numbers as `2,10E+03` / `4,11E-12` (comma follows `decimal-comma`; not with `style`)],
  [`formatted`], [(rexllent) numbers as displayed in Excel; default `true`],
  [`style`], [(rexllent) take fill color, alignment and font from Excel; default `false`],
  [`bold-rows`], [set rows in bold (1 = first row read), also for `read-xlsx`],
  [`bold-cols`], [set columns in bold (1 = first column read), also for `read-xlsx`],
  [`midrule-after`, `midrule-on-change`], [rules between groups of rows, only for `booktabs-xlsx`],
  [`columns`, `header-bold`, `repeat-header`, all `booktabs` parameters], [only for `booktabs-xlsx`, as for `booktabs-csv`],
  bottomrule(),
)

*Dates* are output by `spreet` as `YYYY-MM-DD`; booleans as `TRUE`/`FALSE`. Cells
containing formulas yield the value last calculated by Excel, so the file must
have been saved in Excel after the last change.

// ---------------------------------------------------------------------------
= Templates for external data <templates>

For data from CSV or Excel files, many tables often look the same: the same
alignment, the same colors, the same table header. Instead of repeating these
settings in every call, you define them *once in the document* as a *template*
and pass it to the reading functions.

== Defining and using a template

`booktabs-template(..)` collects options in a single value that you name with
`let`. You hand it over with `template:` to `booktabs-csv`, `booktabs-xlsx`,
`read-table`, `read-xlsx` or `booktabs`. The order of precedence is:

#align(center)[defaults #sym.arrow.r template(s) #sym.arrow.r *arguments of the call*]

So whatever you give directly in the call always overrides the template. The
example uses the same template for a CSV file and for an Excel sheet:

#example(```typ
#let degrees = booktabs-template(
  cols: (2, 3, 4),                    // file columns Subject, Duration, Income
  align: ("l", "c", "r"),
  valign: horizon,
  header-bold: true,
  row-colors: (("even", luma(240)),),
  col-colors: ((3, rgb("#dbeafe")),),
  decimals: ((4, 2),),                // applies to Excel only (spreet)
  decimal-comma: true,                // applies to Excel only
)

#booktabs-csv(read("degrees.csv"), template: degrees)
#v(0.8em)
#booktabs-xlsx(read("degrees.xlsx", encoding: none), template: degrees, sheet: "Data")
```)

Options from a template that a function does not know are ignored there:
`decimals`, `decimal-comma` and `sheet` have no effect for `booktabs-csv`. A
single template can therefore serve CSV and Excel tables alike. (Given directly
in the call, such an option is an error: `booktabs-csv(.., decimals: ..)`.) Only when creating the template
does `booktabs-template` check the names and report unknown options together with
the list of allowed ones.

== What a template can contain

#btp.booktabs(
  columns: "@{}p{3.6cm}p{12.6cm}@{}",
  trim-outer: true,
  toprule(), [Group], [Options], midrule(),
  [Selecting data], [`cols`, `rows`, `skip`, `delimiter`, `quote`, `sheet`, `backend`],
  [Evaluation], [`parse`, `scope`, `plain-cols`, `decimals`, `decimal-comma`, `scientific`, `formatted`, `style`],
  [Structure], [`columns`, `header`, `repeat-header`, `header-rows`, `head-before`, `head`, `foot`],
  [Alignment], [`align`, `valign`, `row-aligns`, `row-valigns`],
  [Colors and font], [`row-colors`, `col-colors`, `rule-color`, `header-bold`, `bold-rows`, `bold-cols`],
  [Rules], [`midrule-after`, `midrule-on-change`],
  [Measures], [`colsep`, `row-padding`, `trim-outer`, rule widths and spacing (`heavy-rule-width`, `above-rule-sep`, ...)],
  [Other], [`table-args`: dictionary with additional arguments for Typst's `table`, e.g. `(column-gutter: 8pt)`],
  bottomrule(),
)

A template is an ordinary value: you can define it in a file of its own and use it
in several documents with `#import`.

== Structure of head and foot: head-before, head, foot <head-foot>

The tables produced by `booktabs-csv` and `booktabs-xlsx` consist of these parts,
from top to bottom:

+ `toprule()`
+ `head-before`: elements above the header row of the file (empty if not given)
+ `head`: the header row(s) of the file and a `midrule()` (default `auto`)
+ the data rows
+ `foot`: elements below the data (empty if not given)
+ `bottomrule()`

The three options `head-before`, `head` and `foot` take either an *array* of cells
and rules, or a *function* `(rows, text) => array`. `rows` contains the rows
concerned as contents, `text` the same rows as strings. This allows you to compute
values from the data; for `foot` these are the data rows, for `head-before` and
`head` the header rows. What `head-before` and `head` produce is repeated at page
breaks, `foot` is not.

The next example puts a group heading above the columns and computes the totals
from the data at the bottom:

#example(```typ
#let degrees-total = booktabs-template(
  cols: (2, 3, 4),
  align: ("l", "c", "r"),
  header-bold: true,
  head-before: (
    multicolumn(3, "c")[*Degree program*],
    cmidrule(1, 3, trim: "lr"),
  ),
  foot: (rows, text) => (
    midrule(),
    [*Total*],
    [*#text.map(r => int(r.at(1))).sum()*],
    [*#str(calc.round(
      text.map(r => float(r.at(2).replace(",", "."))).sum(), digits: 2,
    )).replace(".", ",")*],
  ),
)
#booktabs-csv(read("degrees.csv"), template: degrees-total)
```)

A cell spanning _all_ columns (here `multicolumn(3, ..)` with three columns) fills
the row completely; an `endrow()` after it would create an empty row. You only
need `endrow()` if the row is not full.

With `head` you replace the header row of the file by your own header, here with
the units in a second header row. The header row of the file is not output in that
case. Do not forget the final `midrule()`; it belongs to `head`:

#example(```typ
#booktabs-csv(
  read("degrees.csv"),
  cols: (2, 3, 4),
  head: (
    [*Subject*], [*Duration*], [*Income*],
    [], [(semesters)], [(€)],
    midrule(),
  ),
)
```)

== Combining and overriding templates <combining>

A template can build on others. Positional arguments of `booktabs-template` are
base templates (later ones override earlier ones), the named arguments override
all base templates. `template:` also accepts an array of templates. In the
example, the second table gets by with explicitly given arguments that overrule
the template:

#example(```typ
#let base = booktabs-template(cols: (2, 4), header-bold: true, align: ("l", "r"))
#let zebra = booktabs-template(row-colors: (("even", luma(235)),))

#booktabs-csv(read("degrees.csv"), template: (base, zebra))
#v(0.8em)
#booktabs-csv(
  read("degrees.csv"),
  template: (base, zebra),
  row-colors: (),  // overrides the zebra colors of the template
  header-bold: false,
)
```)

== Templates for booktabs, read-table and read-xlsx

- `booktabs(template: ..)` takes the options of `booktabs` from the template
  (measures, alignment, colors, `columns`, `table-args`, ...).
- `read-table(template: ..)` and `read-xlsx(template: ..)` take the reading options
  (`cols`, `rows`, `skip`, `delimiter`, `sheet`, `bold-rows`, ...). Structure and
  appearance do not concern them.
- For each of these functions, explicit arguments override the template.

// ---------------------------------------------------------------------------
= Captions, page breaks, peculiarities <captions>

*Captions.* `booktabs(..)` returns an ordinary Typst `table`; like any table it
can be put into a `figure` and automatically receives the "Table" caption there:

#example(```typ
#figure(
  booktabs-csv(read("degrees-comma.csv")),
  caption: [Study program, duration and income],
)
```)

*Page breaks inside `figure`.* Typst sets a `figure` as an unbreakable block by
default. If a long table is placed in a `figure`, the whole table therefore jumps
to the next page and the previous page stays partly empty. Without a `figure` the
table breaks anyway. To let it break at the bottom of the page inside a `figure`
and continue on the next page (with a repeated header, see below), put this at
the start of the document:

```typ
#show: breakable-tables
```

This is a shortcut for `#show figure.where(kind: table): set block(breakable: true)`
and affects all table `figure`s. A single image stays unbreakable. Note: the body
of the `figure` must be the table, and if the `figure` body contains its own
`show` rule (e.g. `show table.cell: set text(size: 9pt)`), pass `kind: table`.

*Page breaks.* Long tables break between rows. With `header-rows: n`, the first
_n_ data rows together with the `toprule` and the following `midrule` are repeated
on every following page. `booktabs-csv` does this by default for the header row.
A rule can remain alone at the end of a page; in that rare case you move it by
hand (as in LaTeX).

*Technique.* Rules and spacing are generated as narrow rows of the table (rules
occupy real height as in `booktabs`, partial rules can be trimmed, and colors run
through the spacing). The table therefore internally has more rows than the data
rows you specify; `table.hline` and `table.vline` are not allowed inside
`booktabs(..)`.

== Differences from and limits compared to LaTeX booktabs <limits>

- No cells spanning rows (`rowspan`) and no vertical rules: deliberate.
- Excel files are read through the packages `spreet` and `rexllent` (@excel); the Excel formatting is lost (except with `rexllent`).
- There are no counterparts of `\hline`/`\cline`; use only the `booktabs`
  commands.
- `\addlinespace` in Fear's documentation replaces the default spacing; this also
  applies here, including next to `cmidrule`.
- The numeric values (`em` instead of `ex`) are converted, but the result looks
  like the original.


// ---------------------------------------------------------------------------
= Reference <reference>

#let ref-entry(sig, text) = {
  block(breakable: false, above: 1.1em, below: 0.4em)[
    #block(fill: luma(244), inset: (x: 7pt, y: 5pt), radius: 2pt, width: 100%, raw(sig, lang: "typ"))
    #v(-0.3em)
    #pad(left: 4pt, text)
  ]
}

== Table and control elements

#ref-entry("booktabs(template: none, columns: \"l\", align: auto, colsep: 6pt, ..., ..cells-and-control-elements)")[
  Creates the table. Positional arguments are cells (`[..]`, strings,
  `table.cell(..)`) and control elements; for all named parameters see the table
  above. Named arguments not listed there go to `table`.
]
#ref-entry("toprule(width) / midrule(width) / bottomrule(width)")[
  Full-width rule. Optional `width:`, `color:`, `trim:`; the width may also be
  given as the first positional argument.
]
#ref-entry("cmidrule(a, b, trim: none, width: auto, color: auto)")[
  Partial rule across columns a to b (1-based, negative values count from the
  end). Also usable as `cmidrule(a)` for one column or as `cmidrule("a-b")`.
]
#ref-entry("morecmidrules()")[
  Starts a new row of `cmidrule`s at distance `cmidrule-sep`.
]
#ref-entry("specialrule(width, above, below, color: auto, trim: none)")[
  Rule with exactly specified spacing.
]
#ref-entry("addlinespace(height)")[
  Additional vertical space; without a value `default-add-space`.
]
#ref-entry("endrow()")[
  Ends the current row; missing cells stay empty.
]
#ref-entry("rowcolor(color)")[
  Background color of the row in which the element is placed.
]
#ref-entry("multicolumn(n, align, content, valign: none)")[
  Cell spanning n columns; `align` is `"l"`, `"c"`, `"r"`, `"j"` (justified) or a
  Typst alignment; `valign` is `"top"`, `"horizon"` or `"bottom"`.
]
#ref-entry("cellalign(align, content, valign: none)")[
  Single cell with its own alignment (`"l"`, `"c"`, `"r"`, `"j"` or a Typst
  alignment, optionally `valign`); equivalent to `multicolumn(1, align, content)`.
]
#ref-entry("cellvalign(valign, content)")[
  Single cell with its own vertical alignment (`"top"`, `"horizon"`, `"bottom"`),
  analogous to `table.cell(align: horizon)`.
]

#ref-entry("breakable-tables(body)")[
  Document show rule: `#show: breakable-tables`. Allows page breaks in tables that are placed inside a `figure` (see @captions).
]

== Data

#ref-entry("parse-csv(text, delimiter: auto, quote: \"\\\"\", trim: true)")[
  Splits CSV text into an array of rows of strings. `delimiter`: `auto` or any
  string. `quote`: enclosing character or `none`. `trim`: remove whitespace
  around fields that are not enclosed. Recognises `\n`, `\r\n` and `\r` as line
  endings and ignores a BOM and blank lines.
]
#ref-entry("read-table(text, template: none, delimiter: auto, quote: \"\\\"\", cols: auto, rows: auto,\n           skip: 0, parse: true, scope: (:), plain-cols: (), bold-rows: (), bold-cols: ())")[
  Like `parse-csv`, but additionally selects columns (`cols`) and rows (`rows`),
  skips rows (`skip`) and evaluates the cells. Result: array of rows of
  contents. `parse`: `true`, `false` or `str => content`.
]
#ref-entry("booktabs-csv(text, template: none, ..read-table-arguments, header: 1, header-bold: false, bold-rows: (), bold-cols: (),\n             midrule-after: (), midrule-on-change: none,\n             columns: auto, repeat-header: true, ..booktabs-arguments)")[
  Typesets the complete table from CSV text. `columns: auto` means number
  columns right-aligned, the others left-aligned. `header-bold: true` sets the
  header row(s) in bold, `bold-rows` further rows. All parameters of `booktabs`
  (colors, measures, ...) are allowed here as well.
]
#ref-entry("read-xlsx(data, template: none, sheet: 1, backend: \"spreet\", cols: auto, rows: auto, skip: 0,\n          parse: true, scope: (:), plain-cols: (), decimals: none,\n          decimal-comma: false, scientific: none, formatted: true, style: false, bold-rows: (), bold-cols: ())")[
  Reads a sheet of an Excel file (`data`: `read("x.xlsx", encoding: none)`) and
  returns the selected rows as an array of rows of contents. `backend`:
  `"spreet"` or `"rexllent"`; `decimals`, `scientific`: arrays of pairs
  `(column, digits)` with the column numbers of the file;
  `formatted` and `style` apply to `rexllent` only.
]
#ref-entry("booktabs-xlsx(data, template: none, ..read-xlsx-arguments, header: 1, header-bold: false, bold-rows: (), bold-cols: (),\n             midrule-after: (), midrule-on-change: none,\n               columns: auto, repeat-header: true, ..booktabs-arguments)")[
  Typesets the complete table from an Excel sheet; like `booktabs-csv`.
]
#ref-entry("xlsx-sheets(data)")[
  Returns the names of all sheets of an Excel/ODS file as an array.
]
#ref-entry("booktabs-template(..base-templates, ..options)")[
  Creates a template. Positional arguments are base templates, the named arguments
  any options of `booktabs`, `booktabs-csv` and `booktabs-xlsx` as well as
  `head-before`, `head`, `foot` (array or function `(rows, text) => array`) and
  `table-args`. Used with `template:` for `booktabs`, `booktabs-csv`,
  `booktabs-xlsx`, `read-table` and `read-xlsx`.
]
