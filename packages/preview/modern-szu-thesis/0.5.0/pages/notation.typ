#import "../utils/style.typ": *
#import "../utils/custom-cuti.typ": *
#import "../utils/text-config.typ": *
#import "../utils/invisible-heading.typ": invisible-heading
#import "../utils/auto-pagebreak.typ": auto-pagebreak

#let notation(
  twoside: false,
  doctype: "bachelor",
  title: "符号和缩略语说明",
  outlined: true,
  width: 400pt,
  columns: (60pt, 1fr),
  row-gutter: 16pt,
  ..args,
  body,
) = {
  show: show-cn-fakebold
  if doctype == "bachelor" {
    auto-pagebreak("notation")
    set text(..bachelor-text-set)
    let (title-above-space, title-down-space) = (
      bachelor-heading-above.at(0),
      bachelor-heading-below.at(0),
    )
    let header = ""
    set page(paper: "a4", numbering: "I", header: header)
    v(title-above-space)
    align(
      center,
    )[#text(font: 字体.黑体, weight: "bold", heading(level: 1, numbering: none, outlined: outlined, title)),
    ]
    v(title-down-space)
    align(center, block(width: width, align(start, grid(
      columns: columns,
      row-gutter: row-gutter,
      ..args,
      ..body
        .children
        .filter(it => it.func() == terms.item)
        .map(it => (it.term, it.description))
        .flatten()
    ))))
  } else if doctype == "master" or doctype == "doctor" {
    auto-pagebreak("notation")
    set text(..master-text-set)
    set page(
      paper: "a4",
      numbering: "I",
      header: context master-page-header(title),
      header-ascent: 12.7pt,
    )
    v(master-heading-above.at(0))
    [
      #show heading: it => {}
      #invisible-heading(level: 1, outlined: outlined, title)
    ]
    block(
      width: 100%,
      above: 0pt,
      below: 28pt,
      align(center, text(
        font: 字体.黑体_中文数字,
        size: 字号.三号,
        weight: "bold",
        title,
      )),
    )
    align(start, block(width: 100%, align(start, grid(
      columns: (76pt, 1fr),
      row-gutter: row-gutter,
      ..args,
      ..body
        .children
        .filter(it => it.func() == terms.item)
        .map(it => (it.term, it.description))
        .flatten()
    ))))
  } else {
    panic("This doctype has not yet been supported.")
  }

  // 手动分页
  if (twoside) {
    pagebreak() + " "
  }
}
