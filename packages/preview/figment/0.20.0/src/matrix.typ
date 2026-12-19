// ============================================================
// figment · matrix
// 带轴标签的表：DP 表、LCS 表、倍增表、字符串对齐表。
//
// 和 table.typ 的分工：
//   table.typ  —— 格子地图（迷宫、棋盘），字符表示内容
//   matrix.typ —— 行列都带标签的数值表，标签在格外的轴线上
//
// 布局纯函数返回值，渲染不返回值。
// ============================================================
#import "@preview/cetz:0.5.3": draw
#import draw: *
#import "theme.typ": theme
#import "prim.typ": arrow, tag

// ---------- 纯算术 ----------

/// 算出表格的格坐标。第 0 行在最上面。
///
/// `gap` 是行与行之间的**空白**。默认 0 是紧贴的普通表格；
/// 需要往行间画东西（比如倍增表的拼接斜线）时给它留出空隙，
/// 否则斜线必然穿过其中一行。
///
/// 返回字典：
/// - `corner`：`"r,c"` → 格子左下角
/// - `center`：`"r,c"` → 格子中心
/// - `w` / `h` / `gap` / `total-w` / `total-h` / `x` / `y` / `rows` / `cols`
///
/// ```typst
/// #let pos = mx-cells(5, 10, cw: 0.42, ch: 0.40)
/// #pos.center.at("0,3")     // 第 0 行第 3 列的中心点
///
/// #let pos2 = mx-cells(7, 8, gap: 0.24)   // 行间留白，供斜线穿过
/// ```
#let mx-cells(rows, cols, x: 0.0, y: 0.0, cw: none, ch: none,
              gap: 0.0, t: theme) = {
  let w = if cw == none { t.cw } else { cw }
  let h = if ch == none { t.ch } else { ch }
  let step = h + gap
  let corner = (:)
  let center = (:)
  for r in range(rows) {
    for c in range(cols) {
      let k = str(r) + "," + str(c)
      corner.insert(k, (x + c * w, y - r * step - h))
      center.insert(k, (x + c * w + w / 2, y - r * step - h / 2))
    }
  }
  (
    corner: corner, center: center,
    w: w, h: h, gap: gap, total-w: cols * w,
    total-h: rows * h + (rows - 1) * gap,
    x: x, y: y, rows: rows, cols: cols,
  )
}

// 归一化高亮/键坐标：接受 (r, c) 数组或 "r,c" 字符串
#let normalize-keys(items) = {
  let out = ()
  for it in items {
    if type(it) == str {
      out.push(it)
    } else if type(it) == array and it.len() >= 2 {
      out.push(str(it.at(0)) + "," + str(it.at(1)))
    }
  }
  out
}

// ---------- 渲染 ----------

