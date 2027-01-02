#import "../utils/style.typ": 字体, 字号

#let achievement-page(
  doctype: "master",
  twoside: false,
  papers: (),
  patents: (),
  monographs: (),
  research-reports: (),
  other-achievements: (),
  ..args,
) = {
  set heading(numbering: none)
  // 仅显示一级标题在目录中
  set heading(outlined: false)
  show heading.where(level: 1): set heading(outlined: true)

  let bibitem(body) = figure(kind: "bibitem", supplement: none, body)
  show figure.where(kind: "bibitem"): it => {
    set align(left)
    set text(
      size: 字号.五号,
      weight: "regular",
      top-edge: "ascender",
      bottom-edge: "descender",
    )
    set par(leading: 0.63em, spacing: 0pt)
    block(above: 0pt, below: 7.5pt, {
      box(width: 2em, it.counter.display("[1]"))
      it.body
    })
  }
  show ref: it => {
    let e = it.element
    if e.func() == figure and e.kind == "bibitem" {
      let loc = e.location()
      return link(loc, numbering("[1]", ..e.counter.at(loc)))
    }
    it
  }

  let category(title) = block(
    above: 21pt,
    below: 8.3pt,
    text(
      size: 字号.小三,
      font: 字体.黑体_中文数字,
      weight: "bold",
      top-edge: "ascender",
      bottom-edge: "descender",
      title,
    ),
  )

  set par(
    first-line-indent: (amount: 0em, all: true),
    spacing: 0pt,
    leading: 0.63em,
  )
  set text(size: 字号.五号)

  if doctype == "master" {
    heading(level: 1)[攻读硕士学位期间的科研成果]
  } else if doctype == "doctor" {
    heading(level: 1)[攻读博士学位期间的科研成果]
  } else {
    panic("This doctype has not yet been supported.")
  }

  if (
    (papers.len() == 0 or papers.at(0) == "")
      and (monographs.len() == 0 or monographs.at(0) == "")
      and (patents.len() == 0 or patents.at(0) == "")
      and (research-reports.len() == 0 or research-reports.at(0) == "")
      and (other-achievements.len() == 0 or other-achievements.at(0) == "")
  ) {
    [无]
  }

  if papers.len() != 0 and papers.at(0) != "" {
    category[学术论文]
    for paper in papers {
      bibitem(paper)
    }
  }

  if monographs.len() != 0 and monographs.at(0) != "" {
    category[专著/译著]
    for monograph in monographs {
      bibitem(monograph)
    }
  }

  if patents.len() != 0 and patents.at(0) != "" {
    category[专利]
    for patent in patents {
      bibitem(patent)
    }
  }

  if research-reports.len() != 0 and research-reports.at(0) != "" {
    category[研究报告]
    for research-report in research-reports {
      bibitem(research-report)
    }
  }

  if other-achievements.len() != 0 and other-achievements.at(0) != "" {
    category[其他研究成果]
    for other-achievement in other-achievements {
      bibitem(other-achievement)
    }
  }

  pagebreak(weak: true, to: if twoside {
    "odd"
  })
}
