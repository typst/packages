# Tysty API Reference Manual

[简体中文](README.api.zh_cn.md)

- **Package**: `@preview/tysty:0.2.0`
- **Typst**: `>= 0.15.0`
- **Import**: `#import "@preview/tysty:0.2.0": *`

Each parameter example is a separate source file. HTML/bundle examples require the indicated export target. File-path examples require the referenced file only when it is read or rendered. Public members only; names beginning with `_` are internal.

## Export commands

```sh
typst compile manual.typ manual.pdf
typst compile --features html manual.typ manual.html
typst compile --features html,bundle --format bundle manual.typ output
```

## Member index

- [`mksheet`](#mksheet)
- [`table`](#table)
- [`std.table`](#std-table)
- [`task`](#task)
- [`todo`](#todo)
- [`wip`](#wip)
- [`waiting`](#waiting)
- [`done`](#done)
- [`failed`](#failed)
- [`deferred`](#deferred)
- [`cancelled`](#cancelled)
- [`restart`](#restart)
- [`repeated`](#repeated)
- [`summary`](#summary)
- [`todo-list`](#todo-list)
- [`todos`](#todos)
- [`checkbox`](#checkbox)
- [`mkagenda`](#mkagenda)
- [`mkcalendar`](#mkcalendar)
- [`mktimeline`](#mktimeline)
- [`flatten`](#flatten)
- [`walk-list`](#walk-list)
- [`documents`](#documents)
- [`meta`](#meta)
- [`entry`](#entry)
- [`chrome`](#chrome)
- [`doc-heading`](#doc-heading)
- [`set-base`](#set-base)
- [`embed`](#embed)
- [`pdf.embed`](#pdfembed)
- [`html.embed`](#htmlembed)
- [`ssg.embed`](#ssgembed)
- [`num`](#num)
- [`mkdoc`](#mkdoc)
- [`pdf.mkdoc`](#pdfmkdoc)
- [`html.mkdoc`](#htmlmkdoc)
- [`mkcover`](#mkcover)
- [`pdf.mkcover`](#pdfmkcover)
- [`html.mkcover`](#htmlmkcover)
- [`mkoutline`](#mkoutline)
- [`render-children`](#render-children)
- [`render-tags`](#render-tags)
- [`mkindex`](#mkindex)
- [`lookup`](#lookup)
- [`indexers`](#indexers)
- [`index.lookup`](#indexlookup)
- [`backlinks`](#backlinks)
- [`backlinkref`](#backlinkref)
- [`author.new`](#authornew)
- [`author.update`](#authorupdate)
- [`author.with`](#authorwith)
- [`record.compare`](#recordcompare)
- [`record.fields`](#recordfields)
- [`img.path`](#imgpath)
- [`img.data`](#imgdata)
- [`img.null`](#imgnull)
- [`category.journal`](#categoryjournal)
- [`category.conference`](#categoryconference)
- [`category.book`](#categorybook)
- [`category.bookChapter`](#categorybookchapter)
- [`category.thesis`](#categorythesis)
- [`category.report`](#categoryreport)
- [`category.preprint`](#categorypreprint)
- [`category.blogPost`](#categoryblogpost)
- [`category.null`](#categorynull)
- [`img.new`](#imgnew)
- [`img.with`](#imgwith)
- [`img.compare`](#imgcompare)
- [`img instance`](#imginstance)
- [`category.new`](#categorynew)
- [`category.with`](#categorywith)
- [`category.compare`](#categorycompare)
- [`category instance`](#categoryinstance)
- [`tag.register`](#tagregister)
- [`tag.sub`](#tagsub)
- [`tag.get-doc`](#tagget-doc)
- [`tag data`](#tagdata)
- [`tag.new / tag.update / tag.with`](#tagnew--tagupdate--tagwith)
- [`current.get`](#currentget)
- [`current.final`](#currentfinal)
- [`current.at`](#currentat)
- [`current.update`](#currentupdate)
- [`current.enter`](#currententer)
- [`current.leave`](#currentleave)
- [`pdf.chrome`](#pdfchrome)
- [`html.chrome`](#htmlchrome)
- [`html.bundle`](#htmlbundle)
- [`html.page`](#htmlpage)
- [`html.stylesheet`](#htmlstylesheet)
- [`html.stylesheet.get`](#htmlstylesheetget)
- [`html.stylesheet.final`](#htmlstylesheetfinal)
- [`html.stylesheet.at`](#htmlstylesheetat)
- [`html.stylesheet.update`](#htmlstylesheetupdate)
- [`ssg.route`](#ssgroute)
- [`ssg.mkoutline`](#ssgmkoutline)
- [`ssg.ref`](#ssgref)
- [`ssg.mkdoc`](#ssgmkdoc)
- [`ssg.is-bundle-output`](#ssgis-bundle-output)
- [`ssg.entities`](#ssgentities)
- [`html.entities`](#htmlentities)
- [`pdf.entities`](#pdfentities)

## Inherited namespace members

| Member | Parameters, return value, examples |
| --- | --- |
| `pdf.mkindex / html.mkindex` | [`mkindex`](#mkindex) |
| `pdf.doc-heading / html.doc-heading` | [`doc-heading`](#doc-heading) |
| `pdf.lookup / html.lookup` | [`lookup`](#lookup) |
| `pdf.render-children / html.render-children` | [`render-children`](#render-children) |
| `pdf.render-tags / html.render-tags` | [`render-tags`](#render-tags) |

These members share the referenced signature and examples; replace the unqualified function name with the namespace member. In HTML code, use `std.html` to access Typst built-ins when the package namespace shadows `html`.

<a id="mksheet"></a>

## `mksheet`

```text
mksheet(columns: auto, headers: auto, formulas: auto, scope: (:), format-value: default, ..entries)
```

### Input

| Name | Type | Default |
| --- | --- | --- |
| `columns` | `int / array / auto` | `auto` |
| `headers` | `array<str> / auto` | `auto` |
| `formulas` | `array<str> / auto` | `auto` |
| `scope` | `dictionary` | `(:)` |
| `format-value` | `function` | Default formatter |
| `..entries` | Positional cells | `()` |

#### `columns`

Column count or track array. `auto` uses the header count, or one column without headers. Set native `table` columns separately.

```typst
#import "@preview/tysty:0.2.0": *
#std.table(columns: 2, ..mksheet(columns: 2, 1, 2, 3, 4))
```

#### `headers`

Unique column names, displayed as the first row. `auto` omits headers.

```typst
#import "@preview/tysty:0.2.0": *
#std.table(columns: 2, ..mksheet(headers: ("a", "b"), 10, 20))
```

#### `formulas`

Column expressions; `auto` means none. Requires `headers` and `auto` in every target-column cell. Use `@column` for both the assignment target and same-row references; names match `[A-Za-z_][A-Za-z_0-9]*` and are case-sensitive. The right side is a Typst code expression supporting native functions, conditions and local variables. References inside strings, raw literals and comments are ignored. Arithmetic and division follow Typst semantics. The `c` column below produces `6` and `20`.

```typst
#import "@preview/tysty:0.2.0": *
#std.table(
  columns: 3,
  ..mksheet(
    headers: ("a", "b", "c"),
    formulas: ("@c = @a * @b",),
    2, 3, auto,
    4, 5, auto,
  ),
)
```

#### `scope`

Provides custom functions or other variables to formulas. `@` column references are separate from same-named scope variables. `_tysty-columns` is reserved.

```typst
#import "@preview/tysty:0.2.0": *
#std.table(
  columns: 2,
  ..mksheet(
    headers: ("a", "b"),
    formulas: ("@b = boost(calc.max(@a, 10))",),
    scope: (boost: x => x * 2),
    3, auto,
  ),
)
```

#### `format-value`

Receives a computed value and returns display content; `.payload` holds its value. Applies to data, not headers. The default displays text, values, or `#ERROR(code)`.

```typst
#import "@preview/tysty:0.2.0": *
#std.table(
  columns: 1,
  ..mksheet(format-value: value => [*#str(value.payload)*], 10, 20),
)
```

#### `..entries`

Enter cells row by row, with one entry per column. Accepts content, strings, integers, floats, decimals, and booleans; use `decimal("1.5")` for decimals. Pass styling options to native `table`.

For custom formulas, use `(deps: ((x, y), ...), fun: args => ...)` to reference any data row. Coordinates are zero-based and exclude headers. `args` follows dependency order; read values through `.payload` and return the result directly. Use `((0, 0),)` for one dependency and `()` for none. The total below is `30`.

```typst
#import "@preview/tysty:0.2.0": *
#std.table(
  columns: 2,
  ..mksheet(
    columns: 2,
    10, 20,
    [Total], (
      deps: ((0, 0), (1, 0)),
      fun: args => args.at(0).payload + args.at(1).payload,
    ),
  ),
)
```

### Output

Returns an array with headers first and evaluated data in row order. Elements are `content` by default. A custom `format-value` determines the data element type. Return `content` from the formatter when spreading the array into `std.table`.

Mismatched headers and column counts, incomplete rows, duplicate or unknown columns, invalid formulas, missing or cyclic dependencies, and `auto` without a column formula produce compilation errors.

<a id="table"></a>

## `table`

```text
table(columns: 1, headers: auto, formulas: auto, scope: (:), ..entities)
```

### Input

Import Tysty's `table` before using the examples below.

```typst
#import "@preview/tysty:0.2.0": table
#table([Name])
```

| Parameter | Type and default | Usage | Example |
| --- | --- | --- | --- |
| `columns` | Positive integer or nonempty array of track sizes, defaults to `1` | An integer sets the column count and sizes columns to their content. An array gives each column a size such as `auto`, a relative length such as `20%`, or a share of the remaining space such as `1fr`. The count must match any supplied headers. | `#table(columns: (auto, 1fr), [Name], [Ada])` |
| `headers` | Array of strings or `auto`, defaults to `auto` | Unique column names displayed in order in the first row. `auto` and `()` omit the header row. | `#table(columns: 2, headers: ("item", "qty"), "Pen", 3)` |
| `formulas` | Array of strings or `auto`, defaults to `auto` | Use `@target = Typst expression` once per computed column and put `auto` in every data cell of that column. `@name` refers to a column in the same data row. Names are case-sensitive and match `[A-Za-z_][A-Za-z_0-9]*`. Requires nonempty `headers`. `auto` and `()` omit column formulas. | `#table(columns: 2, headers: ("qty", "total"), formulas: ("@total = @qty * 5",), 3, auto)` → data row `3, 15` |
| `scope` | Dictionary, defaults to `(:)` | Variables and functions available by name in column formulas. The key `_tysty-columns` is reserved. | `#table(columns: 2, headers: ("qty", "total"), formulas: ("@total = price(@qty)",), scope: (price: n => n * 5), 3, auto)` → data row `3, 15` |
| `..entities` | Positional and named arguments, both empty by default | Supply positional cells in row order and fill each row. Cells accept content, strings, integers, floats, decimals, booleans, `auto` for a column formula, and [individual cell formulas](#mksheet). Other named arguments go to [`std.table`](#std-table). | `#table(columns: 2, inset: 6pt, ..([Pen], 3, [Pencil], 5))` |

`columns` defaults to one column. Use `std.table` with [`mksheet`](#mksheet) to infer the calculation width from headers, use `format-value`, or add semantic headers and cell spans. Set the native column count to match and spread the resulting array into the native table.

### Output

Returns `content` with an ordinary first row for supplied headers, followed by evaluated data in input order. Incomplete rows, duplicate or unknown column names, invalid formulas, and missing or cyclic dependencies produce compilation errors.

<a id="std-table"></a>

## `std.table`

### Input

Use these examples directly with Typst. All named arguments except `columns` can also be passed to Tysty's `table`.

`columns`, `rows`, and the three gutter options accept `auto`, a nonnegative integer, a relative length, an `fr` share, or an array of track sizes. An integer gives that many `auto` tracks and a single size acts as a one-item array. Extra rows or gutters reuse the final size. For `inset`, `align`, `fill`, and `stroke`, arrays apply by column and functions `(x, y) => ...` apply by cell. Coordinates are zero-based and count the header row.

| Parameter | Default | Usage | Example |
| --- | --- | --- | --- |
| `columns` | `()` (one column) | Column count or widths. | `#std.table(columns: (auto, 1fr), [A], [B])` |
| `rows` | `()` (content-sized) | Row heights. | `#std.table(rows: (24pt, auto), [A], [B])` |
| `gutter` | `()` (no gap) | Sets both row gaps and column gaps. | `#std.table(columns: 2, gutter: 4pt, [A], [B], [C], [D])` |
| `column-gutter` | `()` (no gap) | Column gaps. Overrides `gutter` for columns. | `#std.table(columns: 2, column-gutter: 8pt, [A], [B])` |
| `row-gutter` | `()` (no gap) | Row gaps. Overrides `gutter` for rows. | `#std.table(row-gutter: 8pt, [A], [B])` |
| `inset` | `5pt` | Cell padding. Use a relative length for all sides, a dictionary with `x`, `y`, or individual sides, an array, or a function. | `#std.table(inset: (x: 8pt, y: 3pt), [A])` |
| `align` | `auto` | Cell content alignment. Use `auto` to inherit the outer alignment, or supply an alignment, array, or function. | `#std.table(columns: 2, align: (left, right + horizon), [Name], [3])` |
| `fill` | `none` | Cell background. Use a color, gradient, tiling, array, function, or `none` for transparency. | `#std.table(fill: (x, y) => if calc.even(y) { luma(235) }, [A], [B])` |
| `stroke` | `1pt + black` | Cell border. Use a length, color, gradient, tiling, stroke, dictionary by side, array, or function. Use `none` to remove borders. | `#std.table(stroke: (bottom: 0.5pt + gray), [A], [B])` |
| `..content` | No positional arguments | Supply cells in row order. Use `std.table.cell` for positioning, spans and per-cell styles, `std.table.header` and `std.table.footer` to mark headers and footers, and `std.table.hline` or `std.table.vline` for explicit rules. | `#std.table(columns: 2, std.table.header([Name], [Qty]), [Pen], [3])` |

[Typst table parameters and child elements](https://typst.app/docs/reference/model/table/) · [Track sizing and gaps](https://typst.app/docs/reference/layout/grid/#sizing-the-tracks)

Use `mksheet` to evaluate cells and put the resulting headers in a repeating native header.

```typst
#import "@preview/tysty:0.2.0": mksheet
#let cells = mksheet(
  headers: ("qty", "total"),
  formulas: ("@total = @qty * 5",),
  3, auto,
)
#std.table(
  columns: (auto, 1fr),
  std.table.header(repeat: true, ..cells.slice(0, 2)),
  ..cells.slice(2),
)
```

### Output

Returns `content`. The example displays columns headed `qty` and `total` and a data row of `3, 15`. The header repeats across pages.

<a id="task"></a>

## `task`

```text
task(label, supplied, ..status, priority: 0, deps: auto, title)
```

### Input

| Name | Type | Default |
| --- | --- | --- |
| `label` | `label` | Required |
| `title` | `content` | Required |
| `supplied` | `declaration` | Required |
| `..status` | `arguments` | `()` |
| `priority` | `int` | `0` |
| `deps` | `array<label> / auto` | `auto` |

#### `label`

The Typst label attached to the task title. Use it to identify the task in
`deps` and calendar selections, or to link to the task from elsewhere in the
document. For a task labeled `<draft>`:

```typst
#link(<draft>)[Draft release notes]
```

#### `title`

Content shown in the document, calendar and timeline.

#### `supplied`

First state, repeated or summary declaration.

#### `..status`

Subsequent states in chronological order.

#### `priority`

Task priority value.

#### `deps`

Prerequisite task labels; auto means none.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list
- #task(<design>, todo(d(1), d(2), d(8)), wip(d(3)), done(d(5)), [Design])
- #task(<build>, todo(d(1), d(6), d(12)), priority: 1, deps: (<design>,), [Build]) — implementation
```

### Output

Returns the displayed task title as `content` and registers the task with its label and state history. The last declaration supplies the current state. A transition that lacks required fields raises an error.

<a id="todo"></a>

## `todo`

```text
todo(opened, scheduled, deadline)
```

Creates a plan.

**Returns**: declaration.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `opened` | `datetime` | Required |
| `scheduled` | `datetime` | Required |
| `deadline` | `datetime` | Required |

#### `opened`

Creation time.

#### `scheduled`

Scheduled start.

#### `deadline`

Deadline.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list
- #task(<example>, todo(d(1), d(2), d(10)), [Example])
```

<a id="wip"></a>

## `wip`

```text
wip(started)
```

Records work starting, retaining the opening time and deadline.

**Returns**: declaration.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `started` | `datetime` | Required |

#### `started`

Actual start time.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list
- #task(<example>, todo(d(1), d(2), d(10)), wip(d(3)), [Example])
```

<a id="waiting"></a>

## `waiting`

```text
waiting(suspended, reason)
```

Records a pause while waiting.

**Returns**: declaration.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `suspended` | `datetime` | Required |
| `reason` | `str` | Required |

#### `suspended`

Suspension time.

#### `reason`

Reason for waiting.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list
- #task(<example>, todo(d(1), d(2), d(10)), wip(d(3)), waiting(d(4), "Review"), [Example])
```

<a id="done"></a>

## `done`

```text
done(closed)
```

Records completion; elapsed time is closed minus started.

**Returns**: declaration.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `closed` | `datetime` | Required |

#### `closed`

Completion time.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list
- #task(<example>, todo(d(1), d(2), d(10)), wip(d(3)), done(d(5)), [Example])
```

<a id="failed"></a>

## `failed`

```text
failed(closed, reason)
```

Records failure or abandonment after work started.

**Returns**: declaration.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `closed` | `datetime` | Required |
| `reason` | `str` | Required |

#### `closed`

Closing time.

#### `reason`

Reason for failure.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list
- #task(<example>, todo(d(1), d(2), d(10)), wip(d(3)), failed(d(5), "Unavailable"), [Example])
```

<a id="deferred"></a>

## `deferred`

```text
deferred(deadline, deferred, reason)
```

Updates the deadline and records when and why the task was deferred.

**Returns**: declaration.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `deadline` | `datetime` | Required |
| `deferred` | `datetime` | Required |
| `reason` | `str` | Required |

#### `deadline`

New deadline.

#### `deferred`

Time of deferral.

#### `reason`

Reason for deferral.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list
- #task(<example>, todo(d(1), d(2), d(10)), wip(d(3)), deferred(d(20), d(4), "Later"), [Example])
```

<a id="cancelled"></a>

## `cancelled`

```text
cancelled(closed, reason)
```

Records cancellation before work starts.

**Returns**: declaration.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `closed` | `datetime` | Required |
| `reason` | `str` | Required |

#### `closed`

Cancellation time.

#### `reason`

Reason for cancellation.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list
- #task(<example>, todo(d(1), d(2), d(10)), cancelled(d(2), "Not needed"), [Example])
```

<a id="restart"></a>

## `restart`

```text
restart(opened, reason)
```

Records reopening. A subsequent todo can establish a new plan before wip.

**Returns**: declaration.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `opened` | `datetime` | Required |
| `reason` | `str` | Required |

#### `opened`

Reopening time.

#### `reason`

Reason for reopening.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list
- #task(<example>, todo(d(1), d(2), d(10)), wip(d(3)), failed(d(4), "Stopped"), restart(d(6), "Retry"), [Example])
```

<a id="repeated"></a>

## `repeated`

```text
repeated(start, period, times, freq)
```

Defines a recurring task every freq days. period is the duration of each occurrence; calendar and timeline display occurrence points.

**Returns**: declaration.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `start` | `datetime` | Required |
| `period` | `duration` | Required |
| `times` | `int` | Required |
| `freq` | `int` | Required |

#### `start`

First occurrence.

#### `period`

Duration of each occurrence.

#### `times`

Occurrence count; 0 means unlimited.

#### `freq`

Positive number of days between occurrences.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list
- #task(<review>, repeated(d(1), duration(hours: 1), 0, 7), [Review])
```

<a id="summary"></a>

## `summary`

```text
summary(format)
```

Defines a descendant-list summary task. The counting rule includes normal tasks, with only done counted as complete; repeated and summary tasks are excluded.

Use `#show list: todo-list` to display the summary. The parent below displays `1/2 (50%)`.

**Returns**: declaration.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `format` | `str` | Required |

#### `format`

Supports {done}, {total}, {percent}; an empty group yields 0, 0, —.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list
- #task(<project>, summary("{done}/{total} ({percent})"), [Project])
  - #task(<a>, todo(d(1), d(2), d(10)), wip(d(3)), done(d(4)), [Done])
  - #task(<b>, todo(d(1), d(2), d(10)), [Pending])
```

<a id="todo-list"></a>

## `todo-list`

```text
todo-list(body, names: (:))
```

A list show rule displaying current task states or summaries before task text. Ordinary list items remain unchanged.

**Returns**: content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |
| `names` | `dictionary` | `(:)` |

#### `body`

List supplied by show list.

#### `names`

Display names for todo, wip, waiting, done, failed, deferred, cancelled, restart and repeated; values are str or content. Unspecified names use uppercase English.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list.with(names: (todo: "Planned", wip: [*Active*]))
- Plain item
- #task(<work>, todo(d(1), d(2), d(10)), wip(d(3)), [Work])
```

<a id="todos"></a>

## `todos`

```text
todos()
```

**Returns**: an array of task records in `context`.

| Field | Type | Meaning |
| --- | --- | --- |
| `label` | `label` | Task identifier. |
| `title` | `content` | Task title. |
| `priority` | `int` | Task priority. |
| `deps` | array of labels | Prerequisite tasks. |
| `kind` | enum record | Task type and its data, read through `kind.variant` and `kind.payload`. |
| `loc` | `location` | Location of the task declaration. |

| `kind.variant` | Fields in `kind.payload` |
| --- | --- |
| `"normal"` | `status`: current status enum; `history`: array of earlier status enums in declaration order. |
| `"repeated"` | `start`: first occurrence (`datetime`); `period`: scheduled duration (`duration`); `times`: number of occurrences (`int`, `0` repeats indefinitely); `freq`: days between occurrences (`int`). |
| `"summary"` | `format`: summary format (`str`). |

Read a normal task's state name through `kind.payload.status.variant` and its
fields through `kind.payload.status.payload`. Each history entry has the same
shape. The date and time fields below are `datetime`, and `reason` is `str`.

| Status variant | Payload fields |
| --- | --- |
| `"todo"` | `opened`, `scheduled`, `deadline` |
| `"wip"` | `opened`, `started`, `deadline` |
| `"waiting"` | `opened`, `started`, `suspended`, `deadline`, `reason` |
| `"done"` | `opened`, `started`, `closed` |
| `"failed"` | `opened`, `started`, `closed`, `deadline`, `reason` |
| `"deferred"` | `opened`, `started`, `deferred`, `deadline`, `reason` |
| `"cancelled"` | `opened`, `closed`, `reason` |
| `"restart"` | `opened`, `reason` |

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#task(<work>, todo(d(1), d(2), d(10)), [Work])
#context {
  let selected = todos().filter(item => item.label == <work>)
  let item = selected.first()
  if item.kind.variant == "normal" {
    let status = item.kind.payload.status
    [#item.title (#status.variant)]
  }
}
```

<a id="flatten"></a>

## `flatten`

```text
flatten(items)
```

Flattens nested arrays at any depth, preserving non-array values and their order. Empty arrays contribute no elements.

**Returns**: array.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `items` | `array` | Required |

#### `items`

Array to flatten.

```typst
#import "@preview/tysty:0.2.0": *
#assert(flatten((1, (2, (3,)), (), 4)) == (1, 2, 3, 4))
```

<a id="walk-list"></a>

## `walk-list`

```text
walk-list(body, visit)
```

Recursively transforms bullet lists, visiting parents before children and returning content with its nested structure.

**Returns**: content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |
| `visit` | `function` | Required |

#### `body`

Raw list content or a list received by show list.

#### `visit`

(item, depth) => list.item; outermost depth is 0. Return item to leave it unchanged.

```typst
#import "@preview/tysty:0.2.0": *
#walk-list([
- Parent
  - Child
- Other
], (item, depth) => list.item([#depth: #item.body]))
```

<a id="documents"></a>

## `documents`

```text
documents()
```

**Returns**: an array of document records in document order, in `context`.
The read methods on `current` return the same record shape when a document is set.

| Field | Type | Meaning |
| --- | --- | --- |
| `id` | `str` | Unique document ID. |
| `parent-id` | `str` | Parent document ID. A root records its own ID here. |
| `file-path` | `str` | Source file path or URI. |
| `title` | `content` | Formatted title. |
| `normalized-title` | `str` | Plain-text form of the title. |
| `authors` | array of strings or author records | Authors in the supplied order. |
| `date` | `datetime` | Document date. |
| `lang` | `str` | Language identifier. |
| `version` | `str` | Document version. |
| `doi` | `str` | Digital object identifier. |
| `abstract` | `str` | Abstract. |
| `keywords` | array of strings | Keywords. |
| `license` | `str` | License identifier or text. |
| `description` | `str` | Description. |
| `cover_image` | `img` | Cover image value. |
| `category` | `category` | Document category and its metadata. |
| `tags` | array of tag records | Assigned tags. |
| `tlb` | `dictionary` | Table of extensive fields. User-defined metadata supplied through `meta` or `entry` for use across documents. |

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#context {
  for doc in documents() {
    par[#doc.title (#doc.id)]
  }
}
```

<a id="meta"></a>

## `meta`

```text
meta(id:, title:, authors:, parent-id: auto, file-path: "(no link (uri))", date: datetime.today(), lang: "en_US", version: "0.0.1", doi: "(none)", abstract: "", keywords: (), license: "apache-v2", description: "", cover_image: img.null, category: category.null, tags: (), tlb: (:))
```

Declares metadata and selects the current document. Does not render a heading or register a reference target.

**Returns**: content containing metadata and a state update.

**Errors**: Duplicate document ID; invalid field type; non-author/non-string authors; non-tag tags; non-string keywords.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `id` | `str` | Required |
| `title` | `content` | Required |
| `authors` | `array<str / author>` | Required |
| `parent-id` | `str / auto` | `auto` |
| `file-path` | `str` | `"(no link (uri))"` |
| `date` | `datetime` | `datetime.today()` |
| `lang` | `str` | `"en_US"` |
| `version` | `str` | `"0.0.1"` |
| `doi` | `str` | `"(none)"` |
| `abstract` | `str` | `""` |
| `keywords` | `array<str>` | `()` |
| `license` | `str` | `"apache-v2"` |
| `description` | `str` | `""` |
| `cover_image` | `img` | `img.null` |
| `category` | `category` | `category.null` |
| `tags` | `array<tag>` | `()` |
| `tlb` | `dictionary` | `(:)` |

#### `id`

Unique document ID; also reserves an index label when rendered.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "unique-note", title: [Note], authors: ())
```

#### `title`

Document title. The plain-text normalized-title field is computed automatically.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [*Formatted* title], authors: ())
```

#### `authors`

Author names or author instances. An empty array is valid.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ("Alice", "Bob"))
```

#### `parent-id`

Parent ID. In meta, auto means a root. In entry, omission inherits the current document; explicit auto creates a root.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), parent-id: auto)
```

#### `file-path`

Source path appended to the prefix configured by set-base.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), file-path: "notes/note.typ")
```

#### `date`

Publication date; displayed by the default doc-heading details.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), date: datetime(year: 2026, month: 11, day: 28))
```

#### `lang`

Stored document language; separate from html.chrome.lang.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), lang: "zh_CN")
```

#### `version`

Document version.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), version: "1.2.0")
```

#### `doi`

Document DOI metadata.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), doi: "10.1234/example")
```

#### `abstract`

Abstract; displayed only in cover mode.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), abstract: "A short abstract.")
```

#### `keywords`

Search keywords; PDF covers also set document keywords.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), keywords: ("notes", "research"))
```

#### `license`

License metadata.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), license: "CC-BY-4.0")
```

#### `description`

Description metadata; also used by PDF covers.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), description: "Research notebook")
```

#### `cover_image`

Cover image value. The referenced file is required when the cover renders.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), cover_image: (img.path)("cover.png"))
```

#### `category`

Publication category and its payload.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), category: (category.book)(publisher: "Example", isbn: "9780000000000", edition: "1"))
```

#### `tags`

Directly assigned tags; each array member must be a tag instance.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#meta(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))
```

#### `tlb`

`tlb` stands for **table of extensive fields**. Pass a dictionary of custom metadata for use across documents in the same compilation. To read another document's metadata, find its record by `id` in `documents()` and read `doc.tlb`.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), tlb: (status: "draft", revision: 2))
```

<a id="entry"></a>

## `entry`

```text
entry(..fields, cover: false, content)
```

Declares a document and renders its native heading or cover, body, and reference target. Does not restore the previous current document.

**Returns**: contextual content; a routed page in bundle output.

**Errors**: Same metadata errors as meta. Rendering options such as new-page are not metadata fields.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `id` | `str` | Required |
| `title` | `content` | Required |
| `authors` | `array<str / author>` | Required |
| `parent-id` | `str / auto` | `auto` |
| `file-path` | `str` | `"(no link (uri))"` |
| `date` | `datetime` | `datetime.today()` |
| `lang` | `str` | `"en_US"` |
| `version` | `str` | `"0.0.1"` |
| `doi` | `str` | `"(none)"` |
| `abstract` | `str` | `""` |
| `keywords` | `array<str>` | `()` |
| `license` | `str` | `"apache-v2"` |
| `description` | `str` | `""` |
| `cover_image` | `img` | `img.null` |
| `category` | `category` | `category.null` |
| `tags` | `array<tag>` | `()` |
| `tlb` | `dictionary` | `(:)` |
| `cover` | `bool` | `false` |
| `content` | `content` | Required |

#### `id`

Unique document ID; also reserves an index label when rendered.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "unique-note", title: [Note], authors: ())[]
```

#### `title`

Document title. The plain-text normalized-title field is computed automatically.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [*Formatted* title], authors: ())[]
```

#### `authors`

Author names or author instances. An empty array is valid.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: ("Alice", "Bob"))[]
```

#### `parent-id`

Parent ID. In meta, auto means a root. In entry, omission inherits the current document; explicit auto creates a root.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), parent-id: auto)[]
```

#### `file-path`

Source path appended to the prefix configured by set-base.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), file-path: "notes/note.typ")[]
```

#### `date`

Publication date; displayed by the default doc-heading details.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), date: datetime(year: 2026, month: 11, day: 28))[]
```

#### `lang`

Stored document language; separate from html.chrome.lang.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), lang: "zh_CN")[]
```

#### `version`

Document version.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), version: "1.2.0")[]
```

#### `doi`

Document DOI metadata.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), doi: "10.1234/example")[]
```

#### `abstract`

Abstract; displayed only in cover mode.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), abstract: "A short abstract.")[]
```

#### `keywords`

Search keywords; PDF covers also set document keywords.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), keywords: ("notes", "research"))[]
```

#### `license`

License metadata.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), license: "CC-BY-4.0")[]
```

#### `description`

Description metadata; also used by PDF covers.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), description: "Research notebook")[]
```

#### `cover_image`

Cover image value. The referenced file is required when the cover renders.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), cover_image: (img.path)("cover.png"))[]
```

#### `category`

Publication category and its payload.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), category: (category.book)(publisher: "Example", isbn: "9780000000000", edition: "1"))[]
```

#### `tags`

Directly assigned tags; each array member must be a tag instance.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#entry(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))[]
```

#### `tlb`

`tlb` stands for **table of extensive fields**. Pass a dictionary of custom metadata for use across documents in the same compilation. To read another document's metadata, find its record by `id` in `documents()` and read `doc.tlb`.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), tlb: (status: "draft", revision: 2))[]
```

#### `cover`

Replaces the ordinary title with a cover containing the title, cover image, and abstract; doc-heading supplies authors, date, and tags.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), cover: true, abstract: "Summary")[Body.]
```

#### `content`

Positional document body. Bundle page-producing entries must remain outside another page body.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: ())[Document body.]
```

<a id="chrome"></a>

## `chrome`

```text
chrome(body, css: none, ..options)
```

Selects PDF, single HTML, or bundle page chrome by the output target.

**Returns**: content.

**Example target**: `html`.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |
| `css` | `str / none` | `none` |
| `..options` | `named arguments` | `()` |

#### `body`

Wrapped document content; supplied automatically by a show rule.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: chrome
#entry(id: "note", title: [Note], authors: ())[Body.]
```

#### `css`

A string updates html.stylesheet globally. none leaves the state unchanged. HTML and bundle use its final value.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: chrome.with(css: "body { color: navy; }")
#entry(id: "note", title: [Note], authors: ())[Body.]
```

#### `..options`

Forwarded to the selected renderer. HTML accepts title, lang, and css-href; PDF and bundle accept no extra options.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: chrome.with(title: "Notebook", lang: "zh")
#entry(id: "note", title: [Note], authors: ())[Body.]
```

<a id="doc-heading"></a>

## `doc-heading`

```text
doc-heading(body, details: default-details)
```

Dispatches through render.typ to pdf.doc-heading or html.doc-heading. Adds source links beside document headings and displays authors, date, and tags below, separated by ` · `. Outline entries omit these decorations.

Applies to document headings produced by `entry` or `mkdoc`, including cover headings; ordinary body headings remain undecorated. Details use `8pt` in PDF and `0.8rem` with the bundled HTML stylesheet. Cover titles and their source links are centered together.

**Returns**: content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |
| `details` | `function / none` | authors · date · tags |

#### `body`

Content containing document headings.

```typst
#import "@preview/tysty:0.2.0": *
#show: chrome
#show: doc-heading
#set-base("https://example.com/notes/")
#entry(id: "note", title: [Note], authors: ("Alice",), date: datetime(year: 2026, month: 11, day: 28), file-path: "note.typ")[Body.]
```

#### `details`

Function receiving the document record and returning content below the title; `none` hides that region. PDF and HTML handle layout separately. The default function displays authors, date, and tags, omitting absent authors/tags and their separators.

```typst
#import "@preview/tysty:0.2.0": *
#show: chrome
#show: doc-heading.with(details: doc => [Revision #doc.version])
#entry(id: "note", title: [Note], authors: (), version: "1.2.0")[Body.]
```

Hide details:

```typst
#import "@preview/tysty:0.2.0": *
#show: chrome
#show: doc-heading.with(details: none)
#entry(id: "note", title: [Note], authors: ())[Body.]
```

<a id="set-base"></a>

## `set-base`

```text
set-base(p)
```

Sets the prefix for source-file links.

**Returns**: contextual state-update content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `p` | `str` | Required |

#### `p`

Prefix concatenated with file-path; include the separator if required.

```typst
#import "@preview/tysty:0.2.0": *
#set-base("https://example.com/notes/")
#show: doc-heading
#entry(id: "note", title: [Note], authors: (), file-path: "note.typ")[Body.]
```

<a id="embed"></a>

## `embed`

```text
embed(body, offset: target-dependent)
```

Saves the current document before the body and restores it afterwards.

**Returns**: content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |
| `offset` | `bool` | `PDF: true; HTML/bundle: false` |

#### `body`

Content rendered in a temporary document scope. include paths resolve at the call site.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#embed[#entry(id: "child", title: [Note], authors: (), parent-id: "note")[Body.]]
```

#### `offset`

If true, increases the inherited heading offset by one inside the body.

```typst
#import "@preview/tysty:0.2.0": *
#embed(offset: true)[
  = Nested heading
]
```

<a id="pdfembed"></a>

## `pdf.embed`

```text
pdf.embed(body, offset: true)
```

Saves the current document before the body and restores it afterwards.

**Returns**: content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |
| `offset` | `bool` | `true` |

#### `body`

Content rendered in a temporary document scope. include paths resolve at the call site.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#pdf.embed[#entry(id: "child", title: [Note], authors: (), parent-id: "note")[Body.]]
```

#### `offset`

If true, increases the inherited heading offset by one inside the body.

```typst
#import "@preview/tysty:0.2.0": *
#pdf.embed(offset: true)[
  = Nested heading
]
```

<a id="htmlembed"></a>

## `html.embed`

```text
html.embed(body, offset: false)
```

Saves the current document before the body and restores it afterwards.

**Returns**: content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |
| `offset` | `bool` | `false` |

#### `body`

Content rendered in a temporary document scope. include paths resolve at the call site.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#html.embed[#entry(id: "child", title: [Note], authors: (), parent-id: "note")[Body.]]
```

#### `offset`

If true, increases the inherited heading offset by one inside the body.

```typst
#import "@preview/tysty:0.2.0": *
#html.embed(offset: true)[
  = Nested heading
]
```

<a id="ssgembed"></a>

## `ssg.embed`

```text
ssg.embed(body, offset: false)
```

Saves the current document before the body and restores it afterwards.

**Returns**: content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |
| `offset` | `bool` | `false` |

#### `body`

Content rendered in a temporary document scope. include paths resolve at the call site.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#ssg.embed[#entry(id: "child", title: [Note], authors: (), parent-id: "note")[Body.]]
```

#### `offset`

If true, increases the inherited heading offset by one inside the body.

```typst
#import "@preview/tysty:0.2.0": *
#ssg.embed(offset: true)[
  = Nested heading
]
```

<a id="num"></a>

## `num`

```text
num(body, pattern: none, ..rest)
```

Resets the heading counter, increases the inherited offset by one, and numbers body headings without the document prefix.

**Returns**: content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |
| `pattern` | `str / function / none` | `none` |
| `..rest` | `heading named options` | `()` |

#### `body`

Content whose headings are configured; place the show rule inside entry.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: ())[
  #show: num
  = Section
]
```

#### `pattern`

Numbering pattern or callback; none disables numbering.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: ())[
  #show: num.with(pattern: "1.")
  = First
  == Details
]
```

#### `..rest`

Forwarded to set heading. Do not repeat offset or numbering.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: ())[
  #show: num.with(pattern: "1.", outlined: false)
  = Hidden from outlines
]
```

<a id="mkdoc"></a>

## `mkdoc`

```text
mkdoc(content, new-page: true, cover: false)
```

Renders the current document and registers its ID as an index target. Automatic mkdoc uses SSG routing for bundles.

**Returns**: content.

**Errors**: Missing metadata; duplicate index label.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `content` | `content` | Required |
| `new-page` | `bool` | `true` |
| `cover` | `bool` | `false` |

#### `content`

Body rendered after the current document heading or cover. Call meta first.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#mkdoc[Body.]
```

#### `new-page`

Requests a new page in PDF; accepted and ignored in HTML.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#mkdoc(new-page: false)[Continuous content.]
```

#### `cover`

Renders a cover instead of an ordinary document heading.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#mkdoc(cover: true)[Body.]
```

<a id="pdfmkdoc"></a>

## `pdf.mkdoc`

```text
pdf.mkdoc(content, new-page: true, cover: false)
```

Renders the current document and registers its ID as an index target. Automatic mkdoc uses SSG routing for bundles.

**Returns**: content.

**Errors**: Missing metadata; duplicate index label.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `content` | `content` | Required |
| `new-page` | `bool` | `true` |
| `cover` | `bool` | `false` |

#### `content`

Body rendered after the current document heading or cover. Call meta first.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#pdf.mkdoc[Body.]
```

#### `new-page`

Requests a new page in PDF; accepted and ignored in HTML.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#pdf.mkdoc(new-page: false)[Continuous content.]
```

#### `cover`

Renders a cover instead of an ordinary document heading.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#pdf.mkdoc(cover: true)[Body.]
```

<a id="htmlmkdoc"></a>

## `html.mkdoc`

```text
html.mkdoc(content, new-page: true, cover: false, ssg: false)
```

Renders the current document and registers its ID as an index target. Automatic mkdoc uses SSG routing for bundles.

**Returns**: content.

**Example target**: `html`.

**Errors**: Missing metadata; duplicate index label.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `content` | `content` | Required |
| `new-page` | `bool` | `true` |
| `cover` | `bool` | `false` |
| `ssg` | `bool` | `false` |

#### `content`

Body rendered after the current document heading or cover. Call meta first.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#html.mkdoc[Body.]
```

#### `new-page`

Requests a new page in PDF; accepted and ignored in HTML.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#html.mkdoc(new-page: false)[Continuous content.]
```

#### `cover`

Renders a cover instead of an ordinary document heading.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#html.mkdoc(cover: true)[Body.]
```

#### `ssg`

Uses the site top bar, grid layout, and page outline. The outline includes the document title and outlined body headings. Does not itself emit a bundle page.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#html.mkdoc(ssg: true)[
  = Section
]
```

<a id="mkcover"></a>

## `mkcover`

```text
mkcover()
```

Renders the current document cover and registers its index target. Does not add a rendered-document reading-sequence marker.

**Returns**: content.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#mkcover()
```

<a id="pdfmkcover"></a>

## `pdf.mkcover`

```text
pdf.mkcover()
```

Renders the current document cover and registers its index target. Does not add a rendered-document reading-sequence marker.

**Returns**: content.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#pdf.mkcover()
```

<a id="htmlmkcover"></a>

## `html.mkcover`

```text
html.mkcover()
```

Renders the current document cover and registers its index target. Does not add a rendered-document reading-sequence marker.

**Returns**: content.

**Example target**: `html`.

**Parameters**: None.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#html.mkcover()
```

<a id="mkoutline"></a>

## `mkoutline`

```text
mkoutline(..args)
```

Uses a native heading outline for PDF/single HTML and ssg.mkoutline for bundle pages. Bundle parameters are documented under ssg.mkoutline.

**Returns**: contextual content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `title` | `content / str / none / auto` | `auto` |
| `target` | `selector / function / label / location` | `heading` |
| `depth` | `int / none` | `none` |
| `indent` | `auto / relative length / function` | `auto` |

#### `title`

Outline title.

```typst
#import "@preview/tysty:0.2.0": *
#mkoutline(title: [Contents])
#entry(id: "note", title: [Note], authors: ())[Body.]
```

#### `target`

Element selector. Child/tag views intersect it with document headings.

```typst
#import "@preview/tysty:0.2.0": *
#mkoutline(target: heading.where(outlined: true))
#entry(id: "note", title: [Note], authors: ())[Body.]
```

#### `depth`

Maximum absolute heading level; none has no depth limit.

```typst
#import "@preview/tysty:0.2.0": *
#mkoutline(depth: 2)
#entry(id: "note", title: [Note], authors: ())[Body.]
```

#### `indent`

Native outline indentation.

```typst
#import "@preview/tysty:0.2.0": *
#mkoutline(indent: 1em)
#entry(id: "note", title: [Note], authors: ())[Body.]
```

<a id="render-children"></a>

## `render-children`

```text
render-children(title: none, target: heading, depth: none, indent: auto)
```

Creates native outlines of rendered document headings. Respects outlined: false; empty groups emit no outline.

**Returns**: contextual content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `title` | `content / str / none / auto` | `none` |
| `target` | `selector / function / label / location` | `heading` |
| `depth` | `int / none` | `none` |
| `indent` | `auto / relative length / function` | `auto` |

#### `title`

Outline title.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "root", title: [Root], authors: ())[#render-children(title: [Contents])]
#entry(id: "child", parent-id: "root", title: [Child], authors: ())[]
```

#### `target`

Element selector. Child/tag views intersect it with document headings.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "root", title: [Root], authors: ())[#render-children(target: heading.where(outlined: true))]
#entry(id: "child", parent-id: "root", title: [Child], authors: ())[]
```

#### `depth`

Maximum absolute heading level; none has no depth limit.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "root", title: [Root], authors: ())[#render-children(depth: 2)]
#entry(id: "child", parent-id: "root", title: [Child], authors: ())[]
```

#### `indent`

Native outline indentation.

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "root", title: [Root], authors: ())[#render-children(indent: 1em)]
#entry(id: "child", parent-id: "root", title: [Child], authors: ())[]
```

<a id="render-tags"></a>

## `render-tags`

```text
render-tags(tree, title: none, target: heading, depth: none, indent: auto)
```

Creates native outlines of rendered document headings. Respects outlined: false; empty groups emit no outline.

**Returns**: contextual content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `tree` | `tag tree` | Required |
| `title` | `content / str / none / auto` | `none` |
| `target` | `selector / function / label / location` | `heading` |
| `depth` | `int / none` | `none` |
| `indent` | `auto / relative length / function` | `auto` |

#### `tree`

Tree returned by tag.register. Options apply to each tag document outline.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#render-tags(topics)
#entry(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))[Body.]
```

#### `title`

Outline title.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#render-tags(topics, title: [Contents])
#entry(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))[Body.]
```

#### `target`

Element selector. Child/tag views intersect it with document headings.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#render-tags(topics, target: heading.where(outlined: true))
#entry(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))[Body.]
```

#### `depth`

Maximum absolute heading level; none has no depth limit.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#render-tags(topics, depth: 2)
#entry(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))[Body.]
```

#### `indent`

Native outline indentation.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#render-tags(topics, indent: 1em)
#entry(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))[Body.]
```

<a id="mkindex"></a>

## `mkindex`

```text
mkindex(label, content)
```

Registers a unique string index label and displays content.

**Returns**: content.

**Errors**: Duplicate label.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `label` | `str` | Required |
| `content` | `content` | Required |

#### `label`

Unique label; document IDs also reserve labels.

```typst
#import "@preview/tysty:0.2.0": *
#mkindex("term")[Term]
```

#### `content`

Visible indexed content.

```typst
#import "@preview/tysty:0.2.0": *
#mkindex("term")[*Indexed content*]
```

<a id="lookup"></a>

## `lookup`

```text
lookup(label, content)
```

Creates a link and records a backlink with the current document ID when available; forward targets are supported.

**Returns**: content.

**Errors**: Unknown target.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `label` | `str` | Required |
| `content` | `content` | Required |

#### `label`

Registered target label.

```typst
#import "@preview/tysty:0.2.0": *
#lookup("term")[Reference]
#mkindex("term")[Term]
```

#### `content`

Visible link text.

```typst
#import "@preview/tysty:0.2.0": *
#mkindex("term")[Term]
#lookup("term")[Read *this term*]
```

<a id="indexers"></a>

## `indexers`

```text
indexers()
```

Queries index targets in document order. Each record has label, loc, content, and lookup(content); the record method does not create backlinks.

**Returns**: array of index records; context required.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#mkindex("term")[Term]
#context { let targets = indexers(); assert.eq(targets.first().label, "term") }
```

<a id="indexlookup"></a>

## `index.lookup`

```text
(index.lookup)(content)
```

Creates a plain link from an index record returned by indexers().

**Returns**: content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `content` | `content` | Required |

#### `content`

Visible link text; does not record a backlink.

```typst
#import "@preview/tysty:0.2.0": *
#mkindex("term")[Term]
#context { let index = indexers().first(); (index.lookup)([Plain link]) }
```

<a id="backlinks"></a>

## `backlinks`

```text
backlinks()
```

Queries all recorded references. No arguments. Each record has label, loc, content, and ctx; ctx.variant is doc or null, with the document ID in ctx.payload for doc.

**Returns**: array of backlink records; context required.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#mkindex("term")[Term]
#lookup("term")[Reference]
#context { let refs = backlinks(); assert.eq(refs.len(), 1) }
```

<a id="backlinkref"></a>

## `backlinkref`

```text
backlinkref(label)
```

Queries references to one index label. Missing targets produce an empty array.

**Returns**: array of backlink records; context required.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `label` | `str` | Required |

#### `label`

Target index label to filter.

```typst
#import "@preview/tysty:0.2.0": *
#mkindex("term")[Term]
#lookup("term")[Reference]
#context { let refs = backlinkref("term"); assert.eq(refs.len(), 1) }
```

<a id="authornew"></a>

## `author.new`

```text
(author.new)(name:, affiliation:, email:, home:, orcid:)
```

Constructs an author record. All fields are required strings; empty strings are valid.

**Returns**: author.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `name` | `str` | Required |
| `affiliation` | `str` | Required |
| `email` | `str` | Required |
| `home` | `str` | Required |
| `orcid` | `str` | Required |

#### `name`

Display name.

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
```

#### `affiliation`

Affiliation.

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
```

#### `email`

Email address metadata.

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
```

#### `home`

Homepage URL used by author links.

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
```

#### `orcid`

ORCID metadata.

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
```

<a id="authorupdate"></a>

## `author.update`

```text
(author.update)(instance, ..fields)
```

Returns a validated copy with selected fields replaced.

**Returns**: author.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `instance` | `author` | Required |
| `..fields` | `author named fields` | `()` |

#### `instance`

Original author; remains unchanged.

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
#let bob = (author.update)(alice, name: "Bob")
```

#### `..fields`

Replacement fields; accepts the five author.new parameters.

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
#let updated = (author.update)(alice, affiliation: "New lab")
```

<a id="authorwith"></a>

## `author.with`

```text
(author.with)(..defaults)
```

Creates an author constructor with prefilled fields.

**Returns**: function.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `..defaults` | `author named fields` | `()` |

#### `..defaults`

Defaults for author.new; remaining fields must be supplied to the returned function.

```typst
#import "@preview/tysty:0.2.0": *
#let make = (author.with)(affiliation: "Lab", email: "", home: "", orcid: "")
#let alice = make(name: "Alice")
```

<a id="recordcompare"></a>

## `record.compare`

```text
(author.compare)(other-type); (tag.compare)(other-type)
```

Checks structural type compatibility, not equality of instances. Extra fields in other-type are allowed.

**Returns**: bool.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `other-type` | `record type` | Required |

#### `other-type`

Type compared against the receiver.

```typst
#import "@preview/tysty:0.2.0": *
#assert((author.compare)(author))
```

<a id="recordfields"></a>

## `record.fields`

```text
(instance.fields)()
```

Extracts data fields recursively from an author, tag, or document record.

**Returns**: dictionary.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
#let data = (alice.fields)()
```

<a id="imgpath"></a>

## `img.path`

```text
(img.path)(path)
```

Constructs an image-path variant.

**Returns**: img with variant "path".

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `path` | `str` | Required |

#### `path`

Path interpreted by image() when the cover renders.

```typst
#import "@preview/tysty:0.2.0": *
#let cover = (img.path)("cover.png")
```

<a id="imgdata"></a>

## `img.data`

```text
(img.data)(data)
```

Constructs an image-bytes variant.

**Returns**: img with variant "data".

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `data` | `bytes` | Required |

#### `data`

Encoded image bytes, for example read(path, encoding: none).

```typst
#import "@preview/tysty:0.2.0": *
#let cover = (img.data)(bytes("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"20\" height=\"20\"><rect width=\"20\" height=\"20\" fill=\"navy\"/></svg>"))
```

<a id="imgnull"></a>

## `img.null`

```text
img.null
```

Ready-made no-image value; do not call it.

**Returns**: img.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#let cover = img.null
```

<a id="categoryjournal"></a>

## `category.journal`

```text
(category.journal)(journal:, volume:, issue:, pages:)
```

Constructs a publication category. All listed fields are required.

**Returns**: category with variant "journal".

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `journal` | `str` | Required |
| `volume` | `int` | Required |
| `issue` | `int` | Required |
| `pages` | `str` | Required |

#### `journal`

Journal name.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.journal)(journal: "Example Journal", volume: 1, issue: 2, pages: "1–8")
```

#### `volume`

Volume number.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.journal)(journal: "Example Journal", volume: 1, issue: 2, pages: "1–8")
```

#### `issue`

Issue number.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.journal)(journal: "Example Journal", volume: 1, issue: 2, pages: "1–8")
```

#### `pages`

Page range.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.journal)(journal: "Example Journal", volume: 1, issue: 2, pages: "1–8")
```

<a id="categoryconference"></a>

## `category.conference`

```text
(category.conference)(conference:, proceedings:)
```

Constructs a publication category. All listed fields are required.

**Returns**: category with variant "conference".

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `conference` | `str` | Required |
| `proceedings` | `str` | Required |

#### `conference`

Conference name.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.conference)(conference: "Example Conference", proceedings: "Proceedings")
```

#### `proceedings`

Proceedings title.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.conference)(conference: "Example Conference", proceedings: "Proceedings")
```

<a id="categorybook"></a>

## `category.book`

```text
(category.book)(publisher:, isbn:, edition:)
```

Constructs a publication category. All listed fields are required.

**Returns**: category with variant "book".

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `publisher` | `str` | Required |
| `isbn` | `str` | Required |
| `edition` | `str` | Required |

#### `publisher`

Publisher.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.book)(publisher: "Example Press", isbn: "9780000000000", edition: "1")
```

#### `isbn`

ISBN.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.book)(publisher: "Example Press", isbn: "9780000000000", edition: "1")
```

#### `edition`

Edition.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.book)(publisher: "Example Press", isbn: "9780000000000", edition: "1")
```

<a id="categorybookchapter"></a>

## `category.bookChapter`

```text
(category.bookChapter)(book:, pages:)
```

Constructs a publication category. All listed fields are required.

**Returns**: category with variant "bookChapter".

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `book` | `str` | Required |
| `pages` | `str` | Required |

#### `book`

Book title.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.bookChapter)(book: "Example Book", pages: "10–20")
```

#### `pages`

Page range.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.bookChapter)(book: "Example Book", pages: "10–20")
```

<a id="categorythesis"></a>

## `category.thesis`

```text
(category.thesis)(degree:, university:)
```

Constructs a publication category. All listed fields are required.

**Returns**: category with variant "thesis".

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `degree` | `str` | Required |
| `university` | `str` | Required |

#### `degree`

Degree.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.thesis)(degree: "PhD", university: "Example University")
```

#### `university`

University.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.thesis)(degree: "PhD", university: "Example University")
```

<a id="categoryreport"></a>

## `category.report`

```text
(category.report)(institution:, number:)
```

Constructs a publication category. All listed fields are required.

**Returns**: category with variant "report".

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `institution` | `str` | Required |
| `number` | `str` | Required |

#### `institution`

Institution.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.report)(institution: "Example Lab", number: "TR-001")
```

#### `number`

Report number.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.report)(institution: "Example Lab", number: "TR-001")
```

<a id="categorypreprint"></a>

## `category.preprint`

```text
(category.preprint)(repository:, platform:)
```

Constructs a publication category. All listed fields are required.

**Returns**: category with variant "preprint".

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `repository` | `str` | Required |
| `platform` | `str` | Required |

#### `repository`

Repository.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.preprint)(repository: "arXiv", platform: "arxiv.org")
```

#### `platform`

Platform.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.preprint)(repository: "arXiv", platform: "arxiv.org")
```

<a id="categoryblogpost"></a>

## `category.blogPost`

```text
(category.blogPost)(site:, series:)
```

Constructs a publication category. All listed fields are required.

**Returns**: category with variant "blogPost".

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `site` | `str` | Required |
| `series` | `str` | Required |

#### `site`

Website name.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.blogPost)(site: "Example Blog", series: "Notes")
```

#### `series`

Post series.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.blogPost)(site: "Example Blog", series: "Notes")
```

<a id="categorynull"></a>

## `category.null`

```text
category.null
```

Ready-made no-category value; do not call it.

**Returns**: category.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#let publication = category.null
```

<a id="imgnew"></a>

## `img.new`

```text
(img.new)(variant, ..args)
```

Constructs the named variant; equivalent to its variant constructor.

**Returns**: img.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `variant` | `str` | Required |
| `..args` | `variant payload arguments` | Required |

#### `variant`

Variant name; null is also supported.

```typst
#import "@preview/tysty:0.2.0": *
#let value = (img.new)("path", "cover.png")
```

#### `..args`

Payload parameters documented under the selected variant.

```typst
#import "@preview/tysty:0.2.0": *
#let value = (img.new)("path", "cover.png")
```

<a id="imgwith"></a>

## `img.with`

```text
(img.with)(variant, ..defaults)
```

Returns a partially applied variant constructor.

**Returns**: function.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `variant` | `str` | Required |
| `..defaults` | `variant payload arguments` | `()` |

#### `variant`

Variant to construct.

```typst
#import "@preview/tysty:0.2.0": *
#let make = (img.with)("path")
#let value = make("cover.png")
```

#### `..defaults`

Prefilled payload parameters.

```typst
#import "@preview/tysty:0.2.0": *
#let make = (img.with)("path", "cover.png")
#let value = make()
```

<a id="imgcompare"></a>

## `img.compare`

```text
(img.compare)(other-type)
```

Checks enum type compatibility.

**Returns**: bool.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `other-type` | `enum type` | Required |

#### `other-type`

Type compared against the receiver.

```typst
#import "@preview/tysty:0.2.0": *
#assert((img.compare)(img))
```

<a id="imginstance"></a>

## `img instance`

```text
instance.variant; instance.payload; (instance.fields)()
```

variant is the variant name; payload is its data. fields() returns a dictionary keyed by variant name.

**Returns**: str; variant payload; dictionary.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#let value = (img.new)("path", "cover.png")
#let variant = value.variant
#let payload = value.payload
#let fields = (value.fields)()
```

<a id="categorynew"></a>

## `category.new`

```text
(category.new)(variant, ..args)
```

Constructs the named variant; equivalent to its variant constructor.

**Returns**: category.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `variant` | `str` | Required |
| `..args` | `variant payload arguments` | Required |

#### `variant`

Variant name; null is also supported.

```typst
#import "@preview/tysty:0.2.0": *
#let value = (category.new)("book", publisher: "Example", isbn: "9780000000000", edition: "1")
```

#### `..args`

Payload parameters documented under the selected variant.

```typst
#import "@preview/tysty:0.2.0": *
#let value = (category.new)("book", publisher: "Example", isbn: "9780000000000", edition: "1")
```

<a id="categorywith"></a>

## `category.with`

```text
(category.with)(variant, ..defaults)
```

Returns a partially applied variant constructor.

**Returns**: function.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `variant` | `str` | Required |
| `..defaults` | `variant payload arguments` | `()` |

#### `variant`

Variant to construct.

```typst
#import "@preview/tysty:0.2.0": *
#let make = (category.with)("book")
#let value = make(publisher: "Example", isbn: "9780000000000", edition: "1")
```

#### `..defaults`

Prefilled payload parameters.

```typst
#import "@preview/tysty:0.2.0": *
#let make = (category.with)("book", publisher: "Example", isbn: "9780000000000", edition: "1")
#let value = make()
```

<a id="categorycompare"></a>

## `category.compare`

```text
(category.compare)(other-type)
```

Checks enum type compatibility.

**Returns**: bool.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `other-type` | `enum type` | Required |

#### `other-type`

Type compared against the receiver.

```typst
#import "@preview/tysty:0.2.0": *
#assert((category.compare)(category))
```

<a id="categoryinstance"></a>

## `category instance`

```text
instance.variant; instance.payload; (instance.fields)()
```

variant is the variant name; payload is its data. fields() returns a dictionary keyed by variant name.

**Returns**: str; variant payload; dictionary.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#let value = (category.new)("book", publisher: "Example", isbn: "9780000000000", edition: "1")
#let variant = value.variant
#let payload = value.payload
#let fields = (value.fields)()
```

<a id="tagregister"></a>

## `tag.register`

```text
(tag.register)(namespace, tree)
```

Creates a tag tree. Each node contains tag and children; registration does not render content.

**Returns**: dictionary: (tag: tag, children: dictionary).

**Errors**: A non-dictionary tree or descendant.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `namespace` | `str` | Required |
| `tree` | `dictionary` | Required |

#### `namespace`

Root tag name and deterministic-ID namespace.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("research", (:))
```

#### `tree`

Nested dictionaries; leaves use (:). Keys become tag names.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (physics: (:),), arts: (:)))
```

<a id="tagsub"></a>

## `tag.sub`

```text
(instance.sub)(name)
```

Creates a child tag with a deterministic ID; does not modify an existing tree.children dictionary.

**Returns**: tag.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `name` | `str` | Required |

#### `name`

Child tag name.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let optics = (topics.children.science.tag.sub)("optics")
```

<a id="tagget-doc"></a>

## `tag.get-doc`

```text
(instance.get-doc)()
```

Queries declared documents directly assigned to this tag, including unrendered documents. Excludes descendant-tag-only assignments.

**Returns**: array of document records; context required.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#meta(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))
#context { let docs = (topics.children.science.tag.get-doc)() }
```

<a id="tagdata"></a>

## `tag data`

```text
instance.id; instance.name; instance._parent; instance.documents
```

id is a deterministic string, name is the tag name, _parent is the parent ID (the registration namespace for a root). documents is the underlying state record; get-doc queries document metadata.

**Returns**: tag fields.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let id = topics.tag.id
#let name = topics.tag.name
#let parent = topics.tag._parent
```

<a id="tagnew--tagupdate--tagwith"></a>

## `tag.new / tag.update / tag.with`

```text
(tag.new)(_parent:, id:, name:, documents:); (tag.update)(instance, ..fields); (tag.with)(..defaults)
```

Low-level record constructors; prefer tag.register and tag.sub. update/with follow the author record methods.

**Returns**: tag; tag; function.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `_parent` | `str` | Required |
| `id` | `str` | Required |
| `name` | `str` | Required |
| `documents` | `state record` | Required |
| `instance` | `tag` | Required |
| `..fields` | `tag named fields` | `()` |
| `..defaults` | `tag named fields` | `()` |

#### `_parent`

Required _parent field.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let source = topics.tag
#let copy = (tag.new)(_parent: source._parent, id: source.id, name: source.name, documents: source.documents)
```

#### `id`

Required id field.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let source = topics.tag
#let copy = (tag.new)(_parent: source._parent, id: source.id, name: source.name, documents: source.documents)
```

#### `name`

Required name field.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let source = topics.tag
#let copy = (tag.new)(_parent: source._parent, id: source.id, name: source.name, documents: source.documents)
```

#### `documents`

Required documents field.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let source = topics.tag
#let copy = (tag.new)(_parent: source._parent, id: source.id, name: source.name, documents: source.documents)
```

#### `instance`

Record to copy when calling update.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let copy = (tag.update)(topics.tag, name: "Renamed")
```

#### `..fields`

Replacement fields for update.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let copy = (tag.update)(topics.tag, name: "Renamed")
```

#### `..defaults`

Prefilled fields for with.

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let source = topics.tag
#let make = (tag.with)(_parent: source._parent, id: source.id, documents: source.documents)
#let copy = make(name: "Copy")
```

<a id="currentget"></a>

## `current.get`

```text
(current.get)()
```

Reads the current document; initially (:).

**Returns**: a [document record](#documents), or `(:)` if no document is set. Read it in `context`.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#context {
  let doc = (current.get)()
  if doc != (:) { doc.title }
}
```

<a id="currentfinal"></a>

## `current.final`

```text
(current.final)()
```

Reads the final current document in the compilation.

**Returns**: a [document record](#documents), or `(:)` if no document is set. Read it in `context`.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#context { let doc = (current.final)() }
```

<a id="currentat"></a>

## `current.at`

```text
(current.at)(loc)
```

Reads the document at a location.

**Returns**: a [document record](#documents), or `(:)` if no document is set. Read it in `context`.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `loc` | `location / label` | Required |

#### `loc`

Location or label to inspect.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#metadata("checkpoint") <checkpoint>
#context { let doc = (current.at)(<checkpoint>) }
```

<a id="currentupdate"></a>

## `current.update`

```text
(current.update)(value)
```

Replaces the current stack entry. Insert the returned content into the document.

**Returns**: state-update content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `value` | `document record / function` | Required |

#### `value`

Replacement record or callback receiving the previous record. Use meta/entry to declare documents.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#(current.update)(doc => doc)
```

<a id="currententer"></a>

## `current.enter`

```text
(current.enter)()
```

Pushes a copy of the current document. Normally managed by embed.

**Returns**: state-update content.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#(current.enter)()
#(current.leave)()
```

<a id="currentleave"></a>

## `current.leave`

```text
(current.leave)()
```

Pops the current document scope. Normally managed by embed.

**Returns**: state-update content.

**Errors**: Cannot leave the root scope.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#(current.enter)()
#(current.leave)()
```

<a id="pdfchrome"></a>

## `pdf.chrome`

```text
pdf.chrome(body)
```

Applies A4 page settings and the document navigation header.

**Returns**: content.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |

#### `body`

Paged document content.

```typst
#import "@preview/tysty:0.2.0": *
#show: pdf.chrome
#entry(id: "note", title: [Note], authors: ())[Body.]
```

<a id="htmlchrome"></a>

## `html.chrome`

```text
html.chrome(body, title: "Notebook", lang: "en", css: none, css-href: none)
```

Builds html/head/body/main. The main element has class tysty.

**Returns**: HTML content.

**Example target**: `html`.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |
| `title` | `str / content` | `"Notebook"` |
| `lang` | `str` | `"en"` |
| `css` | `str / none` | `none` |
| `css-href` | `str / none` | `none` |

#### `body`

Main content.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: html.chrome
Hello.
```

#### `title`

HTML document title.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: html.chrome.with(title: "Research notes")
Hello.
```

#### `lang`

HTML root language attribute.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: html.chrome.with(lang: "zh")
你好。
```

#### `css`

Updates global html.stylesheet if supplied; does not bypass later state updates.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: html.chrome.with(css: "body { color: navy; }")
Hello.
```

#### `css-href`

External stylesheet URL. none embeds the final stylesheet state; a URL emits a link instead.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: html.chrome.with(css-href: "https://example.com/style.css")
Hello.
```

<a id="htmlbundle"></a>

## `html.bundle`

```text
html.bundle(body)
```

Emits tysty.css from the final stylesheet state. Each page provides its own HTML shell. No css parameter.

**Returns**: bundle content.

**Example target**: `bundle`.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |

#### `body`

Bundle documents and assets.

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: html.bundle
#html.page("index.html")[Home.]
```

<a id="htmlpage"></a>

## `html.page`

```text
html.page(path, body, title: "Notebook", lang: "en")
```

Emits one HTML page, links the shared CSS using a relative path, and restores the caller document scope.

**Returns**: bundle document content.

**Example target**: `bundle`.

**Errors**: Invalid page path.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `path` | `str` | Required |
| `body` | `content` | Required |
| `title` | `str / content` | `"Notebook"` |
| `lang` | `str` | `"en"` |

#### `path`

Relative .html path; no empty, dot, or dot-dot segments.

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: html.bundle
#html.page("guide/index.html")[Guide.]
```

#### `body`

Page contents.

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: html.bundle
#html.page("index.html")[Page *body*.]
```

#### `title`

HTML document title.

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: html.bundle
#html.page("index.html", title: "Guide")[Guide.]
```

#### `lang`

HTML root language.

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: html.bundle
#html.page("index.html", lang: "zh")[指南。]
```

<a id="htmlstylesheet"></a>

## `html.stylesheet`

```text
html.stylesheet
```

Global CSS state, initialized with html.render.css. Single HTML and bundles use its final value.

**Returns**: state record.

**Example target**: `html`.

**Parameters**: None.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#(html.stylesheet.update)("body { color: navy; }")
#show: html.chrome
Hello.
```

### HTML classes

| Class | Purpose |
| --- | --- |
| `tysty` | Main container. |
| `node` | Document article. |
| `heading-title` | Document title and source-link row. |
| `node-id` | Source link beside the title. |
| `details` | Default or custom heading details. |
| `cover` | Cover header. |
| `abstract` | Cover abstract. |
| `nav` | Previous, parent, and next links. |
| `breadcrumbs` | Ancestor path. |
| `page` | SSG page wrapper. |
| `topbar` | SSG navigation and breadcrumbs. |
| `layout` | SSG article/sidebar layout. |
| `page-outline` | Current document title and outlined body headings. |
| `site-outline` | Document route tree. |
| `children` | Direct-child document outline. |
| `tags` | Tag hierarchy and document outlines. |
| `unrendered` | Unrendered document text in the site tree. |

The bundled `.cover .heading-title` rule centers cover heading rows. Appending CSS preserves this rule; replacing the whole stylesheet requires supplying the layout rules you want to retain.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: chrome
#show: doc-heading
#(html.stylesheet.update)(css => css + "\n.tysty .details { font-size: 0.75rem; }")
#entry(id: "home", title: [Notebook], authors: ("Alice",),
  file-path: "styled.typ", cover: true)[Home.]
```

<a id="htmlstylesheetget"></a>

## `html.stylesheet.get`

```text
(html.stylesheet.get)()
```

Reads CSS at the current location.

**Returns**: str; context required.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#context { let css = (html.stylesheet.get)() }
```

<a id="htmlstylesheetfinal"></a>

## `html.stylesheet.final`

```text
(html.stylesheet.final)()
```

Reads the final CSS.

**Returns**: str; context required.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#context { let css = (html.stylesheet.final)() }
```

<a id="htmlstylesheetat"></a>

## `html.stylesheet.at`

```text
(html.stylesheet.at)(loc)
```

Reads CSS at a location.

**Returns**: str; context required.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `loc` | `location / label` | Required |

#### `loc`

Location or label to inspect.

```typst
#import "@preview/tysty:0.2.0": *
#metadata("checkpoint") <checkpoint>
#context { let css = (html.stylesheet.at)(<checkpoint>) }
```

<a id="htmlstylesheetupdate"></a>

## `html.stylesheet.update`

```text
(html.stylesheet.update)(value)
```

Updates the global CSS state. To load a CSS file, use read("custom.css"). A Typst file containing the update can be loaded with include.

**Returns**: state-update content.

**Example target**: `html`.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `value` | `str / function` | Required |

#### `value`

CSS string or callback receiving the previous CSS string.

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#(html.stylesheet.update)(css => css + "\nbody { color: navy; }")
#show: html.chrome
Hello.
```

<a id="ssgroute"></a>

## `ssg.route`

```text
ssg.route(id, ancestors: (), root: false)
```

Calculates a route without querying documents. Slugs lowercase text, preserve Unicode letters/digits and slash segments, replace other runs with hyphens, and use untitled for empty slugs.

**Returns**: str.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `id` | `str` | Required |
| `ancestors` | `array<str>` | `()` |
| `root` | `bool` | `false` |

#### `id`

Document ID to slug.

```typst
#import "@preview/tysty:0.2.0": *
#assert.eq(ssg.route("My Note"), "my-note/index.html")
```

#### `ancestors`

Ancestor IDs, root to parent; processed exactly as supplied.

```typst
#import "@preview/tysty:0.2.0": *
#assert.eq(ssg.route("Review", ancestors: ("Research",)), "research/review/index.html")
```

#### `root`

Returns index.html if true.

```typst
#import "@preview/tysty:0.2.0": *
#assert.eq(ssg.route("Home", root: true), "index.html")
```

<a id="ssgmkoutline"></a>

## `ssg.mkoutline`

```text
ssg.mkoutline(depth: none, title: [Documents])
```

Renders the registered document tree with relative route links. Unrendered documents are plain text; the active page has aria-current="page".

**Returns**: contextual HTML content.

**Example target**: `bundle`.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `depth` | `int / none` | `none` |
| `title` | `content` | `[Documents]` |

#### `depth`

Accepted but currently does not limit the tree.

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: chrome
#entry(id: "note", title: [Note], authors: ())[#ssg.mkoutline(depth: 2)]
```

#### `title`

Site outline title.

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: chrome
#entry(id: "note", title: [Note], authors: ())[#ssg.mkoutline(title: [Pages])]
```

<a id="ssgref"></a>

## `ssg.ref`

```text
ssg.ref(label)
```

Reuses a generated page body while temporarily selecting that document. Inserts content, not a link.

**Returns**: contextual content.

**Example target**: `bundle`.

**Errors**: Target document has not been generated.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `label` | `str` | Required |

#### `label`

Generated document ID.

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: chrome
#entry(id: "home", title: [Home], authors: ())[#ssg.ref("snippet")]
#entry(id: "snippet", parent-id: "home", title: [Snippet], authors: ())[Shared content.]
```

<a id="ssgmkdoc"></a>

## `ssg.mkdoc`

```text
ssg.mkdoc(body, cover: false)
```

Uses metadata ancestry for bundle routes; otherwise renders HTML. The root route is index.html; non-root routes omit the root ID.

**Returns**: contextual content.

**Example target**: `bundle`.

**Errors**: Missing parent document; cyclic ancestry; conflicting generated paths.

### Parameters

| Name | Type | Default |
| --- | --- | --- |
| `body` | `content` | Required |
| `cover` | `bool` | `false` |

#### `body`

Current document body; declare metadata first.

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: chrome
#meta(id: "note", title: [Note], authors: ())
#ssg.mkdoc[Body.]
```

#### `cover`

Uses a cover instead of an ordinary title.

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: chrome
#meta(id: "note", title: [Note], authors: ())
#ssg.mkdoc(cover: true)[Body.]
```

<a id="ssgis-bundle-output"></a>

## `ssg.is-bundle-output`

```text
ssg.is-bundle-output()
```

Checks whether bundle markers exist.

**Returns**: bool; context required.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#context { let result = ssg.is-bundle-output() }
```

<a id="ssgentities"></a>

## `ssg.entities`

```text
ssg.entities()
```

Queries rendered document IDs in document order; ssg.entities deduplicates IDs.

**Returns**: array<str>; context required.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#context { let result = ssg.entities() }
```

<a id="htmlentities"></a>

## `html.entities`

```text
html.entities()
```

Queries rendered document IDs in document order; ssg.entities deduplicates IDs.

**Returns**: array<str>; context required.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#context { let result = html.entities() }
```

<a id="pdfentities"></a>

## `pdf.entities`

```text
pdf.entities()
```

Queries rendered document IDs in document order; ssg.entities deduplicates IDs.

**Returns**: array<str>; context required.

**Parameters**: None.

```typst
#import "@preview/tysty:0.2.0": *
#context { let result = pdf.entities() }
```

<a id="checkbox"></a>

## `checkbox`

### Input

`checkbox(body, names: (:), format: "[{percent}]")`

| Parameter | Type and default | Usage | Example |
| --- | --- | --- | --- |
| `body` | Required `content` | List content to transform. A show rule supplies the content that follows it. | `#checkbox(list([[ ] Pending]))` |
| `names` | Dictionary, defaults to `(:)` | Override `todo`, `cancelled`, or `done` with strings or styled content. | `#show: checkbox.with(names: (todo: [*Pending*],))` |
| `format` | String or function, defaults to `"[{percent}]"` | Set how percentage items display. | `#show: checkbox.with(format: "[{done}/{total}]")` |

```typst
#show: checkbox.with(
  names: (todo: "TODO", cancelled: strike[Canceled], done: text(fill: green)[Done]),
  format: "[{done}/{total} · {percent}]",
)
- [%] Project
  - [ ] Pending
  - [-] Canceled
  - [X] Completed
```

Like `todo-list`, `names` accepts strings or styled content for partial overrides. Defaults are `todo: [☐]`, `cancelled: [⊠]`, and `done: [☑]`. Unknown keys and unsupported parameter types are errors.

`format` supports `{done}`, `{total}`, and `{percent}` (including `%`), or a callback receiving `(done: int, total: int, percent: int)` with an integer percentage from 0 to 100, returning custom content:

```typst
#show: checkbox.with(
  format: stats => text(fill: blue)[#stats.done/#stats.total (#stats.percent%)],
)
```

### Output

Returns `content`. By default, `[ ]`, `[-]`, and `[X]` render as ☐, ⊠, and ☑. A `[%]` item displays the percentage of completed descendants, rounded to an integer. Canceled tasks and percentage items are excluded from the count. An empty total displays 0%. The example displays 1/2 · 50%.

<a id="mkagenda"></a>

## `mkagenda`

The top-level `mkagenda`, `mkcalendar`, and `mktimeline` choose a renderer
for the current target. Use the same names under `pdf` or `html` to select a
renderer explicitly.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#task(<work>, todo(d(1), d(2), d(10)), [Work])
#mkagenda(date: d(2), todos: (<work>,))
```

### Input

| Parameter | Type and default | Usage | Example |
| --- | --- | --- | --- |
| `date` | `datetime`, defaults to `datetime.today()` | Reference date including year, month and day. Grouping uses each task's current state. | `#mkagenda(date: datetime(year: 2026, month: 12, day: 2))` |
| `todos` | Array of labels, defaults to `()` | Select tasks by label. Repeated selections are deduplicated. Each label must match exactly one task. | `#mkagenda(todos: (<work>,))` |

### Output

Returns agenda content in PDF or HTML with OVERDUE, TODAY, and TOMORROW sections. Titles link to their tasks and empty sections display `No tasks`. Unfinished tasks due before the reference date appear in OVERDUE in deadline order with elapsed calendar days shown as `+Nd`. Deadlines today or tomorrow appear in the corresponding section.

Daily event times come from the current state: TODO uses scheduled start, WIP uses `started`, WAITING uses `suspended`, DEFERRED uses `deferred`, RESTART uses `opened`, and DONE/FAILED/CANCELLED use `closed`. Terminal states have no deadline or overdue row. RESTART needs a new plan before it has a deadline again.

A task can appear as both an event and a Deadline, including across sections. Intermediate dates without events are not filled. Timed events sort first, followed by date-only `All day` events and then Deadline rows. Repeated tasks show occurrences as `[REPEATED]` without historical overdue tracking. Summary tasks are omitted.

<a id="mkcalendar"></a>

## `mkcalendar`

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#task(<work>, todo(d(1), d(2), d(10)), [Work])
#mkcalendar(m: d(1), todos: (<work>,), week-start: 7)
```

### Input

| Parameter | Type and default | Usage | Example |
| --- | --- | --- | --- |
| `m` | `datetime`, defaults to `datetime.today()` | Selects the month. Supply a full date. | `#mkcalendar(m: datetime(year: 2026, month: 12, day: 1))` |
| `todos` | Array of labels, defaults to `()` | Each selected label must match one task. Repeated selections are deduplicated. | `#mkcalendar(todos: (<work>,))` |
| `week-start` | Integer, defaults to `1` | First weekday, from Monday (`1`) to Sunday (`7`). | `#mkcalendar(week-start: 7)` |

### Output

Returns a monthly calendar as content for PDF or HTML. It displays current unfinished and recurring tasks. TODO spans the scheduled start through the deadline. WIP, WAITING and DEFERRED span the actual start through the current deadline. Both endpoint dates are included. RESTART appears on its opening day. Recurring tasks appear on each occurrence date.

Spans split at week boundaries, with arrows indicating continuation. Overlapping items occupy separate lanes; each week expands to fit. Single-day events display their title without a bar. Leading and trailing dates complete the surrounding weeks and appear gray. Titles link to the original tasks. Invalid intervals and week-start values fail explicitly.

<a id="mktimeline"></a>

## `mktimeline`

### Input

`mktimeline(from, to, todos: (), label-width: 12em)`

The examples in the table use the dates and task defined below.

| Parameter | Type and default | Usage | Example |
| --- | --- | --- | --- |
| `from` | Required positional `datetime` | Inclusive start. Supply a full date. | `#mktimeline(d(1), d(20))` |
| `to` | Required positional `datetime` | Exclusive end. Must be later than `from`. | `#mktimeline(d(1), d(15))` |
| `todos` | Array of labels, defaults to `()` | Select tasks by label. Each label must resolve to one task. Declare state history in chronological order. | `#mktimeline(d(1), d(20), todos: (<work>,))` |
| `label-width` | Length, defaults to `12em` | Width allotted to the task title column. | `#mktimeline(d(1), d(20), todos: (<work>,), label-width: 10em)` |

An unfinished normal task needs a deadline in its state history. A `restart`
keeps the latest deadline from an earlier state. If the history supplies no
deadline, `mktimeline` reports an unmet dependency and names the task.

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#task(<work>, todo(d(1), d(2), d(10)), wip(d(3)), done(d(8)), [Work])
#mktimeline(d(1), d(20), todos: (<work>,), label-width: 10em)
```

### Output

Returns timeline content for PDF, SVG, PNG, or HTML. Each selected task with events in the window occupies one row. The view clips bars and occurrences to the requested interval and displays Today when it falls inside that interval. WIP uses solid bars, WAITING uses dashed bars, and the latest deadline uses a gold marker. Duration uses the task's full dates. Recurring tasks show occurrence markers and a dash for Duration. HTML draws the timeline with CSS and scrolls horizontally when space is limited.
