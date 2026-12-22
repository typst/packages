#import "theme.typ": caption as caption-text

/// diagram(caption: [说明])[内容] 同时兼容 diagram[说明][内容]。
#let diagram(body, kind: image, caption: none, ..args) = {
  let extra = args.pos()
  assert(args.named() == (:) and extra.len() <= 1 and (extra == () or caption == none),
    message: "diagram 接收图表内容和可选的 caption，或依次传入说明和图表内容")
  if extra != () {
    (caption, body) = (body, extra.first())
  }
  figure(
    kind: kind, caption: caption,
    block(width: 100%, align(left, body)),
  )
}

// Typst 在函数返回后绑定标签。标记仅供模板识别自动模式的表格。
#let auto-table-marker = metadata("docdes:auto-table")

#let with-caption(caption, body, kind: image) = {
  if caption == none { return body }
  if kind == table and caption == auto {
    return figure(auto-table-marker + body, kind: table, outlined: false)
  }
  diagram(body, kind: kind, caption: caption)
}

#let is-auto-table(it) = (
  it.kind == table and it.caption == none and not it.outlined
    and it.body.at("children", default: ()).at(0, default: none) == auto-table-marker
)

#let caption-number(it) = text(
  weight: 600, fill: black, [#it.supplement~#it.counter.display(it.numbering)],
)

// 仅标签与显式空题注共用编号样式，编号后不留分隔空白。
#let render-caption(it) = context {
  if it.supplement == none or it.numbering == none {
    it
  } else {
    align(left, caption-text({
      caption-number(it)
      if it.body != [] {
        it.separator
        it.body
      }
    }))
  }
}

#let render-figure(it) = {
  if not is-auto-table(it) {
    set block(above: 5mm, below: 4mm)
    it
  } else if not it.has("label") {
    // 原生 figure 在 show 规则执行前已计数。未编号表格须抵消这一步。
    if it.numbering != none { it.counter.update(n => n - 1) }
    it.body
  } else {
    block(width: 100%, breakable: true, above: 5mm, below: 4mm, {
      it.body
      if it.numbering != none {
        v(it.gap)
        align(left, caption-text(caption-number(it)))
      }
    })
  }
}
