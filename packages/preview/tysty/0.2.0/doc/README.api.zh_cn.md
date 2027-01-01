# Tysty API 参考手册

[English](README.api.en.md)

- **包**: `@preview/tysty:0.2.0`
- **Typst**: `>= 0.15.0`
- **导入**: `#import "@preview/tysty:0.2.0": *`

每个参数示例均为独立源文件。HTML/bundle 示例须使用标明的导出目标。路径示例仅在读取或渲染文件时要求该文件存在。仅列公共成员；以 `_` 开头的名称为内部接口。

## 导出命令

```sh
typst compile manual.typ manual.pdf
typst compile --features html manual.typ manual.html
typst compile --features html,bundle --format bundle manual.typ output
```

## 成员索引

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

## 命名空间继承成员

| 成员 | 参数、返回值与示例 |
| --- | --- |
| `pdf.mkindex / html.mkindex` | [`mkindex`](#mkindex) |
| `pdf.doc-heading / html.doc-heading` | [`doc-heading`](#doc-heading) |
| `pdf.lookup / html.lookup` | [`lookup`](#lookup) |
| `pdf.render-children / html.render-children` | [`render-children`](#render-children) |
| `pdf.render-tags / html.render-tags` | [`render-tags`](#render-tags) |

这些成员复用链接条目的签名和示例；将函数名换成对应命名空间成员即可。包命名空间遮蔽 `html` 时，使用 `std.html` 调用 Typst 内置函数。

<a id="mksheet"></a>

## `mksheet`

```text
mksheet(columns: auto, headers: auto, formulas: auto, scope: (:), format-value: default, ..entries)
```

### 输入

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `columns` | `int / array / auto` | `auto` |
| `headers` | `array<str> / auto` | `auto` |
| `formulas` | `array<str> / auto` | `auto` |
| `scope` | `dictionary` | `(:)` |
| `format-value` | `function` | 默认格式化函数 |
| `..entries` | 单元格位置参数 | `()` |

#### `columns`

列数或列宽数组。`auto` 使用表头数量，无表头时为一列。原生 `table` 的列数和列宽单独设置。

```typst
#import "@preview/tysty:0.2.0": *
#std.table(columns: 2, ..mksheet(columns: 2, 1, 2, 3, 4))
```

#### `headers`

不重复的列名，作为首行输出。`auto` 不输出表头。

```typst
#import "@preview/tysty:0.2.0": *
#std.table(columns: 2, ..mksheet(headers: ("a", "b"), 10, 20))
```

#### `formulas`

列计算表达式，`auto` 表示无列公式。需要 `headers`，目标列的所有单元格填 `auto`。左侧目标与右侧列引用均使用 `@列名`，引用同一行数据，列名使用 `[A-Za-z_][A-Za-z_0-9]*`，区分大小写。右侧使用 Typst 代码表达式，支持原生函数、条件和局部变量；字符串、原始文本及注释中的 `@` 不作为依赖。运算与除法遵循 Typst 语义。下面的 `c` 列得到 `6`、`20`。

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

提供公式中可调用的自定义函数或其他变量。列引用使用 `@`，与 scope 中的同名变量互不影响。`_tysty-columns` 为保留名称。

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

接收计算后的值，返回展示内容；用 `.payload` 读取实际值。仅作用于数据，不作用于表头。默认显示文本、数值或 `#ERROR(code)`。

```typst
#import "@preview/tysty:0.2.0": *
#std.table(
  columns: 1,
  ..mksheet(format-value: value => [*#str(value.payload)*], 10, 20),
)
```

#### `..entries`

按行输入，每行数量须等于列数。支持 content、字符串、整数、float、decimal 和布尔值；小数使用 `decimal("1.5")`。样式参数传给原生 `table`。

手写公式使用 `(deps: ((x, y), ...), fun: args => ...)`，可引用任意数据行。坐标从零开始，不含表头；`args` 按 `deps` 顺序提供值，用 `.payload` 读取。直接返回计算结果。单个依赖写为 `((0, 0),)`，无依赖写为 `()`。下面的总计得到 `30`。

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

### 输出

返回数组，表头元素在前，数据元素随后按行排列。默认元素为 `content`。自定义 `format-value` 时，数据元素采用该函数的返回值。展开到 `std.table` 时，格式化函数须返回 `content`。

列数与表头不匹配、行未填满、列名重复或未知、公式无效、依赖缺失或循环，以及 `auto` 缺少对应列公式时，编译报错。

<a id="table"></a>

## `table`

```text
table(columns: 1, headers: auto, formulas: auto, scope: (:), ..entities)
```

### 输入

先导入 Tysty 的 `table`，再使用下表中的示例。

```typst
#import "@preview/tysty:0.2.0": table
#table([Name])
```

| 参数 | 类型与默认值 | 用法 | 示例 |
| --- | --- | --- | --- |
| `columns` | 正整数或非空列宽数组，默认 `1` | 整数指定列数，各列按内容确定宽度。数组逐列指定宽度，可用 `auto`、相对长度（如 `20%`）或剩余空间份额（如 `1fr`）。提供表头时，列数须等于表头数量。 | `#table(columns: (auto, 1fr), [Name], [Ada])` |
| `headers` | 字符串数组或 `auto`，默认 `auto` | 各列的名称，必须唯一。按数组顺序显示为首行。`auto` 或 `()` 省略表头。 | `#table(columns: 2, headers: ("item", "qty"), "Pen", 3)` |
| `formulas` | 字符串数组或 `auto`，默认 `auto` | 写作 `@目标列 = Typst 表达式`，每个目标列只定义一次，数据中该列的每格均填 `auto`。`@列名` 引用同一数据行；列名区分大小写，匹配 `[A-Za-z_][A-Za-z_0-9]*`。需要非空 `headers`。`auto` 或 `()` 表示无列公式。 | `#table(columns: 2, headers: ("qty", "total"), formulas: ("@total = @qty * 5",), 3, auto)` → 表头下显示 `3, 15` |
| `scope` | 字典，默认 `(:)` | 提供列公式可直接使用的变量和函数。字典键 `_tysty-columns` 为保留名称。 | `#table(columns: 2, headers: ("qty", "total"), formulas: ("@total = price(@qty)",), scope: (price: n => n * 5), 3, auto)` → 表头下显示 `3, 15` |
| `..entities` | 位置参数和命名参数，默认均为空 | 位置参数按行逐个填入，必须填满每行。支持富文本、字符串、整数、浮点数、`decimal`、布尔值、列公式占位符 `auto` 和[单元格公式](#mksheet)。其余命名参数传给 [`std.table`](#std-table)。 | `#table(columns: 2, inset: 6pt, ..([Pen], 3, [Pencil], 5))` |

`columns` 默认固定为一列。需要按表头推断列数、自定义 `format-value`、语义化表头或跨行跨列时，使用 `std.table` 配合 [`mksheet`](#mksheet)。在原生表格中设置与计算结果匹配的列数，再展开数组。

### 输出

返回 `content`。表头作为普通首行，其后是按输入顺序排列的计算结果。行未填满、列名重复或未知、公式无效以及依赖缺失或循环时，编译报错。

<a id="std-table"></a>

## `std.table`

### 输入

除 `columns` 外，下表中的命名参数也可用于 Tysty 的 `table`。`columns` 的取值范围见各自条目。

`columns`、`rows` 和三种间距参数均接受 `auto`、非负整数、相对长度、`fr` 或尺寸数组。整数表示相应数量的 `auto` 尺寸，单个尺寸相当于单项数组。行及间距尺寸不足时，重复最后一个尺寸。`inset`、`align`、`fill` 和 `stroke` 的数组按列指定，函数 `(x, y) => ...` 按单元格指定。坐标从零开始，首行表头也计入 `y`。

| 参数 | 默认值 | 用法 | 示例 |
| --- | --- | --- | --- |
| `columns` | `()`（一列） | 列数或各列宽度。 | `#std.table(columns: (auto, 1fr), [A], [B])` |
| `rows` | `()`（按内容定高） | 指定各行高度。 | `#std.table(rows: (24pt, auto), [A], [B])` |
| `gutter` | `()`（无间距） | 同时设置行间距和列间距。 | `#std.table(columns: 2, gutter: 4pt, [A], [B], [C], [D])` |
| `column-gutter` | `()`（无间距） | 设置列间距，优先于 `gutter`。 | `#std.table(columns: 2, column-gutter: 8pt, [A], [B])` |
| `row-gutter` | `()`（无间距） | 设置行间距，优先于 `gutter`。 | `#std.table(row-gutter: 8pt, [A], [B])` |
| `inset` | `5pt` | 单元格内边距。相对长度应用于四边，字典可用 `x`、`y` 或指定边，也可传数组或函数。 | `#std.table(inset: (x: 8pt, y: 3pt), [A])` |
| `align` | `auto` | 单元格内容对齐。用 `auto` 继承外层对齐，或传入对齐值、数组、函数。 | `#std.table(columns: 2, align: (left, right + horizon), [Name], [3])` |
| `fill` | `none` | 单元格背景。接受颜色、渐变、平铺图案、数组或函数。`none` 表示透明。 | `#std.table(fill: (x, y) => if calc.even(y) { luma(235) }, [A], [B])` |
| `stroke` | `1pt + black` | 单元格描边。接受长度、颜色、渐变、平铺图案、描边、按边字典、数组或函数。`none` 去掉描边。 | `#std.table(stroke: (bottom: 0.5pt + gray), [A], [B])` |
| `..content` | 无位置参数 | 按行放入内容。用 `std.table.cell` 定位、合并或设置单格样式，用 `std.table.header` 和 `std.table.footer` 标记表头与表尾，用 `std.table.hline` 和 `std.table.vline` 绘制局部表线。 | `#std.table(columns: 2, std.table.header([Name], [Qty]), [Pen], [3])` |

[Typst 表格参数与子元素](https://typst.app/docs/reference/model/table/) · [尺寸与间距](https://typst.app/docs/reference/layout/grid/#sizing-the-tracks)

`mksheet` 可先计算数据，再将计算出的表头放入可重复的原生表头。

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

### 输出

返回 `content`。上述示例显示 `qty`、`total` 两列表头和数据 `3, 15`，表头在分页时重复。

<a id="task"></a>

## `task`

```text
task(label, supplied, ..status, priority: 0, deps: auto, title)
```

### 输入

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `label` | `label` | 必填 |
| `title` | `content` | 必填 |
| `supplied` | `declaration` | 必填 |
| `..status` | `arguments` | `()` |
| `priority` | `int` | `0` |
| `deps` | `array<label> / auto` | `auto` |

#### `label`

附在任务标题上的 Typst 标签。可用于 `deps` 和日历选择，也可以从文档中的其他位置跳转到该任务。以标签为 `<draft>` 的任务为例：

```typst
#link(<draft>)[查看发布说明草稿]
```

#### `title`

显示标题内容，也用于日历和时间轴。

#### `supplied`

首个状态、repeated 或 summary 声明。

#### `..status`

后续状态，按发生顺序输入。

#### `priority`

任务优先级数值。

#### `deps`

依赖任务的 label 数组；auto 表示无依赖。

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#show list: todo-list
- #task(<design>, todo(d(1), d(2), d(8)), wip(d(3)), done(d(5)), [Design])
- #task(<build>, todo(d(1), d(6), d(12)), priority: 1, deps: (<design>,), [Build]) — implementation
```

### 输出

返回任务标题 `content`，并登记任务标签与状态历史。最后一个声明提供当前状态。缺少状态所需字段时，报告状态转移不连续。

<a id="todo"></a>

## `todo`

```text
todo(opened, scheduled, deadline)
```

建立计划。

**返回值**: declaration.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `opened` | `datetime` | 必填 |
| `scheduled` | `datetime` | 必填 |
| `deadline` | `datetime` | 必填 |

#### `opened`

创建时间。

#### `scheduled`

计划开始时间。

#### `deadline`

截止时间。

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

记录开始执行，继承创建时间和截止时间。

**返回值**: declaration.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `started` | `datetime` | 必填 |

#### `started`

实际开始时间。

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

记录暂停等待。

**返回值**: declaration.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `suspended` | `datetime` | 必填 |
| `reason` | `str` | 必填 |

#### `suspended`

暂停时间。

#### `reason`

等待原因。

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

记录完成；完成耗时可由 closed 与 started 的差计算。

**返回值**: declaration.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `closed` | `datetime` | 必填 |

#### `closed`

完成时间。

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

记录开始执行后的失败或放弃。

**返回值**: declaration.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `closed` | `datetime` | 必填 |
| `reason` | `str` | 必填 |

#### `closed`

结束时间。

#### `reason`

失败原因。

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

更新截止时间并记录延期时间和原因。

**返回值**: declaration.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `deadline` | `datetime` | 必填 |
| `deferred` | `datetime` | 必填 |
| `reason` | `str` | 必填 |

#### `deadline`

新的截止时间。

#### `deferred`

延期发生时间。

#### `reason`

延期原因。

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

记录开始执行前的取消。

**返回值**: declaration.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `closed` | `datetime` | 必填 |
| `reason` | `str` | 必填 |

#### `closed`

取消时间。

#### `reason`

取消原因。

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

记录重新开启。后续执行可用 todo 重新建立计划，再接 wip。

**返回值**: declaration.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `opened` | `datetime` | 必填 |
| `reason` | `str` | 必填 |

#### `opened`

重新开启时间。

#### `reason`

重启原因。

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

定义重复任务。每隔 freq 天执行一次，period 为每次持续时间。日历和时间轴仅显示执行时间点。

**返回值**: declaration.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `start` | `datetime` | 必填 |
| `period` | `duration` | 必填 |
| `times` | `int` | 必填 |
| `freq` | `int` | 必填 |

#### `start`

首次执行时间。

#### `period`

每次执行的持续时间。

#### `times`

总次数；0 表示无限。

#### `freq`

每隔多少天执行，须为正数。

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

定义子列表汇总任务。统计规则为普通任务中仅 done 算完成，重复和汇总任务不计数。

配合 `#show list: todo-list` 显示汇总。下面的父任务显示 `1/2 (50%)`。

**返回值**: declaration.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `format` | `str` | 必填 |

#### `format`

支持 {done}、{total}、{percent}；无任务时为 0、0、—。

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

作为列表 show 规则，在任务正文前显示当前状态或汇总结果。普通列表项保持原样。

**返回值**: content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |
| `names` | `dictionary` | `(:)` |

#### `body`

show list 传入的列表。

#### `names`

自定义 todo、wip、waiting、done、failed、deferred、cancelled、restart、repeated 的显示名称，值为 str 或 content；未指定时使用大写英文名。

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

在 `context` 中返回任务记录数组。

| 字段 | 类型 | 含义 |
| --- | --- | --- |
| `label` | `label` | 任务标识。 |
| `title` | `content` | 任务标题。 |
| `priority` | `int` | 优先级。 |
| `deps` | 标签数组 | 前置任务的标签。 |
| `kind` | 枚举记录 | 通过 `kind.variant` 读取任务类型，通过 `kind.payload` 读取对应数据。 |
| `loc` | `location` | 任务的声明位置。 |

| `kind.variant` | `kind.payload` 中的字段 |
| --- | --- |
| `"normal"` | `status` 为当前状态枚举，`history` 为按声明顺序排列的先前状态枚举数组。 |
| `"repeated"` | `start` 为首次发生时间（`datetime`），`period` 为持续时长（`duration`），`times` 为发生次数（`int`，`0` 表示无限重复），`freq` 为重复间隔天数（`int`）。 |
| `"summary"` | `format` 为汇总显示格式（`str`）。 |

普通任务通过 `kind.payload.status.variant` 读取状态名，通过
`kind.payload.status.payload` 读取状态字段。`history` 中的每项也有相同结构。
下表的日期和时间字段均为 `datetime`，`reason` 为 `str`。

| 状态名 | 状态字段 |
| --- | --- |
| `"todo"` | `opened`、`scheduled`、`deadline` |
| `"wip"` | `opened`、`started`、`deadline` |
| `"waiting"` | `opened`、`started`、`suspended`、`deadline`、`reason` |
| `"done"` | `opened`、`started`、`closed` |
| `"failed"` | `opened`、`started`、`closed`、`deadline`、`reason` |
| `"deferred"` | `opened`、`started`、`deferred`、`deadline`、`reason` |
| `"cancelled"` | `opened`、`closed`、`reason` |
| `"restart"` | `opened`、`reason` |

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#task(<work>, todo(d(1), d(2), d(10)), [Work])
#context {
  let selected = todos().filter(item => item.label == <work>)
  let item = selected.first()
  if item.kind.variant == "normal" {
    let status = item.kind.payload.status
    [#item.title（#status.variant）]
  }
}
```

<a id="mkcalendar"></a>

## `mkcalendar`

```text
mkcalendar(m: datetime.today(), todos: (), week-start: 1)
```

显示月历，仅列出显式指定的未结束任务，不读取历史状态。标题可点击回原文；DONE、FAILED、CANCELLED 和 summary 不展示。TODO 从 scheduled 到 deadline，WIP/WAITING/DEFERRED 从 started 到当前 deadline，起止日期均占一格；RESTART 在 opened 当天显示单日项，重复任务按每次发生日期显示（没有逐次完成记录）。跨周横条拆段，以左右箭头表示延续；重叠任务自动分行。月首和月尾补齐完整周，相邻月份日期显示为灰色。支持 PDF 和 HTML。重复选择会去重，未知或重复定义的任务标识、无效日期区间会报错。

**返回值**: content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `m` | `datetime` | `datetime.today()` |
| `todos` | `array<label>` | `()` |
| `week-start` | `int` | `1` |

#### `m`

选择显示的月份，须含年月日。示例 `#mkcalendar(m: datetime(year: 2026, month: 12, day: 1))`。

#### `todos`

选择任务，每个标签须匹配唯一任务。默认显示空月历。声明 `<work>` 后可调用 `#mkcalendar(todos: (<work>,))`。

#### `week-start`

每周起始日取 1 至 7，周一为 1。示例 `#mkcalendar(week-start: 7)` 将周日放在首列。

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#task(<work>, todo(d(1), d(2), d(10)), [Work])
#mkcalendar(m: d(1), todos: (<work>,), week-start: 1)
```

<a id="mktimeline"></a>

## `mktimeline`

```text
mktimeline(from, to, todos: (), label-width: 12em)
```

显示所选任务的状态历史，每个任务占一行。未完成事项从首次 WIP 延伸到最新 DDL，逾期时继续展示到 Today；Done 事项展示从最初 TODO 到 Done 的完整历史。WIP 为实心横条，Waiting 为虚线，TODO 阶段及未来部分使用浅色。deferred 仅更新 DDL，延续此前的执行状态。金色竖线标记最后一次 DDL；尚未 WIP 的 TODO 只显示 DDL 标记。Duration 为首次 WIP 到 DDL 的天数，结束事项则为 TODO 到关闭时间的天数，包含 Waiting，且不受视窗裁剪影响。重复事项在同一行显示各次出现的竖线，Duration 为 `–`；summary 不展示。刻度落在自然边界（午夜、整点或一刻钟），所有标记共用线性时间映射。时间范围左闭右开，超出范围的区间截断；仅当当前日期位于时间范围内时才显示 Today 标记。状态历史必须按时间顺序声明。

支持 PDF、SVG、PNG 和 HTML。HTML 使用 CSS 绘制时间线，宽度不足时可横向滚动。

**返回值**: content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `from` | `datetime` | 必填 |
| `to` | `datetime` | 必填 |
| `todos` | `array<label>` | `()` |
| `label-width` | `length` | `12em` |

#### `from`

包含在视窗内的开始时间，须含年月日。`#mktimeline(d(1), d(20))` 从下例定义的 12 月 1 日开始。

#### `to`

视窗的结束时间，必须晚于 `from`。`#mktimeline(d(1), d(15))` 的视窗在 12 月 15 日零点结束，该时刻不计入视窗。

#### `todos`

选择任务，每个标签须匹配唯一任务。`#mktimeline(d(1), d(20), todos: (<work>,))` 选择下例的 `<work>`。

尚未结束的普通任务需要在状态历史中提供截止日期。`restart` 沿用此前最近一次截止日期。
如果历史中没有截止日期，`mktimeline` 会报告依赖未满足，并给出任务标签。

#### `label-width`

任务名称列宽。`#mktimeline(d(1), d(20), todos: (<work>,), label-width: 10em)` 将其设为 `10em`。

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#task(<work>, todo(d(1), d(2), d(10)), [Work])
#task(<review>, repeated(d(1), duration(hours: 1), 3, 7), [Review])
#mktimeline(d(1), d(20), todos: (<work>, <review>), label-width: 10em)
```

<a id="flatten"></a>

## `flatten`

```text
flatten(items)
```

将任意层级的嵌套数组展平；保留非数组元素及顺序，空数组不产生元素。

**返回值**: array.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `items` | `array` | 必填 |

#### `items`

待展平的数组。

```typst
#import "@preview/tysty:0.2.0": *
#assert(flatten((1, (2, (3,)), (), 4)) == (1, 2, 3, 4))
```

<a id="walk-list"></a>

## `walk-list`

```text
walk-list(body, visit)
```

递归转换项目符号列表，先访问父项再访问子项，返回保留嵌套结构的 content。

**返回值**: content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |
| `visit` | `function` | 必填 |

#### `body`

原始列表内容或 show list 接收的列表。

#### `visit`

(item, depth) => list.item；最外层 depth 为 0，返回 item 保持原样。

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

在 `context` 中按文档顺序返回文档记录数组。`current` 的读取方法在有当前文档时返回相同结构的记录。

| 字段 | 类型 | 含义 |
| --- | --- | --- |
| `id` | `str` | 唯一文档 ID。 |
| `parent-id` | `str` | 父文档 ID。根文档在此记录自己的 ID。 |
| `file-path` | `str` | 源文件路径或 URI。 |
| `title` | `content` | 带格式的标题。 |
| `normalized-title` | `str` | 标题的纯文本形式。 |
| `authors` | 字符串或作者记录的数组 | 按传入顺序排列的作者。 |
| `date` | `datetime` | 文档日期。 |
| `lang` | `str` | 语言标识。 |
| `version` | `str` | 文档版本。 |
| `doi` | `str` | 数字对象标识符。 |
| `abstract` | `str` | 摘要。 |
| `keywords` | 字符串数组 | 关键词。 |
| `license` | `str` | 许可证标识或文本。 |
| `description` | `str` | 描述。 |
| `cover_image` | `img` | 封面图像。 |
| `category` | `category` | 文档类别及其元数据。 |
| `tags` | 标签记录数组 | 文档的标签。 |
| `tlb` | `dictionary` | Table of extensive fields。通过 `meta` 或 `entry` 传入、可跨文档读取的自定义元数据。 |

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#context {
  for doc in documents() {
    par[#doc.title（#doc.id）]
  }
}
```

<a id="meta"></a>

## `meta`

```text
meta(id:, title:, authors:, parent-id: auto, file-path: "(no link (uri))", date: datetime.today(), lang: "en_US", version: "0.0.1", doi: "(none)", abstract: "", keywords: (), license: "apache-v2", description: "", cover_image: img.null, category: category.null, tags: (), tlb: (:))
```

声明元数据并选择当前文档；不渲染标题，不注册引用目标。

**返回值**: 包含元数据及状态更新的 content.

**错误**: 文档 ID 重复；字段类型不匹配；作者、标签或关键词元素类型不匹配。

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `id` | `str` | 必填 |
| `title` | `content` | 必填 |
| `authors` | `array<str / author>` | 必填 |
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

唯一文档 ID；渲染时同时占用同名索引标签。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "unique-note", title: [Note], authors: ())
```

#### `title`

文档标题；纯文本字段 normalized-title 自动计算。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [*Formatted* title], authors: ())
```

#### `authors`

作者姓名或 author 实例；允许空数组。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ("Alice", "Bob"))
```

#### `parent-id`

父文档 ID。meta 中 auto 表示根；entry 省略时继承当前文档，显式 auto 则建立根。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), parent-id: auto)
```

#### `file-path`

源文件路径，与 set-base 设置的前缀拼接。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), file-path: "notes/note.typ")
```

#### `date`

发布日期；由 doc-heading 的默认信息区域显示。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), date: datetime(year: 2026, month: 11, day: 28))
```

#### `lang`

文档语言元数据；与 html.chrome.lang 独立。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), lang: "zh_CN")
```

#### `version`

文档版本。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), version: "1.2.0")
```

#### `doi`

文档 DOI 元数据。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), doi: "10.1234/example")
```

#### `abstract`

摘要；仅封面模式显示。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), abstract: "A short abstract.")
```

