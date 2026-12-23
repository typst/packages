// ============================================================
// figment · prim
// 底层图元。⚠️ 本文件的函数调用 draw.*，因此**不能返回值**，
// 只能用于「画」；需要坐标请先用 util / tree / graph 里的纯函数算好。
//
// 用法：在 #canvas({...}) 内部调用，模块头部已 import draw: *。
// ============================================================
#import "@preview/cetz:0.5.3": draw
#import draw: *
#import "theme.typ": theme
#import "util.typ": at-perp, lerp

// 把字族塞进 text() 的参数表：text(font: none) 不合法，只有真给了才带。
// 中文图里这一条是硬需求——包内所有 text() 都不设 font 时，
// tag/badge 里的汉字会掉成豆腐块（正文的 set text 穿不进 CeTZ 的 content）。
#let text-opts(font, t) = {
  let f = if font != none { font } else { t.font }
  if f == none { (:) } else { (font: f) }
}

// ---------- 结点 ----------
/// 圆结点
/// stroke 是**线宽**，stroke-color 是描边颜色（默认主题色）。
/// 「根/重心/答案端点用另一个颜色的圈」是算法图最常见的强调手段。
#let node(pos, label, r: none, fill: white, stroke: none, stroke-color: none,
          label-fill: none, fs: none, font: none, t: theme) = {
  let rr = if r == none { t.r } else { r }
  let sw = if stroke == none { t.lw } else { stroke }
  let sc = if stroke-color == none { t.node } else { stroke-color }
  circle(pos, radius: rr, fill: fill, stroke: sw + sc)
  if label != none {
    let opts = (
      size: if fs == none { t.fs } else { fs },
      fill: if label-fill == none { t.text } else { label-fill },
      weight: "medium",
    ) + text-opts(font, t)
    content(pos, text(..opts)[#label])
  }
}

/// 结点外圈的第二道光环：重心、直径端点、答案起点这类要「再点一次」的结点。
/// gap 是光环与结点边缘的间距；只画圈不填充，所以压在别的线上也看得见。
#let halo(pos, r: none, gap: 0.08, color: none, weight: none, t: theme) = {
  let rr = if r == none { t.r } else { r }
  let c = if color == none { t.accent } else { color }
  let w = if weight == none { t.lw } else { weight }
  circle(pos, radius: rr + gap, fill: none, stroke: w + c)
}

/// 记号：实心/空心 圆点、方块、菱形（可见点、被挡点、障碍格）。
/// dot() 只给圆形，棋盘/方阵类图要方块，图上混用两种形状才分得清「已选/未选」。
#let marker(p, shape: "circle", size: 0.085, fill: none, stroke: none, t: theme) = {
  let f = if fill == none { t.line } else { fill }
  let (x, y) = (p.at(0), p.at(1))
  if shape == "square" {
    rect((x - size, y - size), (rel: (2 * size, 2 * size)), fill: f, stroke: stroke)
  } else if shape == "diamond" {
    line((x, y + size), (x + size, y), (x, y - size), (x - size, y),
      close: true, fill: f, stroke: stroke)
  } else {
    circle(p, radius: size, fill: f, stroke: stroke)
  }
}

/// 实心小点（几何图用）。
/// 名字是 point 不是 dot：dot 是 Typst 数学里的 `dot` 符号，
/// 一旦 `import *` 带进符号表，`$a dot b$` 会静默排成字母 d-o-t。
#let point(pos, r: 0.085, color: none, t: theme) = {
  circle(pos, radius: r, fill: if color == none { t.line } else { color }, stroke: none)
}

