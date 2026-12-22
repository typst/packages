#import "layout.typ": cover-style
#import "fonts.typ": fonts
#import "cover.typ": *
#import "commitment.typ": *
#import "authorization.typ": *
#import "abstract.typ": *
#import "toc.typ": *
#import "figures.typ": *
#import "bibliography.typ": *
#import "utils.typ": *
#import "@preview/cuti:0.4.0": show-cn-fakebold, show-fakebold

// 主模板函数
#let jlu-thesis(
  thesis-info: (
    title-cn: "",
    title-en: "",
    author: "",
    class: "",
    student-id: "",
    school: "",
    major: "",
    mentor: "",
    mentor-title: "",
    date: auto,
  ),
  
  figure-options: (
    numbering-style: "chapter", // "global", "chapter", "chapter-dash"
  ),
  
  bibliography: none, // 改为接收 bibliography 对象
  
  abstract-cn: [],
  keywords-cn: (),
  abstract-en: [],
  keywords-en: (),
  toc-depth: 2,
  
  conclusion: [],
  achievement: none,
  acknowledgement: [],
  
  // 版权使用授权书参数
  authorization-confidential: false,
  authorization-author-sig: none,
  authorization-mentor-sig: none,
  authorization-signature-height: 2.5em,
  authorization-date: auto,

  // 承诺书参数
  commitment-signature-img: none,
  commitment-signature-height: 2.5em,
  commitment-date: auto,

  body
) = {
  let numbering-style = figure-options.at("numbering-style", default: "chapter")
  let chapter-numbered-figures = numbering-style != "global"

  // 全局字体设置
  set text(
    font: fonts.main + fonts.cjk,
    size: 12pt,
    lang: "zh",
    region: "cn"
  )
  
  // 1.5倍行距（规范要求）
  set par(
    leading: 1.5em,
    spacing: 1.5em, 
    justify: true,
    first-line-indent: 2em
  )
  
  // 列表项首行缩进
  set list(indent: 2em)
  set enum(indent: 2em)
  
  // 图表标题与正文间距统一为1.5em
  set figure(gap: 1.5em)
  // 图表标题字号比正文小一号（正文12pt → 标题10.5pt）
  show figure.caption: set text(size: 10.5pt)

  // 强制列表和图表后的段落恢复首行缩进
  show list: it => {
    it
    par(leading: 0em, spacing: 0em, first-line-indent: 0em)[#box()]
  }
  show enum: it => {
    it
    par(leading: 0em, spacing: 0em, first-line-indent: 0em)[#box()]
  }
  // 图表样式：表标题在上方，图标题在下方
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set figure(gap: 1em)
  show figure: it => {
    set par(spacing: 0em)
    block(above: 18pt, below: 0pt, it)
    par(leading: 0em, spacing: 0em, first-line-indent: 0em)[#box()]
  }

  // 表格内部的段落间距恢复为1.5em
  show table: set par(spacing: 1.5em)

  // 中英文加粗伪粗体
  show: show-cn-fakebold
  show: doc => show-fakebold(
    reg-exp: "[^p{script=Han}！-･〇-〰—]+",
    weight: "regular",
    doc
  )

  // 数学公式样式
  show math.equation: set text(font: "Cambria Math")
  show math.equation: set block(above: 1.5em, below: 1.5em)

  // 设置标题编号（一级用中文「第X章」，其余用阿拉伯数字）
  set heading(numbering: (..nums) => {
    if nums.pos().len() == 1 {
      [第#chinese-number(nums.pos().first())章#h(0.5em)]
    } else {
      nums.pos().map(str).join(".")
    }
  })

  // 标题样式设置
  show heading.where(level: 1): it => {
    if chapter-numbered-figures {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
    }
    v(21pt, weak: true)
    set par(first-line-indent: 0em)
    align(center)[
      #text(size: 16pt, weight: "bold", font: fonts.main + fonts.song)[
        #if it.numbering != none [
          #counter(heading).display()
        ]
        #it.body
      ]
    ]
    v(11pt)
  }
  
  show heading.where(level: 2): it => {
    v(3pt)
    set par(first-line-indent: 0em)
    align(left)[
      #text(size: 14pt, weight: "bold", font: fonts.main + fonts.song)[
        #if it.numbering != none [#counter(heading).display()#h(0.5em)]
        #it.body
      ]
    ]
    v(3pt)
  }

  show heading.where(level: 3): it => {
    v(3pt)
    set par(first-line-indent: 0em)
    align(left)[
      #text(size: 12pt, font: fonts.main + fonts.song)[
        #if it.numbering != none [#counter(heading).display()#h(0.5em)]
        #it.body
      ]
    ]
    v(3pt)
  }

  show heading.where(level: 4): it => {
    v(6pt, weak: true)
    set par(first-line-indent: 0em)
    align(left)[
      #text(size: 12pt, font: fonts.main + fonts.song)[
        #if it.numbering != none [#counter(heading).display()#h(0.5em)]
        #it.body
      ]
    ]
  }
  
  // 图表编号设置
  set figure(numbering: figure-numbering-setup(style: numbering-style))
  
  // 安全获取日期，提供默认值
  let thesis-date = thesis-info.at("date", default: auto)
  let final-date = if thesis-date == auto { datetime.today() } else { thesis-date }
  
  // 封面
  cover-style()
  make-cover(
    ctitle: thesis-info.at("title-cn", default: ""),
    etitle: thesis-info.at("title-en", default: ""),
    author: thesis-info.at("author", default: ""),
    class: thesis-info.at("class", default: ""),
    student-id: thesis-info.at("student-id", default: ""),
    school: thesis-info.at("school", default: ""),
    major: thesis-info.at("major", default: ""),
    mentor: thesis-info.at("mentor", default: ""),
    mentor-title: thesis-info.at("mentor-title", default: ""),
    date: final-date
  )
  
  // 承诺书
  commitment-page(
    signature-img: commitment-signature-img,
    signature-height: commitment-signature-height,
    date: commitment-date,
  )
  
  // 版权使用授权书
  authorization-page(
    confidential: authorization-confidential,
    author-signature-img: authorization-author-sig,
    mentor-signature-img: authorization-mentor-sig,
    signature-height: authorization-signature-height,
    date: authorization-date
  )
  
  // 中文摘要
  counter(page).update(1)
  chinese-abstract(abstract-cn, keywords-cn)
  
  // 英文摘要
  english-abstract(abstract-en, keywords-en)
  
  // 目录
  make-toc(depth: toc-depth)
  
  // 正文开始
  set page(
    paper: "a4",
    margin: (top: 25mm, bottom: 38mm, left: 30mm, right: 30mm),
    header: context [
      #set text(size: 9pt, font: fonts.main + fonts.song, fill: black)
      #set par(spacing: 0.5em)
      #let headings = query(heading.where(level: 1))
      #let current-page = here().page()
      #let relevant-headings = headings.filter(h => h.location().page() <= current-page)
      #if relevant-headings.len() > 0 [
        #let last-heading = relevant-headings.last()
        #align(center)[
          #if last-heading.numbering != none [
            第#chinese-number(counter(heading).at(last-heading.location()).first())章 #last-heading.body
          ] else [
            #last-heading.body
          ]
        ]
      ]
      #line(length: 100%, stroke: black)
    ],
    footer: context {
      align(center, text(size: 9pt, counter(page).display("1")))
    },
    header-ascent: 7mm,
    footer-descent: 18pt,
  )
  counter(page).update(1)

  // 正文内容
  body
  
  // 结论
  if conclusion != [] {
    pagebreak()
    heading(level: 1, numbering: none)[结论]
    conclusion
  }

  // 创新性成果
  if achievement != none {
    pagebreak()
    heading(level: 1, numbering: none)[在学期间发表的学术论文与研究成果]
    achievement
  }

  // 致谢
  if acknowledgement != [] {
    pagebreak()
    heading(level: 1, numbering: none)[致谢]
    acknowledgement
  }

    // 参考文献
    if bibliography != none {
      bibliography-page(bibliography)
    }
}
