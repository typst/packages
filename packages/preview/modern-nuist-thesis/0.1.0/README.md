# modern-nuist-thesis

南京信息工程大学本科毕业论文（设计）模板，按学校《本科生毕业论文（设计）撰写规范及模板》编写。

Unofficial bachelor's thesis template for Nanjing University of Information Science and Technology (NUIST). It implements the university's formatting rules, including the cover, declaration, bilingual abstracts, table of contents, GB/T 7714—2015 references and appendices.

> 本模板为非官方模板。提交前请以教务处和所在学院当年的要求为准。

## 使用

在 Typst 网页版中搜索 `modern-nuist-thesis` 新建项目，或在本地运行：

```sh
typst init @preview/modern-nuist-thesis:0.1.0
```

最小示例：

```typ
#import "@preview/modern-nuist-thesis:0.1.0": thesis, three-line-table

#show: thesis.with(
  title: [论文题目],
  title-en: [Thesis Title],
  author: "张三",
  author-en: "ZHANG San",
  abstract: [中文摘要……],
  keywords: ("关键词一", "关键词二", "关键词三"),
  abstract-en: [English abstract ...],
  keywords-en: ("first", "second", "third"),
)

= 前言

正文……
```

封面、声明、摘要、目录、正文、参考文献、致谢、附录、封底会按规定顺序自动排列，页眉、页码也会自动切换。

## 参数

| 参数 | 说明 |
| --- | --- |
| `title`、`subtitle`、`title-en` | 中文题目（可用 `\` 指定封面上的换行位置）、副标题（可省略）、英文题目 |
| `author`、`author-en`、`student-id` | 姓名、英文或拼音姓名、学号 |
| `major`、`college`、`college-en`、`supervisor` | 专业、学院、学院英文名、指导教师 |
| `date` | 封面日期，`datetime` 或任意内容，默认当天 |
| `affiliation`、`affiliation-en` | 摘要页的作者单位，默认由学院名生成 |
| `logo` | 封面校名：默认为内置图片；`none` 改用文字；也可传入自定义图片 |
| `emblem` | 封面校徽：默认为内置图片；`none` 不显示；也可传入自定义图片 |
| `thesis-type` | 封面标题：`"论文"`（默认）或 `"设计"` |
| `cover-title-en` | 封面是否显示英文题目，默认 `false` |
| `abstract`、`keywords`、`abstract-en`、`keywords-en` | 中英文摘要与关键词 |
| `bibliography` | BibTeX 文件内容：`read("refs.bib")` |
| `citation-style` | `"numeric"`（顺序编码，默认）或 `"author-date"`（著者-出版年） |
| `acknowledgement` | 致谢 |
| `appendix` | 附录，每个一级标题为一个附录；内容较长时可用 `include "appendix.typ"` |
| `style` | 章节编号方案，见下文 |
| `chapter-pagebreak` | 每章是否另起一页，默认 `false` |
| `fonts` | 覆盖默认字体，见下文 |
| `cover`、`declaration`、`back-cover` | 默认为内置页面；`none` 不输出；也可传入自定义内容 |

### 章节编号

| `style` | 编号形式 | 适用 |
| --- | --- | --- |
| `"science"`（默认） | 1、1.1、1.1.1 | 理学、工学 |
| `"humanities"` | 第一章、第一节、一、（一） | 人文社科 |
| `"english"` | Chapter 1、1.1、1.1.1 | 英文撰写的论文 |

### 图、表、公式

图、表、公式按章编号（图1.1、表1-1、式(1-1)），附录中为图A1、表A1、式(A1)，用 `@标签` 引用。

`three-line-table` 生成三线表，放在 `figure` 中跨页时会自动重复表头并标注“续表”：

```typ
#import "@preview/modern-nuist-thesis:0.1.0": three-line-table

#figure(
  three-line-table(
    columns: 2,
    header: ([方法], [误差/mm]),
    [方法A], [0.00],
  ),
  caption: [结果对比],
)
```

分图名写在图题下方，用 `\` 换行即可：`caption: [图题 \ a 左图名；b 右图名]`。

### 参考文献

参考文献由 [gb7714-bilingual](https://typst.app/universe/package/gb7714-bilingual) 按 GB/T 7714—2015 排版，中英文文献分别使用“等”和“et al.”。单篇用 `@key` 引用，一处引用多篇用本模板导出的 `multicite`：`#multicite("key1", "key2")`。

### 字体

规范要求使用宋体、黑体、楷体和 Times New Roman。模板依次尝试 Windows、macOS 自带字体和常见开源字体；缺少其中某些字体时，编译器会给出 `unknown font family` 警告，只要实际显示的字体正确即可忽略。指定本机已有的字体可以消除警告：

```typc ignore
thesis.with(
  fonts: (
    latin: "Times New Roman",
    song: "SimSun",
    hei: "SimHei",
    kai: "KaiTi",
  ),
)
```

Typst 网页版不带这些商业字体。如需与规范完全一致，请自行将有权使用的字体文件上传到项目中。

### 使用学校统一的封面

如学院要求使用统一封面，可将官方封面填好后导出为 PDF，再传入：

```typc ignore
thesis.with(
  cover: page(margin: 0pt, image("cover.pdf", width: 100%)),
)
```

## 许可证

`template` 目录中的文件使用 MIT-0 许可证，可以自由修改和分发，无需署名；其余文件使用 MIT 许可证，但下列文件除外。

`assets/name.svg`（校名）和 `assets/emblem.svg`（校徽）是南京信息工程大学的标识，**不在上述许可证范围内**，权利归其权利人所有，仅供制作本校毕业论文封面使用。

学校在[校园标识](https://www.nuist.edu.cn/xxgk/xybs.htm)页面公开提供标识文件下载；使用时须遵守该页面发布的[《视觉识别系统（VI系统）管理手册》](https://www.nuist.edu.cn/wj/xybs/sjsbxtviglsc.pdf)，不得变形、改色或叠加其他图形。

The university name and emblem in `assets/` are **not** covered by the MIT or MIT-0 licenses. All rights remain with their respective holder. The university publishes these marks on its [visual identity page](https://www.nuist.edu.cn/xxgk/xybs.htm) (in Chinese); their use is subject to the [visual identity manual](https://www.nuist.edu.cn/wj/xybs/sjsbxtviglsc.pdf) linked there.
