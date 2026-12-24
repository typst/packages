#import "style.typ": *

#let field-line(body, width: 100%) = box(
  width: width,
  stroke: (bottom: 0.7pt),
  outset: (bottom: 2pt),
  align(center, body),
)

#let chinese-date(date) = {
  if type(date) != datetime { return date }
  let digits = ("〇", "一", "二", "三", "四", "五", "六", "七", "八", "九")
  let year = str(date.year()).clusters().map(d => digits.at(int(d))).join()
  [#year 年 #numbering("一", date.month()) 月]
}

#let ruled-title(body, width, pitch) = context {
  set par(leading: pitch - text.size, justify: false)
  let height(w) = measure(block(width: w, body)).height
  let full = height(width)
  let narrow = width
  while narrow > width * 0.4 and height(narrow - 0.25em.to-absolute()) == full {
    narrow -= 0.25em.to-absolute()
  }
  let lines = int(calc.round((full + pitch - text.size) / pitch))
  block(width: width, height: full, {
    for i in range(lines) {
      place(dy: i * pitch + text.size + 1pt, line(length: 100%, stroke: 0.8pt))
    }
    align(center, block(width: narrow, body))
  })
}

#let cover-page(info, fonts) = {
  set par(first-line-indent: 0pt, justify: false, leading: leading(1.2), spacing: 0pt)
  let logo = if info.logo == auto { image("../assets/name.svg", width: 279pt, alt: "南京信息工程大学") } else { info.logo }
  let emblem = if info.emblem == auto { image("../assets/emblem.svg", width: 127pt, alt: "南京信息工程大学校徽") } else { info.emblem }
  let hei-bold(body) = text(font: fonts.hei, fake-bold(body))
  let label(name) = [#box(width: 4em, name.clusters().join(h(1fr)))：]

  [单位代码：#field-line(width: 54pt)[10300]]
  v(32pt)
  align(center, block(height: 46pt, align(horizon, if logo != none { logo } else {
    text(font: fonts.hei, size: 32pt, weight: "medium", tracking: 0.1em)[南京信息工程大学]
  })))
  v(32pt)
  align(center, text(size: 26pt, tracking: 0.08em, hei-bold[本科毕业#info.thesis-type]))
  v(1fr)
  if emblem != none {
    align(center, emblem)
    v(1fr)
  }
  {
    set text(size: size.小二)
    grid(
      columns: (1fr, 310pt),
      align: (right, left),
      column-gutter: 18pt,
      hei-bold[题#h(1em)目],
      {
        ruled-title(hei-bold(info.title), 310pt, 31pt)
        if info.subtitle != none {
          v(13pt)
          text(size: size.三号, ruled-title(hei-bold[——#info.subtitle], 310pt, 31pt))
        }
        if info.cover-title-en and info.title-en != none {
          v(13pt)
          text(size: size.三号, weight: "bold", ruled-title(info.title-en, 310pt, 31pt))
        }
      },
    )
  }
  v(1fr)
  align(center, {
    set text(size: size.小三)
    grid(
      columns: (auto, 232pt),
      row-gutter: 16pt,
      align: (left, center),
      ..(
        ("学生姓名", info.author),
        ("学号", info.student-id),
        ("专业", info.major),
        ("学院", info.college),
        ("指导教师", info.supervisor),
      )
        .map(((name, value)) => (label(name), field-line(value)))
        .flatten(),
    )
  })
  v(1.4fr)
  align(center, text(size: size.小三, chinese-date(info.date)))
  if emblem != none { v(1.7fr) } else { v(60pt) }
}

#let declaration-page(fonts) = {
  set par(first-line-indent: (amount: 2em, all: true), leading: leading(1.75), spacing: leading(1.75))
  let title(body) = align(center, text(font: fonts.hei, size: size.小二, weight: "medium", body))
  let signature(role) = block(width: 100%, above: 2em, {
    set par(first-line-indent: 0pt)
    [#role：#field-line([], width: 7em)#h(1fr)签字日期：#field-line([], width: 7em)]
  })
  let kai(body) = text(font: fonts.kai, body)

  title[郑#h(1em)重#h(1em)声#h(1em)明]
  v(1em)
  kai[
    本人以“求实 创新”的科学精神从事科学研究工作，所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。本论文尽我所知，所有测试、数据和相关材料均真实有效；文中除引文和致谢内容外，未抄袭其他人或其他机构已经发表或撰写过的研究成果。与我一同工作同志对本研究所做的贡献均已在论文中作了声明并表示谢意。

    本人毕业论文及涉及相关资料若有不实，愿意承担一切相关的法律责任。
  ]
  signature[论文作者签名]
  v(4em)
  title[论文使用授权说明]
  v(1em)
  kai[
    本人授权南京信息工程大学可以保留并向国家有关部门或机构送交论文和电子文档；允许论文被查阅和借阅；可以将学位论文的全部或部分内容编入有关数据库进行检索；可以采用影印、缩印或扫描等复制手段保存、汇编本学位论文。不可用于任何非法用途。论文的公布（包括刊登）授权南京信息工程大学办理。
  ]
  signature[论文作者签名]
  signature[指导教师签名]
}

#let abstract-head(title, author, affiliation) = {
  set align(center)
  set par(first-line-indent: 0pt, justify: false)
  title
  blank-line
  text(size: size.四号, author)
  parbreak()
  text(size: size.五号, affiliation)
  blank-line
}

#let abstract-page-zh(info, body, keywords, fonts) = {
  set text(lang: "zh")
  let label(it) = text(font: fonts.hei, weight: "medium", it)
  abstract-head(
    text(font: fonts.hei, size: size.三号, weight: "medium", {
      join-lines(info.title)
    }) + if info.subtitle != none {
      parbreak()
      text(font: fonts.hei, size: size.三号, weight: "medium")[——#info.subtitle]
    },
    info.author,
    if info.affiliation == auto [南京信息工程大学#info.college，江苏 南京 210044] else { info.affiliation },
  )
  set text(font: fonts.kai)
  h(-2em) + label[摘要：] + trim(body)
  parbreak()
  par(first-line-indent: 0pt)[#label[关键词：]#keywords.join("；")]
}

#let abstract-page-en(info, body, keywords) = {
  set text(lang: "en")
  abstract-head(
    text(size: size.三号, weight: "bold", info.title-en),
    info.author-en,
    if info.affiliation-en == auto [#info.college-en, NUIST, Nanjing 210044, China] else { info.affiliation-en },
  )
  h(-2em) + [*Abstract:* ] + trim(body)
  parbreak()
  par(first-line-indent: 0pt)[*Key Words:* #keywords.join("; ")]
}

#let outline-page(fonts, english: false) = {
  centered-heading(
    if english [Contents] else [目录],
    display: if not english { spaced[目][录] },
    font: fonts.hei,
    size: size.三号,
    outlined: false,
    bookmarked: true,
  )
  blank-line
  set par(first-line-indent: 0pt, justify: false)
  set outline.entry(fill: text(bottom-edge: "baseline", repeat(gap: 0.15em)[.]))
  show outline.entry: set block(spacing: leading(1.5))
  show outline.entry: it => {
    set text(size: size.小四)
    if it.level == 1 {
      set text(font: fonts.hei, size: size.四号, weight: "medium")
      link(it.element.location(), it.indented(it.prefix(), it.inner(), gap: 0.5em))
    } else {
      link(it.element.location(), it.indented(it.prefix(), it.inner(), gap: 0.5em))
    }
  }
  outline(title: none, depth: 3, indent: level => level * 2 * size.小四)
}
