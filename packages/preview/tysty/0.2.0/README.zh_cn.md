# Tysty

Tysty 是一个受 Emacs Org-mode 启发的 Typst 链接笔记库。它提供文档元数据、标签、交叉引用、目录和导航，可将同一份源码输出为 PDF、单文件 HTML 或静态网站。

API 参考：[English](doc/README.api.en.md) · [简体中文](doc/README.api.zh_cn.md)

## 从 0.1.0 升级

将导入版本改为 `@preview/tysty:0.2.0`，并将 `#show: template` 改为
`#show: chrome`。如果需要显示源文件链接以及作者、日期、标签等文档信息，
在其后加上 `#show: doc-heading`。

如果原来显式选择了渲染器，将 `pdf.template` 改为 `pdf.chrome`，
或将 `html.template` 改为 `html.chrome`。输出静态网站时，
`#show: chrome` 会自动选择 bundle 渲染器。

查询指定标签的反向链接时，将 `backlinks(label)` 改为
`backlinkref(label)`。查询文档中的全部反向链接时，使用 `backlinks()`。

## 开始使用

需要 Typst 0.15.0 或更高版本，以及 `@preview/tysty:0.2.0`。将以下内容保存为 `notebook.typ`：

```typst
#import "@preview/tysty:0.2.0": *
#show: chrome
// 显示源文件链接，以及标题下方的作者、日期和标签。
#show: doc-heading

#entry(id: "home", file-path: "notebook.typ", title: [笔记本], authors: ("Alice",), cover: true)[
  #mkoutline(title: [目录])
  欢迎阅读。
]

#embed[
  #entry(id: "first", file-path: "notebook.typ", parent-id: "home", title: [第一篇], authors: ("Alice",))[
    // 在 entry 正文内应用 num，自动编号章节标题。
    #show: num.with(pattern: "1.")
    = 正文
    #mkindex("term")[术语]
    参见 #lookup("term")[术语]。
  ]
]

#render-children(title: [子文档])
```

使用 `typst compile --root . notebook.typ` 输出 PDF；使用 `typst compile --root . --features html notebook.typ notebook.html` 输出单文件 HTML。顶层渲染函数会根据目标格式选择实现，也可以显式调用 `pdf.*` 和 `html.*`。

`entry` 同时声明和渲染文档。`id`、`title`、`authors` 必填，同一次编译中的 ID 必须唯一。`cover: true` 用封面替代标题。省略 `parent-id` 时，文档继承当前文档；显式写 `parent-id: auto` 可创建独立根文档。`embed` 保存并恢复外层文档上下文，PDF 中还默认增加标题层级。语义父子关系由 `parent-id` 决定，与视觉标题层级分开。

标签可用 `(tag.register)(namespace, tree)` 注册，再将返回节点的 `tag` 值放入 `entry` 的 `tags` 数组。`render-tags(tree)` 显示标签树。`lookup(label)[文本]` 创建引用并记录反向引用；`backlinkref(label)` 可在上下文中查询这些引用。

**标题信息。** `#show: doc-heading` 默认在标题下显示“作者 · 日期 · 标签”。PDF 信息行使用 `8pt`；自带 HTML 样式使用 `0.8rem`。自定义 `details` 替换整个信息行：

```typst
#import "@preview/tysty:0.2.0": *
#show: chrome
#show: doc-heading.with(
  details: doc => [#doc.date.display("[year]-[month]-[day]") · Revision #doc.version],
)
#entry(id: "note", title: [Custom details], authors: ("Alice",),
  file-path: "custom.typ", version: "1.2.0",
  date: datetime(year: 2026, month: 11, day: 28))[Body.]
```

传入 `details: none` 隐藏信息行，保留源文件链接：

```typst
#import "@preview/tysty:0.2.0": *
#show: chrome
#show: doc-heading.with(details: none)
#entry(id: "note", title: [Source link only], authors: ("Alice",),
  file-path: "source.typ")[Body.]
```

