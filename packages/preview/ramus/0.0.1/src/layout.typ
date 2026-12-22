// Layout a single node's rows into a compact 4-column grid (number, formula, world, refs)
// and return its rendered content, measured dimensions, and the horizontal center of its
// formula column (`anchor`) so edges and parent centering align to the formulas rather than
// the bounding box.
#let layout-node(rows, muted-fill) = {
  if rows.len() == 0 {
    return (content: [], width: 0pt, height: 0pt, anchor: 0pt)
  }
  let width(i) = calc.max(..rows.map(row => measure(row.at(i)).width))
  let (numbers, formulas, worlds, refs) = (width(0), width(1), width(2), width(3))
  let gap(size) = if size > 0pt { 0.52em.to-absolute() } else { 0pt }
  let strut = box(width: 0pt, hide[(])
  let muted(body) = text(fill: muted-fill, strut + body)
  let content = grid(
    columns: (numbers, auto, worlds, refs),
    column-gutter: (gap(numbers), gap(worlds), gap(refs)),
    row-gutter: 0.65em,
    align: (right + horizon, center + horizon, center + horizon, left + horizon),
    ..rows.map(((num, formula, w, note)) => (
      if num != [] { muted(num) } else { [] },
      strut + formula,
      if w != [] { strut + w } else { [] },
      if note != [] { muted(note) } else { [] },
    )).flatten(),
  )
  let size = measure(content)
  (
    content: content,
    width: size.width,
    height: size.height,
    anchor: numbers + gap(numbers) + formulas / 2,
  )
}

// Minimum horizontal shift of `right-boxes` relative to `left-boxes` so that
// no pair of boxes comes closer than `h-gap` (checking only vertically overlapping
// pairs when `compact` is true, or full bounding widths when `compact` is false).
#let subtree-separation(left-boxes, right-boxes, h-gap, compact) = {
  if not compact {
    let left-max = calc.max(..left-boxes.map(b => b.right))
    let right-min = calc.min(..right-boxes.map(b => b.left))
    return left-max - right-min + h-gap
  }
  let sep = none
  for lb in left-boxes {
    for rb in right-boxes {
      if lb.y0 < rb.y1 and rb.y0 < lb.y1 {
        let need = lb.right - rb.left + h-gap
        if sep == none or need > sep {
          sep = need
        }
      }
    }
  }
  // Sibling subtrees always share y = 0, so at least their roots overlap.
  if sep == none { h-gap } else { sep }
}

#let shift-boxes(boxes, dx: 0pt, dy: 0pt) = boxes.map(b => (
  y0: b.y0 + dy,
  y1: b.y1 + dy,
  left: b.left + dx,
  right: b.right + dx,
))

// Recursively lay out a tree `(rows: ..., children: ...)` in root-anchor-relative
// coordinates where x = 0 is the root's formula center and y = 0 is the root's top.
#let layout-subtree(tree, h-gap, v-gap, edge-pad, compact, muted-fill) = {
  let node = layout-node(tree.rows, muted-fill)
  let root-box = (y0: 0pt, y1: node.height, left: -node.anchor, right: node.width - node.anchor)

  if tree.children.len() == 0 {
    return (
      node: node,
      children: (),
      boxes: (root-box,),
    )
  }

  let kids = tree.children.map(child => layout-subtree(child, h-gap, v-gap, edge-pad, compact, muted-fill))
  let n = kids.len()

  // Pack children left-to-right.
  let pos-ltr = (0pt,)
  let left-boxes = kids.at(0).boxes
  for i in range(1, n) {
    let x = subtree-separation(left-boxes, kids.at(i).boxes, h-gap, compact)
    pos-ltr.push(x)
    left-boxes += shift-boxes(kids.at(i).boxes, dx: x)
  }

  // For 3+ children, also pack right-to-left and average so inner subtrees sit symmetrically.
  let positions = if n <= 2 {
    pos-ltr
  } else {
    let pos-rtl = (0pt,) * n
    let right-boxes = kids.at(n - 1).boxes
    for i in range(n - 1).rev() {
      let x = -subtree-separation(kids.at(i).boxes, right-boxes, h-gap, compact)
      pos-rtl.at(i) = x
      right-boxes += shift-boxes(kids.at(i).boxes, dx: x)
    }
    let shift = pos-ltr.at(n - 1) - pos-rtl.at(n - 1)
    range(n).map(i => (pos-ltr.at(i) + pos-rtl.at(i) + shift) / 2)
  }

  // Center the children span under the parent's formula anchor (x = 0).
  let mid = (positions.at(0) + positions.at(n - 1)) / 2
  let dxs = positions.map(x => x - mid)
  let dy = node.height + v-gap + 2 * edge-pad

  // Reserve the edge corridor so neighboring subtrees cannot poke across branch lines.
  let boxes = (
    root-box,
    (y0: node.height, y1: dy, left: calc.min(0pt, dxs.at(0)), right: calc.max(0pt, dxs.at(n - 1))),
  )
  let placed-children = ()
  for i in range(n) {
    let dx = dxs.at(i)
    let kid = kids.at(i)
    placed-children.push((dx: dx, dy: dy, subtree: kid))
    boxes += shift-boxes(kid.boxes, dx: dx, dy: dy)
  }

  (
    node: node,
    children: placed-children,
    boxes: boxes,
  )
}

#let resolve-stroke(value) = {
  if value == none { return none }
  if value == auto {
    return std.stroke(paint: text.fill, thickness: 0.5pt, cap: "round")
  }
  let s = std.stroke(value)
  std.stroke(
    paint: if s.paint == auto { text.fill } else { s.paint },
    thickness: if s.thickness == auto { 0.5pt } else { s.thickness },
    cap: if s.cap == auto { "round" } else { s.cap },
    join: s.join,
    dash: s.dash,
    miter-limit: s.miter-limit,
  )
}

// Render a laid-out tree into a tightly sized box with top-aligned sibling nodes
// and branch lines anchored to formula centers.
#let render-tree(tree, spacing: (1.3em, 1.5em), stroke: auto, compact: true) = context {
  let (h-gap, v-gap) = if type(spacing) == array { spacing } else { (spacing, spacing) }
  let h-gap = h-gap.to-absolute()
  let v-gap = v-gap.to-absolute()
  let edge-pad = 0.5em.to-absolute()
  let line-stroke = resolve-stroke(stroke)
  let muted-fill = if type(text.fill) == color { text.fill.transparentize(45%) } else { text.fill }

  let laid = layout-subtree(tree, h-gap, v-gap, edge-pad, compact, muted-fill)
  let min-x = calc.min(..laid.boxes.map(b => b.left))
  let max-x = calc.max(..laid.boxes.map(b => b.right))
  let max-y = calc.max(..laid.boxes.map(b => b.y1))

  let draw(sub, ax, y) = {
    let node = sub.node
    if node.content != [] {
      place(top + left, dx: ax - node.anchor, dy: y, node.content)
    }
    for child in sub.children {
      let cx = ax + child.dx
      let cy = y + child.dy
      if line-stroke != none {
        place(
          top + left,
          line(
            start: (ax, y + node.height + edge-pad),
            end: (cx, cy - edge-pad),
            stroke: line-stroke,
          ),
        )
      }
      draw(child.subtree, cx, cy)
    }
  }

  box(width: max-x - min-x, height: max-y, draw(laid, -min-x, 0pt))
}