/// 方格子（左下角 + 宽高）
#let cell(pos, w, h, label: none, fill: white, stroke: none, fs: none,
          label-fill: none, font: none, t: theme) = {
  let sw = if stroke == none { t.lw } else { stroke }
  rect(pos, (rel: (w, h)), fill: fill, stroke: sw + t.node)
  if label != none {
    let opts = (
      size: if fs == none { t.fs } else { fs },
      fill: if label-fill == none { t.text } else { label-fill },
    ) + text-opts(font, t)
    content((pos.at(0) + w / 2, pos.at(1) + h / 2), text(..opts)[#label])
  }
}

// ---------- 连边 ----------
/// 有向边（实心箭头）
/// scale 是箭头相对线宽的放大倍数；none = 取 theme.arrow-scale。
/// 书版小字号（6-7pt）下 1.45 像压住圆环的黑三角，print-theme 把它降到 0.85。
#let arrow(a, b, weight: none, dashed: false, mark: "stealth",
           color: none, stroke: none, scale: none, t: theme) = {
  let w = if weight != none { weight } else if stroke != none { stroke } else { t.lw }
  let c = if color == none { t.line } else { color }
  let sc = if scale != none { scale } else { t.arrow-scale }
  let st = if dashed {
    (paint: c, thickness: w, dash: "dashed")
  } else {
    w + c
  }
  line(a, b, stroke: st, mark: (end: mark, fill: c, scale: sc))
}

/// 无向边
#let edge(a, b, weight: none, dashed: false, color: none, stroke: none, t: theme) = {
  let w = if weight != none { weight } else if stroke != none { stroke } else { t.lw }
  let c = if color == none { t.line } else { color }
  let st = if dashed {
    (paint: c, thickness: w, dash: "dashed")
  } else {
    w + c
  }
  line(a, b, stroke: st)
}

/// 折线；dashed 线；arrow-end 末端加箭头
/// 箭头样式与 arrow() 保持一致（同为 stealth + 相同缩放），
/// 早期写死的 "straight" + 0.9 会导致折线箭头明显小于直线箭头。
#let poly(..points, weight: none, color: none, dashed: false,
          arrow-end: false, stroke: none, mark: "stealth", scale: none, t: theme) = {
  let w = if weight != none { weight } else if stroke != none { stroke } else { t.lw }
  let c = if color == none { t.line } else { color }
  let sc = if scale != none { scale } else { t.arrow-scale }
  let st = if dashed {
    (paint: c, thickness: w, dash: "dashed")
  } else {
    w + c
  }
  let marks = if arrow-end { (end: mark, fill: c, scale: sc) } else { none }
  line(..points.pos(), stroke: st, mark: marks)
}

/// 正交折线连接：竖 → 横 → 竖，自动取中点拐弯（树边绕行、链表指针）
#let ortho-link(a, b, weight: none, color: none, arrow-end: true,
                dy-ratio: 50%, t: theme) = {
  let (x1, y1) = (a.at(0), a.at(1))
  let (x2, y2) = (b.at(0), b.at(1))
  if calc.abs(x1 - x2) < 0.001 {
    if arrow-end {
      arrow(a, b, weight: weight, color: color, t: t)
    } else {
      edge(a, b, weight: weight, color: color, t: t)
    }
  } else {
    let my = y1 + (y2 - y1) * (if type(dy-ratio) == ratio { dy-ratio / 100% } else { 0.5 })
    poly((x1, y1), (x1, my), (x2, my), (x2, y2),
      weight: weight, color: color, arrow-end: arrow-end, t: t)
  }
}

// ---------- 形状 ----------
/// 方框某条边的中点。
/// dir 同时接受两套命名：罗盘向 "n"/"s"/"e"/"w"，
/// 以及格子图的 up/down/left/right 简写 "u"/"d"/"l"/"r"。
/// （早期只认前者，插头 DP 传 "u"/"d" 时静默落到 else 返回中心点，
///   进而画出零长度线，在 CeTZ 里表现为除零报错。）
#let cell-mid(pos, w, h, dir) = {
  let x = pos.at(0) + w / 2
  let y = pos.at(1) + h / 2
  if dir in ("n", "u") { (x, y + h / 2) }
  else if dir in ("s", "d") { (x, y - h / 2) }
  else if dir in ("e", "r") { (x + w / 2, y) }
  else if dir in ("w", "l") { (x - w / 2, y) }
  else { (x, y) }
}

