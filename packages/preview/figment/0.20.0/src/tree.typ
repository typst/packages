// ============================================================
// figment · tree
// 树形结构布局与渲染。
//
// 为什么不用 CeTZ 自带的 tree.tree：它能自动布局，但**结点锚点无法按名称回查**
// （ctx.nodes 里只注册外层组名），而算法图几乎都要在布局后补画层序编号、
// 访问次序、子树高亮。所以这里自己实现布局 —— 布局是纯函数可返回值，
// 绘制是另一组函数，两者分开。
// ============================================================
#import "@preview/cetz:0.5.3": draw
#import draw: *
#import "theme.typ": theme
#import "util.typ": depth-of, pair-key, edge-get
#import "prim.typ": node, edge, arrow, tag, badge, subtree, ortho-link, edge-label

// ============================================================
// 布局（纯函数，可返回值）
// ============================================================

/// 层序编号的二叉堆式布局。
/// 结点 1..n 按完全二叉树层序编号，第 d 层（0 起）有 2^d 个槽位。
/// → ("1": (x, y), "2": (x, y), ...)
/// compact: true 时按「该层真正有几个结点」排布，不按 2^d 满槽位。
/// n=4 这类不满的堆，按满槽位排会把 4 号结点推到 -2.3·dx，看着像画错了腿。
#let binary-pos(n, dx: none, dy: none, cx: 0.0, cy: 0.0, compact: false, t: theme) = {
  let stepx = if dx == none { t.dx } else { dx }
  let stepy = if dy == none { t.dy } else { dy }
  let maxd = depth-of(n)
  let pos = (:)
  for i in range(1, n + 1) {
    let d = depth-of(i)
    let slots = calc.pow(2, d)
    let idx = i - slots                      // 该层内的序号（0 起）
    let x = if compact {
      // 本层实际有几个结点：2^d 与 n - (2^d - 1) 取小
      let m = calc.min(slots, n - (slots - 1))
      cx + (idx - (m - 1) / 2) * stepx
    } else {
      cx + (idx - (slots - 1) / 2) * stepx
    }
    let y = cy + (maxd - d) * stepy
    pos.insert(str(i), (x, y))
  }
  pos
}

/// 层序二叉树的父子边（1..n 的完全二叉树）
#let binary-edges(n) = {
  let es = ()
  for i in range(2, n + 1) {
    let p = calc.quo(i, 2)
    if p >= 1 { es.push((str(p), str(i))) }
  }
  es
}

/// 由父子表生成结点位置（通用树）。
/// children: ("A": ("B", "C"), "B": ("D",), ...)，键为结点名
/// 叶子从左往右依次排开，父结点居中于其子树跨度。
/// → (pos: ("A": (x,y), ...), order: (...))
#let tree-pos(children, root: none, dx: none, dy: none, cx: 0.0, cy: 0.0, t: theme) = {
  let stepx = if dx == none { t.dx } else { dx }
  let stepy = if dy == none { t.dy } else { dy }
  let r = if root == none { children.keys().first() } else { root }

  // 深度表：纯递归返回字典（不能改外部变量）
  let depths(k, d) = {
    let kids = children.at(k, default: ())
    kids.fold(((k): d), (acc, c) => acc + depths(c, d + 1))
  }
  let depth = depths(r, 0)
  let maxd = if depth.len() > 0 { calc.max(..depth.values()) } else { 0 }

  // 叶子按 DFS 顺序编号；返回 (xs: 本子树结点坐标表, next: 下一个可用列)
  let place(k, col) = {
    let kids = children.at(k, default: ())
    if kids.len() == 0 {
      (xs: ((k): col), next: col + stepx)
    } else {
      // 逐个孩子推进列号，累积 xs
      let res = kids.fold((xs: (:), next: col), (st, c) => {
        let r2 = place(c, st.next)
        (xs: st.xs + r2.xs, next: r2.next)
      })
      // 父结点取首末孩子的中点
      let child-xs = kids.map(c => res.xs.at(c))
      let mid = (child-xs.first() + child-xs.last()) / 2
      (xs: res.xs + ((k): mid), next: res.next)
    }
  }
  let xs = place(r, 0.0).xs

  let pos = (:)
  for (k, x) in xs {
    pos.insert(k, (cx + x, cy + (maxd - depth.at(k)) * stepy))
  }
  (pos: pos, depth: depth)
}

