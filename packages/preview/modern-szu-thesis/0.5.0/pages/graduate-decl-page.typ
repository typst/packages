#import "../utils/style.typ": 字体, 字号
#import "../utils/text-config.typ": *
#import "../utils/custom-cuti.typ": *
#import "../utils/auto-pagebreak.typ": auto-pagebreak

// 研究生声明页
#let graduate-decl-page(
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
  if type(info.title) == str {
    info.title = info.title.split("\n")
  }

  let black-font = fonts.at("黑体_中文数字", default: fonts.黑体)
  let song-font = fonts.at("宋体", default: fonts.宋体)

  // 3.  正式渲染
  show: show-cn-fakebold
  auto-pagebreak("graduate-decl-page", weak: true, to: if twoside { "odd" })

  v(41.9pt)

  block(width: 100%, align(center)[
    #set par(leading: 14pt, spacing: 0pt)
    #text(font: black-font, size: 字号.三号, weight: "bold")[深圳大学] \
    #text(font: black-font, size: 字号.三号, weight: "bold")[学位论文原创性声明]
  ])

  v(7.6pt)

  block[
    #set text(
      font: song-font,
      size: 字号.小四,
      top-edge: "ascender",
      bottom-edge: "descender",
    )
    #set par(
      justify: true,
      first-line-indent: (amount: 2em, all: true),
      leading: 11.3pt,
      spacing: 11.3pt,
    )

    本人郑重声明：所呈交的学位论文 #underline(stroke: 1pt, offset: 4pt, info.title.sum())是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写的作品或成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本声明的法律后果由本人承担。
  ]

  v(18.1pt)

  grid(
    columns: (2em + 2pt, 1fr),
    [],
    align(left)[
      #set text(font: song-font, size: 字号.小四, top-edge: "ascender", bottom-edge: "descender")
      论文作者签名：#h(4.86cm)日期：#h(1.06cm)年 #h(0.75cm)月#h(0.85cm)日
    ],
  )

  v(97.2pt)

  block(width: 100%, align(center)[
    #set par(leading: 14pt, spacing: 0pt)
    #text(font: black-font, size: 字号.三号, weight: "bold")[深圳大学] \
    #text(font: black-font, size: 字号.三号, weight: "bold")[学位论文使用授权说明]
  ])

  v(15.4pt)

  block[
    #set text(
      font: song-font,
      size: 字号.小四,
      top-edge: "ascender",
      bottom-edge: "descender",
    )
    #set par(
      justify: true,
      first-line-indent: (amount: 2em, all: true),
      leading: 11.3pt,
      spacing: 11.3pt,
    )

    本学位论文作者完全了解深圳大学关于收集、保存、使用学位论文的规定，即：研究生在校攻读学位期间论文工作的知识产权单位属深圳大学。学校有权保留学位论文并向国家主管部门或其他机构送交论文的电子版和纸质版，允许论文被查阅和借阅。本人授权深圳大学可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。

    （涉密学位论文在解密后适用本授权书）
  ]

  v(20.1pt)

  grid(
    columns: (2em + 2pt, 228pt, 1fr),
    [],
    align(left)[
      #set text(font: song-font, size: 字号.小四, top-edge: "ascender", bottom-edge: "descender")
      #set par(leading: 19.2pt, spacing: 0pt)
      论文作者签名： \ 日期：#h(1.06cm)年#h(0.85cm)月#h(0.85cm)日
    ],
    align(left)[
      #set text(font: song-font, size: 字号.小四, top-edge: "ascender", bottom-edge: "descender")
      #set par(leading: 19.2pt, spacing: 0pt)
      导师签名： \ 日期：#h(1.06cm)年#h(0.85cm)月#h(0.65cm)日
    ],
  )
}