**自定义样式。** 在默认 CSS 后追加规则，以保留站点布局和封面居中样式：

```typst
// Target: html
#import "@preview/tysty:0.2.0": *
#show: chrome
#show: doc-heading
#(html.stylesheet.update)(css => css + "\n.tysty .details { font-size: 0.75rem; }")
#entry(id: "home", title: [Notebook], authors: ("Alice",),
  file-path: "styled.typ", cover: true)[Home.]
```

完整替换 CSS 使用 `#(html.stylesheet.update)(read("custom.css"))`。也可把更新语句保存为 `styles.typ`，再通过 `#include "styles.typ"` 加载。

## 静态网站

将以下内容保存为 `site.typ`：

```typst
#import "@preview/tysty:0.2.0": *
#show: chrome
// 显示源文件链接，以及标题下方的作者、日期和标签。
#show: doc-heading

#entry(id: "home", file-path: "site.typ", title: [笔记本], authors: (), cover: true)[首页]

#embed[
  #entry(id: "research", file-path: "site.typ", parent-id: "home", title: [研究], authors: ())[
    #show: num.with(pattern: "1.")
    = 研究问题
    #mkoutline()
  ]
]
```

运行 `typst compile --root . --features html,bundle --format bundle site.typ output`，生成 `index.html`、`research/index.html` 和共享的 `tysty.css`。页面路由由文档 ID 和语义父链决定；根文档的 ID 不出现在路由中。生成页面的 `entry` 应放在其他页面的正文之外。站点导航、面包屑和章节目录由渲染器生成。

## 复选清单和完成进度

使用 `checkbox` 显示复选清单。用 `[ ]` 标记待办项，用 `[X]` 标记已完成项，
并在父项加上 `[%]` 来显示完成进度。

```typst
#import "@preview/tysty:0.2.0": checkbox
#show: checkbox

- [%] 发布清单
  - [X] 更新文档
  - [ ] 检查示例
```

取消状态和自定义进度格式见 [`checkbox` API 参考](doc/README.api.zh_cn.md#checkbox)。

## 待办列表和月历

用 `task` 为任务指定标签，用 `todo` 记录创建日期、计划开始日期和截止日期。
`todo-list` 显示每项任务的当前状态。把同一组标签传给 `mkcalendar`，
即可在月历上查看这些任务的安排。

```typst
#import "@preview/tysty:0.2.0": *
#let dec(day) = datetime(year: 2026, month: 12, day: day)
#show list: todo-list

= 任务列表

- #task(<draft>, todo(dec(1), dec(3), dec(8)), wip(dec(4)), [撰写发布说明])
- #task(<review>, todo(dec(2), dec(7), dec(10)), [审阅文档])

= 2026 年 12 月

#mkcalendar(m: dec(1), todos: (<draft>, <review>))
```

列表中的撰写任务显示为 `WIP`，审阅任务显示为 `TODO`。月历上的撰写任务从实际
开始的 12 月 4 日延续到 8 日，审阅任务从计划开始的 12 月 7 日延续到 10 日。

详见 API 手册中的 [`todo-list`](doc/README.api.zh_cn.md#todo-list)
和 [`mkcalendar`](doc/README.api.zh_cn.md#mkcalendar)。

## 其他功能

- `num(body, pattern: none, ..rest)` 调整正文标题层级并按指定模式编号；在 `entry` 正文内使用 `#show: num.with(pattern: "1.")`。
- `set-base(prefix)` 设置文档 `file-path` 链接的前缀。
- `ssg.ref(id)` 在另一个已生成页面中复用指定页面的正文。
- `mkcover()` 可在通过 `meta()` 声明文档后单独渲染封面。
- `uid(namespace, name)` 使用纯 Typst 的 32 位 FNV-1a 散列，格式类似 UUID，但不是标准 UUID v5；有效散列空间只有 32 位，可能发生碰撞。

完整的字段、类型、显式渲染器和静态网站 API 请参阅[中文 API 参考](doc/README.api.zh_cn.md)。
