// Cookbook for fearless-booktabs: compact recipes, executed while compiling.
// The example files are in `data/`; section numbers are taken from `manual.typ`.

#import "@preview/fearless-booktabs:0.1.0" as btp
#import "@preview/fearless-booktabs:0.1.0": *

#set document(title: "fearless-booktabs: Cookbook", author: "Koetsen")
#set page(paper: "a4", margin: (x: 1.8cm, y: 1.7cm), numbering: "1", number-align: center)
#set text(font: "Libertinus Serif", size: 10pt, lang: "en")
#set heading(numbering: "1.1")
#show heading.where(level: 1): set block(above: 1.6em, below: 0.9em)
#show heading.where(level: 2): set text(size: 10.5pt)
#show raw: set text(font: "DejaVu Sans Mono", size: 0.8em)
#show link: set text(fill: rgb("#1d4ed8"))

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

// Section number of every labeled heading in the manual: (label: "9.3", ...)
#let manual-sections = {
  let counters = (0, 0, 0)
  let sections = (:)
  for m in read("manual.typ").matches(regex("(?m)^(=+) .*?(?:<([a-z-]+)>)?$")) {
    let (marks, name) = m.captures
    let level = marks.len()
    counters = range(3).map(i => {
      if i + 1 < level { counters.at(i) } else if i + 1 == level { counters.at(i) + 1 } else { 0 }
    })
    if name != none { sections.insert(name, counters.slice(0, level).map(str).join(".")) }
  }
  sections
}

/// Link to one or more labeled sections of the manual.
#let manual(..names) = names.pos().map(name => {
  link("manual.pdf#nameddest=" + name)[§~#manual-sections.at(name)]
}).join(", ")

#let read-data(name, ..args) = read("data/" + name, ..args)
#let scope = dictionary(btp) + (read: read-data)

#let panel(body, fill: white) = block(
  width: 100%, fill: fill, stroke: 0.5pt + luma(205), radius: 3pt, inset: 7pt, body,
)

/// Contents of an example file.
#let data-file(name) = block(breakable: false, above: 0.8em, below: 0.8em, panel(fill: rgb("#fffbeb"), {
  text(size: 8pt, fill: luma(90), weight: "bold", name)
  raw(read-data(name), block: true)
}))

/// A recipe: title, manual sections, code and its result.
#let recipe(title, sections, code, wide: false) = block(breakable: false, width: 100%, above: 1.3em, {
  heading(level: 2, {
    title
    h(1fr)
    text(size: 8.5pt, weight: "regular")[Manual #manual(..sections)]
  })
  let source = panel(fill: luma(248), raw(code.text, lang: "typ", block: true))
  let result = panel(eval(code.text, mode: "markup", scope: scope))
  if wide {
    stack(spacing: 4pt, source, result)
  } else {
    grid(columns: (1.15fr, 1fr), column-gutter: 6pt, source, result)
  }
})

// ---------------------------------------------------------------------------
#align(center)[
  #text(size: 22pt, weight: "bold")[fearless-booktabs]
  #v(-0.6em)
  #text(size: 13pt)[Cookbook]
]

Ready-to-use recipes with as little text as possible. All of them assume

```typ
#import "@preview/fearless-booktabs:0.1.0": *
```

The links marked *§* lead to the section of the detailed documentation,
#link("manual.pdf")[`manual.pdf`], that explains the feature. @overview lists every
command and option next to its LaTeX equivalent.

#outline(depth: 1, indent: 1.2em)

= Building tables