#### `keywords`

检索关键词；PDF 封面也将其写入文档属性。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), keywords: ("notes", "research"))
```

#### `license`

许可证元数据。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), license: "CC-BY-4.0")
```

#### `description`

描述元数据；PDF 封面也使用此字段。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), description: "Research notebook")
```

#### `cover_image`

封面图片值；渲染封面时要求引用的图片文件存在。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), cover_image: (img.path)("cover.png"))
```

#### `category`

出版物类别及其数据。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), category: (category.book)(publisher: "Example", isbn: "9780000000000", edition: "1"))
```

#### `tags`

直接关联的标签；数组元素必须为 tag 实例。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#meta(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))
```

#### `tlb`

`tlb` 的全称是 **table of extensive fields**。传入自定义元数据字典后，同一次编译中的其他文档可以通过 `documents()` 按 `id` 找到该文档记录，再读取 `doc.tlb`。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: (), tlb: (status: "draft", revision: 2))
```

<a id="entry"></a>

## `entry`

```text
entry(..fields, cover: false, content)
```

声明文档，渲染原生标题或封面、正文及引用目标；不恢复之前的当前文档。

**返回值**: 上下文 content；bundle 输出中为路由页面.

**错误**: 与 meta 相同的元数据错误。new-page 等渲染选项不属于元数据字段。

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `id` | `str` | 必填 |
| `title` | `content` | 必填 |
| `authors` | `array<str / author>` | 必填 |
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
| `content` | `content` | 必填 |

#### `id`

唯一文档 ID；渲染时同时占用同名索引标签。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "unique-note", title: [Note], authors: ())[]
```

