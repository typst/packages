#import "../utils/custom-cuti.typ": *
#import "../utils/style.typ": 字体, 字号
#import "../utils/invisible-heading.typ": invisible-heading
#import "../utils/text-config.typ": *
#import "../utils/auto-pagebreak.typ": auto-pagebreak

// 本科生中文摘要页
#let bachelor-abstract(
  // documentclass 传入的参数
  anonymous: false,
  twoside: false,
  fonts: (:),
  info: (:),
  // 其他参数
  keywords: (),
  outline-title: "中文摘要",
  outlined: true,
  leading: 0.22em,
  spacing: 0.79em,
  body,
) = {
  // 1.  默认参数
  fonts = 字体 + fonts
  info = (
    (
      title: ("基于 Typst 的", "深圳大学学位论文"),
    )
      + info
  )

  // 2.  对参数进行处理
  // 2.1 如果是字符串，则使用换行符将标题分隔为列表
  if type(info.title) == str {
    info.title = info.title.split("\n")
  }

  // 3.  正式渲染
  [
    #show: show-cn-fakebold
    #auto-pagebreak("bachelor-abstract", weak: true, to: if twoside { "odd" })
    #set text(
      font: 字体.楷体,
      size: 字号.五号,
      top-edge: "ascender",
      bottom-edge: "descender",
    )
    #set par(
      leading: leading,
      spacing: spacing,
      justify: true,
      first-line-indent: 0pt,
    )
    #show heading: it => {}

    // 标记一个不可见的标题用于目录生成
    #invisible-heading(level: 1, outlined: outlined, outline-title)

    // 论文中文标题：小二号华文中宋加粗，居中
    #align(center, text(
      font: fonts.at("华文中宋", default: fonts.宋体),
      size: 字号.小二,
      weight: "bold",
      info.title.sum(),
    ))

    #v(5.2pt)

    // 【摘要】与正文同行，正文五号楷体、无首行缩进；【摘要】为小四号加粗
    // 前置零宽空格，防止行首的「【」被 Typst 按行首标点压缩左移
    #fakebold(text(size: 字号.小四)[\u{200B}【摘要】])#trim-inline-space(body)

    #parbreak()

    // 【关键词】为小四号加粗，关键词为五号楷体、分号分隔
    #fakebold(text(size: 字号.小四)[\u{200B}【关键词】])#text(
      size: 字号.五号,
      weight: "regular",
      (("",) + keywords.intersperse("；")).sum(),
    )
  ]
}
