#import "@preview/gb7714-bilingual:0.2.3": gb7714-bibliography, init-gb7714
#import "style.typ": *
#import "numbering.typ": *
#import "pages.typ": *
#import "table.typ": in-table-figure


#let thesis(
  /// 中文题目，一般不超过 20 字
  title: [论文题目],
  /// 副标题，可省略
  subtitle: none,
  /// 英文题目
  title-en: [Thesis Title],
  /// 姓名
  author: "",
  /// 作者拼音或英文姓名
  author-en: "",
  /// 学号
  student-id: "",
  /// 专业
  major: "",
  /// 学院
  college: "",
  /// 学院英文名称
  college-en: "",
  /// 校内指导教师
  supervisor: "",
  /// 封面日期：datetime 或任意内容
  date: datetime.today(),
  /// 摘要页的作者单位，默认由学院生成
  affiliation: auto,
  affiliation-en: auto,
  /// 封面校名：auto 为内置图片，none 为文字，也可传入自定义图片
  logo: auto,
  /// 封面校徽：auto 为内置图片，none 为不显示，也可传入自定义图片
  emblem: auto,
  /// 封面标题“本科毕业XX”："论文" 或 "设计"
  thesis-type: "论文",
  /// 封面是否显示英文题目
  cover-title-en: false,
  /// 中英文摘要与关键词（各 3～5 个）
  abstract: [],
  keywords: (),
  abstract-en: [],
  keywords-en: (),
  /// BibTeX 文件内容：`read("refs.bib")`
  bibliography: none,
  /// 引用方式："numeric"（顺序编码）或 "author-date"（著者-出版年）
  citation-style: "numeric",
  /// 致谢
  acknowledgement: none,
  /// 附录；每个一级标题为一个附录
  appendix: none,
  /// 章节编号方案：
  /// "science"（1、1.1、1.1.1）、"humanities"（第一章、第一节、一、（一））、
  /// "english"（Chapter 1、1.1、1.1.1，用于英文撰写的论文）
  style: "science",
  /// 每章是否另起一页
  chapter-pagebreak: false,
  /// 覆盖默认字体，键为 latin、song、hei、kai
  fonts: (:),
  /// 封面、声明、封底：auto 为内置页面，none 为不输出，也可传入自定义内容
  cover: auto,
  declaration: auto,
  back-cover: auto,
  body,
) = {
  assert(
    style in ("science", "humanities", "english"),
    message: "style 应为 \"science\"、\"humanities\" 或 \"english\"",
  )
  let english = style == "english"
  let fonts = resolve-fonts(fonts, english: english)
  let info = (
    title: title,
    subtitle: subtitle,
    title-en: title-en,
    author: author,
    author-en: author-en,
    student-id: student-id,
    major: major,
    college: college,
    college-en: college-en,
    supervisor: supervisor,
    date: date,
    affiliation: affiliation,
    affiliation-en: affiliation-en,
    logo: logo,
    emblem: emblem,
    thesis-type: thesis-type,
    cover-title-en: cover-title-en,
  )

  // ---------- 全局样式 ----------
  set document(title: if english { title-en } else { join-lines(title) })
  set document(author: author) if type(author) == str and author != ""
  set page(paper: "a4", margin: 2.5cm)
  set text(
    font: fonts.song,
    size: size.小四,
    lang: if english { "en" } else { "zh" },
    region: if english { "us" } else { "cn" },
    top-edge: 0.86em,
    bottom-edge: -0.14em,
  )
  set par(
    justify: true,
    first-line-indent: (amount: 2em, all: true),
    leading: leading(1.5),
    spacing: leading(1.5),
  )
  show strong: it => {
    show regex("[\p{Han}，。；：、！？（）《》“”]+"): fake-bold
    it
  }
  show emph: set text(font: fonts.kai)
  show raw: set text(font: ("DejaVu Sans Mono",) + fonts.song, size: size.五号)
  show raw.where(block: true): set par(justify: false, leading: leading(1.2))
  set enum(indent: 2em)
  set list(indent: 2em)
  // 部分中文字体（如 Songti SC）的上标数据有误，会使上标中的汉字标点消失，故显式指定
  set super(typographic: false, size: 0.65em, baseline: -0.4em)
  set footnote(numbering: n => str(n) + "〕")
  show footnote.entry: set text(size: size.小五)
  show footnote.entry: set par(first-line-indent: 0pt, leading: leading(1.2))

  // ---------- 标题 ----------
  set heading(numbering: heading-numbering(style))
  show heading: it => {
    let font = if it.level <= 2 { fonts.hei } else { fonts.song }
    let weight = if it.level <= 2 { "medium" } else { "regular" }
    let font-size = if it.level == 1 { size.四号 } else { size.小四 }
    set text(font: font, size: font-size, weight: weight)
    set par(first-line-indent: 0pt, justify: false)
    let centered = it.level == 1 and in-appendix.get()
    block(width: 100%, above: 1.3em, below: leading(1.5), sticky: true, {
      set align(center) if centered
      if it.numbering != none {
        let number = counter(heading).display(it.numbering)
        number
        // 全角括号、顿号自带空隙
        if not (style == "humanities" and it.level in (3, 4) and not in-appendix.get()) {
          h(if it.level == 1 { 1em } else { 0.5em })
        }
      }
      it.body
    })
  }
  show heading.where(level: 1): it => {
    if (chapter-pagebreak and chapter-started.get()) or in-appendix.get() {
      pagebreak(weak: true)
    }
    chapter-started.update(true)
    reset-counters()
    it
  }

  // ---------- 图、表、公式 ----------
  show figure: set par(first-line-indent: 0pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): it => {
    // 不足半页的表格整体移到下一页，更长的才跨页续排
    let long = measure(it.body, width: 16cm).height > 12cm
    set block(breakable: long)
    if long and it.placement == none {
      // 页面剩余不足 3cm 时先换页，避免表题与表格分离
      block(height: 3cm, width: 100%, breakable: false, below: 0pt)
      v(-3cm)
    }
    in-table-figure.update(true)
    it
    in-table-figure.update(false)
  }
  show figure.caption: it => {
    set text(font: fonts.song, size: size.五号)
    if it.numbering != none {
      let n = it.counter.get().first()
      [#it.supplement#if english [ ]#figure-number(it.kind, n, here())#h(1em)]
    }
    it.body
  }
  show table: set text(font: fonts.song, size: size.五号)
  show table: set par(justify: false, first-line-indent: 0pt, leading: leading(1.2))
  set math.equation(
    numbering: n => text(font: fonts.song, "(" + chapter-number(n, here(), "-") + ")"),
    supplement: if english { "Eq." } else { "式" },
  )
  show ref: it => show-ref(style, it)

  // 自定义页面单独成页；传入内容可以自带 page(..) 设置
  let custom-page(it) = if it != none {
    it
    pagebreak(weak: true)
  }

  // ---------- 封面、声明（不编页码） ----------
  if cover == auto { page(cover-page(info, fonts)) } else { custom-page(cover) }
  if declaration == auto { page(declaration-page(fonts)) } else { custom-page(declaration) }

  // ---------- 摘要、目录（罗马数字页码） ----------
  let page-number = context align(center, text(
    font: fonts.song,
    size: size.小五,
    counter(page).display(),
  ))
  {
    set page(numbering: "I", footer: page-number)
    counter(page).update(1)
    abstract-page-zh(info, abstract, keywords, fonts)
    pagebreak()
    abstract-page-en(info, abstract-en, keywords-en)
    pagebreak()
    outline-page(fonts, english: english)
  }

  // ---------- 正文至附录（阿拉伯数字页码） ----------
  {
    set page(
      margin: (top: 1.75cm, rest: 2.5cm),
      numbering: "1",
      header: align(center, text(
        font: fonts.song,
        size: size.小五,
      )[南京信息工程大学本科毕业论文（设计）]),
      footer: page-number,
    )
    counter(page).update(1)
    show: it => if bibliography == none { it } else {
      init-gb7714(bibliography, style: citation-style, version: "2015", it)
    }

    body

    if bibliography != none {
      if chapter-pagebreak { pagebreak(weak: true) } else { blank-line }
      set par(first-line-indent: 0pt)
      // 起止页码按学校示例用短横线
      show "–": "-"
      gb7714-bibliography(title: heading(level: 1, numbering: none)[
        #if english [References] else [参考文献]
      ])
    }

    if acknowledgement != none {
      pagebreak(weak: true)
      centered-heading(
        if english [Acknowledgements] else [致谢],
        display: if not english { spaced[致][谢] },
        font: fonts.hei,
      )
      blank-line
      set text(font: fonts.kai)
      acknowledgement
    }

    if appendix != none {
      pagebreak(weak: true)
      in-appendix.update(true)
      counter(heading).update(0)
      set heading(numbering: appendix-numbering(style))
      set text(font: fonts.kai)
      appendix
    }
  }

  // ---------- 封底 ----------
  if back-cover == auto { page[] } else { custom-page(back-cover) }
}
