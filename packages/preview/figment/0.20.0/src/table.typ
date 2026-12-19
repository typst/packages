// ============================================================
// figment · table
// 二维格子表：邻域图、棋盘、DP 表、单纯形表。
// 布局纯函数可返回值，渲染不返回值。
// ============================================================
#import "@preview/cetz:0.5.3": draw
#import draw: *
#import "theme.typ": theme
#import "util.typ": as-indices
#import "prim.typ": cell, tag, arrow, marker, cross, _topt

// ---------- 纯算术 ----------

/// 格子表位置：返回 ("r,c": 左下角坐标) 与格宽高
#let grid-cells(rows, cols, x: 0.0, y: 0.0, cw: none, ch: none, t: theme) = {
  let w = if cw == none { t.cw } else { cw }
  let h = if ch == none { t.ch } else { ch }
  let cells = (:)
  let centers = (:)
  for r in range(rows) {
    for c in range(cols) {
      let k = str(r) + "," + str(c)
      cells.insert(k, (x + c * w, y + (rows - 1 - r) * h))
      centers.insert(k, (x + c * w + w / 2, y + (rows - 1 - r) * h + h / 2))
    }
  }
  (cells: cells, centers: centers, w: w, h: h,
   total-w: cols * w, total-h: rows * h)
}

/// 用字符串行描述的格子地图 → 每格该填什么色（以及可选的标记）。
///
/// 迷宫、棋盘、状态网格这类图，用「字符串行」表达比逐个写坐标可靠得多：
/// 改一格只改一个字符，行列位置天然对齐；手写坐标时错一格肉眼很难发现。
/// 而按字符查颜色又要写一遍 `rows.enumerate()` 的嵌套循环 —— 每张图重复一次。
///
/// ```typst
/// #let map = (".....", "..#..", "..o..")
/// #let spec = cell-map(map, "#": rgb("#4b5159"), "o": rgb("#cdd0d6"))
/// // spec: ((row: 2, col: 2, ch: "o", fill: ..), ...)，按绘制顺序给出
/// ```
///
/// `colors` 的值可以是颜色（只填底色），也可以是字典：
///
/// ```typst
/// #let colors = (
///   "o": (fill: theme.fill, mark: "dot"),   // 填底色 + 格心实心点
///   "#": (fill: theme.gray),                // 只填底色
/// )
/// ```
///
/// 返回数组，元素含 row（自上而下、0 基）、col、ch、fill、mark、
/// mark-color、mark-size、mark-shape。未在 `colors` 里登记的字符视为空格，不产出。
/// 地图各行长度必须一致：少一个字符就少画一格，而图上很难看出来。
#let cell-map(map, colors) = {
  assert(map.len() > 0, message: "figment: cell map has no rows")
  let width = map.at(0).len()
  for (r, row) in map.enumerate() {
    assert(type(row) == str,
      message: "figment: cell map row " + str(r) + " is not a string")
    assert(row.len() == width,
      message: "figment: cell map row " + str(r) + " has " + str(row.len())
        + " chars, expected " + str(width))
  }
  let out = ()
  for (r, row) in map.enumerate() {
    for c in range(row.len()) {
      let ch = row.at(c)
      if ch in colors {
        let spec = colors.at(ch)
        let fill = spec
        let mark = none
        let mark-color = none
        let mark-size = none
        let mark-shape = none
        if type(spec) == dictionary {
          fill = spec.at("fill", default: none)
          mark = spec.at("mark", default: none)
          mark-color = spec.at("mark-color", default: none)
          mark-size = spec.at("mark-size", default: none)
          mark-shape = spec.at("mark-shape", default: none)
        }
        out.push((row: r, col: c, ch: ch, fill: fill, mark: mark,
          mark-color: mark-color, mark-size: mark-size,
          mark-shape: mark-shape))
      }
    }
  }
  out
}