#### `title`

文档标题；纯文本字段 normalized-title 自动计算。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [*Formatted* title], authors: ())[]
```

#### `authors`

作者姓名或 author 实例；允许空数组。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: ("Alice", "Bob"))[]
```

#### `parent-id`

父文档 ID。meta 中 auto 表示根；entry 省略时继承当前文档，显式 auto 则建立根。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), parent-id: auto)[]
```

#### `file-path`

源文件路径，与 set-base 设置的前缀拼接。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), file-path: "notes/note.typ")[]
```

#### `date`

发布日期；由 doc-heading 的默认信息区域显示。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), date: datetime(year: 2026, month: 11, day: 28))[]
```

#### `lang`

文档语言元数据；与 html.chrome.lang 独立。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), lang: "zh_CN")[]
```

#### `version`

文档版本。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), version: "1.2.0")[]
```

#### `doi`

文档 DOI 元数据。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), doi: "10.1234/example")[]
```

#### `abstract`

摘要；仅封面模式显示。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), abstract: "A short abstract.")[]
```

#### `keywords`

检索关键词；PDF 封面也将其写入文档属性。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), keywords: ("notes", "research"))[]
```

#### `license`

许可证元数据。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), license: "CC-BY-4.0")[]
```

#### `description`

描述元数据；PDF 封面也使用此字段。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), description: "Research notebook")[]
```