/// 椭圆（四段三次贝塞尔逼近，k = 0.5523 为标准圆弧常数）。
/// 命名为 draw-ellipse 而非 ellipse：后者是 Typst 0.13+ 的内置形状函数，
/// 转出同名符号会遮蔽它（与 content 同类问题）。
#let draw-ellipse(center, rx, ry, weight: none, color: none, dashed: false,
                 fill: none, t: theme) = {
  let w = if weight != none { weight } else { t.lw }
  let c = if color == none { t.line } else { color }
  let st = if dashed { (paint: c, thickness: w, dash: "dashed") } else { w + c }
  let (x, y) = (center.at(0), center.at(1))
  // 先铺填充：用 72 边形近似，CeTZ 的 bezier 只给单段路径，不好一键闭合填充
  if fill != none {
    let pts = range(72).map(i => {
      let a = 360deg * i / 72
      (x + rx * calc.cos(a), y + ry * calc.sin(a))
    })
    line(..pts, close: true, fill: fill, stroke: none)
  }
  let kx = rx * 0.5523
  let ky = ry * 0.5523
  let segs = (
    ((x + rx, y), (x, y + ry), (x + rx, y + ky), (x + kx, y + ry)),
    ((x, y + ry), (x - rx, y), (x - kx, y + ry), (x - rx, y + ky)),
    ((x - rx, y), (x, y - ry), (x - rx, y - ky), (x - kx, y - ry)),
    ((x, y - ry), (x + rx, y), (x + kx, y - ry), (x + rx, y - ky)),
  )
  for (p0, p1, c1, c2) in segs {
    bezier(p0, p1, c1, c2, stroke: st)
  }
}

