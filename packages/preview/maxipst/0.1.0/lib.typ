// maxipst —— 中文报告排版的 Typst 模板（单文件库）
//
// 项目地址：https://github.com/MaxforCherubim/maxipst
//
// 来源与形态：haxipst（https://github.com/haxibami/haxipst）的中文化改写，2026-11-29 起收成**单文件**。
// 本项目只用到它的 report 报告版式，因此只把实际依赖的部分按依赖顺序并入这里：
//   set-metadata（PDF 元数据）→ better-heading / better-indent（标题与缩进）→
//   resume（页面基础引擎）→ report（报告版式与脚注）→ three-line-table / note（组件）。
// haxipst 原包里的独立简历版式、progress-chart 阶梯图、signature-block 签署栏、pct-bar、
// latex 字标等本项目用不到，没有搬过来。
//
// 用法：
//   #import "@preview/maxipst:0.1.0": *        // 作为包使用
//   #import "../lib.typ": *                    // 或直接引用本文件
//   #show footnote.entry: report-footnote-entry   // 必须在 #show: report.with(...) 之前挂载
//   #show: report.with(
//     title: [报告标题],
//     author: [编制人],
//     date: [2026年12月11日],
//     header: [报告类别 #h(1fr) 单位],
//   )
//   正文……
//
// 关键约定（改版式前先读）：
//   - 西文 Times New Roman（covers: "latin-in-cjk"，只认领真正的拉丁字母和数字），中文
//     Noto Serif CJK SC（静态字体；可变版默认实例是 ExtraLight，不要用）；
//     引号/破折号/连接号等中西共用标点全部交给中文字体。
//   - region：决定**两端对齐时的标点挤压幅度**——"cn" 压得狠（大陆习惯），"hk" 保留更多全角留白；
//     标点的字面宽度由字体决定，region 改不了。默认 "cn"。
//   - 页底不留白：costs: (widow: 0%, orphan: 0%)——默认 100% 会为躲孤行提前换页，
//     页末出现整段空白（本模板选择接受页底孤字）。
//   - 目录自然排在标题下方、正文紧跟目录，不强制分页（需要三页分离时才传 toc-break: true）。
//   - 标题编号：一级 "1."，二级及以下 "1.1"（末级不带点）。
//   - 列表：序号/符号从 2em 处起排（含序号一起缩进两字），折行与序号后的正文对齐。
//   - 引文（block quote）：楷体 + 左侧竖线；段落与硬换行后的行都首行缩进 2em。
//   - 代码块：codly 语法高亮 + 行号 + 语言标签（codly-languages）。

// 代码高亮：codly 负责语法着色、行号；不挂 codly-languages，避免出现语言标签。
// 主题固定 thesis。
#import "@preview/codly:2.0.0" as codly

// ============ PDF 元数据 ============

#let set-metadata(
  pdf-title: none,
  pdf-author: (),
  pdf-keywords: (),
  pdf-date: auto,
  body,
) = {

  set document(
    title: pdf-title,
    author: pdf-author,
    keywords: pdf-keywords,
    date: pdf-date,
  )

  body
}

// ============ 标题版式（haxipst lib/better-heading）============

#let better-heading(
  font: (
    "sans-serif",
  ),
  tight: false,
  inset-y: none,
  prefix: none,
  body,
) = {

  if tight {
    inset-y = 0.5em
  } else if inset-y == none {
    inset-y = 0.75em
  }

  show heading: it => {
    block(inset: (
      y: inset-y,
    ))[
      #text(
        font: font,
        weight: "bold",
        size: 1em,
      )[
        #prefix
        #if it.numbering != none {
          counter(heading).display()
          h(0.6em)
        }
        #it.body
      ]
    ]
  }

  body
}

// ============ 缩进引擎（haxipst lib/better-indent）============

