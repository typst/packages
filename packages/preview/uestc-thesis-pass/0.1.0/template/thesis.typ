#import "@preview/uestc-thesis-pass:0.1.0": documentclass

// 修改 default 值，或在编译时通过 --input key=value 覆盖。
#let thesis = documentclass(
  doctype: sys.inputs.at(
    "doctype",
    default: "master",
  ), // bachelor | master | doctor
  degree: sys.inputs.at(
    "degree",
    default: "academic",
  ), // academic | professional
  anonymous: sys.inputs.at("anonymous", default: "false") == "true",
  twoside: sys.inputs.at("twoside", default: "false") == "true",
  font-set: sys.inputs.at(
    "font-set",
    default: "standard",
  ), // standard（正式提交） | preview（开源字体预览，适合 Web App / CI）
  bibliography-style: sys.inputs.at("bibliography-style", default: "uestc"),
  // 以下身份信息均为虚构，请在写作时替换。
  info: (
    title: "电子科技大学学位论文模板使用指南",
    title-en: "A Guide to the UESTC Thesis Template",
    author: "陈知行",
    author-en: "Zhixing Chen",
    student-id: "202600000001",
    school: "计算机科学与工程学院",
    school-en: "School of Computer Science and Engineering",
    major: "计算机科学与技术",
    major-en: "Computer Science and Technology",
    degree-category: "电子信息",
    degree-category-en: "Electronic Information",
    field: "计算机技术", // 仅专业学位使用，留空可隐藏。
    supervisor: "李明远",
    supervisor-title: "教授",
    supervisor-en: "Prof. Mingyuan Li",
    supervisor-unit: "电子科技大学",
    supervisor-city: "成都",
    // 无合作导师时填写 ()，最多两位。
    co-supervisors: (
      (
        name: "王静",
        title: "教授",
        unit: "电子科技大学",
        city: "成都",
        en: "Prof. Jing Wang",
      ),
    ),
    clc: "TP391",
    udc: "004",
    secrecy: "公开",
    submit-date: datetime(year: 2026, month: 3, day: 20),
    defend-date: "2026年5月20日",
    confer-date: "2026年6月",
    chairman: "周文清",
    reviewers: ("刘思远", "赵云舒"),
  ),
)

#show: thesis.doc
#(thesis.cover)()
#(thesis.declaration)()

#(thesis.frontmatter)[
  #(thesis.abstract)(keywords: ("学位论文", "Typst", "模板使用", "自动编号"))[
    本文是一份以学位论文形式编排的模板使用指南。读者可以同时阅读生成的 PDF 和对应源文件，了解如何使用 uestc-thesis-pass 完成论文配置、内容写作与编译。示例覆盖本科、学术硕士与博士、专业硕士与博士的配置方式，并说明盲审和双面打印模式的使用方法。

    正文按照实际写作流程组织：首先介绍文件分工、学位选择和封面信息，然后说明论文结构、标题、段落、列表与脚注，接着演示双语图表、数学公式、交叉引用和参考文献，最后给出编译检查与提交步骤。附录补充独立编号示例和常用接口速查。文中的身份信息与示例数据均用于展示排版，使用时应替换为论文的真实内容。
  ]
  #(thesis.abstract-en)(
    keywords: ("Thesis", "Typst", "Template Guide", "Automatic Numbering"),
  )[
    This document is a user guide presented in the form of a thesis. By reading the compiled PDF alongside its source, readers can learn how to configure, write, and compile a document with uestc-thesis-pass. The guide covers undergraduate theses, academic and professional master's theses, and doctoral dissertations, together with anonymous review and double-sided printing.

    The chapters follow a writing workflow: project files, degree selection, and cover information come first, followed by document structure and basic typesetting. Worked examples demonstrate bilingual figures and tables, equations, cross-references, footnotes, and bibliography entries. The final chapter provides compilation and submission checks, while the appendices illustrate separate numbering and summarize the public interface. Personal details and sample data are illustrative and should be replaced before submission.
  ]
  #(thesis.contents)(depth: 3)
  #(thesis.figure-list)()
  #(thesis.table-list)()
]