#### `cover_image`

封面图片值；渲染封面时要求引用的图片文件存在。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), cover_image: (img.path)("cover.png"))[]
```

#### `category`

出版物类别及其数据。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), category: (category.book)(publisher: "Example", isbn: "9780000000000", edition: "1"))[]
```

#### `tags`

直接关联的标签；数组元素必须为 tag 实例。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#entry(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))[]
```

#### `tlb`

`tlb` 的全称是 **table of extensive fields**。传入自定义元数据字典后，同一次编译中的其他文档可以通过 `documents()` 按 `id` 找到该文档记录，再读取 `doc.tlb`。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), tlb: (status: "draft", revision: 2))[]
```

#### `cover`

用包含标题、封面图片和摘要的封面替代普通标题；作者、日期和标签由 doc-heading 显示。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: (), cover: true, abstract: "Summary")[Body.]
```

#### `content`

位置参数，文档正文；bundle 中产生页面的 entry 不得放入其他页面正文。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: ())[Document body.]
```

<a id="chrome"></a>

## `chrome`

```text
chrome(body, css: none, ..options)
```

按输出目标选择 PDF、单文件 HTML 或 bundle 页面外观。

**返回值**: content.

**示例目标**: `html`.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |
| `css` | `str / none` | `none` |
| `..options` | `named arguments` | `()` |

#### `body`

被包装的文档内容；show 规则自动传入。

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: chrome
#entry(id: "note", title: [Note], authors: ())[Body.]
```

#### `css`

字符串用于更新全局 html.stylesheet；none 保持原值。HTML 与 bundle 使用其最终值。

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: chrome.with(css: "body { color: navy; }")
#entry(id: "note", title: [Note], authors: ())[Body.]
```

#### `..options`

转发给所选渲染器。HTML 接受 title、lang、css-href；PDF 和 bundle 不接受额外选项。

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

由 render.typ 根据输出目标分派到 pdf.doc-heading 或 html.doc-heading。为文档标题添加源文件链接，并在下方显示作者、日期和标签，以 ` · ` 分隔；目录条目不显示这些装饰。

适用于 `entry` 或 `mkdoc` 产生的文档标题，包括封面标题；不装饰普通正文标题。PDF 信息行使用 `8pt`，自带 HTML 样式使用 `0.8rem`。封面中的标题与来源链接整体居中。

**返回值**: content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |
| `details` | `function / none` | 作者 · 日期 · 标签 |

#### `body`

包含文档标题的内容。

```typst
#import "@preview/tysty:0.2.0": *
#show: chrome
#show: doc-heading
#set-base("https://example.com/notes/")
#entry(id: "note", title: [Note], authors: ("Alice",), date: datetime(year: 2026, month: 11, day: 28), file-path: "note.typ")[Body.]
```

#### `details`

接受文档记录并返回标题下方内容的函数；`none` 隐藏该区域。PDF 与 HTML 各自处理布局。默认函数显示作者、日期和标签；无作者或标签时省略对应部分及分隔符。

```typst
#import "@preview/tysty:0.2.0": *
#show: chrome
#show: doc-heading.with(details: doc => [Revision #doc.version])
#entry(id: "note", title: [Note], authors: (), version: "1.2.0")[Body.]
```

隐藏信息：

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

设置源文件链接前缀。

**返回值**: 上下文状态更新 content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `p` | `str` | 必填 |

#### `p`

与 file-path 拼接的前缀；需要分隔符时自行包含。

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

在正文前保存当前文档，正文结束后恢复。

**返回值**: content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |
| `offset` | `bool` | `PDF: true; HTML/bundle: false` |

#### `body`

在临时文档作用域中渲染的内容；include 路径在调用位置解析。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#embed[#entry(id: "child", title: [Note], authors: (), parent-id: "note")[Body.]]
```

#### `offset`

为 true 时，将正文内继承的标题偏移增加一级。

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

在正文前保存当前文档，正文结束后恢复。

**返回值**: content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |
| `offset` | `bool` | `true` |

#### `body`

在临时文档作用域中渲染的内容；include 路径在调用位置解析。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#pdf.embed[#entry(id: "child", title: [Note], authors: (), parent-id: "note")[Body.]]
```

#### `offset`

为 true 时，将正文内继承的标题偏移增加一级。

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

在正文前保存当前文档，正文结束后恢复。

**返回值**: content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |
| `offset` | `bool` | `false` |

#### `body`

在临时文档作用域中渲染的内容；include 路径在调用位置解析。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#html.embed[#entry(id: "child", title: [Note], authors: (), parent-id: "note")[Body.]]
```

#### `offset`

为 true 时，将正文内继承的标题偏移增加一级。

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

在正文前保存当前文档，正文结束后恢复。

**返回值**: content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |
| `offset` | `bool` | `false` |

#### `body`

在临时文档作用域中渲染的内容；include 路径在调用位置解析。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#ssg.embed[#entry(id: "child", title: [Note], authors: (), parent-id: "note")[Body.]]
```

#### `offset`

为 true 时，将正文内继承的标题偏移增加一级。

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

重置标题计数器，将继承的偏移增加一级，并在正文标题编号中去除文档前缀。

**返回值**: content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |
| `pattern` | `str / function / none` | `none` |
| `..rest` | `heading named options` | `()` |

#### `body`

需要设置标题的内容；show 规则放在 entry 正文内。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: ())[
  #show: num
  = Section
]
```

#### `pattern`

编号模式或回调；none 禁用编号。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "note", title: [Note], authors: ())[
  #show: num.with(pattern: "1.")
  = First
  == Details
]
```

#### `..rest`

转发给 set heading；不得重复传入 offset 或 numbering。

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

渲染当前文档并将其 ID 注册为索引目标；自动 mkdoc 在 bundle 中使用 SSG 路由。

**返回值**: content.

**错误**: 未声明元数据；索引标签重复。

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `content` | `content` | 必填 |
| `new-page` | `bool` | `true` |
| `cover` | `bool` | `false` |

#### `content`

在当前文档标题或封面后渲染的正文；先调用 meta。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#mkdoc[Body.]
```

#### `new-page`

PDF 中请求新页；HTML 接受但忽略此参数。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#mkdoc(new-page: false)[Continuous content.]
```