/// 画格子里的标记：`mark` 可以是 "dot"/"circle"（实心点）、"square"、
/// "diamond"、"cross"/"x"，也可以是任意内容（如 `[√]`）。
#let _draw-cell-mark(center, mark, color, size, shape, t: theme) = {
  let c = if color == none { t.line } else { color }
  let s = if size == none { 0.085 } else { size }
  let sh = if shape == none {
    if mark in ("square", "box") { "square" }
    else if mark == "diamond" { "diamond" }
    else { "circle" }
  } else { shape }
  if mark == true or mark in ("dot", "circle", "disc", "point") {
    marker(center, shape: sh, size: s, fill: c, t: t)
  } else if mark in ("square", "box") {
    marker(center, shape: "square", size: s, fill: c, t: t)
  } else if mark == "diamond" {
    marker(center, shape: "diamond", size: s, fill: c, t: t)
  } else if mark in ("cross", "x", "×") {
    cross(center, size: s * 1.6, color: c, t: t)
  } else if type(mark) == str {
    content(center, text(size: t.fs, fill: t.text)[#mark])
  } else {
    content(center, mark)
  }
}

/// 在网格四周画行列编号。`row-ys` / `col-xs` 是行中心与列中心的坐标；
/// `left/right/top/bottom` 是网格的四条边。标签用词与 draw-matrix 一致。
#let _draw-axis-labels(row-ys, col-xs, left, right, top, bottom,
                       row-labels: (), col-labels: (),
                       row-label-side: "left", col-label-side: "top",
                       fs: 7pt, color: black, gap: 0.14, font: none, t: theme) = {
  let opts = (size: fs, fill: color) + _topt(font, t)
  for (r, y) in row-ys.enumerate() {
    if r >= row-labels.len() { break }
    let lab = row-labels.at(r)
    if lab != none {
      if row-label-side == "right" {
        content((right + gap, y), anchor: "west", text(..opts)[#lab])
      } else {
        content((left - gap, y), anchor: "east", text(..opts)[#lab])
      }
    }
  }
  for (c, x) in col-xs.enumerate() {
    if c >= col-labels.len() { break }
    let lab = col-labels.at(c)
    if lab != none {
      if col-label-side == "top" {
        content((x, top + gap), anchor: "south", text(..opts)[#lab])
      } else {
        content((x, bottom - gap), anchor: "north", text(..opts)[#lab])
      }
    }
  }
}

/// 画格子地图。map 是字符串行数组，colors 是字符 → 填充色（或
/// `(fill: …, mark: "dot")` 字典）的字典。
/// 空格（未登记的字符）不填色，只保留网格线。
///
/// `cw` 缺省取 `theme.cw`，与 `draw-grid` 一致；`ch` 缺省与 `cw` 相同
/// （保持方格）。要叠点标记又需要格心时，直接用 `grid-cells(..., cw: cw)`
/// 配合同一个 cw，或先 `cell-map()` 再 `draw-cell-map()`——后者现在也能
/// 直接画 `mark: "dot"`，不必再把地图遍历一遍。
///
/// `row-labels` 画在左侧（或 `row-label-side: "right"`），`col-labels`
/// 画在上方（或 `col-label-side: "bottom"`）；编号同样计入 canvas 的包围盒。
#let draw-cell-map(map, colors, cw: none, ch: none, x: 0.0, y: 0.0,
                   line-color: rgb("#b4b9c1"), grid: true,
                   row-labels: (), col-labels: (),
                   row-label-side: "left", col-label-side: "top",
                   label-fs: none, label-color: none, label-gap: 0.14,
                   font: none, mark-size: none, mark-color: none,
                   t: theme) = {
  // 先校验并解析地图，短行等错误在任何绘制发生前就报出来。
  let spec = cell-map(map, colors)
  let rl = if row-labels == none { () } else { row-labels }
  let cl = if col-labels == none { () } else { col-labels }
  let w = if cw == none { t.cw } else { cw }
  let h = if ch == none { w } else { ch }
  let rows = map.len()
  let cols = map.at(0).len()
  let cells = grid-cells(rows, cols, x: x, y: y, cw: w, ch: h, t: t)
  for c in spec {
    let k = str(c.row) + "," + str(c.col)
    let p = cells.cells.at(k)
    if c.fill != none {
      draw.rect(p, (p.at(0) + w, p.at(1) + h), fill: c.fill, stroke: none)
    }
  }
  if grid {
    for i in range(cols + 1) {
      draw.line((x + i * w, y), (x + i * w, y + rows * h),
        stroke: t.lw-thin + line-color)
    }
    for j in range(rows + 1) {
      draw.line((x, y + j * h), (x + cols * w, y + j * h),
        stroke: t.lw-thin + line-color)
    }
  }
  // 标记画在网格线之上，避免被线条压住。
  for c in spec {
    if c.mark != none {
      let k = str(c.row) + "," + str(c.col)
      let center = cells.centers.at(k)
      let mc = if c.mark-color != none { c.mark-color } else { mark-color }
      let ms = if c.mark-size != none { c.mark-size } else { mark-size }
      _draw-cell-mark(center, c.mark, mc, ms, c.mark-shape, t: t)
    }
  }
  let fsz = if label-fs == none { t.fs-sm } else { label-fs }
  let lc = if label-color == none { t.text } else { label-color }
  _draw-axis-labels(
    range(rows).map(r => y + (rows - 1 - r) * h + h / 2),
    range(cols).map(c => x + (c + 0.5) * w),
    x, x + cols * w, y + rows * h, y,
    row-labels: rl, col-labels: cl,
    row-label-side: row-label-side, col-label-side: col-label-side,
    fs: fsz, color: lc, gap: label-gap, font: font, t: t,
  )
}

// ---------- 渲染 ----------

/// 二维格子表。
/// rows: 二维数组，none 表示空格（仍画框）
/// highlight: 高亮格坐标数组，元素为 (行, 列)；也支持 "r,c" 字符串
/// header: 表头行（第一行样式加粗 + 浅底）
/// marks: ("r,c": 内容) 在格内加额外标记
/// value-fs: 格内字号
#let draw-grid(pos, rows, cw: none, ch: none, highlight: (),
               header: false, header-fill: none, hl-fill: none,
               marks: (:), stroke: none, fill: white, widths: none,
               value-fs: none,
               row-labels: (), col-labels: (),
               row-label-side: "left", col-label-side: "top",
               label-fs: none, label-color: none, label-gap: 0.14,
               font: none, t: theme) = {
  // pos 既接受 (x, y)，也接受 grid-cells() 的返回值 —— 名字对称的两个函数
  // 早期接不上，直接把字典喂进来会在 pos.at(0) 上炸出「expected string」。
  // (x, y) 是**整张表**的左下角；grid-cells 的 "0,0" 则是首行（最上面一行）
  // 的左下角。这里统一折算成「首行左下角」再画，否则喂字典时整张表会
  // 比指定 y 高出 (rows-1)·ch，和它自己的 centers 对不上。
  let w = if cw != none { cw }
    else if type(pos) == dictionary and "w" in pos { pos.w }
    else { t.cw }
  let h = if ch != none { ch }
    else if type(pos) == dictionary and "h" in pos { pos.h }
    else { t.ch }
  let nrows = rows.len()
  let origin = if type(pos) == dictionary {
    pos.cells.at("0,0")
  } else {
    (pos.at(0), pos.at(1) + (nrows - 1) * h)
  }
  // widths 给的是各列宽度；不给就按 cw 等宽。列宽不等时（权重表、频率表）
  // 只能手写 rect 的历史到此为止。
  let col-x = (c) => if widths == none { c * w } else { widths.slice(0, c).sum() }
  let sw = if stroke == none { t.lw } else { stroke }
  let fsz = if value-fs == none { t.fs } else { value-fs }
  let hf = if header-fill == none { t.fill2 } else { header-fill }
  let hlf = if hl-fill == none { t.fill } else { hl-fill }

  // 行里可能直接放内容块（表头写成 table.header 那样的单元格），
  // 这时没有 .len()，按 1 列算，不让整个函数炸掉
  let width-of(r) = if type(r) == array { r.len() } else { 1 }
  let ncols = if nrows > 0 { calc.max(..rows.map(width-of)) } else { 0 }

  // 归一化高亮坐标为字符串键
  let hlkeys = ()
  for h in highlight {
    if type(h) == str { hlkeys.push(h) }
    else if type(h) == array and h.len() >= 2 { hlkeys.push(str(h.at(0)) + "," + str(h.at(1))) }
  }

  for (r, row) in rows.enumerate() {
    for c in range(ncols) {
      let k = str(r) + "," + str(c)
      let x = origin.at(0) + col-x(c)
      let y = origin.at(1) - r * h
      let f = if k in hlkeys { hlf }
        else if header and r == 0 { hf }
        else { fill }
      let cw-actual = if widths == none { w } else { widths.at(c) }
      rect((x, y), (rel: (cw-actual, h)), fill: f, stroke: sw + t.node)
      let v = if type(row) == array and c < row.len() { row.at(c) } else { none }
      if v != none {
        content((x + cw-actual / 2, y + h / 2),
          text(size: fsz, fill: t.text,
            weight: if header and r == 0 { "bold" } else { "regular" })[#v])
      }
      if k in marks {
        content((x + cw-actual / 2, y + h / 2), text(size: fsz, fill: t.accent)[#marks.at(k)])
      }
    }
  }

  // 格子外面的一圈编号：行列中心已经由 origin / widths 决定，不必手算坐标。
  let rl = if row-labels == none { () } else { row-labels }
  let cl = if col-labels == none { () } else { col-labels }
  if rl.len() > 0 or cl.len() > 0 {
    let total-w = if widths == none {
      ncols * w
    } else {
      widths.slice(0, calc.min(ncols, widths.len())).sum()
    }
    let fsz2 = if label-fs == none { t.fs-sm } else { label-fs }
    let lc = if label-color == none { t.text } else { label-color }
    _draw-axis-labels(
      range(nrows).map(r => origin.at(1) - r * h + h / 2),
      range(ncols).map(c => origin.at(0) + col-x(c)
        + (if widths == none { w } else { widths.at(c) }) / 2),
      origin.at(0), origin.at(0) + total-w,
      origin.at(1) + h, origin.at(1) - (nrows - 1) * h,
      row-labels: rl, col-labels: cl,
      row-label-side: row-label-side, col-label-side: col-label-side,
      fs: fsz2, color: lc, gap: label-gap, font: font, t: t,
    )
  }
}

/// 邻域图：中心格 + 若干方向箭头（四邻域 / 八邻域）
/// dirs: 方向列表，如 ((1,0), (-1,0), (0,1), (0,-1))
#let draw-neighborhood(pos, dirs, s: 1.0, center-fill: white,
                       neighbor-fill: none, arrow-len: 0.98, t: theme) = {
  let nf = if neighbor-fill == none { t.fill } else { neighbor-fill }
  // 先画邻格
  for d in dirs {
    let (dr, dc) = (d.at(0), d.at(1))
    rect((pos.at(0) + dc * s, pos.at(1) + dr * s), (rel: (s, s)),
      fill: nf, stroke: t.lw + t.node)
  }
  // 中心格
  rect(pos, (rel: (s, s)), fill: center-fill, stroke: t.lw + t.node)
  // 箭头
  let c = (pos.at(0) + s / 2, pos.at(1) + s / 2)
  for d in dirs {
    let (dr, dc) = (d.at(0), d.at(1))
    let diag = dr != 0 and dc != 0
    let len = if diag { s * 0.72 } else { s * arrow-len }
    let mag = calc.sqrt(dr * dr + dc * dc)
    let ux = dc / mag
    let uy = dr / mag
    arrow(c, (c.at(0) + ux * len, c.at(1) + uy * len),
      weight: t.lw * 1.1, t: t)
  }
}

/// 棋盘状态行：一格一态，可放图标（用内容块传入）
/// states: 每格内容，none 为空格
#let draw-board-row(pos, states, cw: 1.38, ch: 1.30, highlight: (),
                    hl-fill: none, t: theme) = {
  let hlf = if hl-fill == none { t.fill } else { hl-fill }
  for (i, v) in states.enumerate() {
    let x = pos.at(0) + i * cw
    let f = if i in highlight { hlf } else { white }
    rect((x, pos.at(1)), (rel: (cw, ch)), fill: f,
      stroke: (t.lw * 1.2) + t.node)
    if v != none {
      content((x + cw / 2, pos.at(1) + ch / 2), v)
    }
  }
}