#recipe("Minimal table", ("quick-start", "full-rules"), ```typ
#booktabs(
  columns: "lr",
  toprule(),
  [Item], [Price (€)],
  midrule(),
  [Pen],      [1.20],
  [Notebook], [3.50],
  bottomrule(),
)
```)

#recipe("Column groups", ("cmidrule", "multicolumn"), ```typ
#booktabs(
  columns: "@{}lcccc@{}",
  toprule(),
  [], multicolumn(2, "c")[Group A],
      multicolumn(2, "c")[Group B],
  cmidrule(2, 3, trim: "lr"),
  cmidrule(4, 5, trim: "lr"),
  [Name], [x], [y], [x], [y],
  midrule(),
  [a], [1], [2], [3], [4],
  [b], [5], [6], [7], [8],
  bottomrule(),
)
```)

#recipe("Subheadings and total", ("multicolumn", "addlinespace"), ```typ
#booktabs(
  columns: "lr",
  toprule(),
  [Item], [Amount (€)],
  midrule(),
  [_Material_], endrow(),
  [Wood],   [120.00],
  [Screws], [8.00],
  addlinespace(),
  [_Labor_], endrow(),
  [Joiner], [340.00],
  midrule(),
  [*Total*], [*468.00*],
  bottomrule(),
)
```)

#recipe("Wrapped text, full width", ("column-spec", "valign"), ```typ
#booktabs(
  columns: "@{}lXr@{}",
  valign: "horizon",
  toprule(),
  [No.], [Description], [Qty],
  midrule(),
  [1], [`X` takes the remaining width and wraps.], [4],
  [2], [Short.], [12],
  bottomrule(),
)
```)

#recipe("Fixed widths and alignment", ("alignment", "column-spec"), ```typ
#let words = [Some words that wrap.]
#booktabs(
  columns: "p{1.6cm}pc{1.6cm}pr{1.6cm}",
  toprule(),
  [`p`], [`pc`], [`pr`],
  midrule(),
  words, words, words,
  bottomrule(),
)
```)

#recipe("Align one row or one cell", ("row-aligns", "cellalign"), ```typ
#booktabs(
  columns: "lrr",
  row-aligns: ((1, "c"),),
  toprule(),
  [Subject], [Duration], [Income (€)],
  midrule(),
  [CS],  [2], [12.75],
  [MST], [6], cellalign("c")[n/a],
  bottomrule(),
)
```)

#recipe("House style as a preset", ("parameters",), ```typ
#let my-table = booktabs.with(
  heavy-rule-width: 1.4pt,
  light-rule-width: 0.6pt,
  row-padding: 0.45em,
  trim-outer: true,
)
#my-table(
  columns: "lr",
  toprule(), [Key], [Value], midrule(),
  [a], [1], [b], [2], bottomrule(),
)
```)

= Colors

#recipe("Zebra stripes without the header", ("row-colors",), ```typ
#booktabs(
  columns: "lr",
  row-colors: (("odd", luma(240)), (1, none)),
  toprule(), [Month], [Revenue], midrule(),
  [January], [1200], [February], [1350],
  [March], [1100], [April], [1500],
  bottomrule(),
)
```)

#recipe("Highlight a row, a column, a cell", ("row-colors", "rowcolor", "precedence"), ```typ
#booktabs(
  columns: "lrr",
  rule-color: navy,
  col-colors: ((3, luma(240)),),
  toprule(),
  rowcolor(rgb("#dbeafe")), [Item], [Plan], [Actual],
  midrule(),
  [Rent],  [800], [800],
  [Power], [60],
  table.cell(fill: red.lighten(60%))[95],
  bottomrule(),
)
```)

= CSV files <csv-recipes>

#data-file("degrees.csv")

#recipe("Whole file", ("csv", "delimiter"), ```typ
#booktabs-csv(read("degrees.csv"))
```, wide: true)

#recipe("Pick and reorder columns, bold header", ("cols", "bold-rows"), ```typ
#booktabs-csv(
  read("degrees.csv"),
  cols: (2, 4, 3),
  header-bold: true,
)
```)

#recipe("Pick rows", ("rows",), ```typ
#booktabs-csv(
  read("degrees.csv"),
  cols: (2, 3),
  rows: (1, 3, -1),  // 1 = header, -1 = last
)
```)

#recipe("Skip comment lines", ("rows",), ```typ
#booktabs-csv(
  read("comments.csv"),
  skip: 2,
  cols: (1, 2, 4),
)
```)

#recipe("Tabs or unusual delimiters", ("delimiter",), ```typ
#booktabs-csv(read("grades.tsv"), delimiter: "\t")
#booktabs-csv(read("materials.txt"), delimiter: "\"")
```)

#recipe("Rules between groups, bold column", ("group-rules", "bold-cols"), ```typ
#booktabs-csv(
  read("measurements.csv"),
  midrule-on-change: 1,  // or midrule-after: (3, 5)
  bold-cols: (2,),
)
```)

#recipe("Formulas in the file", ("formulas",), ```typ
#booktabs-csv(read("formulas.csv"), columns: "lcr")
```)

#recipe("Own functions in cells, raw columns", ("formulas",), ```typ
#let ok = text(green.darken(30%))[passed]
#booktabs-csv(
  "Test,Result,Code\nA,#ok,*x*\nB,#ok,$y$",
  scope: (ok: ok),
  plain-cols: (3,),
)
```)

#recipe("Conditional formatting", ("read-table", "rowcolor"), ```typ
#let rows = parse-csv(read("degrees.csv"))
#let mark(r) = {
  let v = float(r.at(3).replace(",", "."))
  let c = if v > 11 { green } else { red }
  (r.at(1), table.cell(fill: c.lighten(70%), r.at(3)))
}
#booktabs(
  columns: "lr",
  toprule(), [Subject], [Income (€)], midrule(),
  ..rows.slice(1).map(mark).flatten(),
  bottomrule(),
)
```)

= Excel files <excel-recipes>

#recipe("Sheet by name, two decimals, decimal comma", ("sheets",), ```typ
#let file = read("degrees.xlsx", encoding: none)
Sheets: #xlsx-sheets(file).join(", ")
#booktabs-xlsx(
  file,
  sheet: "Data",
  cols: (2, 3, 4),
  decimals: ((4, 2),),  // file column 4
  decimal-comma: true,
)
```)

#recipe("Scientific notation", ("sheets",), ```typ
#booktabs-xlsx(
  read("degrees.xlsx", encoding: none),
  cols: (2, 4),
  scientific: ((4, 2),),
)
```)

#recipe("Keep colors and fonts from Excel", ("rexllent",), ```typ
#booktabs-xlsx(
  read("degrees-styled.xlsx", encoding: none),
  backend: "rexllent",
  style: true,
  cols: (2, 3, 4),
)
```)

#recipe("Rows of a sheet in your own table", ("more-excel",), ```typ
#let z = read-xlsx(
  read("degrees.xlsx", encoding: none),
  cols: (2, 5), rows: (1, 2, 4),
)
#booktabs(
  columns: "ll",
  toprule(), ..z.first(), midrule(),
  ..z.slice(1).flatten(), bottomrule(),
)
```)

= Templates <template-recipes>

#recipe("One template for CSV and Excel", ("templates",), ```typ
#let report = booktabs-template(
  cols: (2, 3, 4),
  align: ("l", "c", "r"),
  header-bold: true,
  row-colors: (("even", luma(240)),),
  decimals: ((4, 2),),  // Excel only
  decimal-comma: true,  // Excel only
)
#booktabs-csv(read("degrees.csv"), template: report)
#booktabs-xlsx(
  read("degrees.xlsx", encoding: none),
  template: report,
)
```)

#recipe("Combine and override", ("combining",), ```typ
#let base = booktabs-template(
  cols: (2, 4), header-bold: true)
