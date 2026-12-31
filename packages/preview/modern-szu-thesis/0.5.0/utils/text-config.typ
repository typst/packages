#import "style.typ": *
// magic number

// 正文行距、段距
#let bachelor-spacing = 0.80em
#let bachelor-leading = 0.22em

#let master-leading = 10.1pt
#let master-spacing = master-leading

// 页码：置于页脚居中，Times New Roman 五号，无修饰线
#let page-footer = context {
  set text(
    font: 字体.宋体,
    size: 字号.五号,
    top-edge: "ascender",
    bottom-edge: "descender",
  )
  align(center, counter(page).display())
}

// 研究生论文页眉：页眉文字 + 上粗下细双横线
#let master-page-header(title) = {
  set par(leading: 0pt, spacing: 0pt)
  set text(
    font: 字体.宋体,
    size: 字号.五号,
  )
  align(center, title)
  v(1.7pt)
  line(length: 100%, stroke: 1.5pt)
  v(2.2pt)
  line(length: 100%, stroke: 0.75pt)
}

// 正文字体字号
#let bachelor-text-set = (
  font: 字体.宋体,
  size: 字号.五号,
  top-edge: "ascender",
  bottom-edge: "descender",
)
#let master-text-set = (
  font: 字体.宋体,
  size: 字号.小四,
  top-edge: "ascender",
  bottom-edge: "descender",
)

// 标题行距、段距（与 WPS 输出的 2026 模板 PDF 实测核对后的等效值）
#let bachelor-heading-above = (8pt, 8pt, 8pt, 8pt)
#let bachelor-heading-below = (9.8pt, 9.8pt, 9.8pt, 9.8pt)

#let master-heading-above = (24pt, 28.6pt, 16.3pt, 15.9pt)
#let master-heading-below = (18pt, 15.3pt, 15.3pt, 15.9pt)


// 去掉内容首尾的空白节点（例如模板中换行产生的首尾空格）
#let trim-inline-space(body) = {
  if body.has("children") {
    let cs = body.children
    let start = 0
    let end = cs.len()
    while start < end and repr(cs.at(start)) == "[ ]" {
      start += 1
    }
    while end > start and repr(cs.at(end - 1)) == "[ ]" {
      end -= 1
    }
    cs.slice(start, end).join()
  } else {
    body
  }
}