/// 从 children 表展开所有父子边
#let tree-edges(children) = {
  let es = ()
  for (k, kids) in children {
    for c in kids { es.push((k, c)) }
  }
  es
}

// ============================================================
// 渲染（调用 draw.*，不返回值）
// ============================================================

/// 画树。
/// pos:    结点坐标（binary-pos 或 tree-pos().pos）
/// edges:  ((父, 子), ...)
/// labels: 结点名 → 显示内容；auto 时直接用键名
/// fills:  结点名 → 填充色（高亮）
/// badges: 结点名 → 角标文字（层序编号、访问次序）
/// edge-labels: (父, 子) → 边标注内容
#let draw-tree(pos, edges, labels: auto, fills: (:), badges: (:),
               edge-labels: (:), badge-dir: "ne", r: none,
               node-stroke: none, edge-dashed: (), t: theme) = {
  // 先画边（在结点下层）
  for (a, b) in edges {
    let pa = pos.at(a)
    let pb = pos.at(b)
    let d = edge-get(edge-dashed, a, b, default: false)
    if d {
      edge(pa, pb, dashed: true, t: t)
    } else {
      edge(pa, pb, t: t)
    }
    let elab = edge-get(edge-labels, a, b)
    if elab != none {
      // 用统一的边上标注定位：k 是沿左法线让开的距离，斜边不会被压住；
      // 带白底，竖边的标注不会和边线叠在一起
      edge-label(pa, pb, elab, k: 0.20, fs: t.fs-sm, fill: white, plate: white,
        font: t.font, t: t)
    }
  }
  // 再画结点
  for (k, p) in pos {
    let lab = if labels == auto { k } else { labels.at(k, default: k) }
    let f = fills.at(k, default: white)
    node(p, lab, r: r, fill: f, stroke: node-stroke, t: t)
    if k in badges {
      badge(p, badges.at(k), dir: badge-dir, t: t)
    }
  }
}

/// 画「层序编号 + 结点值」的双行结点（原书常见：圈内是值，圈外是编号）
#let draw-tree-numbered(pos, edges, numbered, values: auto, fills: (:),
                        r: none, t: theme) = {
  let labels = (:)
  for (k, v) in pos {
    labels.insert(k, values.at(k, default: k))
  }
  draw-tree(pos, edges, labels: labels, fills: fills,
    badges: numbered, r: r, t: t)
}