// ---------- 文字 ----------
/// 无边框标注。
/// ⚠️ fill 是**底板**颜色（压在图线上让字看得清），不是字色；字色用 color。
/// 0.1.0 早期版本把 fill 当字色，导致 tag(fill: white) 变成白字白底，
/// 后来所有「给标注加白底」的调用都静默失效——现已纠正为底板语义。
/// 需要描边底板时给 stroke。
/// plate: 是 fill: 的别名（语义更直白：它是压在字下面的底板）。
/// 0.2.0 之前只有一个 fill:，六张图的作者都先把它当字色用错过一次。
#let tag(pos, body, anchor: "center", fs: none, fill: none, color: none,
         stroke: none, inset: 1.6pt, weight: "regular", font: none,
         plate: none, t: theme) = {
  if plate != none and fill == none { fill = plate }
  let opts = (
    size: if fs == none { t.fs } else { fs },
    fill: if color == none { t.text } else { color },
    weight: weight,
  ) + text-opts(font, t)
  let txt = text(..opts)[#body]
  let body2 = if fill == none and stroke == none {
    txt
  } else {
    // box 才能做出真正的底板：draw.content 的 fill/stroke 不起作用（实测）
    box(
      fill: fill,
      stroke: stroke,
      inset: inset,
      outset: inset * 0.5,
    )[#txt]
  }
  content(pos, anchor: anchor, body2)
}

/// 纯文字标注：没有底板，不压线。
/// 与 tag() 的分工：tag 是「盖在图线上的标注」（自带白底），
/// label-at 是「本就在空白处的字」（标题、说明行、轴标签）。
/// font 传 none 时沿用文档字体，书稿里通常传自已的正文字族。
///
/// 命名带 -at 是为了不与 Typst 内建的 `label()` 冲突：`import *`
/// 会把本包的导出全部带进作用域，旧名 `label` 会让 `#label("my-fig")`
/// 走到这里并报「missing argument: body」。
#let label-at(pos, body, fs: none, fill: none, anchor: "center",
              font: none, weight: "regular", t: theme) = {
  // text(font: none) 不合法：只有真给了字族才把 font 塞进参数表
  let opts = (
    size: if fs == none { t.fs } else { fs },
    fill: if fill == none { t.text } else { fill },
    weight: weight,
  ) + text-opts(font, t)
  content(pos, anchor: anchor, text(..opts)[#body])
}

/// 叉号：标「这条边被删掉」「这个方案不可行」。
#let cross(p, size: 0.14, weight: none, color: none, t: theme) = {
  let w = if weight == none { t.lw } else { weight }
  let c = if color == none { t.line } else { color }
  let (x, y) = (p.at(0), p.at(1))
  line((x - size, y - size), (x + size, y + size), stroke: w + c)
  line((x + size, y - size), (x - size, y + size), stroke: w + c)
}

/// 在边上打一个 ×，表示「这条边被否决 / 不入选」。
/// 最小生成树、Dijkstra、最大流的过程图都用它：某条候选边因为会成环、
/// 或不通向未访问结点而被跳过。
///
/// 自己算位置很容易压住权重数字：边中点既是权重标注的默认位置，也是 × 的
/// 自然位置，两者必然重叠。这里把 × 放在边上 t 处、权重放在 label-t 处，
/// 权重还沿左法线让开 label-k，所以 × 与数字互不相压。
///
/// at 是边参数 [0,1] 上的位置；配合 edge-label(at-t:) 错开即可。
///
/// 旧名 `strike` 与 Typst 内建的删除线函数 `strike[…]` 同名，
/// `import *` 后会把内建函数遮住；因此导出名改为 `strike-edge`。
#let strike-edge(a, b, at: 0.32, size: 0.055, weight: none, color: none, t: theme) = {
  let p = lerp(a, b, at)
  cross(p, size: size, weight: weight, color: color, t: t)
}

/// 结点旁的小徽标（层序编号、访问次序）
/// 结点旁的小徽标（层序编号、访问次序）。
/// dir 支持 "n"/"s"/"e"/"w" 四正方向与 "ne"/"nw"/"se"/"sw" 四斜角。
/// anchor 取「背离结点」的那一侧，这样文字不会压在圆上。
#let badge(pos, body, dir: "ne", gap: 0.42, fs: none, fill: none, t: theme) = {
  let dx = if dir.contains("e") { gap } else if dir.contains("w") { -gap } else { 0.0 }
  let dy = if dir.contains("n") { gap } else if dir.contains("s") { -gap } else { 0.0 }
  // anchor 取反：徽标在结点东侧时，用它的西边对齐该点
  let ax = if dir.contains("e") { "west" } else if dir.contains("w") { "east" } else { "center" }
  let ay = if dir.contains("n") { "south" } else if dir.contains("s") { "north" } else { "horizon" }
  let anchor = if ax == "center" and ay == "horizon" { "center" } else if ax == "center" { ay } else if ay == "horizon" { ax } else { ay + "-" + ax }
  content((pos.at(0) + dx, pos.at(1) + dy), anchor: anchor, text(..(
    size: if fs == none { t.fs-sm } else { fs },
    fill: if fill == none { t.gray } else { fill },
  ) + text-opts(none, t))[#body])
}

/// 边标注：给 k 时按「沿左法线让开 k」定位（k>0 在 a→b 左侧），
/// 给 off 时按直角坐标偏移。两者同给时 k 优先。
/// 这是画带权图最常用的一次定位：手算 dx/len 的那套三角推导见 util.at-perp。
/// 边上的标注。两种定位方式，二选一：
///   k:    沿左法线让开 k（推荐；at-t 决定落在边的哪一段）
///   off:  相对边中点的直角偏移（早期写法，保留兼容）
/// 注意 k 与 at-t 是**正交**的两件事：at-t 沿着边移动，k 垂直边移动。
/// 只给 at-t 不给 k，标注仍贴在边线上，会被线穿过。
#let edge-label(a, b, body, off: (0.0, 0.0), k: none, at-t: 0.5,
                fs: none, fill: none, color: none, weight: "medium",
                anchor: "center", font: none, t: theme) = {
  let p = if k != none {
    at-perp(a, b, k, t: at-t)
  } else {
    let m = lerp(a, b, at-t)
    (m.at(0) + off.at(0), m.at(1) + off.at(1))
  }
  tag(p, body, anchor: anchor, fs: fs, fill: fill, color: color,
    weight: weight, font: font, t: t)
}

/// 一条边两侧各一个标注（流量/容量 + 残余容量、上下界、权值与编号）。
///
/// 手写两次 `edge-label(k: +d)` / `edge-label(k: -d)` 时，两个 d 极易写成
/// 不等的数（0.20 与 0.22），两行字于是不对称地贴在边两侧；而且两个 d
/// 都要跟着字号、边方向反复试。这里只给一个 `k`，两侧自动对称。
///
/// ```typst
/// edge-label-pair(a, b, text(underline("3/5")), text(style: "italic")[2],
///   k: 0.22, at-t: 0.5)
/// ```
#let edge-label-pair(a, b, left, right, k: 0.20, at-t: 0.5,
                     fs: none, weight: "medium", font: none, t: theme) = {
  edge-label(a, b, left, k: k, at-t: at-t, fs: fs, weight: weight,
    font: font, t: t)
  edge-label(a, b, right, k: -k, at-t: at-t, fs: fs, weight: weight,
    font: font, t: t)
}

