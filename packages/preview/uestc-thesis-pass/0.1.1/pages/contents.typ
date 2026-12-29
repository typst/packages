#import "../utils/metrics.typ": texpt
#import "../layouts/matter.typ": front-break

#let contents(config, depth: 3) = {
  heading(
    level: 1,
    numbering: none,
    outlined: false,
    bookmarked: true,
    supplement: [目录],
  )[目录]
  set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt)
  outline(
    title: none,
    depth: depth,
    indent: n => if n == 0 { 0pt } else if n == 1 { 21 * texpt } else {
      44 * texpt
    },
  )
  [#metadata("uestc-front-end")<uestc-contents-end>]
  front-break(config, <uestc-contents-end>)
}

#let object-outline(kind) = {
  show outline.entry: entry => {
    let f = entry.element
    let data = f.caption.body
    let title = if (
      data.func() == metadata
        and type(data.value) == dictionary
        and data.value.at("kind", default: none) == "uestc-caption"
    ) { data.value.title } else { entry.body() }
    link(
      f.location(),
      entry.indented(
        entry.prefix(),
        [#title #box(width: 1fr, repeat[.])#sym.wj#entry.page()],
      ),
    )
  }
  outline(title: none, target: figure.where(kind: kind), indent: 0pt)
}

#let object-list(kind, title, config) = {
  heading(level: 1, numbering: none, outlined: false, bookmarked: true, title)
  set par(first-line-indent: 0pt)
  object-outline(kind)
  let end = label(
    "uestc-list-end-" + if kind == image { "figure" } else { "table" },
  )
  [#metadata("uestc-front-end")#end]
  front-break(config, end)
}

#let figure-list = object-list.with(image, [图目录])
#let table-list = object-list.with(table, [表目录])
