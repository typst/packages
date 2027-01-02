#import "../utils/style.typ": 字体, 字号
#import "../utils/custom-cuti.typ": *
#import "../utils/invisible-heading.typ": invisible-heading
#import "../utils/text-config.typ": *
#import "../utils/auto-pagebreak.typ": auto-pagebreak

// 研究生英文摘要页
#let graduate-abstract-en(
  // documentclass 传入的参数
  doctype: "master",
  degree: "academic",
  anonymous: false,
  twoside: false,
  fonts: (:),
  info: (:),
  // 其他参数
  keywords: (),
  outline-title: "ABSTRACT",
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
      title-en: "SZU Thesis Template for Typst",
    )
      + info
  )

  // 2.  对参数进行处理
  // 2.1 如果是字符串，则使用换行符将标题分隔为列表
  if type(info.title-en) == str {
    info.title-en = info.title-en.split("\n")
  }
  let latin-font = fonts.宋体

  // 3.  正式渲染
  auto-pagebreak("graduate-abstract-en", weak: true, to: if twoside { "odd" })

  [
    #set page(
      header: context master-page-header(info.title-en.sum()),
      header-ascent: 18pt,
    )

    // 标记一个不可见的标题用于目录生成
    #invisible-heading(level: 1, outlined: outlined, outline-title)

    #v(title-above-space)

    #block(
      width: 100%,
      above: 0pt,
      below: title-down-space + 14.1pt,
      align(center, fakebold(text(
        font: fonts.黑体,
        size: 字号.三号,
        "ABSTRACT",
      ))),
    )

    #[
      #set text(font: latin-font, size: 字号.小四)
      #set par(
        first-line-indent: (amount: 2em, all: true),
        spacing: spacing,
        leading: leading,
        justify: true,
      )
      #body
    ]

    #v(23pt)

    #text(font: latin-font, size: 字号.小四, weight: "bold")[Key words]#text(
      font: latin-font,
      size: 字号.小四,
      weight: "regular",
      ": " + (("",) + keywords.intersperse(", ")).sum(),
    )
  ]
}