// ---------- 结构块 ----------
/// 三角形子树块（表示省略的子树，标注高度/规模）
#let subtree(pos, label, w: 0.52, h: 0.46, dashed: false,
             fill: none, t: theme) = {
  let (x, y) = (pos.at(0), pos.at(1))
  let f = if fill == none { t.fill } else { fill }
  let st = if dashed {
    (paint: t.node, thickness: t.lw, dash: "dashed")
  } else {
    t.lw + t.node
  }
  line((x - w / 2, y), (x + w / 2, y), (x, y + h), close: true, fill: f, stroke: st)
  if label != none {
    content((x, y + h * 0.28), text(..((size: t.fs-sm, fill: t.text) + text-opts(none, t)))[#label])
  }
}

/// 区间 / 子树范围标注（横线 + 两端短竖 + 居中标签）。
/// 端刺用普通短线画，不用箭头符号：`mark: "straight"` 在 0.9pt 下会看成箭头。
/// dir 决定括号挂在链的哪一侧："up"（默认，端刺向上、标签在上）或 "down"。
#let brace(a, b, above: 0.22, label: none, fs: none, color: none,
           dir: "up", label-gap: 0.10, t: theme) = {
  let c = if color == none { t.gray } else { color }
  let sgn = if dir == "down" { -1.0 } else { 1.0 }
  let (x1, y1) = (a.at(0), a.at(1))
  let (x2, y2) = (b.at(0), b.at(1))
  line((x1, y1), (x1, y1 + sgn * above), stroke: t.lw-thin + c)
  line((x1, y1), (x2, y2), stroke: t.lw-thin + c)
  line((x2, y2), (x2, y2 + sgn * above), stroke: t.lw-thin + c)
  if label != none {
    content(((x1 + x2) / 2, (y1 + y2) / 2 + sgn * (above + label-gap)),
      text(size: if fs == none { t.fs-sm } else { fs }, fill: c)[#label])
  }
}

/// 标量版括号：只要给两端的 x 和所在高度，比 brace() 少掉「点 vs 圆心」的坑。
#let bracket(x1, x2, y, above: 0.22, label: none, fs: none, color: none,
             dir: "up", t: theme) = {
  brace((x1, y), (x2, y), above: above, label: label, fs: fs, color: color,
    dir: dir, t: t)
}

/// 旋转变换弧线（AVL/Splay 旋转示意）
#let rotate-arc(center, radius: 0.7, from: 200deg, to: 340deg,
                weight: none, color: none, label: none, label-pos: none, t: theme) = {
  let c = if color == none { t.line } else { color }
  let w = if weight == none { t.lw * 1.4 } else { weight }
  let pts = ()
  let steps = 24
  for i in range(steps + 1) {
    let a = from + (to - from) * (i / steps)
    pts.push((center.at(0) + radius * calc.cos(a),
              center.at(1) + radius * calc.sin(a)))
  }
  line(..pts, stroke: w + c, mark: (end: "stealth", fill: c, scale: t.arrow-scale * 0.76))
  if label != none {
    let lp = if label-pos == none {
      (center.at(0), center.at(1) + radius + 0.22)
    } else { label-pos }
    tag(lp, label, weight: "medium", t: t)
  }
}

/// 阶段间的大箭头（过程图用）
#let stage-arrow(from, to, label: none, weight: none, color: none, t: theme) = {
  let c = if color == none { t.line } else { color }
  let w = if weight == none { t.lw * 2.2 } else { weight }
  line(from, to, stroke: w + c, mark: (end: "stealth", fill: c, scale: t.arrow-scale * 0.83))
  if label != none {
    tag(((from.at(0) + to.at(0)) / 2, (from.at(1) + to.at(1)) / 2 + 0.30),
      label, weight: "medium", t: t)
  }
}

// ---------- 直绘 ----------
// 不转出 line/rect/circle/content/bezier：它们与 Typst 内置名同名，
// 一旦 `import *` 就会把内置的 content **类型值**遮蔽成函数
// （`type(x) == content` 从此恒为 false）。调用请写 `draw.line(...)`，
// 包已把 `draw` 一并导出。

