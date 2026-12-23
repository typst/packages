// =============================================================================
//  北京师范大学 · 地理科学学部 演示模板 —— 示例文档
//  初始化：typst init @preview/bnu-unoffical-slides:0.1.0
//  编译：typst compile main.typ main.pdf
//  切换配色：typst compile --input theme=wine main.typ wine.pdf
//  仅校徽：typst compile --input faculty=false main.typ main.pdf
//  （主题与素材由 @preview/bnu-unoffical-slides 包提供）
//
//  四套配色主题（blue 为默认，dark = 完整暗色模式）：
//    #show: bnu-theme-blue.with(...)  / bnu-theme-wine / bnu-theme-green / bnu-theme-dark
//    或统一入口：#show: bnu-theme.with(theme: "wine", ...)
//  两个徽标模式（与主题正交，可组合）：
//    #show: bnu-theme-faculty.with(...)   ← 本示例：校徽 + 院徽并排
//    #show: bnu-theme-bnu.with(...)       ← 仅校徽，不出现院徽 / 学部横标
//    例如：#show: bnu-theme.with(theme: "dark", faculty-logo: false, ...)
//
//  代码块：模板已内置 codly 2.0.0 + codly-languages 0.1.10，
//          直接写 ```python ... ``` 围栏即可（无需再写 import / show / codly-init），
//          题注在下方、按「代码 部分.序」编号，可用 @label 引用。
// =============================================================================

#import "@preview/touying:0.8.0": *
#import "@preview/bnu-unoffical-slides:0.1.0": * // 后导入：覆盖 Touying 默认 slide

#let selected-theme = sys.inputs.at("theme", default: "blue")
#let selected-faculty-logo = sys.inputs.at("faculty", default: "true") != "false"
#let selected-font-profile = sys.inputs.at("fonts", default: "system")

#show: bnu-theme.with(
  theme: selected-theme,
  faculty-logo: selected-faculty-logo,
  font-profile: selected-font-profile,
  aspect-ratio: "16-9",
  config-info(
    title: [北京师范大学学术演示模板],
    short-title: [BNU 报告模板],
    subtitle: [可以选择是否包含院徽],
    author: [作者姓名],
    institution: [北京师范大学 \ 地理科学学部],
    date: datetime.today(),
  ),
)

// ---------- 封面 / 目录 ----------
#title-slide(authors: [作者姓名 \ 地理科学学部])
#outline-slide()

// =============================================================================
= 模板概览
== Typst 简介
#align(center)[_Typst is a new markup-based typesetting system for the sciences._]
- Typst 是一个类似 LaTeX 的写作工具，使用 Rust 开发。
- Typst 的语法比 LaTeX 更轻便简洁，易于上手。
- 文档办公应用，可在线使用，下载编译器亦可本地使用
- 增量式编译器，修改文档即刻预览，响应时间为毫秒级至秒级
- Typst能用在哪里？
 - 图书、发票、小告示，追求高效自动与成本低廉的商业出版
 - 讲义、论文、试卷等，数学公式或交叉引用繁多的教育需求
 - 笔记、简历、幻灯片，能套用模板并个人定制的可打印文档
 - 读取数据、简单计算、绘图制表能融入文档排版


== 设计说明
- 版式骨架来自 *academic-conf-pre*；盒子样式参照 *scholia*
- 标题西文 Times New Roman、中文*黑体*；盒子按 scholia knot-style，左侧色条加宽到 3.8pt

- 提供 *blue / wine / green / dark* 四种配色，以及校徽 + 院徽、仅校徽两种模式

#pause
- #alert[所有素材均可直接叠在深色页眉或浅色正文上]，无需去背

== 字体与字号
正文 24pt ，一级标题 34pt、二级 28pt、三级 26pt；*所有标题使用黑体（SimHei）*。

图注 / 表注为 0.86em 楷体，盒子的「定理 2.1」标注为 22.8pt 黑体加粗、主题色；盒子标题为斜体墨色，内容为 Times New Roman+楷体。
*加粗*按 scholia 用 Libertinus Serif + 黑体、_强调_用 Times New Roman + 楷体斜体；两者颜色统一为主题色。

