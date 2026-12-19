// ============================================================
// figment · graph
// 图（有向/无向、加权、DFS 边分类）的布局与渲染。
// 布局是纯函数（可返回值），渲染不返回值。
// ============================================================
#import "@preview/cetz:0.5.3": draw
#import draw: *
#import "theme.typ": theme
#import "util.typ": pair-key, trim, at-perp, edge-get
#import "prim.typ": node, edge, arrow, tag, point, poly

// ============================================================
// 布局（纯函数）
// ============================================================

/// 环形布局：n 个顶点均匀分布在一个圆上。
/// start 为第一个顶点的角度（90deg 即在正上方，顺时针排列）。
/// base 是首个顶点的编号（默认 0；题面用 1..n 时传 base: 1，键就是 "1".."n"）。
#let circle-pos(n, r: 2.0, cx: 0.0, cy: 0.0, start: 90deg, clockwise: true,
                base: 0) = {
  let pos = (:)
  for i in range(n) {
    let ang = if clockwise {
      start - i * (360deg / n)
    } else {
      start + i * (360deg / n)
    }
    pos.insert(str(i + base), (cx + r * calc.cos(ang), cy + r * calc.sin(ang)))
  }
  pos
}

/// 网格布局：cols × rows，返回 ("r,c": (x,y))
/// origin 决定第 0 行的位置："nw"（默认，第 0 行在上）或 "sw"（第 0 行在下）。
/// 算法图里 (i, j) 的原点几乎总在左下角，默认从上往下排会让每个人
/// 再写一遍 str(rows-1-r)；直接给 origin: "sw" 就不必翻。
#let grid-pos(cols, rows, dx: 1.2, dy: 1.2, cx: 0.0, cy: 0.0,
              origin: "nw") = {
  let pos = (:)
  let flip = origin in ("sw", "se")
  for r in range(rows) {
    for c in range(cols) {
      let y = if flip { cy + (r - (rows - 1) / 2) * dy }
        else { cy + ((rows - 1) / 2 - r) * dy }
      pos.insert(str(r) + "," + str(c), (cx + (c - (cols - 1) / 2) * dx, y))
    }
  }
  pos
}

/// 分层布局：给定层列表，每层内结点均匀分布
/// layers: (("A", "B"), ("C",), ("D", "E"))   →  ("A": (x,y), ...)
#let layered-pos(layers, dx: 1.5, dy: 1.2, cx: 0.0, cy: 0.0) = {
  let pos = (:)
  let n = layers.len()
  for (li, layer) in layers.enumerate() {
    let y = cy + ((n - 1) / 2 - li) * dy
    let m = layer.len()
    for (i, k) in layer.enumerate() {
      pos.insert(str(k), (cx + (i - (m - 1) / 2) * dx, y))
    }
  }
  pos
}

// ============================================================
// 渲染（不返回值）
// ============================================================

