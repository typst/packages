#import "theme.typ": ink, klein-blue, chapter-red, muted
#import "figure.typ": with-caption

// 类型名与节点文字分开排版，黑白打印时仍可按类型和上下顺序读图。
#let styles = (
  selector:  (tag: [选择], fill: klein-blue, stroke: klein-blue, color: rgb("#f1f5f7")),
  sequence:  (tag: [顺序], fill: rgb("#dbe5ff"), stroke: klein-blue, color: klein-blue),
  condition: (tag: [条件], fill: rgb("#fdf6e3"), stroke: rgb("#c69b42"), color: rgb("#835808")),
  action:    (tag: [动作], fill: none, stroke: muted, color: muted),
  subtree:   (tag: [子树], fill: rgb("#ece6fc"), stroke: rgb("#7358ae"), color: rgb("#563698")),
)

#let composite(kind, body, ..children) = {
  assert(children.named().len() == 0 and children.pos().len() > 0,
    message: "选择和顺序节点至少需要一个子节点，请按执行顺序传入")
  (kind: kind, body: body, children: children.pos())
}

#let selector = composite.with("selector")
#let sequence = composite.with("sequence")
#let condition(body) = (kind: "condition", body: body, children: ())
#let action(body) = (kind: "action", body: body, children: ())
#let subtree(body) = (kind: "subtree", body: body, children: ())

/// 从左向右展开，同一父节点的子项按书写顺序从上到下排列。
/// focus 是从根开始的子节点序号（从 1 起），只标示路径，不执行 AI。
#let behavior-tree(root, width: 100%, node-width: 45mm, level-gap: 13mm,
                   row-gap: 3.25mm, font-size: 10.5pt, focus: (), highlight: chapter-red,
                   caption: none) = with-caption(caption, context {
  assert(node-width > 0pt and level-gap > 0pt and row-gap >= 0pt and font-size > 0pt,
    message: "行为树的节点宽度、层距、字号须为正值，行距不能为负")
  assert(type(focus) == array, message: "focus 须为子节点序号数组，例如 (2, 1)")

  let card(n, selected) = {
    // 将文字样式放进被测量的内容，保证 measure 和实际排版使用相同的行距。
    set par(justify: false, leading: 0.35em)
    set text(size: font-size, fill: ink)
    let s = styles.at(n.kind)
    let border = if selected { 1.4pt + highlight } else { 0.8pt + s.stroke }
    block(width: node-width, radius: 2.2mm, stroke: border, fill: s.fill,
      inset: (x: 0.65em, y: 0.6em), breakable: false,
      grid(columns: (auto, auto, 1fr), align: horizon, column-gutter: 0.5em,
        text(0.8em, weight: 600, fill: s.color, if text.lang == "en" { n.kind } else { s.tag }),
        line(end: (0pt, 1em), stroke: 0.55pt + s.color),
        align(center, text(fill: if n.kind == "selector" { s.color } else { ink }, n.body)),
      ))
  }

  let at(x, y, body) = place(top + left, dx: x, dy: y, body)

  let child-x = node-width + level-gap
  let joint = node-width + level-gap / 2

  // 先画共同的分支线，再沿选定路径加粗着色。
  let draw-branches(mid, anchors, next) = {
    let wire(x, y, x2, y2, stroke: 0.8pt + muted) = {
      if (x, y) != (x2, y2) {
        at(0pt, 0pt, line(start: (x, y), end: (x2, y2), stroke: stroke))
      }
    }
    wire(node-width, mid, joint, mid)
    wire(joint, anchors.first(), joint, anchors.last())
    for y in anchors { wire(joint, y, child-x, y) }
    if next != none {
      let y = anchors.at(next)
      let active = wire.with(stroke: 1.45pt + highlight)
      active(node-width, mid, joint, mid)
      active(joint, mid, joint, y)
      active(joint, y, child-x, y)
    }
  }

  // 每棵子树返回实际宽高、根节点中心高度和图形。长标签换行时一并调整行距。
  let arrange(n, path) = {
    assert(type(n) == dictionary and n.at("kind", default: none) in styles,
      message: "请用 selector、sequence、condition、action 或 subtree 构造行为树节点")
    // none 表示不在高亮路径上，空数组表示已抵达目标节点。
    let next = if path != none and path != () {
      let i = path.first()
      assert(type(i) == int and 1 <= i and i <= n.children.len(),
        message: "focus 中的序号超出当前节点的子节点范围")
      i - 1
    }
    let item = card(n, focus != () and path == ())
    let h = measure(item).height
    if n.children.len() == 0 {
      return (w: node-width, h: h, y: h / 2, body: item)
    }

    let parts = ()
    let anchors = ()
    let height = 0pt
    let total-w = 0pt
    for (i, child) in n.children.enumerate() {
      let part = arrange(child, if i == next { path.slice(1) } else { none })
      if i > 0 {
        height += row-gap
        if child.children != () or n.children.at(i - 1).children != () { height += row-gap }
      }
      parts.push((height, part.body))
      anchors.push(height + part.y)
      height += part.h
      total-w = calc.max(total-w, child-x + part.w)
    }

    // 父节点与首尾子节点的中点对齐。父节点较高时整组下移，防止顶部越界。
    let mid = (anchors.first() + anchors.last()) / 2
    let offset = calc.max(0pt, h / 2 - mid)
    height = offset + calc.max(height, mid + h / 2)
    mid += offset
    let diagram = block(width: total-w, height: height, breakable: false, {
      draw-branches(mid, anchors.map(y => y + offset), next)
      at(0pt, mid - h / 2, item)
      for (top-y, body) in parts { at(child-x, top-y + offset, body) }
    })
    (w: total-w, h: height, y: mid, body: diagram)
  }

  let tree = arrange(root, focus)
  block(width: width, breakable: false, layout(size => {
    let ratio = calc.min(100%, size.width / (tree.w + 2pt) * 100%)
    align(center, scale(x: ratio, y: ratio, reflow: true, pad(1pt, tree.body)))
  }))
})