#let zebra = booktabs-template(
  row-colors: (("even", luma(235)),))
#booktabs-csv(
  read("degrees.csv"),
  template: (base, zebra),
  header-bold: false,  // the call wins
)
```)

#recipe("Group heading and computed total", ("head-foot",), ```typ
#let total = booktabs-template(
  cols: (2, 3),
  head-before: (
    multicolumn(2, "c")[*Degree programs*],
    cmidrule(1, 2, trim: "lr"),
  ),
  foot: (rows, text) => (
    midrule(),
    [*Total*],
    [*#text.map(r => int(r.at(1))).sum()*],
  ),
)
#booktabs-csv(read("degrees.csv"), template: total)
```)

#recipe("Replace the header, add units", ("head-foot",), ```typ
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

= Captions and page breaks

#recipe("Caption and reference", ("captions",), ```typ
#figure(
  booktabs-csv(read("degrees-comma.csv")),
  caption: [Duration and income],
) <tab-income>

See @tab-income.
```)

#recipe("Long tables", ("captions", "parameters"), ```typ
// At the start of the document: tables in
// figures may break across pages.
#show: breakable-tables

// Repeat one header row on every page
// (booktabs-csv and booktabs-xlsx: automatic).
#booktabs(
  columns: "lr", header-rows: 1,
  toprule(), [Key], [Value], midrule(),
  [a], [1], bottomrule(),
)
```)

#recipe("Smaller font", ("captions",), ```typ
#[
  #show table: set text(size: 8pt)
  #booktabs-csv(read("degrees-comma.csv"))
]
```)

= Command overview with LaTeX equivalents <overview>

The LaTeX column names the equivalent from `booktabs` or a common additional package
(`array`, `colortbl`, `xcolor`, `makecell`, `csvsimple`, `pgfplotstable`, `longtable`).
An empty field means that there is no direct counterpart. The last column links to the
manual; exact signatures are in #manual("reference").

#let command-table(..rows) = {
  set text(size: 9pt)
  booktabs(
    columns: "@{}p{4.7cm}p{4.4cm}Xp{2.2cm}@{}",
    header-rows: 1,
    default-add-space: 2pt,
    toprule(),
    [fearless-booktabs], [LaTeX], [Meaning], [Manual],
    midrule(),
    ..rows.pos().map(((command, latex, meaning, sections)) => (
      command, latex, meaning, manual(..sections), addlinespace(),
    )).flatten().slice(0, -1),
    bottomrule(),
  )
}

== Table structure and rules

#command-table(
  ([`booktabs(columns: "@{}lrr@{}", ..)`], [`\begin{tabular}{@{}lrr@{}}` \ `\end{tabular}`], [table with column specification], ("column-spec", "quick-start",)),
  ([`toprule()`], [`\toprule`], [heavy rule at the top], ("full-rules",)),
  ([`midrule()`], [`\midrule`], [light rule across the full width], ("full-rules",)),
  ([`bottomrule()`], [`\bottomrule`], [heavy rule at the bottom], ("full-rules",)),
  ([`toprule(3pt)` \ `midrule(1pt)`], [`\toprule[3pt]` \ `\midrule[1pt]`], [width of a single rule], ("full-rules",)),
  ([`cmidrule(2, 3, trim: "lr")` \ `cmidrule("2-3")`], [`\cmidrule(lr){2-3}`], [partial rule over columns 2 to 3, trimmed at the sides], ("cmidrule",)),
  ([`morecmidrules()`], [`\morecmidrules`], [new row of partial rules], ("cmidrule",)),
  ([`addlinespace(2pt)`], [`\addlinespace[2pt]`], [additional vertical space], ("addlinespace",)),
  ([`specialrule(1pt, 2pt, 3pt)`], [`\specialrule{1pt}{2pt}{3pt}`], [rule with exactly specified spacing], ("addlinespace",)),
  ([`midrule()` \ `midrule()`], [`\midrule\midrule`], [double rule (two rules in a row)], ("double-rules",)),
  ([`endrow()`], [`\\`], [end a row early], ("multicolumn", "quick-start",)),
  ([`multicolumn(2, "c")[Text]`], [`\multicolumn{2}{c}{Text}`], [cell spanning several columns], ("multicolumn",)),
  ([_not available on purpose_], [`\hline, \cline, |`], [no vertical rules, no mixed forms], ("limits",)),
)

== Alignment

#command-table(
  ([`columns: "lcr"`], [`{lcr}`], [columns left, centered, right], ("column-spec", "alignment",)),
  ([`p{3cm}` \ `m{3cm}` \ `b{3cm}`], [`p{3cm}` \ `m{3cm}` \ `b{3cm}`], [column of fixed width, top, middle, bottom (array package)], ("column-spec", "valign",)),
  ([`pc{3cm}`], [`>{\centering\arraybackslash}p{3cm}`], [fixed width with alignment (also `pl`, `pr`, `pj`)], ("column-spec", "alignment",)),
  ([`X`, `X{c}`], [`X` (tabularx)], [column filling the remaining width], ("column-spec",)),
  ([`cellalign("c")[Text]`], [`\multicolumn{1}{c}{Text}`], [align a single cell], ("cellalign",)),
  ([`align: ("l", "c", "r")`], [], [alignment per column via parameter], ("align-param",)),
  ([`row-aligns: ((1, "c"),)`], [], [alignment of individual rows], ("row-aligns",)),
  ([`valign: "horizon"` \ `cellvalign("horizon")[..]` \ `row-valigns: (..)`], [`\makecell[c]{a\\b}` \ `m{3cm}`], [vertically centered (Typst: align: horizon), per column, cell or row], ("valign",)),
)

== Colors and bold

#command-table(
  ([`rule-color: gray`], [`\arrayrulecolor{gray}`], [rule color (colortbl)], ("precedence",)),
  ([`rowcolor(luma(240))`], [`\rowcolor{gray!10}`], [color a single row (colortbl)], ("rowcolor",)),
  ([`row-colors: (("even", luma(240)),)`], [`\rowcolors{2}{gray!10}{white}`], [rows by number, even/odd or function (xcolor)], ("row-colors",)),
  ([`col-colors: ((2, blue.lighten(80%)),)`], [`\columncolor{blue!10}`], [color columns (colortbl)], ("row-colors",)),
  ([`table.cell(fill: ..)[Text]`], [`\cellcolor{blue!10}`], [color a single cell (colortbl)], ("rowcolor",)),
  ([`*Text*` \ `strong[Text]`], [`\textbf{..}` \ `\bfseries`], [single cell in bold], ("formulas",)),
  ([`bold-cols: (1,)`], [`>{\bfseries}l`], [bold column(s) (array)], ("bold-cols",)),
  ([`header-bold: true` \ `bold-rows: (-1,)`], [`\textbf{..} in each cell of the row`], [header or any rows in bold], ("bold-rows",)),
)

== Lengths and parameters

#command-table(
  ([`heavy-rule-width`], [`\heavyrulewidth`], [thickness of toprule and bottomrule], ("parameters",)),
  ([`light-rule-width`], [`\lightrulewidth`], [thickness of midrule], ("parameters",)),
  ([`cmidrule-width`], [`\cmidrulewidth`], [thickness of cmidrule], ("parameters",)),
  ([`above-rule-sep` \ `below-rule-sep`], [`\aboverulesep` \ `\belowrulesep`], [space above and below a rule], ("parameters", "spacing",)),
  ([`above-top-sep` \ `below-bottom-sep`], [`\abovetopsep` \ `\belowbottomsep`], [space above toprule, below bottomrule], ("parameters",)),
  ([`cmidrule-sep` \ `cmidrule-kern`], [`\cmidrulesep` \ `\cmidrulekern`], [space between cmidrule rows, default trim], ("parameters", "cmidrule",)),
  ([`double-rule-sep`], [`\doublerulesep`], [space between two consecutive rules], ("parameters", "double-rules",)),
  ([`default-add-space`], [`\defaultaddspace`], [default height of addlinespace], ("parameters",)),
  ([`colsep`], [`\tabcolsep`], [space left and right in every cell], ("parameters",)),
  ([`row-padding`], [`\arraystretch`], [space above and below cell text], ("parameters",)),
  ([`trim-outer: true` \ `"@{}lr@{}"`], [`@{}`], [no padding at the table edge], ("column-spec", "parameters",)),
  ([`header-rows: 1`], [`\endhead (longtable)`], [repeat header rows at page breaks], ("captions",)),
  ([`booktabs.with(..)`], [], [create your own presets], ("parameters",)),
)

== Reading data (CSV)

#command-table(
  ([`booktabs-csv(read("data.csv"))`], [`\csvautobooktabular{data.csv}` \ `(csvsimple)`], [complete table from CSV text], ("csv", "data",)),
  ([`read-table(read("data.csv"))`], [`\pgfplotstableread{data.csv}` \ `(pgfplotstable)`], [read rows as content, process further yourself], ("read-table",)),
  ([`parse-csv(text)`], [`\csvreader`], [split CSV text into rows and cells (plain text)], ("data", "csv",)),
  ([`delimiter: ";"` \ `quote: "\""`], [`separator=semicolon` \ `col sep=semicolon`], [delimiter and quotation mark], ("delimiter",)),
  ([`cols: (2, 3)` \ `cols: (-1, 1)`], [`columns={a,b}`], [select columns by number, also reorder], ("cols",)),
  ([`rows: (..)` \ `skip: 2`], [], [select rows or skip rows at the start], ("rows",)),
  ([`header: 0` \ `header: 2`], [`no head`], [number of header rows], ("rows",)),
  ([`parse: false` \ `plain-cols: (1,)` \ `scope: (..)`], [], [cells as plain text instead of Typst markup; formulas and own functions], ("formulas",)),
  ([`midrule-after: (3, 5)` \ `midrule-on-change: 1`], [`\midrule after certain rows (by hand)`], [rules between groups of rows while reading], ("group-rules",)),
  ([`columns: auto`], [], [number columns right, others left], ("csv",)),
)

== Reading data (Excel)

#command-table(
  ([`booktabs-xlsx(read("x.xlsx", encoding: none), sheet: "Data")`], [], [complete table from an Excel sheet (no LaTeX counterpart; export to CSV there first)], ("excel",)),
  ([`read-xlsx(..)`], [], [read a sheet as rows of content], ("excel", "sheets",)),
  ([`xlsx-sheets(data)`], [], [names of all sheets], ("sheets",)),
  ([`backend: "spreet"` \ `backend: "rexllent"`], [], [choose the reader (raw values or formats/colors)], ("excel", "rexllent",)),
  ([`formatted: true` \ `style: true`], [], [number formats and fill, alignment, font from Excel (rexllent)], ("rexllent",)),
  ([`sheet: "Name"` \ `sheet: 2`], [], [sheet by name or number], ("sheets",)),
  ([`decimals: ((4, 2),)` \ `decimal-comma: true`], [`fixed, precision=2 (pgfplotstable)`], [decimal places and decimal comma], ("sheets", "more-excel",)),
  ([`scientific: ((4, 2),)`], [`sci, precision=2 (pgfplotstable)`], [scientific notation `2,10E+03`], ("sheets", "more-excel",)),
)

== Head, foot and templates

#command-table(
  ([`head-before: (..)`], [], [elements between toprule and header row (e.g. group heading)], ("head-foot",)),
  ([`head: (..)` \ `head: (rows, text) => (..)`], [], [replace or compute the header], ("head-foot",)),
  ([`foot: (..)`], [], [footer such as a total, before bottomrule], ("head-foot",)),
  ([`booktabs-template(..)`], [`\pgfplotstableset{..}` \ `\newcommand`], [define a template (alignment, colors, header, rules, reading options)], ("templates",)),
  ([`template: report` \ `template: (base, zebra)`], [], [apply a template, also combine several], ("templates", "combining",)),
  ([`table-args: (..)`], [], [further arguments for Typst's table], ("templates",)),
)

== Captions and references

#command-table(
  ([`figure(kind: table, caption: [..], ..)`], [`\begin{table}...\end{table}` \ `\caption{..}`], [table with caption], ("captions",)),
  ([`figure(..) <tab:x>` \ `@tab:x`], [`\label{tab:x}` \ `\ref{tab:x}`], [label directly after the figure, reference with `@`], ("captions",)),
  ([`show table.cell: set text(size: 9pt)`], [`\small` \ `\footnotesize`], [change the font size of the table], ("captions",)),
  ([`#show: breakable-tables`], [`longtable`], [tables inside `figure` may break at the end of the page], ("captions",)),
)