/// 画图。
/// edges: ((a, b), ...) 或 (a, b, 标注内容)
/// directed: 有向图
/// labels: 顶点名 → 显示内容（auto 用键名）
/// fills:  顶点名 → 填充
/// edge-labels: pair-key(a,b) → 标注（用 (a,b) 三元组写法时自动带上）
/// edge-class: pair-key(a,b) → "T"/"B"/"F"/"C"（DFS 边分类，自动上色并加字母）
/// weights: pair-key(a,b) → 权值
/// edge-styles: pair-key(a,b) → (paint:, thickness:, dash:, side:) 单项覆盖，
///              个别边要加粗/描灰时不必再手画一遍；`side: -1` 把边标注
///              （以及 edge-class 的字母）换到另一侧，默认 `+1` 为左法线侧。
/// label-off:   边标注离边的垂直距离（默认 0.20）。
/// trim-r:      连边两端让出结点半径的距离。
///              none = 自动用 r（与结点同半径）；0 = 不缩进（画到圆心）。
///              结点半径大于主题默认值时（小图放大、书版大结点），
///              必须显式给 r:，否则箭头头会压在圆上——见 CHANGELOG 0.4.0。
#let draw-graph(pos, edges, directed: false, labels: auto, fills: (:),
                edge-labels: (:), edge-class: (:), weights: (:),
                dashed-edges: (), edge-styles: (:), label-off: 0.20,
                r: none, trim-r: none, fs: none, t: theme) = {
  let class-color = (
    "T": t.line, "B": t.accent, "F": t.node, "C": t.gray,
  )
  // 结点半径：顶点实际画多大，连边就缩进多少
  let rr = if r == none { t.r } else { r }
  let gap = if trim-r == none { rr } else { trim-r }

  for e in edges {
    let a = e.at(0)
    let b = e.at(1)
    let inline-lab = if e.len() >= 3 { e.at(2) } else { none }
    let pa = pos.at(str(a))
    let pb = pos.at(str(b))
    let ck = pair-key(a, b)
    // 三个表都按无向查：边写成 (2,1) 时标注不会凭空消失
    let cls = edge-get(edge-class, a, b)
    let sty = edge-get(edge-styles, a, b, default: (:))
    let side = if "side" in sty { sty.side } else { 1 }
    assert(side == 1 or side == -1,
      message: "figment: edge-styles.side must be +1 or -1, got " + str(side))
    let col = if "paint" in sty { sty.paint }
      else if cls != none { class-color.at(cls, default: t.line) }
      else { t.line }
    let lw = if "thickness" in sty { sty.thickness } else { none }
    let is-dashed = if "dash" in sty { sty.dash != none }
      else { edge-get(dashed-edges, a, b, default: false) }

    // 连边两端各让出 gap，箭头不会扎进圆里、也不会压在圆环上。
    // 两端重合（自环 / 零长边）时不缩进，否则会画出反向线段。
    let dxg = pb.at(0) - pa.at(0)
    let dyg = pb.at(1) - pa.at(1)
    let leng = calc.sqrt(dxg * dxg + dyg * dyg)
    let (sa, sb) = if leng > 2 * gap and gap > 0 {
      trim(pa, pb, r: gap)
    } else {
      (pa, pb)
    }

    if directed {
      arrow(sa, sb, dashed: is-dashed, color: col, weight: lw, t: t)
    } else {
      edge(sa, sb, dashed: is-dashed, color: col, weight: lw, t: t)
    }

    // 标注：优先 edge-labels，其次内联，其次 weights
    let lab = none
    let lab-from-table = edge-get(edge-labels, a, b)
    let w-from-table = edge-get(weights, a, b)
    if lab-from-table != none { lab = lab-from-table }
    else if inline-lab != none { lab = inline-lab }
    else if w-from-table != none { lab = w-from-table }

    if lab != none or cls != none {
      let mx = (pa.at(0) + pb.at(0)) / 2
      let my = (pa.at(1) + pb.at(1)) / 2
      // 垂直方向偏移，避免压在线上
      let dxs = pb.at(0) - pa.at(0)
      let dys = pb.at(1) - pa.at(1)
      let len = calc.sqrt(dxs * dxs + dys * dys)
      let nx = side * (if len > 0.001 { -dys / len * label-off } else { 0.0 })
      let ny = side * (if len > 0.001 { dxs / len * label-off } else { label-off + 0.02 })
      if lab != none {
        // 白底压线：短边上裸字必然被线穿过
        tag((mx + nx, my + ny), lab, fs: fs, fill: white, plate: white,
          font: t.font, t: t)
      }
      if cls != none {
        content((mx - nx * 1.6, my - ny * 1.6),
          text(size: t.fs, fill: col, weight: "bold")[#cls])
      }
    }
  }

  for (k, p) in pos {
    let lab = if labels == auto { k } else { labels.at(k, default: k) }
    node(p, lab, r: r, fill: fills.at(k, default: white), fs: fs, t: t)
  }
}

/// 只画顶点不画边（用于分层补边、邻接表左半）
#let draw-vertices(pos, labels: auto, fills: (:), r: none, t: theme) = {
  for (k, p) in pos {
    let lab = if labels == auto { k } else { labels.at(k, default: k) }
    node(p, lab, r: r, fill: fills.at(k, default: white), t: t)
  }
}

/// 从结点边缘出发的弧（避免箭头扎进圆里）
/// dashed: 虚线连边——BFS/拓扑排序图用虚线表示「这条边已经走过了」，
///         这是过程图最常见的表达；早期没有这个参数，调用方只能改用
///         draw-graph(dashed-edges:)，但那又拿不到两端缩进。
/// bend:   拱起的幅度（单位与坐标一致），0 = 直线。
///         **平行边**（欧拉图里 c 与 d 之间那两条）只能靠它分开：
///         无向图不允许重边画成同一条线，而 CeTZ 没有「两点之间曲线」的图元。
///         正值向左法线方向拱（沿 a→b 看过去），负值反向。
#let draw-arc(pos, a, b, r-a: 0.28, r-b: 0.28, directed: true, label: none,
              off: (0.0, 0.0), color: none, dashed: false, weight: none,
              bend: 0.0, label-off: none, t: theme) = {
  let pa = pos.at(str(a))
  let pb = pos.at(str(b))
  let dxs = pb.at(0) - pa.at(0)
  let dys = pb.at(1) - pa.at(1)
  let len = calc.sqrt(dxs * dxs + dys * dys)
  let ux = if len > 0.001 { dxs / len } else { 1.0 }
  let uy = if len > 0.001 { dys / len } else { 0.0 }
  let sa = (pa.at(0) + ux * r-a, pa.at(1) + uy * r-a)
  let sb = (pb.at(0) - ux * r-b, pb.at(1) - uy * r-b)

  let w = if weight != none { weight } else { t.lw }
  let c = if color == none { t.line } else { color }
  let st = if dashed {
    (paint: c, thickness: w, dash: "dashed")
  } else { w + c }
  let sc = t.arrow-scale

  // 直线的中点；拱起时移到曲线顶点（= 贝塞尔的 m 控制点）
  let straight-mid = ((sa.at(0) + sb.at(0)) / 2, (sa.at(1) + sb.at(1)) / 2)
  let bent = calc.abs(bend) >= 0.001
  let ctrl = (straight-mid.at(0) - uy * bend, straight-mid.at(1) + ux * bend)
  let mid = if bent { ctrl } else { straight-mid }

  if bent {
    // 三次贝塞尔逼近以 ctrl 为控制点的二次曲线：c1 = a + 2/3(m-a)，c2 = b + 2/3(m-b)
    let c1 = (sa.at(0) + 2 / 3 * (ctrl.at(0) - sa.at(0)),
              sa.at(1) + 2 / 3 * (ctrl.at(1) - sa.at(1)))
    let c2 = (sb.at(0) + 2 / 3 * (ctrl.at(0) - sb.at(0)),
              sb.at(1) + 2 / 3 * (ctrl.at(1) - sb.at(1)))
    let mark = if directed { (end: "stealth", fill: c, scale: sc) } else { none }
    bezier(sa, sb, c1, c2, stroke: st, mark: mark)
  } else if directed {
    arrow(sa, sb, dashed: dashed, color: color, weight: weight, t: t)
  } else {
    edge(sa, sb, dashed: dashed, color: color, weight: weight, t: t)
  }

  if label != none {
    let lo = if label-off == none { off } else {
      (off.at(0) + label-off, off.at(1))
    }
    content((mid.at(0) + lo.at(0), mid.at(1) + lo.at(1)),
      text(size: t.fs, fill: t.text, weight: "medium")[#label])
  }
}

/// 一条路径：按结点序列依次连边，逐段两端缩进 r（不压圆）。
/// 算法图里「高亮 1→3→4」「最短路上色」都是它；箭头只加在最后一段。
/// path: ("1", "3", "4") 这类结点键序列；keys 会经 str() 归一，
///       所以 pos 里是 "1" 还是 1 都能对上。
#let draw-path(pos, path, color: none, width: none, dashed: false,
               arrow-end: false, trim-r: none, t: theme) = {
  let c = if color == none { t.line } else { color }
  let w = if width == none { t.lw } else { width }
  let rad = if trim-r == none { t.r } else { trim-r }
  let n = path.len()
  if n < 2 { return }
  for i in range(n - 1) {
    let a = pos.at(str(path.at(i)))
    let b = pos.at(str(path.at(i + 1)))
    let (p, q) = trim(a, b, r: rad)
    let mark = if arrow-end and i == n - 2 {
      (end: "stealth", fill: c, scale: t.arrow-scale)
    } else { none }
    if dashed {
      line(p, q, stroke: (paint: c, thickness: w, dash: "dashed"), mark: mark)
    } else {
      line(p, q, stroke: w + c, mark: mark)
    }
  }
}
