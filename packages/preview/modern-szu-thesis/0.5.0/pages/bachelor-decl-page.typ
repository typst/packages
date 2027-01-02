#import "../utils/custom-cuti.typ": *
#import "../utils/style.typ": 字体, 字号
#import "../utils/auto-pagebreak.typ": auto-pagebreak

// 本科生声明页
#let bachelor-decl-page(
  anonymous: false,
  twoside: false,
  fonts: (:),
  info: (:),
) = {
  // 0. 如果需要匿名则短路返回
  if anonymous {
    return
  }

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
  show: show-cn-fakebold
  auto-pagebreak("bachelor-decl-page", weak: true, to: if twoside { "odd" })

  v(101.7pt)

  align(center, text(
    font: fonts.黑体,
    size: 字号.小二,
    weight: "bold",
    "深圳大学本科毕业论文（设计）诚信声明",
  ))

  v(55.3pt)

  block[
    #set text(
      font: fonts.宋体,
      size: 字号.四号,
      top-edge: "ascender",
      bottom-edge: "descender",
    )
    #set par(
      justify: true,
      first-line-indent: (amount: 2em, all: true),
      leading: 1.23em,
    )

    本人郑重声明：所呈交的毕业论文（设计），题目《 #info.title.sum()》是本人在指导教师的指导下，独立进行研究工作所取得的成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式注明。除此之外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。本人完全意识到本声明的法律结果。

  ]

  v(10.1em)

  grid(
    columns: (1fr, 15cm),
    [],
    align(right)[
      #set text(font: fonts.宋体, size: 字号.四号)
      #set par(leading: 1.37em)

      毕业论文（设计）作者签名：#h(2.8cm)#linebreak()
      日期：#h(2.45cm)年 #h(.6cm)月#h(.75cm)日#h(2.4cm)
    ],
  )
}