#(thesis.mainmatter)[
  = 开始使用
  <chap:start>

  == 阅读与修改方式
  本示例既是论文起点，也是一份使用说明：正文解释用途，代码给出写法，图表和公式展示效果。建议对照 PDF 与源文件阅读。初次接触 Typst 可先阅读#link("https://typst-doc-cn.github.io/guide/word.html")[《面向 Word 用户的 Typst 快速入门向导》]。

  日常写作主要涉及三个位置：
  - `thesis.typ`：配置、封面信息和论文正文。
  - `ref.bib`：参考文献条目。
  - `figures/`：论文插图。

  通过 Typst Universe 初始化项目后，在项目根目录直接编译，输出为 `thesis.pdf`：
  ```sh
  typst compile thesis.typ
  ```
  若从源码仓库根目录编译，请运行 `typst compile --root . template/thesis.typ`（`--root .` 允许访问仓库内的模板和素材）。将 `compile` 改为 `watch` 可在保存后自动编译。正式写作时，保留开头的配置与页面调用，逐章替换示例内容。

  == 选择论文类型
  `doctype` 决定本科、硕士或博士层次，`degree` 决定学术或专业学位。配置组合见 @tab:degrees；示例默认采用学术硕士。
  #(thesis.table)(
    (thesis.three-line-table)(
      columns: (1.2fr, 1fr, 1fr),
      header: ([论文类型], [`doctype`], [`degree`]),
      [本科],
      [`bachelor`],
      [`academic`],
      [学术硕士],
      [`master`],
      [`academic`],
      [学术博士],
      [`doctor`],
      [`academic`],
      [专业硕士],
      [`master`],
      [`professional`],
      [专业博士],
      [`doctor`],
      [`professional`],
    ),
    caption: [论文类型与配置组合],
    caption-en: [Degree types and configuration values],
    label: <tab:degrees>,
  )

  修改 `sys.inputs.at(...)` 的 `default` 值，或用 `--input key=value` 临时覆盖。例如，专业博士使用 `--input doctype=doctor --input degree=professional`。题目、姓名等信息在 `info` 中填写。

  == 填写封面信息
  === 学科与学位字段
  `title` 和 `title-en` 分别填写中英文题目，题目会自动换行；中文题目也可在字符串中用 `\n` 指定断行位置。`author`、`school` 及其 `-en` 字段用于中英文页面，`student-id` 为学号。

  本科及学术学位填写 `major` 和 `major-en`；专业学位必须填写 `degree-category` 和 `degree-category-en`。专业学位的 `field` 用于填写领域，设为空字符串即可隐藏。本示例同时保留两组字段，方便切换学位类型。

  === 导师与日期字段
  导师信息包括姓名、职称、单位、城市及英文署名。`co-supervisors` 是合作导师数组，最多支持两位；本示例填写一位以展示中英文扉页，无合作导师时改为 `()`。

  `submit-date`、`defend-date`、`confer-date` 分别表示提交、答辩和授予学位的日期，支持字符串与 `datetime`，写法见开头配置。分类号 `clc`、`udc`、密级 `secrecy`、答辩主席与评阅人据实填写；非“公开”的密级也会显示在外封面。

  == 选择字体
  默认 `font-set: "standard"` 在所有平台使用同一套字体：中文正文为宋体，标题为黑体，研究生封面题名为华文中宋，英文和数字为 Times New Roman。代码中的西文为 Consolas、中文为宋体，数学使用 Typst 自带的 New Computer Modern Math。

  请先安装所需字体，或用 `--font-path` 指定字体文件所在目录。跨平台复现排版时，应使用相同版本的字体文件。
  ```sh
  typst compile --font-path /path/to/fonts thesis.typ
  ```

  缺少指定字体时，可用 `--input font-set=preview` 预览。该模式使用开源替代字体，供 CI 和日常预览使用；正式提交应切回 `standard` 并补齐字体。

  需要自定义时，在 `documentclass(...)` 中用 `fonts` 覆盖字体角色：
  ```typst
  fonts: (song: "Source Han Serif SC", hei: "Source Han Sans SC"),
  ```
  其他角色为 `kai`、`cover`、`latin`、`mono`、`math`。更换字体后需检查换行与分页。

  = 论文结构与页面
  <chap:structure>

  == 全局样式与前置部分
  `documentclass(...)` 返回一组共享配置的函数，保存在 `thesis` 中。`#show: thesis.doc` 应用全文样式；其后的函数依次生成页面。无参数函数写为 `#(thesis.cover)()`，接收正文的函数写为 `#(thesis.mainmatter)[...]`。

  `cover` 按论文类型绘制封面：本科生成中文封面，研究生另有中英文扉页。`declaration` 默认仅在研究生非盲审模式中生成独创性声明与授权书；本科如需使用，可传入 `enabled: true`，也可用 `enabled: false` 关闭。

  `frontmatter` 包裹中英文摘要、目录与图表目录，并从大写罗马页码 I 开始编号。摘要通过 `keywords` 数组传入 3—5 个关键词，英文关键词每个单词首字母大写。`contents(depth: 3)` 收录三级标题，不收录前置部分；图目录与表目录由实际图表自动生成，图表较少时可省略。

  == 正文与后置部分
  `mainmatter` 从阿拉伯页码 1 开始，包含正文各章及其后的致谢、参考文献、附录与成果页。一级标题另起一页，二级、三级标题随正文连续排版。正文结构可参照以下顺序：
  + 使用标题组织研究背景、方法、结果与结论。
  + 用 `acknowledgements` 写致谢。
  + 用 `bibliography` 输出文献表。
  + 用 `appendix` 包裹一个或多个附录。
  + 用 `achievements` 列出攻读学位期间的成果。

  `appendix` 会把章号切换为字母，并重新开始章节编号。@app:numbering 和 @app:api 展示两个附录；图、表和公式也随附录使用字母前缀。无需手写“附录 A”或具体序号。

  == 盲审与双面打印
  两个模式均可独立启用。开头的 `anonymous` 与 `twoside` 从命令行字符串读取布尔值，因此可将对应的 `default: "false"` 改为 `default: "true"`，也可添加 `--input anonymous=true` 或 `--input twoside=true`。

  盲审模式使用匿名封面，省略声明、致谢、成果页及 PDF 作者信息。正文中的身份信息可用 `identity` 包裹：
  ```typst
  #(thesis.identity)[此处填写需要在盲审稿中隐藏的内容。]
  #(thesis.identity)(replacement: [某实验室])[实验室名称]
  ```
  以下两句展示这两种写法，切换盲审模式后可直接比较结果。

  身份信息示例：#(thesis.identity)[本文由陈知行在李明远教授指导下完成。]

  工作地点示例：#(thesis.identity)(replacement: [某实验室])[知行信息处理实验室]。

  默认替换文本为“（匿名评审中隐去）”；`replacement: []` 可直接省略内容。模板不会自动识别自由文本、引用或图片中的个人信息，提交前仍需逐项检查。

  电子版保持 `twoside: false`，不插入空白背页。打印版使用 `twoside: true`：封面、扉页和声明背面留白；中英文摘要、目录及图表目录分别从新纸开始，空白背页不显示页眉页码，也不计入罗马页码。正文从右页开始，各章另起一页，但不强制从右页开始。

  研究生正文按逻辑页码交替显示页眉，奇数页为章名，偶数页为学校与学位名称，电子版亦如此。本科仅在双面模式下交替显示。研究生正文采用小四号字、固定 20 磅行距，本科沿用 thesisuestc 的字号与间距。

  = 正文写作
  <chap:writing>

  == 标题与段落
  === 章节层级
  Typst 使用 `=`、`==`、`===` 表示三级标题，模板自动生成章号与节号。本小节展示三级标题版式；以下标签可用 `@chap:method` 引用。
  ```typst
  = 研究方法
  <chap:method>
  == 模型设计
  === 参数设置
  ```

  空行表示新段落，普通换行仍属于同一段。正文采用小四号宋体与西文衬线字体，首行缩进两个汉字，不需要用连续空格或空行调整版式。

  `*重点内容*` 显示为 *重点内容*，反引号可标记文件名，如 `thesis.typ`。局部字号可用 `#text(size: thesis.zihao.wuhao)[五号文字]`，效果为 #text(size: thesis.zihao.wuhao)[五号文字]；正文通常沿用模板样式。

  == 列表与脚注
  无序列表以 `-` 开头，有序列表以 `+` 开头：

  - 一条列表项表达一个要点。
  - 相邻列表项保持相同的句式与粒度。

  有序列表的效果可见 @chap:structure 的结构说明。脚注写为 `#footnote[说明文字]`。#footnote[这是脚注示例，编号使用带圈数字，并在每个物理页重新开始。]<note:example>
  用 `#footnote(<note:example>)` 可再次引用同一注释，保留原编号。#footnote(<note:example>)

  == 代码块
  三个反引号围成代码块，起始行指定语言可启用高亮。以下是 Python 示例：
  ```python
  def mean(values):
      return sum(values) / len(values)
  ```

  = 图表与数学公式
  <chap:objects>

  == 插图与双语标题
  图片放在 `figures/` 中，路径相对当前源文件。`thesis.figure` 为图片添加标题、编号与引用标签；可选的 `caption-en` 在中文标题下方添加英文标题，两者共用一个编号。@fig:workflow 使用仓库附带的 SVG，展示论文生成流程。
  #(thesis.figure)(
    image("figures/workflow.svg", width: 95%),
    caption: [从内容到论文的生成流程],
    caption-en: [From source content to a typeset thesis],
    label: <fig:workflow>,
  )

  `width` 控制图片宽度；`label` 用于引用，须全文唯一：
  ```typst
  #(thesis.figure)(
    image("figures/workflow.svg", width: 95%),
    caption: [论文生成流程], caption-en: [Thesis workflow],
    label: <fig:workflow>,
  )
  ```
  省略 `caption-en` 即为中文单语标题。图片支持 SVG、PDF、PNG、JPEG；线条图宜用矢量格式。

  == 三线表
  `thesis.three-line-table` 设置线型与单元格，外层 `thesis.table` 添加表题、编号和标签。表题位于表格上方。@tab:samples 展示小数、单位和中文表头，数据仅用于排版。
  #(thesis.table)(
    (thesis.three-line-table)(
      columns: (1fr, 1fr, 1fr),
      header: ([方案], [耗时 / s], [样本数]),
      [方案 A],
      [1.25],
      [100],
      [方案 B],
      [0.96],
      [100],
      [方案 C],
      [0.82],
      [100],
    ),
    caption: [示例数据及其单位],
    caption-en: [Illustrative data with units],
    label: <tab:samples>,
  )

  `columns` 指定列宽，`header` 定义表头，后续内容按行依次填入：
  ```typst
  #(thesis.table)(
    (thesis.three-line-table)(
      columns: (1fr, 1fr),
      header: ([方案], [耗时 / s]),
      [方案 A], [1.25],
    ),
    caption: [耗时示例], label: <tab:time>,
  )
  ```
  `three-line-table` 也接受 `align`、`inset` 等原生表格参数。需要合并单元格等复杂结构时，可直接向 `thesis.table` 传入原生 `table(...)`。

  == 行内与独立公式
  行内公式 `$f(x) = x^2$` 显示为 $f(x) = x^2$，不编号。独立公式在两侧美元符号内留空格。图、表和公式分别按“章号-章内序号”计数，附录使用字母前缀。

  $ overline(x) = 1 / n sum_(i=1)^n x_i $ <eq:mean>

  $
    L(theta) &= 1 / n sum_(i=1)^n (y_i - f_theta(x_i))^2 \
    theta_(t+1) &= theta_t - eta nabla L(theta_t)
  $ <eq:update>

  @eq:mean 给出均值，@eq:update 演示多行公式：`&` 指定对齐位置，反斜线换行。公式后写 `<eq:mean>`，正文用 `@eq:mean` 引用。

  在局部内容块中设置 `math.equation(numbering: none)` 可取消某个独立公式的编号：
  #[
    #set math.equation(numbering: none)
    $ a^2 + b^2 = c^2 $
  ]

  = 文献与交叉引用
  <chap:references>

  == 管理参考文献
  在 `ref.bib` 中保存文献，正文用 `@键名` 引用。本示例包含英文期刊论文 @shannon1948、英文专著 @knuth1984、中文专著 @liuhaiyang2013 和在线文档 @typst-docs，展示不同条目的排版。

  模板默认使用按学校规范调整的 GB/T 7714 顺序编码样式 `uestc`。引用同一键名会复用编号；例如，再次引用信息论论文 @shannon1948。叙述式引用可写 `#cite(<shannon1948>, form: "prose")`，效果为 #cite(<shannon1948>, form: "prose")。

  文献表位于正文之后，使用以下调用：
  ```typst
  #(thesis.bibliography)(bibliography("ref.bib"))
  ```
  默认仅列出已引用条目，正式论文不应列入未引用文献。`bibliography-style` 也可指定 Typst 内置样式，同时用于正文引文与文献表。

  作者、题名、年份、出版信息和页码应据原文填写。英文作者按 `Shannon, Claude E.` 的形式录入，排为“Shannon C E”；中文姓名按原文填写。英文文献设置 `langid = {english}`，题名采用句首大写，期刊名采用标题式大小写；用 `{Typst}`、`{TeX}`、`{IEEE}` 保护专有名词与缩写。

  == 标签、编号与页码
  标签建议使用 `chap:`、`fig:`、`tab:`、`eq:` 等前缀。引用不依赖出现顺序，可以指向后文的图表。

  常见写法与本指南中的效果如下：
  - 章节引用：`@chap:objects`，得到 @chap:objects。
  - 插图引用：`@fig:workflow`，得到 @fig:workflow。
  - 表格引用：`@tab:samples`，得到 @tab:samples。
  - 公式引用：`@eq:mean`，得到 @eq:mean。
  - 页码引用：`#ref(<fig:workflow>, form: "page")`，得到 #ref(<fig:workflow>, form: "page")。

  需要修改引用前缀时可用 `#ref(<fig:workflow>, supplement: [Figure])`，效果为 #ref(<fig:workflow>, supplement: [Figure])。对图表使用 `supplement: none` 则仅显示编号：#ref(<fig:workflow>, supplement: none)。英文图题由 `caption-en` 提供，无需为同一张图另建英文标签。

  外部链接使用 `#link("网址")[链接文字]`，例如 #link("https://typst.app/docs/")[Typst 官方文档]。

  = 编译检查与提交
  <chap:checks>

  == 从编译到核对
  @fig:checks 直接用 Typst 的 `grid` 与 `block` 绘制，说明 `thesis.figure` 也可以包裹原生绘图内容。它与 @fig:workflow 使用不同的章号，无需手动重置计数器。
  #(thesis.figure)(
    grid(
      columns: (1fr, auto, 1fr, auto, 1fr),
      column-gutter: 8pt,
      align: horizon,
      block(width: 100%, inset: 10pt, stroke: 0.5pt)[#align(center)[修改内容]],
      [→],
      block(width: 100%, inset: 10pt, stroke: 0.5pt)[#align(center)[编译预览]],
      [→],
      block(width: 100%, inset: 10pt, stroke: 0.5pt)[#align(center)[核对提交]],
    ),
    caption: [修改、编译与核对流程],
    caption-en: [Editing, compilation, and final checks],
    label: <fig:checks>,
  )

  编译成功后，还需检查内容与页面。本章再给出一个独立公式，观察它从新的章号开始编号：
  $ r = n_"checked" / n_"total" $ <eq:progress>
  @eq:progress 把已检查项数占总项数的比例作为示意量，不表示模板能够自动判断论文是否符合提交要求。

  == 提交前检查
  + 确认论文类型、学科或专业学位类别、题目和中英文署名。
  + 替换所有示例文字、图表数据、致谢与成果信息。
  + 检查字体警告、长标题换行、表格宽度、公式和页末分页。
  + 检查目录、图表目录、交叉引用及参考文献条目。
  + 按提交用途选择盲审和双面模式，并检查相应 PDF。
  + 核对学院要求、声明签署方式和最终文件命名；正式提交时按要求放入签署后的声明页。

  研究生论文规范可从学校发布的《电子科技大学研究生学位论文撰写规范（2022年1月修订）》获取 @uestc2022。提交时以实际适用的学校与学院要求为准。本指南中的结构和内容用于说明模板功能，不应原样作为学位论文提交。

  #(thesis.acknowledgements)[
    本节展示致谢页的结构。正式论文可在此感谢导师、合作者及提供支持的单位，内容由作者据实撰写。使用 `thesis.acknowledgements` 包裹后，盲审模式会自动省略本页及其目录条目。

    感谢 thesisuestc 提供的版式实现参考，以及 modern-nju-thesis 和 modern-sjtu-thesis 提供的 Typst 模板架构参考。感谢 Typst 社区的文档与工具，为本指南的编写和示例排版提供帮助。
  ]

  #(thesis.bibliography)(bibliography("ref.bib"))

  #(thesis.appendix)[
    = 补充材料与独立编号
    <app:numbering>

    == 附录中的公式与表格
    将补充推导、额外数据或较长说明放入附录，正文通过标签引用。下面的等差数列公式展示附录公式编号：
    $ sum_(i=1)^n i = (n(n+1)) / 2 $ <eq:appendix>

    @tab:appendix 用几个小整数验证 @eq:appendix。这些数值仅用于说明表格与公式的关联；附录中的表格仍使用相同的三线表接口。
    #(thesis.table)(
      (thesis.three-line-table)(
        columns: (1fr, 1fr, 1fr),
        header: ([$n$], [逐项相加], [公式结果]),
        [3],
        [$1 + 2 + 3$],
        [6],
        [4],
        [$1 + 2 + 3 + 4$],
        [10],
        [5],
        [$1 + 2 + 3 + 4 + 5$],
        [15],
      ),
      caption: [等差数列求和示例],
      caption-en: [Examples of arithmetic sums],
      label: <tab:appendix>,
    )

    == 附录中的插图
    同一图片文件可以在不同位置复用，但每次出现都应有独立标签。@fig:appendix 复用正文的 SVG，展示附录中的图号与图题。
    #(thesis.figure)(
      image("figures/workflow.svg", width: 80%),
      caption: [附录中的流程图示例],
      caption-en: [A workflow figure in the appendix],
      label: <fig:appendix>,
    )

    = 常用接口速查
    <app:api>

    下表汇总 `documentclass(...)` 返回的公开接口。它们共享开头的配置；正文通常只需调用这些接口，无需编辑 `layouts/`、`pages/` 或 `utils/`。
    #(thesis.table)(
      (thesis.three-line-table)(
        columns: (1fr, 1fr),
        header: ([接口], [用途]),
        [`doc`],
        [全文样式],
        [`cover`、`declaration`],
        [封面、扉页与声明],
        [`frontmatter`、`mainmatter`],
        [前置部分与正文的分页和页码],
        [`abstract`、`abstract-en`],
        [中英文摘要与关键词],
        [`contents`],
        [章节目录，可设置深度],
        [`figure-list`、`table-list`],
        [自动图表目录],
        [`figure`、`table`],
        [图表标题、编号与引用],
        [`three-line-table`],
        [三线表内容],
        [`bibliography`],
        [参考文献标题与版式],
        [`appendix`],
        [附录字母章号],
        [`acknowledgements`、`achievements`],
        [致谢与成果页，盲审时省略],
        [`identity`],
        [正文身份信息的替换],
        [`zihao`],
        [中文字号映射],
      ),
      caption: [模板公开接口速查],
      label: <tab:api>,
    )

    可选参数的例子包括 `contents(depth: 2)`、`declaration(enabled: false)` 和 `identity(replacement: [])`。它们分别控制目录层级、声明页显示与匿名替换文本；在源文件中调用时仍使用 `#(thesis.函数名)(...)` 形式。
  ]

  #(thesis.achievements)[
    本页用于列出攻读学位期间的论文、专利、软件或其他成果，并说明本人贡献。以下条目为填写提示，不代表真实成果；无相关内容时可移除此调用，盲审模式会自动省略本页。

    + 学术论文：作者、题名、刊物或会议、年份、页码及发表状态。
    + 专利或软件：名称、申请或登记编号、日期及本人贡献。
    + 其他成果：项目、竞赛或公开数据等，按学校要求填写。
  ]
]