#### `cover`

渲染封面，替代普通文档标题。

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

渲染当前文档并将其 ID 注册为索引目标；自动 mkdoc 在 bundle 中使用 SSG 路由。

**返回值**: content.

**错误**: 未声明元数据；索引标签重复。

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `content` | `content` | 必填 |
| `new-page` | `bool` | `true` |
| `cover` | `bool` | `false` |

#### `content`

在当前文档标题或封面后渲染的正文；先调用 meta。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#pdf.mkdoc[Body.]
```

#### `new-page`

PDF 中请求新页；HTML 接受但忽略此参数。

```typst
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#pdf.mkdoc(new-page: false)[Continuous content.]
```

#### `cover`

渲染封面，替代普通文档标题。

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

渲染当前文档并将其 ID 注册为索引目标；自动 mkdoc 在 bundle 中使用 SSG 路由。

**返回值**: content.

**示例目标**: `html`.

**错误**: 未声明元数据；索引标签重复。

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `content` | `content` | 必填 |
| `new-page` | `bool` | `true` |
| `cover` | `bool` | `false` |
| `ssg` | `bool` | `false` |

#### `content`

在当前文档标题或封面后渲染的正文；先调用 meta。

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#html.mkdoc[Body.]
```

#### `new-page`

PDF 中请求新页；HTML 接受但忽略此参数。

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#html.mkdoc(new-page: false)[Continuous content.]
```

#### `cover`

渲染封面，替代普通文档标题。

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#meta(id: "note", title: [Note], authors: ())
#html.mkdoc(cover: true)[Body.]
```

#### `ssg`

使用站点顶栏、网格布局和页内目录；目录包含文档主标题和允许进入目录的正文标题；本身不生成 bundle 页面。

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

渲染当前文档封面并注册索引目标；不加入已渲染文档阅读序列。

**返回值**: content.

**参数**: 无。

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

渲染当前文档封面并注册索引目标；不加入已渲染文档阅读序列。

**返回值**: content.

**参数**: 无。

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

渲染当前文档封面并注册索引目标；不加入已渲染文档阅读序列。

**返回值**: content.

**示例目标**: `html`.

**参数**: 无。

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

PDF 和单文件 HTML 使用原生标题目录；bundle 页面使用 ssg.mkoutline，参数见对应条目。

**返回值**: 上下文 content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `title` | `content / str / none / auto` | `auto` |
| `target` | `selector / function / label / location` | `heading` |
| `depth` | `int / none` | `none` |
| `indent` | `auto / relative length / function` | `auto` |

#### `title`

目录标题。

```typst
#import "@preview/tysty:0.2.0": *
#mkoutline(title: [Contents])
#entry(id: "note", title: [Note], authors: ())[Body.]
```

#### `target`

元素选择器；子文档和标签视图将其与文档标题集合求交。

```typst
#import "@preview/tysty:0.2.0": *
#mkoutline(target: heading.where(outlined: true))
#entry(id: "note", title: [Note], authors: ())[Body.]
```

#### `depth`

最大的绝对标题层级；none 不限制深度。

```typst
#import "@preview/tysty:0.2.0": *
#mkoutline(depth: 2)
#entry(id: "note", title: [Note], authors: ())[Body.]
```

#### `indent`

原生目录缩进。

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

为已渲染文档标题生成原生目录；遵循 outlined: false，空分组不产生目录。

**返回值**: 上下文 content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `title` | `content / str / none / auto` | `none` |
| `target` | `selector / function / label / location` | `heading` |
| `depth` | `int / none` | `none` |
| `indent` | `auto / relative length / function` | `auto` |

#### `title`

目录标题。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "root", title: [Root], authors: ())[#render-children(title: [Contents])]
#entry(id: "child", parent-id: "root", title: [Child], authors: ())[]
```

#### `target`

元素选择器；子文档和标签视图将其与文档标题集合求交。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "root", title: [Root], authors: ())[#render-children(target: heading.where(outlined: true))]
#entry(id: "child", parent-id: "root", title: [Child], authors: ())[]
```

#### `depth`

最大的绝对标题层级；none 不限制深度。

```typst
#import "@preview/tysty:0.2.0": *
#entry(id: "root", title: [Root], authors: ())[#render-children(depth: 2)]
#entry(id: "child", parent-id: "root", title: [Child], authors: ())[]
```

#### `indent`

原生目录缩进。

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

为已渲染文档标题生成原生目录；遵循 outlined: false，空分组不产生目录。

**返回值**: 上下文 content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `tree` | `tag tree` | 必填 |
| `title` | `content / str / none / auto` | `none` |
| `target` | `selector / function / label / location` | `heading` |
| `depth` | `int / none` | `none` |
| `indent` | `auto / relative length / function` | `auto` |

#### `tree`

tag.register 返回的树；选项分别应用于各标签下的文档目录。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#render-tags(topics)
#entry(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))[Body.]
```

#### `title`

目录标题。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#render-tags(topics, title: [Contents])
#entry(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))[Body.]
```

#### `target`

元素选择器；子文档和标签视图将其与文档标题集合求交。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#render-tags(topics, target: heading.where(outlined: true))
#entry(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))[Body.]
```

#### `depth`

最大的绝对标题层级；none 不限制深度。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#render-tags(topics, depth: 2)
#entry(id: "note", title: [Note], authors: (), tags: (topics.children.science.tag,))[Body.]
```

#### `indent`

原生目录缩进。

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

注册唯一字符串索引标签并显示内容。

**返回值**: content.

**错误**: 标签重复。

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `label` | `str` | 必填 |
| `content` | `content` | 必填 |

#### `label`

唯一标签；文档 ID 也占用标签。

```typst
#import "@preview/tysty:0.2.0": *
#mkindex("term")[Term]
```

#### `content`

索引位置显示的内容。

```typst
#import "@preview/tysty:0.2.0": *
#mkindex("term")[*Indexed content*]
```

<a id="lookup"></a>

## `lookup`

```text
lookup(label, content)
```

创建链接并记录反向引用；存在当前文档时记录其 ID，支持前向引用。

**返回值**: content.

**错误**: 目标不存在。

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `label` | `str` | 必填 |
| `content` | `content` | 必填 |

#### `label`

已注册的目标标签。

```typst
#import "@preview/tysty:0.2.0": *
#lookup("term")[Reference]
#mkindex("term")[Term]
```

#### `content`

链接文本。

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

按文档顺序查询索引目标；记录包含 label、loc、content 和 lookup(content)，记录方法不产生反向引用。

**返回值**: 索引记录数组；需要 context.

**参数**: 无。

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

通过 indexers() 返回的索引记录创建普通链接。

**返回值**: content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `content` | `content` | 必填 |

#### `content`

链接文本；不记录反向引用。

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

查询全部引用记录；无参数。记录包含 label、loc、content 和 ctx；ctx.variant 为 doc 或 null，doc 的 ctx.payload 为文档 ID。

**返回值**: 反向引用记录数组；需要 context.

**参数**: 无。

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

查询指定索引标签的引用；无匹配项时返回空数组。

**返回值**: 反向引用记录数组；需要 context.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `label` | `str` | 必填 |

#### `label`

用于过滤的目标索引标签。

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

构造作者记录；全部字段为必填字符串，允许空字符串。

**返回值**: author.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `name` | `str` | 必填 |
| `affiliation` | `str` | 必填 |
| `email` | `str` | 必填 |
| `home` | `str` | 必填 |
| `orcid` | `str` | 必填 |

#### `name`

显示姓名。

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
```

#### `affiliation`

所属机构。

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
```

#### `email`

电子邮件元数据。

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
```

#### `home`

作者链接使用的主页 URL。

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
```

#### `orcid`

ORCID 元数据。

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
```

<a id="authorupdate"></a>

## `author.update`

```text
(author.update)(instance, ..fields)
```

返回替换指定字段后的已验证副本。

**返回值**: author.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `instance` | `author` | 必填 |
| `..fields` | `author named fields` | `()` |

#### `instance`

原作者实例；保持不变。

```typst
#import "@preview/tysty:0.2.0": *
#let alice = (author.new)(name: "Alice", affiliation: "Lab", email: "alice@example.com", home: "https://example.com/alice", orcid: "0000-0002-1825-0097")
#let bob = (author.update)(alice, name: "Bob")
```

#### `..fields`

替换字段；接受 author.new 的五个参数。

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

创建预填字段的作者构造函数。

**返回值**: function.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `..defaults` | `author named fields` | `()` |

#### `..defaults`

author.new 的预填字段；其余字段须在调用返回的函数时提供。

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

检查结构类型兼容性，不比较实例相等性；other-type 可含额外字段。

**返回值**: bool.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `other-type` | `record type` | 必填 |

#### `other-type`

与接收者比较的类型。

```typst
#import "@preview/tysty:0.2.0": *
#assert((author.compare)(author))
```

<a id="recordfields"></a>

## `record.fields`

```text
(instance.fields)()
```

递归提取 author、tag 或文档记录的数据字段。

**返回值**: dictionary.

**参数**: 无。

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

构造图片路径变体。

**返回值**: variant 为 "path" 的 img.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `path` | `str` | 必填 |

#### `path`

渲染封面时交给 image() 解析的路径。

```typst
#import "@preview/tysty:0.2.0": *
#let cover = (img.path)("cover.png")
```

<a id="imgdata"></a>

## `img.data`

```text
(img.data)(data)
```

构造图片字节变体。

**返回值**: variant 为 "data" 的 img.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `data` | `bytes` | 必填 |

#### `data`

编码后的图片字节，例如 read(path, encoding: none)。

```typst
#import "@preview/tysty:0.2.0": *
#let cover = (img.data)(bytes("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"20\" height=\"20\"><rect width=\"20\" height=\"20\" fill=\"navy\"/></svg>"))
```

<a id="imgnull"></a>

## `img.null`

```text
img.null
```

表示无图片的现成值；不要调用。

**返回值**: img.

**参数**: 无。

```typst
#import "@preview/tysty:0.2.0": *
#let cover = img.null
```

<a id="categoryjournal"></a>

## `category.journal`

```text
(category.journal)(journal:, volume:, issue:, pages:)
```

构造出版物类别；所列字段全部必填。

**返回值**: variant 为 "journal" 的 category.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `journal` | `str` | 必填 |
| `volume` | `int` | 必填 |
| `issue` | `int` | 必填 |
| `pages` | `str` | 必填 |

#### `journal`

期刊名称。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.journal)(journal: "Example Journal", volume: 1, issue: 2, pages: "1–8")
```

#### `volume`

卷号。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.journal)(journal: "Example Journal", volume: 1, issue: 2, pages: "1–8")
```

#### `issue`

期号。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.journal)(journal: "Example Journal", volume: 1, issue: 2, pages: "1–8")
```

