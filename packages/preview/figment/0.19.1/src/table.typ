// ============================================================
// figment · table
// 二维格子表：邻域图、棋盘、DP 表、单纯形表。
// 布局纯函数可返回值，渲染不返回值。
// ============================================================
#import "@preview/cetz:0.5.3": draw
#import draw: *
#import "theme.typ": theme
#import "util.typ": as-indices
#import "prim.typ": cell, tag, arrow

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

/// 用字符串行描述的格子地图 → 每格该填什么色。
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
/// 返回数组，元素含 row（自上而下、0 基）、col、ch、fill。
/// 未在 `colors` 里登记的字符视为空格，不产出。
#let cell-map(map, colors) = {
  let out = ()
  for (r, row) in map.enumerate() {
    for c in range(row.len()) {
      let ch = row.at(c)
      if ch in colors {
        out.push((row: r, col: c, ch: ch, fill: colors.at(ch)))
      }
    }
  }
  out
}

/// 画格子地图。map 是字符串行数组，colors 是字符 → 填充色的字典。
/// 空格（未登记的字符）不填色，只保留网格线。
#let draw-cell-map(map, colors, cw: 0.34, ch: none, x: 0.0, y: 0.0,
                   line-color: rgb("#b4b9c1"), grid: true, t: theme) = {
  let h = if ch == none { cw } else { ch }
  let rows = map.len()
  let cols = map.at(0).len()
  let cells = grid-cells(rows, cols, x: x, y: y, cw: cw, ch: h, t: t)
  for c in cell-map(map, colors) {
    let k = str(c.row) + "," + str(c.col)
    let p = cells.cells.at(k)
    draw.rect(p, (p.at(0) + cw, p.at(1) + h), fill: c.fill, stroke: none)
  }
  if grid {
    for i in range(cols + 1) {
      draw.line((x + i * cw, y), (x + i * cw, y + rows * h),
        stroke: t.lw-thin + line-color)
    }
    for j in range(rows + 1) {
      draw.line((x, y + j * h), (x + cols * cw, y + j * h),
        stroke: t.lw-thin + line-color)
    }
  }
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
               value-fs: none, t: theme) = {
  // pos 既接受 (x, y)，也接受 grid-cells() 的返回值 —— 名字对称的两个函数
  // 早期接不上，直接把字典喂进来会在 pos.at(0) 上炸出「expected string」。
  let origin = if type(pos) == dictionary {
    if type(cw) == none and "w" in pos { cw = pos.w }
    if type(ch) == none and "h" in pos { ch = pos.h }
    pos.cells.at("0,0")
  } else { pos }
  let w = if cw == none { t.cw } else { cw }
  let h = if ch == none { t.ch } else { ch }
  // widths 给的是各列宽度；不给就按 cw 等宽。列宽不等时（权重表、频率表）
  // 只能手写 rect 的历史到此为止。
  let col-x = (c) => if widths == none { c * w } else { widths.slice(0, c).sum() }
  let sw = if stroke == none { t.lw } else { stroke }
  let fsz = if value-fs == none { t.fs } else { value-fs }
  let hf = if header-fill == none { t.fill2 } else { header-fill }
  let hlf = if hl-fill == none { t.fill } else { hl-fill }

  let nrows = rows.len()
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
      let y = origin.at(1) + (nrows - 1 - r) * h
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
