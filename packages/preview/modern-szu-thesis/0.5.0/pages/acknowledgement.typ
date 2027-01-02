// 致谢页
#import "../utils/custom-cuti.typ": *
#import "../utils/invisible-heading.typ": invisible-heading
#import "../utils/style.typ": 字体, 字号
#import "../utils/text-config.typ": master-heading-above, master-heading-below
#import "../utils/auto-pagebreak.typ": auto-pagebreak

#let acknowledgement(
  // documentclass 传入参数
  anonymous: false,
  twoside: false,
  doctype: "bachelor",
  // 其他参数
  title: auto,
  outlined: true,
  body,
) = {
  show: show-cn-fakebold
  let title = if title == auto {
    if doctype == "bachelor" { "致谢" } else { "致 谢" }
  } else {
    title
  }
  if (not anonymous) {
    auto-pagebreak("acknowledgement", weak: true, to: if twoside { "odd" })
    if doctype == "bachelor" {
      // 本科模板：标题小四号黑体加粗、左对齐，正文五号宋体
      [
        #v(1.6pt)
        #show heading: it => {}
        #invisible-heading(level: 1, outlined: outlined, title)
        #block(
          above: 0pt,
          below: 8pt,
          text(font: 字体.黑体, size: 字号.小四, weight: "bold", title),
        )
      ]
      body
    } else {
      let short-title = title.replace("　", "").replace(" ", "")
      [
        #show heading: it => {}
        #invisible-heading(level: 1, outlined: outlined, short-title)
        #v(master-heading-above.at(0))
        #block(
          width: 100%,
          above: 0pt,
          below: 28.5pt,
          align(center, text(
            font: 字体.黑体_中文数字,
            size: 字号.三号,
            weight: "bold",
            title,
          )),
        )
      ]
      body
    }
  }
}