#### `pages`

页码范围。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.journal)(journal: "Example Journal", volume: 1, issue: 2, pages: "1–8")
```

<a id="categoryconference"></a>

## `category.conference`

```text
(category.conference)(conference:, proceedings:)
```

构造出版物类别；所列字段全部必填。

**返回值**: variant 为 "conference" 的 category.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `conference` | `str` | 必填 |
| `proceedings` | `str` | 必填 |

#### `conference`

会议名称。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.conference)(conference: "Example Conference", proceedings: "Proceedings")
```

#### `proceedings`

论文集标题。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.conference)(conference: "Example Conference", proceedings: "Proceedings")
```

<a id="categorybook"></a>

## `category.book`

```text
(category.book)(publisher:, isbn:, edition:)
```

构造出版物类别；所列字段全部必填。

**返回值**: variant 为 "book" 的 category.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `publisher` | `str` | 必填 |
| `isbn` | `str` | 必填 |
| `edition` | `str` | 必填 |

#### `publisher`

出版社。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.book)(publisher: "Example Press", isbn: "9780000000000", edition: "1")
```

#### `isbn`

ISBN。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.book)(publisher: "Example Press", isbn: "9780000000000", edition: "1")
```

#### `edition`

版次。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.book)(publisher: "Example Press", isbn: "9780000000000", edition: "1")
```

<a id="categorybookchapter"></a>

## `category.bookChapter`

```text
(category.bookChapter)(book:, pages:)
```

构造出版物类别；所列字段全部必填。

**返回值**: variant 为 "bookChapter" 的 category.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `book` | `str` | 必填 |
| `pages` | `str` | 必填 |

#### `book`

书名。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.bookChapter)(book: "Example Book", pages: "10–20")
```

#### `pages`

页码范围。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.bookChapter)(book: "Example Book", pages: "10–20")
```

<a id="categorythesis"></a>

## `category.thesis`

```text
(category.thesis)(degree:, university:)
```

构造出版物类别；所列字段全部必填。

**返回值**: variant 为 "thesis" 的 category.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `degree` | `str` | 必填 |
| `university` | `str` | 必填 |

#### `degree`

学位。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.thesis)(degree: "PhD", university: "Example University")
```

#### `university`

大学。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.thesis)(degree: "PhD", university: "Example University")
```

<a id="categoryreport"></a>

## `category.report`

```text
(category.report)(institution:, number:)
```

构造出版物类别；所列字段全部必填。

**返回值**: variant 为 "report" 的 category.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `institution` | `str` | 必填 |
| `number` | `str` | 必填 |

#### `institution`

机构。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.report)(institution: "Example Lab", number: "TR-001")
```

#### `number`

报告编号。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.report)(institution: "Example Lab", number: "TR-001")
```

<a id="categorypreprint"></a>

## `category.preprint`

```text
(category.preprint)(repository:, platform:)
```

构造出版物类别；所列字段全部必填。

**返回值**: variant 为 "preprint" 的 category.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `repository` | `str` | 必填 |
| `platform` | `str` | 必填 |

#### `repository`

仓库。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.preprint)(repository: "arXiv", platform: "arxiv.org")
```

#### `platform`

平台。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.preprint)(repository: "arXiv", platform: "arxiv.org")
```

<a id="categoryblogpost"></a>

## `category.blogPost`

```text
(category.blogPost)(site:, series:)
```

构造出版物类别；所列字段全部必填。

**返回值**: variant 为 "blogPost" 的 category.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `site` | `str` | 必填 |
| `series` | `str` | 必填 |

#### `site`

网站名称。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.blogPost)(site: "Example Blog", series: "Notes")
```

#### `series`

文章系列。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = (category.blogPost)(site: "Example Blog", series: "Notes")
```

<a id="categorynull"></a>

## `category.null`

```text
category.null
```

表示无类别的现成值；不要调用。

**返回值**: category.

**参数**: 无。

```typst
#import "@preview/tysty:0.2.0": *
#let publication = category.null
```

<a id="imgnew"></a>

## `img.new`

```text
(img.new)(variant, ..args)
```

构造指定变体；等价于对应变体构造函数。

**返回值**: img.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `variant` | `str` | 必填 |
| `..args` | `variant payload arguments` | 必填 |

#### `variant`

变体名称；也支持 null。

```typst
#import "@preview/tysty:0.2.0": *
#let value = (img.new)("path", "cover.png")
```

#### `..args`

所选变体条目中列出的数据参数。

```typst
#import "@preview/tysty:0.2.0": *
#let value = (img.new)("path", "cover.png")
```

<a id="imgwith"></a>

## `img.with`

```text
(img.with)(variant, ..defaults)
```

返回预填参数的变体构造函数。

**返回值**: function.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `variant` | `str` | 必填 |
| `..defaults` | `variant payload arguments` | `()` |

#### `variant`

要构造的变体。

```typst
#import "@preview/tysty:0.2.0": *
#let make = (img.with)("path")
#let value = make("cover.png")
```

#### `..defaults`

预填的数据参数。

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

检查枚举类型兼容性。

**返回值**: bool.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `other-type` | `enum type` | 必填 |

#### `other-type`

与接收者比较的类型。

```typst
#import "@preview/tysty:0.2.0": *
#assert((img.compare)(img))
```

<a id="imginstance"></a>

## `img instance`

```text
instance.variant; instance.payload; (instance.fields)()
```

variant 为变体名，payload 为数据；fields() 返回以变体名为键的字典。

**返回值**: str；变体数据；dictionary.

**参数**: 无。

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

构造指定变体；等价于对应变体构造函数。

**返回值**: category.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `variant` | `str` | 必填 |
| `..args` | `variant payload arguments` | 必填 |

#### `variant`

变体名称；也支持 null。

```typst
#import "@preview/tysty:0.2.0": *
#let value = (category.new)("book", publisher: "Example", isbn: "9780000000000", edition: "1")
```

#### `..args`

所选变体条目中列出的数据参数。

```typst
#import "@preview/tysty:0.2.0": *
#let value = (category.new)("book", publisher: "Example", isbn: "9780000000000", edition: "1")
```

<a id="categorywith"></a>

## `category.with`

```text
(category.with)(variant, ..defaults)
```

