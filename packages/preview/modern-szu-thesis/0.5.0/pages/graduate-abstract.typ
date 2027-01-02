#import "../utils/style.typ": 字体, 字号
#import "../utils/custom-cuti.typ": *
#import "../utils/invisible-heading.typ": invisible-heading
#import "../utils/text-config.typ": *
#import "../utils/auto-pagebreak.typ": auto-pagebreak

// 研究生中文摘要页
#let graduate-abstract(
  // documentclass 传入的参数
  doctype: "master",
  degree: "academic",
  anonymous: false,
  twoside: false,
  fonts: (:),
  info: (:),
  // 其他参数
  keywords: (),
  outline-title: "摘 要",
  outlined: true,
  title-above-space: master-heading-above.at(0),
  title-down-space: master-heading-below.at(0),
  leading: master-leading,
  spacing: master-spacing,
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

  let black-font = fonts.at("黑体_中文数字", default: fonts.黑体)
  let song-font = fonts.at("宋体", default: fonts.宋体)

  // 2.  正式渲染
  show: show-fakebold

  auto-pagebreak("graduate-abstract", weak: true, to: if twoside { "odd" })
  [
    #set page(header: context master-page-header(info.title.sum()), header-ascent: 12.7pt)
    #set text(..master-text-set)
    #set par(leading: leading, spacing: spacing, justify: true)

    // 标记一个不可见的标题用于目录生成
    #invisible-heading(level: 1, outlined: outlined, outline-title)

    #v(title-above-space)

    #block(
      width: 100%,
      above: 0pt,
      below: title-down-space + 10pt,
      align(center, text(
        font: black-font,
        size: 字号.三号,
        weight: "bold",
        "摘 要",
      )),
    )

    #[
      #set text(font: song-font, size: 字号.小四)
      #set par(
        first-line-indent: (amount: 2em, all: true),
        spacing: spacing,
        leading: leading,
        justify: true,
      )
      #body
    ]

    #v(23.9pt)

    #text(font: black-font, size: 字号.小四, weight: "bold")[关键词]#text(
      font: song-font,
      size: 字号.小四,
      weight: "regular",
      "：" + (("",) + keywords.intersperse("，")).sum(),
    )
  ]
}
