// 注释：正文中使用 #note[注释内容]，注释页自动汇总到“注释”一节。
#import "../utils/custom-cuti.typ": *
#import "../utils/invisible-heading.typ": invisible-heading
#import "../utils/style.typ": 字体, 字号

#let note-counter = counter("note")

// 正文中的注释锚点：显示可点击的上标 ①②③…，同时记录注释正文。
// 正文上标与文末“注释”条目之间可以双向点击跳转。
#let note(body) = {
  note-counter.step()
  [
    #metadata(body) <note-entry>
    #context {
      let n = note-counter.get().first()
      let marker = super(numbering("①", n))
      [#metadata(n) <note-ref>]
      let anchors = query(<note-anchor>)
      let target = anchors.find(a => a.value == n)
      if target != none {
        link(target.location(), marker)
      } else {
        marker
      }
    }
  ]
}

#let notes(
  // documentclass 传入参数
  doctype: "bachelor",
  // 其他参数
  title: "注释",
  outlined: true,
) = {
  show: show-cn-fakebold
  context {
    let entries = query(<note-entry>)
    if entries.len() > 0 {
      if doctype == "bachelor" {
        [
          #show heading: it => {}
          #invisible-heading(level: 1, outlined: outlined, title)
          // 标题：五号楷体加粗，左对齐
          #block(
            above: 9.2pt,
            below: 8.8pt,
            text(font: 字体.楷体, size: 字号.五号, weight: "bold", title),
          )
          // 内容：小五号楷体顶格；编号为 ①②③…
          #set par(
            leading: 0.54em,
            spacing: 0.96em,
            first-line-indent: 0pt,
            justify: true,
          )
          #set text(
            font: 字体.楷体,
            size: 字号.小五,
            top-edge: "ascender",
            bottom-edge: "descender",
          )
          #let refs = query(<note-ref>)
          #for (i, entry) in entries.enumerate() {
            let n = i + 1
            let content = [#numbering("①", n)#h(4.4pt)#entry.value]
            let ref = refs.find(r => r.value == n)
            [#metadata(n) <note-anchor>#if ref != none { link(ref.location(), content) } else { content }]
            if i < entries.len() - 1 {
              parbreak()
            }
          }
        ]
      } else {
        [
          #heading(level: 1, numbering: none, outlined: outlined, title)
          #set par(first-line-indent: 0pt, justify: true)
          #set text(font: 字体.楷体, size: 字号.小五)
          #let refs = query(<note-ref>)
          #for (i, entry) in entries.enumerate() {
            let n = i + 1
            let content = [#numbering("①", n)#h(4.4pt)#entry.value]
            let ref = refs.find(r => r.value == n)
            [#metadata(n) <note-anchor>#if ref != none { link(ref.location(), content) } else { content }]
            if i < entries.len() - 1 {
              parbreak()
            }
          }
        ]
      }
    }
  }
}