/// 两个格子之间的推导弧（从 a 格下方绕到 b 格）。
///
/// 递推式的示意图几乎都靠它：Min[i] 由 Min[i-1] 推出、f[i] 由 f[i-w] 推出……
/// 画法是「向下拱一个半圆 + 末端箭头」，手写要算 bezier 的两个控制点，
/// 而且弧高、箭头位置都随格宽变化 —— 每张图重算一遍。
///
/// `from-i` / `to-i` 是格子序号，`left` 是第一个格子的左边界，`cw` 格宽，
/// `base` 是格子底边（弧从这里往下拱）。
///
/// ```typst
/// #draw-bezier-arc(left: 1.0, cw: 0.34, base: 0.0, from-i: 0, to-i: 1)
/// ```
#let draw-bezier-arc(left, cw, base, from-i, to-i, drop: 0.30,
                     stroke: none, t: theme) = {
  let st = if stroke == none { t.lw + t.gray } else { stroke }
  // 弧从起点格中心下方出来，落到终点格中心下方
  let a = (left + (from-i + 0.5) * cw, base - 0.02)
  let b = (left + (to-i + 0.5) * cw, base - 0.02)
  // 控制点压在同一高度：弧度只由 drop 决定
  let c1 = (a.at(0) + (b.at(0) - a.at(0)) * 0.12, base - drop)
  let c2 = (a.at(0) + (b.at(0) - a.at(0)) * 0.88, base - drop)
  bezier(a, b, c1, c2, stroke: st, mark: (end: "stealth", scale: 0.55))
}

/// 直角标记：在 corner 处画一个小方框，表示 angle-to-1 与 angle-to-2 垂直。
///
/// 几何图里到处都是直角：点到直线的垂足、对称点的中垂足、投影的落点。
/// 手写要算两条边的单位向量、再各自平移一个边长 —— 这段代码在本书图里
/// 已经重写过三次（点积投影、点到直线投影、对称点），每次都算错一次方向。
///
/// `size` 是小方框的边长；`two` 是方框开口的方向（朝向哪两条边之间）。
///
/// ```typst
/// #right-angle(foot, p, line-end, size: 0.10)
/// ```
#let right-angle(corner, one, two, size: 0.10, weight: none, color: none,
                 t: theme) = {
  let w = if weight == none { t.lw-thin } else { weight }
  let c = if color == none { t.line } else { color }
  let unit(p) = {
    let dx = p.at(0) - corner.at(0)
    let dy = p.at(1) - corner.at(1)
    let len = calc.sqrt(dx * dx + dy * dy)
    (dx / len, dy / len)
  }
  let (u1x, u1y) = unit(one)
  let (u2x, u2y) = unit(two)
  let a = (corner.at(0) + u1x * size, corner.at(1) + u1y * size)
  let b = (a.at(0) + u2x * size, a.at(1) + u2y * size)
  let d = (corner.at(0) + u2x * size, corner.at(1) + u2y * size)
  // 两笔，不闭合：方框的第四边由两条原始线充当。
  // 必须写 draw.line —— 本文件 import draw: *，裸 line 会被 CeTZ 的版本遮蔽。
  draw.line(a, b, stroke: w + c)
  draw.line(b, d, stroke: w + c)
}

// ---------- 通用图例 ----------
// draw-legend() 只画曲线项（一条线 + 一段文字）；书里的图例常常是
// 「色块 + 文字」「线段 + 文字」「实心点 + 文字」混排。swatch 构造器
// 只返回描述字典（纯函数），由 legend() 统一排版和绘制。

/// 色块 swatch：填色方块（可带描边）。`w` / `h` 单位与坐标一致。
#let cell-swatch(fill: none, stroke: none, w: 0.28, h: 0.18,
                 radius: 0.0) = (
  kind: "cell", fill: fill, stroke: stroke, w: w, h: h, radius: radius,
)

/// `cell-swatch` 的别名，语义更泛化（不一定是格子）。
#let box-swatch(fill: none, stroke: none, w: 0.28, h: 0.18,
                radius: 0.0) = cell-swatch(fill: fill, stroke: stroke,
  w: w, h: h, radius: radius)

