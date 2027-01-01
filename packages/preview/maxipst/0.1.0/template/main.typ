//! maxipst 模板入口。
//! 开发期可改用下一行的 @local 导入（需先把本仓库链接到本地包目录，见 README「在仓库内开发」）；
//! 发布到 Typst Universe 时保持 @preview 导入不变。
#import "@preview/maxipst:0.1.0": *
// #import "@local/maxipst:0.1.0": *

//! 脚注版式必须先挂载，再调用 report
#show footnote.entry: report-footnote-entry

#show: report.with(
  title: [中文报告排版示例],
  author: [作者姓名],
  date: [2026 年 12 月 11 日],
  header: [报告类别 #h(1fr) 单位名称],
  pdf-title: [中文报告排版示例],
  pdf-keywords: ("Typst", "中文排版"),
)

= 项目概述

本模板提供中文报告的常用版式：A4 页面、西文 Times New Roman + 中文思源宋体、
自动目录、中文图表题注、三线表与圈号脚注。正文默认两端对齐、首行缩进 2em。

== 主要特性

+ 一级标题编号为“1.”，二级及以下为“1.1”，目录自然排在标题下方；
+ 正文首行缩进 2em，列表序号/符号从 2em 起排，折行回到左边界；
+ 表格题注置顶，图表题注自动加“表”“图”前缀，三线表可选择千分位；
+ 脚注用圈号（①…⑳），注文悬挂缩进；
+ 代码块按语言高亮（codly）、行内代码带浅灰底框，引文使用楷体与左侧竖线；
+ 页脚左侧署名、右侧页码，均可在 `report()` 参数中关闭。

= 组件用法

== 三线表

#figure(
  three-line-table(
    columns: (auto, auto, auto),
    header: ("字段", "类型", "说明"),
    rows: (
      ("name", "string", "姓名"),
      ("score", "number", "分数"),
    ),
    col-align: (left, left, left),
  ),
  caption: [三线表示例],
)

#figure(
  three-line-table(
    header: ("项目", "数值"),
    rows: (
      ("合计", "1234567"),
    ),
    col-align: (left, right),
    group-digits: true,
  ),
  caption: [千分位开关],
)

== 代码块与脚注

行内代码 `report.with(...)` 与代码块（codly 语法高亮）：

```python
def hello(name: str) -> str:
    return f"你好，{name}"  # 中文注释
```

这是一个带脚注的句子#footnote[脚注使用圈号编号，注文悬挂缩进。]。

#note[表注 / 图注可用 `note()` 组件，自动加粗“注：”前缀。]

#quote(block: true)[
  引文使用楷体与左侧竖线；引文内每个段落、以及硬换行后的行都首行缩进两个字。
  这是第二行，同样缩进。
]