返回预填参数的变体构造函数。

**返回值**: function.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `variant` | `str` | 必填 |
| `..defaults` | `variant payload arguments` | `()` |

#### `variant`

要构造的变体。

```typst
#import "@preview/tysty:0.2.0": *
#let make = (category.with)("book")
#let value = make(publisher: "Example", isbn: "9780000000000", edition: "1")
```

#### `..defaults`

预填的数据参数。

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

检查枚举类型兼容性。

**返回值**: bool.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `other-type` | `enum type` | 必填 |

#### `other-type`

与接收者比较的类型。

```typst
#import "@preview/tysty:0.2.0": *
#assert((category.compare)(category))
```

<a id="categoryinstance"></a>

## `category instance`

```text
instance.variant; instance.payload; (instance.fields)()
```

variant 为变体名，payload 为数据；fields() 返回以变体名为键的字典。

**返回值**: str；变体数据；dictionary.

**参数**: 无。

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

创建标签树；每个节点包含 tag 和 children，注册不渲染内容。

**返回值**: dictionary：(tag: tag, children: dictionary).

**错误**: 树或子节点不是字典。

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `namespace` | `str` | 必填 |
| `tree` | `dictionary` | 必填 |

#### `namespace`

根标签名及确定性 ID 命名空间。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("research", (:))
```

#### `tree`

嵌套字典；叶子使用 (:)；键作为标签名称。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (physics: (:),), arts: (:)))
```

<a id="tagsub"></a>

## `tag.sub`

```text
(instance.sub)(name)
```

创建具有确定性 ID 的子标签；不修改已有 tree.children 字典。

**返回值**: tag.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `name` | `str` | 必填 |

#### `name`

子标签名称。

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

查询直接关联此标签的已声明文档，包括未渲染文档；不包含仅关联后代标签的文档。

**返回值**: 文档记录数组；需要 context.

**参数**: 无。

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

id 为确定性字符串，name 为标签名，_parent 为父 ID（根节点为注册命名空间）；documents 为底层状态记录，get-doc 查询文档元数据。

**返回值**: 标签字段.

**参数**: 无。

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

底层记录构造接口；优先使用 tag.register 与 tag.sub；update/with 与 author 记录方法相同。

**返回值**: tag；tag；function.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `_parent` | `str` | 必填 |
| `id` | `str` | 必填 |
| `name` | `str` | 必填 |
| `documents` | `state record` | 必填 |
| `instance` | `tag` | 必填 |
| `..fields` | `tag named fields` | `()` |
| `..defaults` | `tag named fields` | `()` |

#### `_parent`

_parent 必填字段。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let source = topics.tag
#let copy = (tag.new)(_parent: source._parent, id: source.id, name: source.name, documents: source.documents)
```

#### `id`

id 必填字段。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let source = topics.tag
#let copy = (tag.new)(_parent: source._parent, id: source.id, name: source.name, documents: source.documents)
```

#### `name`

name 必填字段。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let source = topics.tag
#let copy = (tag.new)(_parent: source._parent, id: source.id, name: source.name, documents: source.documents)
```

#### `documents`

documents 必填字段。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let source = topics.tag
#let copy = (tag.new)(_parent: source._parent, id: source.id, name: source.name, documents: source.documents)
```

#### `instance`

调用 update 时复制的记录。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let copy = (tag.update)(topics.tag, name: "Renamed")
```

#### `..fields`

update 的替换字段。

```typst
#import "@preview/tysty:0.2.0": *
#let topics = (tag.register)("topics", (science: (:),))
#let copy = (tag.update)(topics.tag, name: "Renamed")
```

#### `..defaults`

with 的预填字段。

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

读取当前位置的文档；初始值为 (:)。

在 `context` 中返回[文档记录](#documents)。没有当前文档时，返回空字典 `(:)`。

**参数**: 无。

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

读取编译结束时的当前文档。

在 `context` 中返回[文档记录](#documents)。没有当前文档时，返回空字典 `(:)`。

**参数**: 无。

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

读取指定位置的当前文档。

在 `context` 中返回[文档记录](#documents)。没有当前文档时，返回空字典 `(:)`。

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `loc` | `location / label` | 必填 |

#### `loc`

要查询的位置或标签。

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

替换当前栈顶记录；返回的内容须插入文档。

**返回值**: 状态更新 content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `value` | `document record / function` | 必填 |

#### `value`

替换记录，或接受旧记录的回调；声明文档使用 meta/entry。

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

压入当前文档的副本；通常由 embed 管理。

**返回值**: 状态更新 content.

**参数**: 无。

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

弹出当前文档作用域；通常由 embed 管理。

**返回值**: 状态更新 content.

**错误**: 不能退出根作用域。

**参数**: 无。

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

应用 A4 页面设置和文档导航页眉。

**返回值**: content.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |

#### `body`

分页文档内容。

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

构建 html/head/body/main，main 元素的类名为 tysty。

**返回值**: HTML content.

**示例目标**: `html`.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |
| `title` | `str / content` | `"Notebook"` |
| `lang` | `str` | `"en"` |
| `css` | `str / none` | `none` |
| `css-href` | `str / none` | `none` |

#### `body`

主内容。

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: html.chrome
Hello.
```

#### `title`

HTML 文档标题。

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: html.chrome.with(title: "Research notes")
Hello.
```

#### `lang`

HTML 根元素的语言属性。

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: html.chrome.with(lang: "zh")
你好。
```

#### `css`

传入时更新全局 html.stylesheet；不覆盖后续状态更新。

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: html.chrome.with(css: "body { color: navy; }")
Hello.
```

#### `css-href`

外部样式表 URL；none 内联最终样式状态，URL 则输出 link。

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

从最终样式状态生成 tysty.css；各页面自行生成 HTML 外壳；无 css 参数。

**返回值**: bundle content.

**示例目标**: `bundle`.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |

#### `body`

bundle 中的文档和资源。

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

输出一个 HTML 页面，用相对路径链接共享 CSS，并恢复调用者的文档作用域。

**返回值**: bundle 文档 content.

**示例目标**: `bundle`.

**错误**: 页面路径无效。

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `path` | `str` | 必填 |
| `body` | `content` | 必填 |
| `title` | `str / content` | `"Notebook"` |
| `lang` | `str` | `"en"` |

#### `path`

相对 .html 路径；不得含空路径段、. 或 ..。

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: html.bundle
#html.page("guide/index.html")[Guide.]
```

#### `body`

页面内容。

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: html.bundle
#html.page("index.html")[Page *body*.]
```

#### `title`

HTML 文档标题。

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: html.bundle
#html.page("index.html", title: "Guide")[Guide.]
```

#### `lang`

HTML 根元素语言。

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

全局 CSS 状态，初始值为 html.render.css；单文件 HTML 和 bundle 使用其最终值。

**返回值**: 状态记录.

**示例目标**: `html`.