/// 线段 swatch：图例中的「线」通常用颜色区分曲线 / 路径。
#let line-swatch(color: none, length: 0.34, weight: none,
                 dashed: false) = (
  kind: "line", color: color, length: length, weight: weight, dashed: dashed,
)

/// 实心点 swatch：圆点 / 方块 / 菱形，对应 marker() 的三种形状。
#let dot-swatch(color: none, size: 0.08, shape: "circle",
                stroke: none) = (
  kind: "dot", color: color, size: size, shape: shape, stroke: stroke,
)

/// 通用图例（白底可选、无边框）。`pos` 是第一行 swatch 的左侧中点，
/// 后续行向下排。
///
/// `items` 的每一项是 `(swatch: …, label: …)`，其中 swatch 来自
/// `cell-swatch` / `line-swatch` / `dot-swatch`；label 可以是任意内容。
///
/// ```typst
/// #canvas({
///   legend((0.2, 2.0), (
///     (swatch: cell-swatch(fill: theme.fill, stroke: theme.lw-thin + theme.node),
///      label: [看得见]),
///     (swatch: line-swatch(color: theme.accent, dashed: true),
///      label: [对角线]),
///     (swatch: dot-swatch(color: theme.line),
///      label: [可见格]),
///   ))
/// })
/// ```
///
/// `frame: true` 会画一块白底遮线；底板宽度缺省按常见短标签估算，
/// 需要精确宽度时给 `frame-w:`。
#let legend(pos, items, row-h: 0.30, gap: 0.12, swatch-w: 0.34,
            fs: none, font: none, t: theme,
            frame: false, frame-fill: white, frame-stroke: none,
            frame-pad: 0.12, frame-w: none) = {
  let fsz = if fs == none { t.fs-sm } else { fs }
  let opts = (size: fsz, fill: t.text) + text-opts(font, t)
  let content-w = if frame-w == none { swatch-w + gap + 1.6 } else { frame-w }
  let n = items.len()
  if n > 0 and frame {
    let half = 0.11
    let bottom = pos.at(1) - (n - 1) * row-h - half - frame-pad
    let h = (n - 1) * row-h + 2 * (half + frame-pad)
    let st = if frame-stroke == none { t.lw-thin + t.node } else { frame-stroke }
    rect((pos.at(0) - frame-pad, bottom),
      (rel: (content-w + 2 * frame-pad, h)),
      fill: frame-fill, stroke: st, radius: 0.04)
  }
  for (i, it) in items.enumerate() {
    let y = pos.at(1) - i * row-h
    let x = pos.at(0)
    let sw = if type(it) == dictionary {
      it.at("swatch", default: none)
    } else { none }
    let lab = if type(it) == dictionary {
      it.at("label", default: none)
    } else { none }
    if sw != none {
      let kind = sw.at("kind", default: "line")
      if kind in ("cell", "box") {
        let w = sw.at("w", default: 0.28)
        let h = sw.at("h", default: 0.18)
        let st = sw.at("stroke", default: none)
        rect((x, y - h / 2), (rel: (w, h)),
          fill: sw.at("fill", default: white),
          stroke: if st == none { t.lw-thin + t.node } else { st },
          radius: sw.at("radius", default: 0.0))
      } else if kind == "dot" {
        let c = sw.at("color", default: none)
        marker((x + swatch-w / 2, y),
          shape: sw.at("shape", default: "circle"),
          size: sw.at("size", default: 0.08),
          fill: if c == none { t.line } else { c },
          stroke: sw.at("stroke", default: none), t: t)
      } else {
        let c = sw.at("color", default: none)
        let col = if c == none { t.line } else { c }
        let wt = sw.at("weight", default: none)
        let wgt = if wt == none { t.lw } else { wt }
        let dashed = sw.at("dashed", default: false)
        let st = if dashed {
          (paint: col, thickness: wgt, dash: "dashed")
        } else { wgt + col }
        line((x, y), (x + sw.at("length", default: 0.34), y), stroke: st)
      }
    }
    if lab != none {
      content((x + swatch-w + gap, y), anchor: "west", text(..opts)[#lab])
    }
  }
}
