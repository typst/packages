#import "@preview/i-figured:0.2.4"
#import "../utils/style.typ": 字体, 字号
#import "../utils/custom-cuti.typ": *
#import "../utils/custom-numbering.typ": (
  bachelor-art-numbering, bachelor-sci-numbering, custom-numbering,
  master-art-numbering, master-sci-numbering,
)
#import "../utils/text-config.typ": *
#import "../utils/unpairs.typ": unpairs
#import "@preview/numbly:0.1.0": numbly
#import "@preview/hydra:0.6.2": hydra

#let mainmatter(
  // documentclass 传入参数
  doctype: "bachelor",
  twoside: false,
  majortype: "art",
  fonts: (:),
  info: (:),
  // 其他参数
  leading: auto,
  spacing: auto,
  justify: true,
  first-line-indent: (amount: 2em, all: true),
  numbering: custom-numbering,
  // 正文字体与字号参数
  text-args: auto,
  // 标题字体与字号
  heading-font: auto,
  heading-size: auto,
  heading-weight: ("bold", "bold", "bold", "bold"),
  heading-above: auto,
  heading-below: auto,
  heading-pagebreak: (true, false),
  heading-align: auto,
  // 页眉
  header-render: auto,
  header-vspace: 0em,
  display-header: false,
  skip-on-first-level: true,
  stroke-width: 0.5pt,
  reset-footnote: true,
  // caption 的 separator
  separator: "　",
  //footnote 样式
  bachelor-footnote-size: 字号.小五,
  master-footnote-size: 字号.五号,
  // caption 样式（auto: 本科不加粗，研究生加粗）
  caption-style: auto,
  bachelor-caption-size: 字号.小五,
  master-caption-size: 字号.五号,
  // figure 计数
  show-figure: i-figured.show-figure.with(numbering: "1-1"),
  // equation 计数
  show-equation: auto,
  ..args,
  it,
) = {
  // 0.  标志前言结束
  set page(numbering: "1")

  // 1.  默认参数
  fonts = 字体 + fonts
  text-args = if text-args == auto {
    if doctype == "bachelor" {
      bachelor-text-set
    } else if doctype == "master" or doctype == "doctor" {
      master-text-set
    } else {
      panic("This doctype has not yet been supported.")
    }
  } else {
    text-args
  }
  // 1.1 字体与字号
  heading-font = if heading-font == auto {
    if doctype == "bachelor" {
      (字体.黑体TimesNewRoman, 字体.黑体TimesNewRoman, 字体.黑体TimesNewRoman, 字体.黑体TimesNewRoman)
    } else if doctype == "master" or doctype == "doctor" {
      (字体.黑体_中文数字, 字体.黑体_中文数字, 字体.宋体_中文数字, 字体.宋体_中文数字)
    } else {
      panic("This doctype has not yet been supported.")
    }
  } else {
    heading-font
  }
  heading-size = if heading-size == auto {
    if doctype == "bachelor" {
      (字号.三号, 字号.小三, 字号.四号, 字号.小四)
    } else if doctype == "master" or doctype == "doctor" {
      (字号.三号, 字号.小三, 字号.四号, 字号.小四)
    } else {
      panic("This doctype has not yet been supported.")
    }
  } else {
    heading-size
  }
  if heading-align == auto {
    heading-align = if doctype == "bachelor" {
      (left, left, left, left)
    } else {
      (center, auto)
    }
  }
  // 1.2 处理 heading- 开头的其他参数
  let heading-text-args-lists = args
    .named()
    .pairs()
    .filter(pair => pair.at(0).starts-with("heading-"))
    .map(pair => (pair.at(0).slice("heading-".len()), pair.at(1)))
  // 1.3 章节序号 numbering
  let numbering = if numbering == custom-numbering {
    if doctype == "bachelor" {
      // 本科论文
      if majortype == "art" {
        bachelor-art-numbering
      } else if majortype == "sci" {
        bachelor-sci-numbering
      } else {
        panic("This majortype has not yet been supported.")
      }
    } else if doctype == "master" or doctype == "doctor" {
      // 硕士/博士论文
      if majortype == "art" {
        master-art-numbering
      } else if majortype == "sci" {
        master-sci-numbering
      } else {
        panic("This majortype has not yet been supported.")
      }
    } else {
      panic("This doctype has not yet been supported.")
    }
  } else {
    numbering
  }
  // 2.  辅助函数
  let array-at(arr, pos) = {
    arr.at(calc.min(pos, arr.len()) - 1)
  }

  // 3.  设置基本样式
  // 3.1 文本和段落样式
  show: if doctype == "bachelor" { show-cn-fakebold } else { show-fakebold }
  if spacing == auto and leading == auto {
    if doctype == "bachelor" {
      spacing = bachelor-spacing
      leading = bachelor-leading
    } else if doctype == "master" or doctype == "doctor" {
      spacing = master-spacing
      leading = master-leading
    } else {
      panic("This doctype has not yet been supported.")
    }
  } else if spacing == auto {
    if doctype == "bachelor" {
      spacing = bachelor-spacing
    } else if doctype == "master" or doctype == "doctor" {
      spacing = master-spacing
    } else {
      panic("This doctype has not yet been supported.")
    }
  } else if leading == auto {
    if doctype == "bachelor" {
      leading = bachelor-leading
    } else if doctype == "master" or doctype == "doctor" {
      leading = master-leading
    } else {
      panic("This doctype has not yet been supported.")
    }
  }
  set par(first-line-indent: first-line-indent)
  set par(spacing: spacing, leading: leading, justify: justify)
  set text(..text-args)
  show raw: set text(font: fonts.等宽)
  // 研究生表格单元格上下留白各增加 3 磅
  set table(inset: if doctype == "bachelor" {
    (x: 5pt, y: 5pt)
  } else {
    (x: 5pt, y: 8pt)
  })
  // 表内文字：本科小五号宋体，研究生五号宋体
  show table.cell: it => {
    if doctype == "bachelor" {
      set text(font: fonts.宋体, size: 字号.小五)
      set par(first-line-indent: 0pt)
      it
    } else {
      set text(font: fonts.宋体, size: 字号.五号)
      set par(first-line-indent: 0pt)
      it
    }
  }
  // 3.2 脚注样式
  let footnote-size = if doctype == "bachelor" {
    bachelor-footnote-size
  } else if doctype == "master" or doctype == "doctor" {
    master-footnote-size
  } else {
    panic("This doctype has not yet been supported.")
  }
  show footnote.entry: set text(font: fonts.宋体, size: footnote-size)
  // 3.3 设置 figure 的编号
  let show-figure = if doctype == "bachelor" {
    i-figured.show-figure.with(level: 0, numbering: "1")
  } else if doctype == "master" or doctype == "doctor" {
    i-figured.show-figure.with(numbering: "1-1")
  } else {
    panic("This doctype has not yet been supported.")
  }
  // 研究生按章重置图表/公式计数器；本科全篇连续编号
  show heading: it => {
    if doctype != "bachelor" {
      i-figured.reset-counters(it, return-orig-heading: false)
    }
    it
  }
  show figure: show-figure
  // 3.4 设置 equation 的编号和假段落首行缩进
  let equation-show = if show-equation == auto {
    if doctype == "bachelor" {
      i-figured.show-equation.with(
        level: 0,
        numbering: n => text(font: fonts.宋体, size: 字号.五号, "（" + str(n) + "）"),
      )
    } else if doctype == "master" or doctype == "doctor" {
      i-figured.show-equation.with(numbering: "(1-1)")
    } else {
      panic("This doctype has not yet been supported.")
    }
  } else {
    show-equation
  }
  show math.equation.where(block: true): equation-show
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  // 3.5 表格表头置顶 + 不用冒号用空格分割 + 样式
  let caption-size = if doctype == "bachelor" {
    bachelor-caption-size
  } else if doctype == "master" or doctype == "doctor" {
    master-caption-size
  } else {
    panic("This doctype has not yet been supported.")
  }
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: separator)
  let caption-style-fn = if caption-style == auto {
    if doctype == "bachelor" { it => it } else { strong }
  } else {
    caption-style
  }
  show figure.caption: caption-style-fn
  show figure.caption: set text(
    font: fonts.宋体,
    size: caption-size,
    weight: if doctype == "bachelor" { "regular" } else { "bold" },
  )
  // 图表题名：与 docx 的“段前段后 0.5 行”核对后的间距
  let table-caption-gap = if doctype == "bachelor" { 9.5pt } else { 6pt }
  let table-block-above = if doctype == "bachelor" { 9.1pt } else { 12pt }
  let table-block-below = if doctype == "bachelor" { 9.5pt } else { auto }
  let image-caption-gap = if doctype == "bachelor" { 6pt } else { 6pt }
  let image-block-above = if doctype == "bachelor" { 9.1pt } else { auto }
  let image-block-below = if doctype == "bachelor" { 9.3pt } else { 12pt }
  show figure.where(kind: table): set figure(gap: table-caption-gap)
  show figure.where(kind: table): set block(
    above: table-block-above,
    below: table-block-below,
  )
  show figure.where(kind: image): set figure(gap: image-caption-gap)
  show figure.where(kind: image): set block(
    above: image-block-above,
    below: image-block-below,
  )
  // 3.6 优化列表显示
  //     术语列表 terms 不应该缩进
  show terms: set par(first-line-indent: 0pt)
  // 3.7 有序列表样式
  set enum(full: true, numbering: numbly("{1:1.}", "{2:（1）}", "{3:①}"))

  // 4.  处理标题
  // 4.1 设置标题的 Numbering
  set heading(numbering: numbering)
  // 4.2 设置字体字号
  if doctype == "bachelor" {
    heading-above = bachelor-heading-above
    heading-below = bachelor-heading-below
  } else if doctype == "master" or doctype == "doctor" {
    heading-above = master-heading-above
    heading-below = master-heading-below
  } else {
    panic("This doctype has not yet been supported.")
  }
  show heading: it => {
    set text(
      font: array-at(heading-font, it.level),
      size: array-at(heading-size, it.level),
      weight: array-at(heading-weight, it.level),
      ..unpairs(heading-text-args-lists.map(pair => (
        pair.at(0),
        array-at(pair.at(1), it.level),
      ))),
    )
    block(
      above: array-at(heading-above, it.level),
      below: array-at(heading-below, it.level),
      sticky: true,
      {
        if doctype == "bachelor" {
          set par(leading: bachelor-leading, spacing: 1em)
        } else {
          set par(leading: 1em, spacing: 1em)
          show regex("[A-Za-z][A-Za-z0-9 .-]*"): set text(font: fonts.黑体)
        }
        it
      },
    )
  }
  // 4.3 标题居中与自动换页
  show heading: it => {
    if (array-at(heading-pagebreak, it.level)) {
      // 如果打上了 no-auto-pagebreak 标签，则不自动换页
      if ("label" not in it.fields() or str(it.label) != "no-auto-pagebreak") {
        pagebreak(weak: true)
        if doctype != "bachelor" {
          v(array-at(heading-above, it.level))
        }
      }
    }
    if (array-at(heading-align, it.level) != auto) {
      set align(array-at(heading-align, it.level))
      it
    } else {
      it
    }
  }
  set heading()

  // 5.  处理正文页眉
  let master-header = context {
    let prev-hs = query(selector(heading.where(level: 1)).before(here()))
    let cur-hs = query(selector(heading.where(level: 1)).after(here()))
      .filter(it => it.location().page() == here().page())
    let h = if cur-hs.len() != 0 {
      cur-hs.first()
    } else if prev-hs.len() != 0 {
      prev-hs.last()
    } else {
      none
    }
    if h == none {
      ""
    } else {
      let nums = counter(heading).at(h.location())
      let h-num = h.fields().at("numbering", default: none)
      let num = if h-num == none {
        none
      } else if type(h-num) == function {
        h-num(..nums)
      } else {
        numbering(h-num, ..nums)
      }
      let h-body = h.fields().at("body")
      let title = if num == none { h-body } else { [#num#h-body] }
      master-page-header(title)
    }
  }

  let bachelor-header = context {
    ""
  }

  let header = if header-render == auto or header-render == true {
    if doctype == "bachelor" {
      bachelor-header
    } else if doctype == "master" or doctype == "doctor" {
      master-header
    } else {
      panic("This doctype has not yet been supported.")
    }
  } else {
    ""
  }

  set page(
    paper: "a4",
    numbering: "1",
    header: header,
    footer: page-footer,
    header-ascent: if doctype == "bachelor" { 21.6pt } else { 12.7pt },
  )

  counter(page).update(1)

  it
}