#let better-indent(
  indent: true,
  length: 1em,
  spacing: 1.2em,
  font-size: 11pt,
  body,
) = {

  let block-extra-height = calc.max(
    1.2em - spacing,
    0em,
  )

  set par(first-line-indent: length) if indent

  show heading: it => {
    it
    text(size: font-size)[#v(
        0em,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show raw.where(block: true): it => {
    it
    text(size: font-size)[#v(
        0em,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show quote.where(block: true): it => {
    it
    text(size: font-size)[#v(
        0em,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show terms: it => {
    it
    text(size: font-size)[#v(
        0em,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show math.equation.where(block: true): it => {
    it
    text(size: font-size)[#v(
        0em,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show list: it => {
    it
    text(size: font-size)[#v(
        block-extra-height,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show enum: it => {
    it
    text(size: font-size)[#v(
        block-extra-height,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show figure: it => {
    it
    text(size: font-size)[#v(
        block-extra-height,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show table: it => {
    it
    text(size: font-size)[#v(
        block-extra-height,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show outline: it => {
    set par(first-line-indent: 0em)
    it
  }

  body
}

// ============ 页面基础引擎（haxipst resume）============

#let resume(
  pdf-title: none,
  pdf-author: (),
  pdf-keywords: (),
  pdf-date: auto,
  title: none,
  author: [],
  date: [],
  size: "a4",
  pagenum: true,
  header: [],
  indent: true,
  lang: "zh",
  // region 只影响两端对齐时的标点挤压幅度（cn 更狠、hk 更松），字面宽度由字体定。
  // 默认 "cn" 贴近大陆中文习惯；需要更松的全角留白时传 "hk"。
  region: "cn",
  font-serif: (
    "Linux Libertine",
    "Latin Modern Math",
    "Latin Modern Roman",
    "Noto Serif CJK JP",
    "serif",
  ),
  font-sans: (
    "Liberation Sans",
    "Noto Sans CJK JP",
  ),
  font-emoji: (
    "Twitter Color Emoji",
  ),
  font-mono: (
    "Liberation Mono",
    "Noto Sans Mono CJK JP",
    "monospace",
  ),
  font-size: 10pt,
  spacing: 1.5em,
  tight: false,
  heading-inset: none,
  body,
) = {

  // set PDF metadata
  show: set-metadata.with(
    pdf-title: if (
      pdf-title == none
    ) {
      title
    } else {
      pdf-title
    },
    pdf-author: pdf-author,
    pdf-keywords: pdf-keywords,
    pdf-date: pdf-date,
  )

  // language, font family & size
  set text(
    lang: lang,
    region: region,
    size: font-size,
    font: (
      ..font-serif,
      ..font-sans,
      ..font-emoji,
    ),
    // 页底不留白：允许页末拆行、放下孤行/寡行。默认 100% 会为躲孤行提前换页，
    // 页末出现整段空白；这里选择页底不留白（接受页末孤字）。
    costs: (widow: 0%, orphan: 0%),
  )

  set enum(indent: 1em)
  set table(inset: 0.8em)
  set list(marker: (
    [•],
    [▹],
    [»],
    [--],
  ))

  // page size
  set page(paper: size)

  // header
  set page(header: [
    #set text(8pt)
    #header
  ]) if header != []

  set page(numbering: "1") if pagenum

  // heading
  show: better-heading.with(
    font: font-sans,
    tight: tight,
    inset-y: heading-inset,
  )

  // title, date, author
  align(
    center,
    text[
      #set text(font: font-sans)
      #title
      #v(0.5em)
    ],
  )
  align(
    right,
    text[
      #date
    ],
  )
  align(
    right,
    text[
      #author
    ],
  )

  // 行内代码：等宽字体 + 浅灰包裹框（与 codly 代码块的 thesis 底纹呼应）。
  // 用 highlight 而不是 box：highlight 不截断断行，长路径能自然折行，
  // 不会把后续文字挤到上一行末尾（box 方案的实测缺陷）。
  // 字体要在 show 规则里显式 set：引文（楷体）里的 raw 否则会继承楷体，不再是等宽。
  show raw.where(block: false): it => {
    set text(font: font-mono)
    highlight(
      fill: luma(240),
      radius: 2pt,
      extent: 2.5pt,
      top-edge: 0.85em,
      bottom-edge: 0.15em,
    )[#it]
  }

  // code block style：底纹/行号/语言标签由 report 里的 codly 处理；
  // 这里只钉等宽字体（含 CJK 回退），避免中文在 code 里回落到比例字体。
  show raw.where(block: true): set text(font: font-mono)

  // link style
  show link: it => {
    underline(
      offset: 3pt,
      text(
        blue,
        it,
      ),
    )
  }

  // paragraph style
  set par(spacing: spacing)
  set par(leading: 1em)
  show: better-indent.with(
    indent: indent,
    length: 1em,
    spacing: spacing,
    font-size: font-size,
  )

  body
}

// ============ 报告版式（本项目的实际入口）============

// 拉丁文用 Times New Roman，中文用静态字体 Noto Serif CJK SC（可变版默认实例是 ExtraLight，不要用）。
// 西文字体加 covers: "latin-in-cjk"，只认领真正的拉丁字母和数字，
// 引号/破折号/连接号等中西共用标点全部交给中文字体。
#let report-font-serif = (
  (name: "Times New Roman", covers: "latin-in-cjk"),
  "Noto Serif CJK SC",
)

#let report-font-mono = (
  "Consolas",
  "DejaVu Sans Mono",
  // CJK 回退：Consolas / DejaVu Sans Mono 都没有汉字，缺了这行中文会回落到
  // 比例字体而被压扁。Microsoft YaHei 与西文等宽字体并列时观感一致。
  "Microsoft YaHei",
)

// 引文（quote）用楷体：中文传统里长引文以楷体区别于正文宋体；
// 西文仍用 Times New Roman，引号/破折号等共用标点交给中文楷体。
#let report-font-kaishu = (
  (name: "Times New Roman", covers: "latin-in-cjk"),
  "KaiTi",
  "STKaiti",
  "FZKai-Z03S",
)

#let report-font-emoji = (
  "Segoe UI Emoji",
)

// 中文脚注：页面底部注文的序号用**正常字号**（与注文同大），只有正文里的引用标记是上标。
// 序号列取 auto：宽度正好等于圈号字形，序号与注文之间没有多余空隙；
// 正文列 1fr 提供悬挂缩进（换行与注文左缘对齐），注文段落不吃首行缩进。
// 本函数是**唯一实现**；report() 内部不要再放另一份内联版，
// 否则两套脚注版式并存（旧实现会印出字面 [XX]，不要恢复）。
// 调用方必须在 #show: report.with(...) **之前**挂载：
//   #show footnote.entry: report-footnote-entry
#let report-footnote-entry(it) = context {
  let n = counter(footnote).get().first()
  set text(size: 0.9em)
  set par(first-line-indent: 0em)
  grid(
    columns: (auto, 1fr),
    align: (left, left),
    numbering(it.note.numbering, n),
    it.note.body,
  )
}

// 标题编号规则：一级带末尾的点（"1."），更深层级去掉末尾的点（"1.1"、"1.1.1"）。
// 也接受自定义函数 (..nums) => ...，可直接传给 heading-numbering。
#let heading-numbering-fn(pattern) = {
  if type(pattern) == function {
    pattern
  } else if type(pattern) == str {
    (..nums) => {
      let p = pattern
      if nums.len() > 1 and p.ends-with(".") {
        p = p.slice(0, -1)
      }
      numbering(p, ..nums)
    }
  } else {
    pattern
  }
}

// 报告版式：建立在 resume 的页面与标题排版之上，补齐中文报告的常用约定。
// 默认值即本模板推荐的报告版式：A4、TNR + Noto Serif CJK SC、一级标题 "1."、
// 二级标题 "1.1"、正文首行缩进 2em（含列表后的段落）、表格题注置顶、自动生成两级目录。
#let report(
  // --- 文档信息 ---
  title: none,
  author: [],
  date: [],
  pdf-title: auto,
  pdf-author: (),
  pdf-keywords: (),
  pdf-date: auto,
  header: [],
  // 页脚左侧的署名（角标）：说明谁做的、怎么找到我。URL 要能看清（打印/转发时链接点不了也能读）。
  // 默认「Typst 排版 · MaxforCherubim · github.com/MaxforCherubim」；传 none 可关。
  footer-credit: [
    由 #link("https://typst.app")[Typst] 排版生成 · 制作者 #link("https://github.com/MaxforCherubim")[MaxforCherubim]
  ],
  // 文末的落款/致谢：默认注明模板来源（haxipst 与本项目），项目自用时可覆盖或传 none。
  colophon: [
    本模板基于 #link("https://github.com/haxibami/haxipst")[haxipst] 改写，源码见 #link("https://github.com/MaxforCherubim/maxipst")[github.com/MaxforCherubim/maxipst]。
  ],
  // --- 页面 ---
  size: "a4",
  pagenum: true,
  lang: "zh",
  // region 决定两端对齐时的标点挤压幅度（cn 更狠、hk 更松），字面宽度由字体定；
  // 与 resume 的默认值一致：cn（大陆习惯，标点挤压更狠）。
  region: "cn",
  font-size: 10pt,
  font-serif: report-font-serif,
  font-sans: auto,
  font-mono: report-font-mono,
  font-emoji: report-font-emoji,
  // --- 正文版式 ---
  spacing: 1.15em,
  indent: 2em,
  // 列表项目符号的起排位置：默认与正文首行缩进对齐（中文习惯）；传 0em 则符号顶格。
  list-indent: 2em,
  // 无序列表的项目符号。默认「▪」（U+25AA 小方块）：10pt 中文下比「•」更清楚，又不抢正文。
  // 备选：▸（U+25B8 小三角，更有指向感）、•（U+2022 圆点，最保守）、◆（U+25C6 菱形，偏重）。
  list-marker: [▪],
  heading-inset: 0.35em,
  // 一级标题 "1."，二级及以下 "1.1"、"1.1.1"（末级不带点）。传函数可完全自定义。
  heading-numbering: "1.1.",
  title-size: 1.5em,
  table-caption-position: top,
  // 两端对齐（与论文模板一致）：行尾拉满，英文长词才会在行尾断词并加短横线
  justify: true,
  // --- 目录 ---
  toc: true,
  toc-title: "目录",
  toc-depth: 2,
  toc-indent: 1.5em,
  // 目录是否独占一页。默认 false：目录紧跟标题、正文紧跟目录连续排（本工作区约定）。
  // 需要"标题页 → 目录页 → 正文"三页分离时传 toc-break: true。
  toc-break: false,
  body,
) = {
  let sans = if font-sans == auto { font-serif } else { font-sans }
  let meta-title = if pdf-title == auto { title } else { pdf-title }
  let doc-title = if title == none {
    none
  } else {
    text(size: title-size, weight: "bold", title)
  }

  // 页脚：左侧署名（角标）+ 右侧页码。必须在 resume 之前 set，否则第一页会漏。
  // 注意：set 规则有作用域，不能塞进 if 块里（那样只影响空块），要用「set ... if」形式。
  set page(footer: context {
    set text(size: 7.5pt)
    grid(
      columns: (1fr, auto),
      align: (left, right),
      text(size: 8pt, fill: luma(115), footer-credit),
      if pagenum { text(size: 8pt, fill: black, counter(page).display()) },
    )
  }) if footer-credit != none

  resume.with(
    pdf-title: meta-title,
    pdf-author: pdf-author,
    pdf-keywords: pdf-keywords,
    pdf-date: pdf-date,
    title: doc-title,
    author: author,
    date: date,
    size: size,
    pagenum: pagenum,
    header: header,
    lang: lang,
    region: region,
    font-serif: font-serif,
    font-sans: sans,
    font-emoji: font-emoji,
    font-mono: font-mono,
    font-size: font-size,
    spacing: spacing,
    indent: false,
    heading-inset: heading-inset,
  )([
    // 拉丁词断词：中文正文里的英文长词要能跨行，断开处带短横线。
    // 两端对齐（justify: true）是前提：参差排版下 Typst 会优先把整词推到下一行，
    // 几乎不触发断词；对齐后行尾要拉满，英文长词才会按 en 断词规则拆开并补短横线。
    // 中文本身没有断词规则，CJK 仍按字断行；带短横线的英文词（state-of-the-art）
    // 恰好断在已有短横线处，不会多补一个。
    #set text(lang: "en", hyphenate: true)
    // 标题编号：一级 "1."，二级及以下 "1.1"、"1.1.1"（末级不带点）。
    #set heading(numbering: heading-numbering-fn(heading-numbering))
    // 脚注用圈号（①…⑳），中文语境下比上标数字更清楚；超过 20 条会没有字形，多脚注文档改成 "1"。
    #set footnote(numbering: "①")
    // 脚注版式（序号正常字号、悬挂缩进）由调用方挂载的
    // #show footnote.entry: report-footnote-entry 提供，这里不再放内联实现。
    // 图表题注用中文：Typst 默认按 kind 生成英文 "Table" / "Figure"。
    // 中文习惯是「表 1　标题」——supplement 给「表」，分隔符换成全角空格（不用冒号）。
    #show figure.where(kind: table): set figure.caption(position: table-caption-position)
    #show figure.where(kind: table): set figure(supplement: [表])
    #show figure.where(kind: table): set figure.caption(separator: [　])
    #show figure.where(kind: image): set figure(supplement: [图])
    #show figure.where(kind: image): set figure.caption(separator: [　])
    // 列表版式：序号/符号从 list-indent（默认 2em）处起排——即「含序号一起」缩进两个字。
    // 正文紧跟序号；折行回到页面左边界（无悬挂缩进），和普通段落的折行一致。
    #set par(justify: justify, first-line-indent: (amount: indent, all: false))
    #set list(indent: 0em, body-indent: 0em, spacing: 0.45em)
    #set enum(indent: 0em, body-indent: 0em, spacing: 0.45em)
    #let list-gap = 0.40em
    // 首行缩进用 h(list-indent) 显式给，不依赖 first-line-indent：
    // 后者在「列表是段落第一个块」时（如引文里的第一条）会失效，导致首条不缩进；
    // 显式 h 在任何位置都稳定，且折行自然回到左边界（h 不作用于折行后）。
    #show list: it => {
      set par(first-line-indent: 0em, spacing: spacing)
      let mark = list-marker
      for child in it.children {
        par[#h(list-indent)#mark#h(list-gap)#child.body]
      }
    }
    #show enum: it => {
      set par(first-line-indent: 0em, spacing: spacing)
      for (i, child) in it.children.enumerate() {
        par[#h(list-indent)#numbering(it.numbering, i + 1)#h(list-gap)#child.body]
      }
    }

    // 引文（block quote）：楷体 + 左侧竖线；每个段落、以及每个硬换行（\）后的行
    // 都按正文首行缩进两个字，不做整块左右缩进。
    #show quote.where(block: true): it => {
      set text(font: report-font-kaishu)
      block(
        width: 100%,
        stroke: (left: 2.5pt + luma(175)),
        inset: (left: 1em, right: 0.5em, top: 0.15em, bottom: 0.15em),
        above: spacing,
        below: spacing,
      )[
        // 必须在代码块里 set：直接写在内容块里不会作用到已有的 it.body 段落。
        // all: true —— 引文首段前面是块边界，all: false 时不会缩进。
        // 但 enum/list 当**引文第一个块**时也不吃首行缩进（段落判断对块同样失效），
        // 所以 show list/enum 里用 h(indent) 显式缩进首行，而不依赖 first-line-indent。
        #{
          set par(first-line-indent: (amount: indent, all: true), spacing: spacing)
          show linebreak: it => it + h(indent)
          it.body
        }
        #if it.attribution != none {
          v(0.4em, weak: true)
          align(right)[——#it.attribution]
        }
      ]
      // 引文块结束后补一个隐形元素，让下一段（如「AI 的调整：」）恢复正文首行缩进。
      // 机制同 better-indent：block 后 Typst 不给下一段缩进，需要人为续上段落流。
      text(size: font-size)[#v(0em, weak: true)]
      text(size: font-size)[#h(0em)]
    }

    // 代码块：codly 语法高亮 + 行号；不挂 codly-languages，语言名用内置字段显示。
    // 语言标签放左上角；aliases 把 Typst 未内置语法的语言映射到相近语法（例如 pwsh → bash）。
    #show: codly.lang-set_(
      languages: (
        python: (name: "Python"),
        typst: (name: "Typst"),
        pwsh: (name: "PowerShell"),
        powershell: (name: "PowerShell"),
        bash: (name: "Bash"),
        sh: (name: "Shell"),
        text: (name: "Text"),
      ),
    )
    #show: codly.set_(
      lang-position: top + left,
      aliases: ("pwsh": "bash", "powershell": "bash", "ps1": "bash"),
    )
    // 边框：codly 本体只画底纹，没有描边；包一层 block 让代码块有个完整边框。
    #show: codly.line-set_(stroke: 0.6pt + luma(200), radius: 6pt)
    #show raw.where(block: true): codly.new
    #if toc {
      if toc-break {
        pagebreak()
        outline(title: toc-title, indent: toc-indent, depth: toc-depth)
        pagebreak()
      } else {
        // 默认：目录自然排在标题下方，正文紧跟目录，不强制分页
        outline(title: toc-title, indent: toc-indent, depth: toc-depth)
      }
    }
    #body
    // 文末落款：模板来源（haxipst），由 colophon 参数控制。
    #if colophon != none {
      v(1.6em)
      block(width: 100%)[
        #set text(size: 8pt, fill: luma(110))
        #set par(first-line-indent: (amount: 0em, all: true), justify: false)
        #align(center)[#line(length: 30%, stroke: 0.3pt + luma(190))]
        #v(0.4em)
        #align(center)[#colophon]
      ]
    }
  ])
}

// ============ 组件 ============

// 三线表：仅保留顶线、表头线、底线，表头浅灰底，整表居中，列宽随内容自适应。
//
// 用法：
//   #figure(
//     three-line-table(
//       col-align: (left, right, left),
//       header: ("指标", "数值", "说明"),
//       rows: (("借款本金", "200000 元", "据当事人陈述"),),
//     ),
//     caption: [关键数字],
//   )
//
// 参数：
//   columns    列宽数组；auto 时按表头列数等分（要按内容自适应请传 (auto, auto, ...)）
//   header     表头单元格（字符串或内容）
//   rows       数据行，二维数组，按行展开（可混入 table.cell(rowspan:) 合并单元格、
//              table.hline() 分组分隔线）
//   col-align  正文各列对齐方式；auto 时由 table 决定
//   header-align 表头各列对齐方式；auto = 与 col-align 相同（可只让表头居中、正文左对齐）
//   size       表内字号，默认 9pt（宽表可传 8.5pt）
//   inset      单元格内边距
//   header-fill 表头底色
//   rule / header-rule  顶线、底线 / 表头线粗细
//   group-digits  千分位：false（默认，不加）/ true（加）/ none（原样不动）
//   group-separator 千分位符号，默认 ","
//   round-unit    四舍五入到单位：none（默认，不改）/ 10000（万）/ 100000000（亿），
//                 也可传数组按列指定，如 (none, none, 10000, 10000)；
//                 只对绝对值不小于单位的数生效，返回如 "177.03 万"。
//
// 千分位只作用于「数字、纯数字字符串」；内容（table.cell、混排文字）原样保留。
#let format-number(
  value,
  group: false,
  separator: ",",
  round-unit: none,
) = {
  let s = str(value)
  let cleaned = s
  for ch in (",", "，", " ", "\u{00A0}", "'") {
    cleaned = cleaned.replace(ch, "")
  }
  if cleaned.match(regex("^[+-]?[0-9]+(\.[0-9]+)?$")) == none {
    return value
  }

  let parts = cleaned.split(".")
  let intpart = parts.at(0)
  let frac = if parts.len() > 1 { "." + parts.at(1) } else { "" }
  let sign = ""
  if intpart.starts-with("-") or intpart.starts-with("+") {
    sign = intpart.slice(0, 1)
    intpart = intpart.slice(1)
  }

  // 四舍五入到单位：例如 1770333 → "177.03 万"；小数固定两位。
  // round-unit: "auto" 时自动选 亿（≥1 亿）或 万，否则用给定单位。
  // 小到四舍五入后为 0.00 的数保持原样（如时长列 9、28），其余统一换算，保证整列口径一致。
  let unit-value = if round-unit == "auto" {
    if calc.abs(float(cleaned)) >= 100000000 { 100000000 } else { 10000 }
  } else {
    round-unit
  }
  if unit-value != none and unit-value > 1 {
    let num = float(sign + intpart + frac)
    if calc.abs(num) >= unit-value * 0.005 {
      let rounded = calc.round(num / unit-value * 100) / 100
      let unit = if unit-value == 10000 { "万" } else if unit-value == 100000000 { "亿" } else { str(unit-value) }
      let ps = str(rounded).split(".")
      let ip = ps.at(0)
      let fp = if ps.len() > 1 { ps.at(1) } else { "" }
      fp = ("00").slice(0, 2 - fp.len()) + fp
      return ip + "." + fp + " " + unit
    }
    // 低于单位时去掉原字符串里的千分位，避免同列一半有逗号一半是“万”
    return sign + intpart + frac
  }

  if not group {
    return sign + intpart + frac
  }

  let n = intpart.len()
  let out = ""
  for i in range(n) {
    if i > 0 and calc.rem(n - i, 3) == 0 {
      out += separator
    }
    out += intpart.at(i)
  }
  sign + out + frac
}

#let three-line-table(
  columns: auto,
  header: (),
  rows: (),
  col-align: auto,
  header-align: auto,
  size: 9pt,
  inset: (x: 4pt, y: 3.4pt),
  header-fill: luma(243),
  rule: 0.8pt,
  header-rule: 0.45pt,
  group-digits: false,
  group-separator: ",",
  round-unit: none,
) = {
  set text(size: size)
  set par(justify: false, first-line-indent: (amount: 0pt, all: true))
  // 列数：优先按表头推断；没有表头时按第一行数据推断。
  // （之前只看 header.len()，不传 header 时 columns: auto 会得到 0 列并报错。）
  let first-row-cols = if rows.len() > 0 and type(rows.at(0)) == array { rows.at(0).len() } else { 1 }
  let cols = if columns == auto {
    if header.len() > 0 { header.len() } else { first-row-cols }
  } else {
    columns
  }
  let has-header = header.len() > 0
  // round-unit 可传单个单位（全表）或数组（按列）；数组里缺的列按 none 处理。
  let unit-at(c) = if type(round-unit) == array { round-unit.at(c, default: none) } else { round-unit }
  let format-cell(cell, unit) = {
    if type(cell) == str or type(cell) == int or type(cell) == float {
      format-number(cell, group: group-digits, separator: group-separator, round-unit: unit)
    } else {
      cell
    }
  }
  let header-cells = table.header(..header.enumerate().map(((i, h)) => {
    let cell = text(weight: "bold")[#h]
    if header-align == auto { cell } else { table.cell(align: header-align.at(i, default: auto))[#cell] }
  }))
  align(center, table(
    columns: cols,
    align: col-align,
    stroke: none,
    inset: inset,
    fill: (x, y) => if has-header and y == 0 { header-fill } else { none },
    table.hline(stroke: rule),
    ..(if has-header { (header-cells, table.hline(stroke: header-rule)) } else { () }),
    ..rows.map(row => if type(row) == array {
      row.enumerate().map(((c, cell)) => format-cell(cell, unit-at(c)))
    } else {
      row
    }).flatten(),
    table.hline(stroke: rule),
  ))
}

// 表注 / 图注：小一号字，自动加粗「注：」前缀，首行缩进沿用正文设置。
//
// 用法：#note[① 号流水……（详见附录 B）。]
#let note(
  label: "注",
  body,
) = {
  set text(size: 8.5pt)
  strong[#label：]
  [ ]
  body
}
