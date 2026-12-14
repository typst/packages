#import "../utils/cover.typ": form-text

// Baselines follow the school's declaration form; wording is fixed.
#let declaration() = {
  set text(size: 14pt, top-edge: 0pt, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 30pt, spacing: 0pt, justify: true)
  let at(y, body) = place(top + left, dy: y - 30mm, block(width: 100%, body))
  form-text(
    85.04pt,
    128.66pt,
    425.2pt,
    [独创性声明],
    size: 18pt,
    weight: "bold",
    alignment: center,
  )
  at(
    177.74pt,
    par(
      first-line-indent: 28pt,
      (
        "本人声明所呈交的学位论文是本人在导师指导下进行的研究工作",
        "及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，",
        "论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得",
        "电子科技大学或其它教育机构的学位或证书而使用过的材料。与我一",
        "同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明",
        "并表示谢意。",
      ).join(),
    ),
  )
  let signature = box(
    width: 41mm,
    move(dy: 2.74pt, line(length: 100%, stroke: 0.5pt)),
  )
  at(
    365.93pt,
    [#h(28pt)作者签名：#signature#h(42pt)日期：#h(2em)年#h(21pt)月#h(21pt)日],
  )
  form-text(
    85.04pt,
    440.57pt,
    425.2pt,
    [论文使用授权],
    size: 18pt,
    weight: "bold",
    alignment: center,
  )
  at(
    489.55pt,
    par(
      first-line-indent: 28pt,
      (
        "本学位论文作者完全了解电子科技大学有关保留、使用学位论文",
        "的规定，同意学校有权保留并向国家有关部门或机构送交论文的复印",
        "件和数字文档，允许论文被查阅。本人授权电子科技大学可以将学位论",
        "文的全部或部分内容编入有关数据库进行检索及下载，可以采用影印、",
        "扫描等复制手段保存、汇编学位论文。",
      ).join(),
    ),
  )
  at(
    639.55pt,
    par(
      first-line-indent: 21pt,
    )[（涉密的学位论文须按照国家及学校相关规定管理，在解密后适用于本授权。）],
  )
  at(707.74pt, [#h(28pt)作者签名：#signature#h(12pt)导师签名：#signature])
  at(744.82pt, [#h(264.35pt)日期：#h(2em)年#h(21pt)月#h(21pt)日])
  box(height: 230mm)
}