**参数**: 无。

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#(html.stylesheet.update)("body { color: navy; }")
#show: html.chrome
Hello.
```

### HTML 类名

| 类名 | 用途 |
| --- | --- |
| `tysty` | 主内容容器。 |
| `node` | 文档文章容器。 |
| `heading-title` | 文档标题与源文件链接行。 |
| `node-id` | 标题旁的源文件链接。 |
| `details` | 默认或自定义标题信息。 |
| `cover` | 封面头部。 |
| `abstract` | 封面摘要。 |
| `nav` | 上一篇、父文档和下一篇链接。 |
| `breadcrumbs` | 祖先路径。 |
| `page` | SSG 页面外层容器。 |
| `topbar` | SSG 导航与面包屑顶栏。 |
| `layout` | SSG 正文与侧栏布局。 |
| `page-outline` | 当前文档主标题与允许进入目录的正文标题。 |
| `site-outline` | 文档路由树。 |
| `children` | 直接子文档目录。 |
| `tags` | 标签层级和文档目录。 |
| `unrendered` | 站点树中未渲染文档的文本。 |

自带 CSS 的 `.cover .heading-title` 规则使封面标题行居中。追加自定义 CSS 可保留此规则；完整替换样式表时须自行提供所需布局规则。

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

读取当前位置的 CSS。

**返回值**: str；需要 context.

**参数**: 无。

```typst
#import "@preview/tysty:0.2.0": *
#context { let css = (html.stylesheet.get)() }
```

<a id="htmlstylesheetfinal"></a>

## `html.stylesheet.final`

```text
(html.stylesheet.final)()
```

读取最终 CSS。

**返回值**: str；需要 context.

**参数**: 无。

```typst
#import "@preview/tysty:0.2.0": *
#context { let css = (html.stylesheet.final)() }
```

<a id="htmlstylesheetat"></a>

## `html.stylesheet.at`

```text
(html.stylesheet.at)(loc)
```

读取指定位置的 CSS。

**返回值**: str；需要 context.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `loc` | `location / label` | 必填 |

#### `loc`

要查询的位置或标签。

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

更新全局 CSS 状态；读取 CSS 文件使用 read("custom.css")；包含更新语句的 Typst 文件可用 include 加载。

**返回值**: 状态更新 content.

**示例目标**: `html`.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `value` | `str / function` | 必填 |

#### `value`

CSS 字符串，或接受旧 CSS 字符串的回调。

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

不查询文档，直接计算路由；slug 转小写，保留 Unicode 字母、数字和斜杠分段，其他连续字符变为连字符，空 slug 使用 untitled。

**返回值**: str.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `id` | `str` | 必填 |
| `ancestors` | `array<str>` | `()` |
| `root` | `bool` | `false` |

#### `id`

用于生成 slug 的文档 ID。

```typst
#import "@preview/tysty:0.2.0": *
#assert.eq(ssg.route("My Note"), "my-note/index.html")
```

#### `ancestors`

从根到父的祖先 ID；按传入值原样处理，不自动排除根。

```typst
#import "@preview/tysty:0.2.0": *
#assert.eq(ssg.route("Review", ancestors: ("Research",)), "research/review/index.html")
```

#### `root`

为 true 时返回 index.html。

```typst
#import "@preview/tysty:0.2.0": *
#assert.eq(ssg.route("Home", root: true), "index.html")
```

<a id="ssgmkoutline"></a>

## `ssg.mkoutline`

```text
ssg.mkoutline(depth: none, title: [Documents])
```

以相对路由链接显示已注册文档树；未渲染文档显示纯文本，当前页带 aria-current="page"。

**返回值**: 上下文 HTML content.

**示例目标**: `bundle`.

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `depth` | `int / none` | `none` |
| `title` | `content` | `[Documents]` |

#### `depth`

接受此参数，但当前不限制树深度。

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: chrome
#entry(id: "note", title: [Note], authors: ())[#ssg.mkoutline(depth: 2)]
```

#### `title`

站点目录标题。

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

临时选择目标文档并复用已生成页面正文；插入内容，不是链接。

**返回值**: 上下文 content.

**示例目标**: `bundle`.

**错误**: 目标文档尚未生成。

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `label` | `str` | 必填 |

#### `label`

已生成文档的 ID。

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

bundle 中按元数据祖先关系生成路由，否则渲染 HTML；根路由为 index.html，非根路由不包含根 ID。

**返回值**: 上下文 content.

**示例目标**: `bundle`.

**错误**: 父文档缺失；祖先关系成环；生成路径冲突。

### 参数

| 名称 | 类型 | 默认值 |
| --- | --- | --- |
| `body` | `content` | 必填 |
| `cover` | `bool` | `false` |

#### `body`

当前文档正文；先声明元数据。

```typst
// Target: bundle
#import "@preview/tysty:0.2.0": *
#show: chrome
#meta(id: "note", title: [Note], authors: ())
#ssg.mkdoc[Body.]
```

#### `cover`

用封面替代普通标题。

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

查询是否存在 bundle 标记。

**返回值**: bool；需要 context.

**参数**: 无。

```typst
#import "@preview/tysty:0.2.0": *
#context { let result = ssg.is-bundle-output() }
```

<a id="ssgentities"></a>

## `ssg.entities`

```text
ssg.entities()
```

按文档顺序查询已渲染文档 ID；ssg.entities 会去重。

**返回值**: array<str>；需要 context.

**参数**: 无。

```typst
#import "@preview/tysty:0.2.0": *
#context { let result = ssg.entities() }
```

<a id="htmlentities"></a>

## `html.entities`

```text
html.entities()
```

按文档顺序查询已渲染文档 ID；ssg.entities 会去重。

**返回值**: array<str>；需要 context.

**参数**: 无。

```typst
#import "@preview/tysty:0.2.0": *
#context { let result = html.entities() }
```

<a id="pdfentities"></a>

## `pdf.entities`

```text
pdf.entities()
```

按文档顺序查询已渲染文档 ID；ssg.entities 会去重。

**返回值**: array<str>；需要 context.

**参数**: 无。

```typst
#import "@preview/tysty:0.2.0": *
#context { let result = pdf.entities() }
```

<a id="checkbox"></a>

## `checkbox`

### 输入

`checkbox(body, names: (:), format: "[{percent}]")`

| 参数 | 类型与默认值 | 用法 | 示例 |
| --- | --- | --- | --- |
| `body` | `content`，必填 | 要处理的列表内容。`#show` 会将其后的内容作为输入。 | `#checkbox(list([[ ] 待办]))` |
| `names` | 字典，默认 `(:)` | 用字符串或内容覆盖 `todo`、`cancelled`、`done` 的显示。 | `#show: checkbox.with(names: (todo: [*待办*],))` |
| `format` | 字符串或函数，默认 `"[{percent}]"` | 设置统计项显示。 | `#show: checkbox.with(format: "[{done}/{total}]")` |

```typst
#show: checkbox
- [%] 项目进度
  - [ ] 待办
  - [-] 已取消
  - [X] 已完成
```

显示配置与 `todo-list` 一样使用 `names` 字典，键为 `todo`、`cancelled`、`done`，值可以是字符串或富文本；未指定的状态保持默认显示。未知状态名或不支持的参数类型会报错。

```typst
#show: checkbox.with(
  names: (
    todo: text(fill: orange)[待办],
    cancelled: strike[取消],
    done: text(fill: green)[完成],
  ),
  format: "[{done}/{total} · {percent}]",
)
```

`format` 默认是 `"[{percent}]"`，支持 `{done}`、`{total}`、`{percent}` 占位符（百分比包含 `%`）。也可以传入函数，接收 `(done: int, total: int, percent: int)` 字典并返回显示内容；此时 `percent` 是 0–100 的整数：

```typst
#show: checkbox.with(
  format: stats => text(fill: blue)[#stats.done/#stats.total (#stats.percent%)],
)
```

### 输出

返回 `content`。`[ ]`、`[-]`、`[X]` 默认分别显示为 ☐、⊠、☑。`[%]` 显示后代任务完成百分比，四舍五入到整数。取消项和统计项跳过计数，有效任务为零时显示 0%。示例中一项完成、一项待办，显示 50%。

<a id="mkagenda"></a>

## `mkagenda`

顶层的 `mkagenda`、`mkcalendar` 和 `mktimeline` 会根据当前输出目标选择渲染器。
也可以通过 `pdf` 或 `html` 命名空间中的同名函数显式选择渲染器。

```typst
#import "@preview/tysty:0.2.0": *
#let d(n) = datetime(year: 2026, month: 12, day: n)
#task(<work>, todo(d(1), d(2), d(10)), [Work])
#mkagenda(date: d(2), todos: (<work>,))
```

### 输入

| 参数 | 类型与默认值 | 用法 | 示例 |
| --- | --- | --- | --- |
| `date` | `datetime`，默认 `datetime.today()` | 含年月日的分组基准日期。分组使用任务当前状态。 | `#mkagenda(date: datetime(year: 2026, month: 12, day: 2))` |
| `todos` | 标签数组，默认 `()` | 选择任务。重复标签只选择一次，每个标签须匹配唯一任务。 | `#mkagenda(todos: (<work>,))` |

### 输出

返回 PDF 或 HTML 中的日程内容，包含 OVERDUE、TODAY、TOMORROW 三个分区。标题链接到原任务，空分区显示 `No tasks`。未结束任务的截止日期早于基准日时，按截止时间升序显示在 OVERDUE，标出自然日差 `+Nd`。今天或明天截止的任务在对应分区显示 Deadline 行。

日程时间使用当前状态对应事件：TODO 为计划开始 `scheduled`，WIP 为 `started`，WAITING 为 `suspended`，DEFERRED 为 `deferred`，RESTART 为 `opened`，DONE/FAILED/CANCELLED 为 `closed`。结束状态不再显示截止或逾期行；RESTART 等重新建立计划后才有截止行。

同一任务可同时显示日程和 Deadline，也可出现在不同分区；没有对应事件的中间日期不补行。具体时间升序在前，无时分的 `All day` 其次，Deadline 最后。重复任务按发生日期显示 `[REPEATED]`，不累计历史逾期；summary 不展示。
