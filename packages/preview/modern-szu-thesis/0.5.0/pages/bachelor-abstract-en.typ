#import "../utils/custom-cuti.typ": *
#import "../utils/style.typ": 字体, 字号
#import "../utils/invisible-heading.typ": invisible-heading
#import "../utils/text-config.typ": *
#import "../utils/auto-pagebreak.typ": auto-pagebreak

// 本科生英文摘要页
#let bachelor-abstract-en(
  // documentclass 传入的参数
  anonymous: false,
  twoside: false,
  fonts: (:),
  info: (:),
  // 其他参数
  keywords: (),
  outline-title: "英文摘要",
  outlined: true,
  leading: 0.22em,
  spacing: 0.83em,
  body,
) = {
  // 1.  默认参数
  fonts = 字体 + fonts
  info = (
    (
      title-en: "SZU Thesis Template for Typst",
    )
      + info
  )

  // 2.  对参数进行处理
  // 2.1 如果是字符串，则使用换行符将标题分隔为列表
  if type(info.title-en) == str {
    info.title-en = info.title-en.split("\n")
  }
  let title-text = info.title-en.join(" ")

  // 3.  正式渲染
  [
    #show: show-cn-fakebold
    #auto-pagebreak("bachelor-abstract-en", weak: true, to: if twoside { "odd" })
    #set text(
      font: 字体.宋体,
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

    // 英文标题：小四号 Times New Roman，1.5 倍行距居中
    #align(center, text(
      size: 字号.小四,
      weight: "regular",
      title-text,
    ))

    #v(7pt)

    // 【Abstract】为小四号加粗，正文五号 Times New Roman、无首行缩进
    // 中文括号用伪粗体，英文保留 Times New Roman 的真粗体
    #fakebold(text(size: 字号.小四)[\u{200B}【])#text(size: 字号.小四, weight: "bold")[Abstract]#fakebold(text(size: 字号.小四)[】])#h(0.5em)#trim-inline-space(body)

    #parbreak()

    // 【Key words】为小四号加粗，关键词五号 Times New Roman、分号分隔
    #fakebold(text(size: 字号.小四)[\u{200B}【])#text(size: 字号.小四, weight: "bold")[Key words]#fakebold(text(size: 字号.小四)[】])#text(
      size: 字号.五号,
      weight: "regular",
      (("",) + keywords.intersperse("; ")).sum(),
    )
  ]
}