/// 画层序二叉堆：values[0] 是根，按完全二叉树编号 1..n。
/// highlight 为 1 基下标数组；labels: auto 时直接显示 values。
/// cx/cy 与 binary-pos 一致：把整棵树平移到别处（一张图里画两棵树时必需）。
#let draw-heap(values, highlight: (), labels: auto, dx: none, dy: none,
               cx: 0.0, cy: 0.0, r: none, fs: none, t: theme) = {
  let n = values.len()
  let pos = binary-pos(n, dx: dx, dy: dy, cx: cx, cy: cy, t: t)
  let labs = (:)
  for i in range(n) {
    let v = if labels == auto { values.at(i) } else { labels.at(i) }
    labs.insert(str(i + 1), text(size: if fs == none { t.fs-sm } else { fs })[#v])
  }
  let fills = (:)
  for i in highlight { fills.insert(str(i), t.current) }
  draw-tree(pos, binary-edges(n), labels: labs, fills: fills, r: r, t: t)
}


// ============================================================
// 旋转对照图（两棵树并排 + 中间箭头）
// ============================================================

/// 并排画「旋转前 / 旋转后」两棵树，中间一个水平箭头和标注。
///
/// 平衡树（Treap / Splay / AVL）的章节里，旋转图是同一个模板：
/// 左树、名称在箭头上方、右树。5.13 / 5.16 / 5.17 / 5.18 / 5.20 都是它。
/// 手写时每张图都要各自算两棵树的宽度、把它们对齐到同一条基线上，
/// 而且两棵树叶数不同时很容易左右错位。
///
/// 这里用 `tree-pos` 各排一次，再按实际包围盒左对齐拼接，
/// 高度按各自深度分别放置（不强行拉平）。
///
/// ```typst
/// #tree-pair(
///   ("k": ("o", "b"), "o": ("a", "x")), "k",     // 旋转前
///   ("o": ("a", "k"), "k": ("x", "b")), "o",     // 旋转后
///   arrow-label: [左旋],
/// )
/// ```
///
/// - `fills`：结点名 → 填充色（原书用浅色标出被移动的三个结点）
/// - `r` / `fs`：圆半径与字号
/// - `gap`：两树之间留给箭头与文字的距离
/// 一串树并排，相邻两棵之间画一个水平箭头和标注。
///
/// 这是平衡树旋转图的通用形态：Splay 的 zig-zig / zig-zag 要画**三棵**
/// （旋转前、第一次旋转后、第二次旋转后），单旋转只要两棵。
/// `items` 每项是 `(children 字典, 根名)`，`labels` 是箭头标注（比 items 少一个）。
///
/// 每棵树各自用 `tree-pos` 排布，再按各自的包围盒依次拼接 ——
/// 树与树之间不共用坐标，所以叶数变化不会让它们错位。
///
/// `fills`：结点名 → 填充色（原书用浅色标出被移动的结点）
/// `x` / `y`：整体平移（渲染函数不能用 `translate()` 包）
#let tree-chain(items, labels: (), gap: 0.95, dx: 0.52, dy: 0.48,
                fills: (:), r: 0.155, fs: none, x: 0.0, y: 0.0, t: theme) = {
  let fsz = if fs == none { t.fs } else { fs }
  // 先全部排好，再算每棵的横向跨度
  let layouts = items.map(it => tree-pos(it.at(0), root: it.at(1), dx: dx, dy: dy, t: t))
  let span(pos) = {
    let (lo, hi) = (1e9, -1e9)
    for p in pos.values() {
      lo = calc.min(lo, p.at(0))
      hi = calc.max(hi, p.at(0))
    }
    (lo, hi)
  }
  let spans = layouts.map(level => span(level.pos))
  // 依次拼接：第 i 棵的右边界 + gap 就是第 i+1 棵的左边界
  let cursors = ()
  let cur = x
  for (i, sp) in spans.enumerate() {
    cursors.push(cur - sp.at(0))
    cur = cur + (sp.at(1) - sp.at(0)) + gap
  }
  let shift(pos, s) = pos.pairs().map(((k, p)) => (k, (p.at(0) + s, p.at(1) + y))).to-dict()
  for (i, level) in layouts.enumerate() {
    let pos = shift(level.pos, cursors.at(i))
    let ch = items.at(i).at(0)
    for (u, vs) in ch {
      if u not in pos { continue }
      for v in vs {
        if v not in pos { continue }
        line(pos.at(u), pos.at(v), stroke: t.lw + t.line)
      }
    }
    for (k, p) in pos {
      circle(p, radius: r, fill: fills.at(k, default: white), stroke: t.lw + t.gray)
      content(p, text(size: fsz)[$#k$])
    }
  }
  // 相邻两棵之间的箭头与标注
  for i in range(items.len() - 1) {
    let w = spans.at(i).at(1) - spans.at(i).at(0)
    let x0 = cursors.at(i) + spans.at(i).at(1) + gap * 0.18
    let x1 = cursors.at(i) + spans.at(i).at(1) + gap * 0.82
    // 箭头高度取左树的平均 y
    let mid-y = {
      let acc = 0.0
      for p in layouts.at(i).pos.values() { acc = acc + p.at(1) + y }
      acc / layouts.at(i).pos.len()
    }
    arrow((x0, mid-y), (x1, mid-y), t: t)
    if i < labels.len() and labels.at(i) != none {
      content(((x0 + x1) / 2, mid-y + 0.26), text(size: fsz, labels.at(i)))
    }
  }
}

/// 两棵树并排（`tree-chain` 的常用特例）。
#let tree-pair(before, before-root, after, after-root,
               arrow-label: none, gap: 0.95, dx: 0.52, dy: 0.48,
               fills: (:), r: 0.155, fs: none, x: 0.0, y: 0.0, t: theme) = {
  tree-chain(
    ((before, before-root), (after, after-root)),
    labels: (arrow-label,), gap: gap, dx: dx, dy: dy,
    fills: fills, r: r, fs: fs, x: x, y: y, t: t,
  )
}