#underline[下划线]沿用 scholia 的 `evade: false` 与 0.04em 描边；
填空可写 #fillin(width: 3cm)；行内代码 `typst compile` 用等宽字体。

== 列表与枚举
+ 一级枚举：1. / 2. / 3.
  + 二级枚举：(1) / (2)
    + 三级枚举：① / ②
- 项目符号：• / ◦ / ▶（scholia default-config）
  - 次级符号

// =============================================================================
= 盒子与编号

== scholia 风格盒子（自动编号 · 可交叉引用）
#thmbox(title: [勾股定理])[
  设直角三角形两直角边为 $a, b$，斜边为 $c$，则 $a^2 + b^2 = c^2$。
] <thm:py>

#defbox(title: [平衡气候敏感度])[
  大气 $"CO"_2$ 浓度加倍后，全球平均地表温度的平衡响应，记为 $Delta T_(2x)$。
] <def:ecs>

#egbox(title: [引用演示])[
  由 @thm:py 可推出距离公式；@def:ecs 是评估气候模式的核心指标。
] <eg:demo>

#notebox(title: [注意])[
  盒子编号与图表、公式一样按「部分.序」自动排列，并可用 `@label` 引用。
]

== 原模板 tblock（配色）
#tblock(title: [三段式盒子])[
  - 深色标题条 + 4pt 渐变细线 + 浅色内容框
  - 与 scholia 风格盒子并存，按需选用
]

// =============================================================================
= 图表与公式

== 自动编号的图
#figure(
  bnu-faculty-seal-image(width: 18%),
  caption: [地理科学学部徽章（透明底素材示例）],
) <fig:seal>

#figure(
  bnu-emblem-image(width: 12%),
  caption: [北京师范大学校徽],
) <fig:emblem>

== 三线表（scholia 样式）
#figure(
  table(
    columns: (auto, auto, auto, auto),
    inset: 6pt,
    align: (left, center, center, center),
    table.header([站点], [经度 / °E], [纬度 / °N], [年均温 / ℃]),
    [北京], [116.4], [39.9], [12.9],
    [上海], [121.5], [31.2], [16.6],
    [广州], [113.3], [23.1], [22.4],
  ),
  caption: [三个气象站点的位置与年均温（表题在上，仅三条横线）],
) <tab:stations>

== 公式与交叉引用
能量守恒可写为
$ E = m c^2 $ <eq:emc>
编号按「部分.序」排列，引用显示为 式（3.1） 这样的形式：见 @eq:emc。

未加标签的块公式不占用编号（scholia 规则）：
$ integral_0^1 x dif x = 1 / 2 $

综合引用：@fig:seal、@fig:emblem、@tab:stations、@thm:py 与 @eq:emc。

== 代码块（内置 codly）
模板已内置 `codly 2.0.0` 与语言库，直接写围栏代码块即可获得行号、语言图标与语法高亮；题注在下方。

#figure(
```python
def fib(n):
    if n <= 1:
        return n
    return fib(n - 1) + fib(n - 2)
```,
  caption: [递归求斐波那契数],
) <code:fib>

引用 @code:fib；行内代码 `typst compile` 不受影响。

== 复杂布局
#slide(composer: (1fr, 1fr))[
  #set text(0.85em)
  #summarybox(title: [小结])[
    左侧可放正文、盒子与列表；右侧放图或表。
  ]

  - 版式来自 academic-conf-pre
  - 格式来自 scholia
  - 视觉来自北师大与地理科学学部
][
  #figure(
    table(
      columns: 3,
      align: center,
      [A], [B], [C],
      [1], [2], [3],
      [4], [5], [6],
    ),
    caption: [右侧的三线表],
  ) <tab:right>
]

// ---------- 结束页 ----------
#ending-slide(title: [感谢聆听])[
  北京师范大学 · 地理科学学部
]