/// 带行列轴标签的表。
///
/// DP 表、LCS 表这类图，格子本身好画，麻烦的是外面那几层标签：
/// 列号、列上方的字符、行号、行左侧的 `w_i = 2` 之类。手写时每张图都要
/// 重算一遍 y 偏移，而且改一个字号就要重排一遍。
///
/// ```typst
/// #canvas({
///   let pos = mx-cells(5, 10, cw: 0.42, ch: 0.40)
///   draw-matrix(pos, dp,
///     col-labels: range(10).map(str),
///     row-labels: ("0", "1", "2", "3", "4"),
///     row-header: ("", $w_1 = 2, v_1 = 6$, $w_2 = 3, v_2 = 3$),
///     highlight: ((3, 8), (4, 7)),
///   )
/// }, length: 1cm)
/// ```
///
/// 参数：
/// - `pos`：`mx-cells()` 的返回值
/// - `values`：二维数组。`""` = 有框但空白；`none` = 该格不存在，连框也不画
///   （两行长度不同时，短的一行用它补齐）
/// - `col-labels` / `col-header`：每列两档标签，`col-labels` 贴着表格
/// - `row-labels` / `row-header`：每行两档标签，`row-labels` 贴着表格
/// - `row-title` / `col-title`：轴名（如 `X=` / `Y=`），画在标签外侧
/// - `highlight`：`(行, 列)` 数组，命中的值加下划线
/// - `cell-text`：`("r,c": 内容)` 覆盖某格的字（临时标注如 `3+0`）
/// - `right-labels`：表格**右侧**再加一列标签（如背包回溯的 `x_1 = 1 … x_4 = 0`）
/// - `header-fs` / `right-fs`：第二档标签与右侧列的字号，缺省同 `label-fs`
/// - `frame`：是否画格框。`false` 时只留字符，适合"对照两行字符"这类无框图
/// - `close-right`：右边界竖线；`close-bottom`：下边界横线
#let draw-matrix(pos, values,
                 col-labels: (), col-header: (), col-title: none,
                 row-labels: (), row-header: (), row-title: none,
                 highlight: (), cell-text: (:),
                 fill: white, cell-stroke: none, fs: none, label-fs: none,
                 label-gap: 0.14, tier-gap: 0.28,
                 row-gap: none, col-gap: none,
                 row-tier-gap: none, col-tier-gap: none,
                 right-labels: (), right-gap: none,
                 header-fs: none, right-fs: none, frame: true,
                 close-right: true, close-bottom: false, t: theme) = {
  let (x, y, w, h) = (pos.x, pos.y, pos.w, pos.h)
  // 两侧需要的留白并不相同：左侧只有"下标 + 一个字符"，
  // 上方的字符行还要和表格拉开距离才不挤。默认沿用共享值，可分别覆盖。
  let rg = if row-gap == none { label-gap } else { row-gap }
  let cg = if col-gap == none { label-gap } else { col-gap }
  let rtg = if row-tier-gap == none { tier-gap } else { row-tier-gap }
  let ctg = if col-tier-gap == none { tier-gap } else { col-tier-gap }
  let step = h + pos.gap
  let rows = pos.rows
  let cols = pos.cols
  let sw = if cell-stroke == none { t.lw-thin + t.gray } else { cell-stroke }
  let fsz = if fs == none { t.fs-sm } else { fs }
  let lsz = if label-fs == none { t.fs-sm } else { label-fs }
  // 第二档标签（`*-header`）通常是"注释性"的，原图里比第一档小；
  // 右侧那列同理，可以单独给字号。
  let hsz = if header-fs == none { lsz } else { header-fs }
  let rsz = if right-fs == none { lsz } else { right-fs }
  let hlkeys = normalize-keys(highlight)

  // ---- 格子 ----
  for r in range(rows) {
    for c in range(cols) {
      let k = str(r) + "," + str(c)
      let p = pos.corner.at(k)
      let row = if r < values.len() { values.at(r) } else { () }
      let v = if type(row) == array and c < row.len() { row.at(c) } else { none }
      // none = 这一格**不存在**（不画框）；"" = 有框但空白。
      // 两行长度不同时（KMP 的 P 右移），补齐位就该用 none。
      if v != none and frame { rect(p, (rel: (w, h)), fill: fill, stroke: sw) }
      let body = if k in cell-text { cell-text.at(k) } else { v }
      if body != none and body != "" {
        // 数值直接进 underline() 会报「expected content, found integer」，
        // 先归一到可排版的形态；已经是内容的（数学式、富文本）原样保留。
        let as-content = if type(body) == int or type(body) == float {
          str(body)
        } else { body }
        let shown = if k in hlkeys { underline(as-content) } else { as-content }
        content((p.at(0) + w / 2, p.at(1) + h / 2), text(size: fsz)[#shown])
      }
    }
  }

  // ---- 列标签（表格上方两档）----
  let y-l1 = y + cg
  let y-l2 = y + cg + ctg
  for (c, lab) in col-labels.enumerate() {
    if c >= cols { break }
    content((x + c * w + w / 2, y-l1), text(size: lsz)[#lab])
  }
  for (c, lab) in col-header.enumerate() {
    if c >= cols { break }
    content((x + c * w + w / 2, y-l2), text(size: hsz, style: "italic")[#lab])
  }
  if col-title != none {
    let ty = if col-header.len() > 0 { y-l2 } else { y-l1 }
    content((x - rg, ty), text(size: lsz)[#col-title], anchor: "east")
  }

  // ---- 行标签（表格左侧两档）----
  for (r, lab) in row-labels.enumerate() {
    if r >= rows { break }
    content((x - rg, y - r * step - h / 2),
      text(size: lsz)[#lab], anchor: "east")
  }
  for (r, lab) in row-header.enumerate() {
    if r >= rows { break }
    content((x - rg - rtg, y - r * step - h / 2),
      text(size: hsz, style: "italic")[#lab], anchor: "east")
  }
  if row-title != none {
    // 轴名画在"角落"位置：与 row-header 同列，但落在第 0 行的 y 上。
    // 所以调用方应把 row-header 的第 0 项留空（那里本来就是角落格）。
    let tx = if row-header.len() > 0 { x - rg - rtg } else { x - rg }
    content((tx, y - h / 2), text(size: lsz)[#row-title], anchor: "east")
  }

  // ---- 右侧一列标签（图 7.11 的 x1=1 … x4=0）----
  if right-labels.len() > 0 {
    let qg = if right-gap == none { cg } else { right-gap }
    for (r, lab) in right-labels.enumerate() {
      if r >= rows { break }
      content((x + cols * w + qg, y - r * step - h / 2),
        text(size: rsz)[#lab], anchor: "west")
    }
  }

  // ---- 封口线 ----
  if close-right {
    line((x + cols * w, y), (x + cols * w, y - pos.total-h), stroke: t.lw-thin + t.text)
  }
  if close-bottom {
    line((x, y - pos.total-h), (x + cols * w, y - pos.total-h), stroke: t.lw-thin + t.text)
  }
}

/// 格间箭头：表示"这格的值取自那格"。
///
/// `arrows` 每项是 `(从行, 从列, 到行, 到列)`，也接受
/// `((r0, c0), (r1, c1))` 形式。
///
/// ```typst
/// #draw-cell-arrows(pos, ((1, 0, 2, 3),))   // 从 (1,0) 斜指到 (2,3)
/// ```
#let draw-cell-arrows(pos, arrows, color: none, t: theme) = {
  let c = if color == none { t.line } else { color }
  for a in arrows {
    let (r0, c0, r1, c1) = if a.len() == 4 {
      (a.at(0), a.at(1), a.at(2), a.at(3))
    } else {
      (a.at(0).at(0), a.at(0).at(1), a.at(1).at(0), a.at(1).at(1))
    }
    let p = pos.center.at(str(r0) + "," + str(c0))
    let q = pos.center.at(str(r1) + "," + str(c1))
    arrow(p, q, color: c, t: t)
  }
}

/// 相邻两行之间的斜线：表示"这两行同一列相邻的项被拼接"。
///
/// 倍增法（后缀数组）里，第 k 轮的名次由第 k-1 轮**相邻两项**拼成，
/// 所以连线画在两格之间的**间隙**里，不能压在格子上。
///
/// `pairs` 每项是 `(上行, 下行)`；`count` 缺省为 `cols - 1`。
///
/// ```typst
/// #draw-row-slashes(pos, ((1, 2), (2, 3)))   // 第 1→2 行、第 2→3 行之间
/// ```
#let draw-row-slashes(pos, pairs, count: none, color: none, t: theme) = {
  let c = if color == none { t.line } else { color }
  let n = if count == none { pos.cols - 1 } else { count }
  let (w, h) = (pos.w, pos.h)
  // 行间必须留出空隙，否则斜线必然穿过其中一行
  let step = h + pos.gap
  for (ra, rb) in pairs {
    let ybot = pos.y - ra * step - h
    let ytop = pos.y - rb * step
    for i in range(n) {
      line((pos.x + (i + 1) * w, ytop), (pos.x + i * w, ybot), stroke: t.lw-thin + c)
    }
  }
}

/// 游标：在某一行的格子下/上方画箭头，并标出 `i = 0` 之类的文字。
///
/// 归并排序"第几次比较"、KMP 的 `i`/`j` 都是这个形状。
///
/// `items` 每项是 `(列, 文字)`；`side` 取 `"below"`（箭头向上指，文字在下方）
/// 或 `"above"`（箭头向下指，文字在上方）。
///
/// 注意：游标占的高度约 `h * 0.75 + 字高`，**画在表格内部的行上时**，
/// 必须先用 `mx-cells(gap:)` 把行距拉到装得下它，否则箭头会伸进下一行的格子。
/// 画在首行（above）或末行（below）时不受此限。
///
/// ```typst
/// #draw-cursors(pos, 0, ((0, "i = 0"), (3, "j = 3")), side: "below")
/// ```
#let draw-cursors(pos, row, items, side: "below", fs: none,
                  arm: none, color: none, t: theme) = {
  let fsz = if fs == none { t.fs-sm } else { fs }
  let c = if color == none { t.line } else { color }
  let (w, h) = (pos.w, pos.h)
  let a = if arm == none { h * 0.75 } else { arm }
  let y-edge = pos.y - row * (h + pos.gap)   // 该行的上边缘
  for it in items {
    let col = it.at(0)
    let lab = it.at(1)
    let cx = pos.x + col * w + w / 2
    if side == "above" {
      // 从上方往下指
      line((cx, y-edge + a + 0.10), (cx, y-edge + 0.04), stroke: t.lw-thin + c)
      arrow((cx, y-edge + a * 0.35), (cx, y-edge + 0.05), color: c, t: t)
      content((cx, y-edge + a + 0.14), text(size: fsz)[#lab], anchor: "south")
    } else {
      // 从下方往上指
      let yb = y-edge - h
      line((cx, yb - a - 0.10), (cx, yb - 0.04), stroke: t.lw-thin + c)
      arrow((cx, yb - a * 0.35), (cx, yb - 0.05), color: c, t: t)
      content((cx, yb - a - 0.14), text(size: fsz)[#lab], anchor: "north")
    }
  }
}

/// 结点旁的小注记：每个结点外侧挂一到多个数字/文字。
///
/// 线段树的"区间 + 和值 + 下标"、堆的"值 + 计数"都是这个形状：
/// 圆圈里放一样，外面还要挂两样，而且挂的位置要互不遮挡。
///
/// `notes` 每项是字典：
/// - `key`：结点名（与 `pos` 的键一致）
/// - `text`：内容
/// - `at`：相对结点的偏移，缺省 `(0.0, 0.0)`
/// - `anchor`：对齐方式，缺省 `"center"`
/// - `fs` / `color`：可选
///
/// ```typst
/// #draw-node-notes(pos, (
///   (key: "2", text: "15", at: (0.30, 0.20), anchor: "south-west"),
///   (key: "2", text: "2",  at: (0.26, -0.22), anchor: "north-west"),
/// ))
/// ```
#let draw-node-notes(pos, notes, fs: none, color: none, t: theme) = {
  let fsz = if fs == none { t.fs-sm } else { fs }
  let c = if color == none { t.text } else { color }
  for n in notes {
    let p = pos.at(n.key)
    let off = if "at" in n { n.at } else { (0.0, 0.0) }
    let anc = if "anchor" in n { n.anchor } else { "center" }
    let size2 = if "fs" in n { n.fs } else { fsz }
    let col = if "color" in n { n.color } else { c }
    content((p.at(0) + off.at(0), p.at(1) + off.at(1)),
      text(size: size2, fill: col)[#n.text], anchor: anc)
  }
}

/// 格下（或格上）的符号标记：`√` / `×` 这类逐位判定，不带箭头。
///
/// 和 `draw-cursors` 的区别：游标**指向**某格并标出下标，标记只是在该格
/// 正下方（或正上方）放一个符号。KMP 的逐位匹配图整幅都是这种标记。
///
/// ```typst
/// #draw-cell-marks(pos, 1, ((0, $checkmark$), (1, $checkmark$), (2, $times$)))
/// ```
#let draw-cell-marks(pos, row, items, side: "below", fs: none,
                     gap: none, color: none, t: theme) = {
  let fsz = if fs == none { t.fs } else { fs }
  let c = if color == none { t.text } else { color }
  let (w, h) = (pos.w, pos.h)
  let g = if gap == none { h * 0.5 } else { gap }
  let y-edge = pos.y - row * (h + pos.gap)
  let y = if side == "above" { y-edge + g } else { y-edge - h - g }
  let anc = if side == "above" { "south" } else { "north" }
  for it in items {
    let col = it.at(0)
    let sym = it.at(1)
    content((pos.x + col * w + w / 2, y), text(size: fsz, fill: c)[#sym], anchor: anc)
  }
}
