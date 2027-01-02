#import "@preview/modern-szu-thesis:0.5.0": documentclass, 字体, 字号
// 此模板仅用于本科生毕业论文。由于研究生与本科生论文主体顺序不一致，故分成两个文件。你可以删除另一个用于本科生论文的文件
// 你首先应该安装仓库 fonts 目录（https://github.com/yjdyamv/modern-szu-thesis/tree/main/fonts）里的所有字体，
// 如果是 Web App 上编辑，你应该手动上传fonts/FangZheng里的字体，否则不能正常使用「楷体」和「仿宋」，导致显示错误。

#let (
  // 布局函数
  twoside,
  doc,
  preface,
  mainmatter,
  appendix,
  // 页面函数
  cover,
  decl-page,
  abstract,
  abstract-en,
  bilingual-bibliography,
  outline-page,
  acknowledgement,
  note,
  notes,
) = documentclass(
  twoside: false, // 双面模式，会加入空白页，便于打印
  // 你会发现 Typst 有许多警告，这是因为 modern-szu-thesis 加入了很多不必要的 fallback 字体
  // 你可以自定义字体消除警告，先英文字体后中文字体，应传入「宋体」、「黑体」、「楷体」、「仿宋」、「等宽」
  info: (
    title: ("基于 Typst 的", "深圳大学学位论文"),
    title-en: "My Title in English",
    student-id: "1234567890",
    author: "张三",
    department: "某学院",
    major: "某专业",
    supervisor: ("李四", "教授"),
    submit-date: datetime.today(),
  ),
  // 参考文献源
  bibliography: bibliography.with("ref.bib"),
)

// 图表下方的说明文字（小五号宋体）
#let figure-note(body) = {
  set par(first-line-indent: 0pt, justify: true)
  set text(font: 字体.宋体, size: 字号.小五)
  body
}

// 文稿设置
#show: doc

// 封面页
#cover()

// 声明页
#decl-page()

// 前言
#show: preface
// 目录
#outline-page()

// 正文（摘要及之后均使用阿拉伯数字连续编页）
#show: mainmatter

// 中文摘要
#abstract(
  keywords: (
    "关键词一",
    "关键词二",
    "关键词三",
    "关键词四（一般3—4个，每词一般6字以内，分号分隔，五号楷体）",
  ),
)[
  中文摘要内容。（不少于200字，五号楷体，单倍行距，段前段后0.5行，两端对齐）
]

// 正文
// 第一章与中文摘要、关键词同页，不自动换页；如需另起一页可删除 <no-auto-pagebreak>

= 引言 <no-auto-pagebreak>

正文内容。（本科毕业论文正文字数不少于12000字；正文五号宋体，单倍行距，段前段后0.5行，两端对齐；一级标题不大于三号黑体加粗，二、三级依次小半号）

正文内容#[@蒋有绪1998]，正文内容#[@中国力学学会1990 @WHO1970]。正文内容#note[注释内容。（非必需，如有需要可按此格式补充，标题五号楷体加粗，内容小五号楷体顶格）]。

== 二级标题

正文内容。

=== 三级标题

（1）分点内容。

（2）分点内容。

（3）分点内容。

= 一级标题

== 二级标题

正文内容，见表1。

#figure(
  kind: table,
  table(
    columns: (99.2pt, 99.2pt, 99.2pt, 99.2pt),
    align: center + horizon,
    stroke: none,
    table.hline(stroke: 1.2pt),
    [项目], [列一], [列二], [列三],
    table.hline(stroke: 0.5pt),
    [内容], [数据], [数据], [数据],
    [内容], [数据], [数据], [数据],
    [内容], [数据], [数据], [数据],
    table.hline(stroke: 1.2pt),
  ),
  caption: [表格标题（小五号宋体，表次顺序编号并随文排）],
) <tbl:sample>

#figure-note[注：表格说明。（非必需，如有需要可按此格式补充，小五号宋体）]

== 二级标题

正文内容，如图1所示。

#figure(
  align(center, block(
    width: 311.8pt,
    height: 96.4pt,
    stroke: (paint: rgb("#777777"), thickness: 0.75pt, dash: "dashed"),
    {
      align(center + horizon, text(
        font: 字体.宋体,
        size: 字号.五号,
        [插图位置],
      ))
    },
  )),
  caption: [插图标题（小五号宋体，图次顺序编号并随文排）],
) <fig:sample>

#figure-note[说明：插图说明。（非必需，如有需要可按此格式补充，小五号宋体）]

== 二级标题

正文内容，见式（1）。

$ y = a x + b $ <eq:sample>

式中，变量含义说明。

= 一级标题

正文内容。

== 二级标题

正文内容#[@张志祥1998 @河北绿洲2001 @李炳穆2000]，正文内容#note[注释内容。]。

== 二级标题

正文内容。

= 结论 <no-auto-pagebreak>

结论内容。


// 手动分页
#if twoside {
  pagebreak() + " "
}

// 中英双语参考文献
// 默认使用 gb-7714-2015-numeric 样式
#bilingual-bibliography(full: true) <no-auto-pagebreak>

// 注释（可选，按需启用；位于参考文献之后）
// 正文中的 #note[注释内容] 会自动汇总到这里
#notes()

// 致谢
#acknowledgement[
  致谢内容。（标题小四号黑体加粗，正文五号宋体，单倍行距，段前段后0.5行，两端对齐）

  致谢内容。
]

// 手动分页
#if twoside {
  pagebreak() + " "
}

// 英文摘要
#abstract-en(
  keywords: (
    "keyword 1",
    "keyword 2",
    "keyword 3",
    "keyword 4（一般3—4个，五号，Times New Roman体，分号分隔，与中文关键词对应）",
  ),
)[
  English abstract content.（五号，Times New Roman体，与中文摘要对应）
]

// 附录
#show: appendix

= 附录标题

附录内容。（非必需，如有需要可按此格式补充）

附录内容，见@tbl:appendix。

#figure(
  kind: table,
  table(
    columns: (99.2pt, 99.2pt, 99.2pt, 99.2pt),
    align: center + horizon,
    stroke: none,
    table.hline(stroke: 1.2pt),
    [项目], [列一], [列二], [列三],
    table.hline(stroke: 0.5pt),
    [内容], [数据], [数据], [数据],
    [内容], [数据], [数据], [数据],
    [内容], [数据], [数据], [数据],
    [内容], [数据], [数据], [数据],
    [内容], [数据], [数据], [数据],
    table.hline(stroke: 1.2pt),
  ),
  caption: [表格标题],
) <tbl:appendix>

#figure-note[注：表格说明。（非必需，如有需要可按此格式补充，小五号宋体）]
