// ============================================================
// figment · process
// 多阶段过程图：同一结构画 N 遍，每阶段只改标注/高亮。
// 网络流增广、Splay 旋转序列、斜率优化、单纯形表迭代都属于这一类。
//
// 设计取舍：不做「万能 stages()」——各图的差异（布局横竖、标注位置、
// 是否共用坐标）太大，过度抽象反而难用。这里只提供两类最常用的骨架：
//   1) stages-h：横排 N 个同尺寸面板，每面板共享同一套局部坐标
//   2) stages-v：纵排 N 个同尺寸面板
// 每面板的绘制函数由调用方提供，包只负责偏移与编号（a/b/c/d 或 ①②③）。
// ============================================================
#import "@preview/cetz:0.5.3": draw
#import draw: *
#import "theme.typ": theme
#import "prim.typ": tag, stage-arrow

// 面板编号字母表（a/b/c…）；超出后用数字
#let panel-letters = ("a", "b", "c", "d", "e", "f", "g", "h", "i", "j",
  "k", "l", "m", "n", "o", "p", "q", "r", "s", "t")

// ---------- 纯算术（可返回值）----------

/// 面板偏移表。返回每块面板的**左下角**坐标与总尺寸。
/// CeTZ 的 y 轴向上，所以第 r 行要向下移 r*(ph+gap)。
/// cols: 每行几块；n: 总块数；gap: 间距
#let panel-offsets(n, pw, ph, gap: 1.2, cols: none, x: 0.0, y: 0.0) = {
  let c = if cols == none { n } else { cols }
  let rows = calc.ceil(n / c)
  let offsets = ()
  for i in range(n) {
    let r = calc.quo(i, c)
    let col = calc.rem(i, c)
    offsets.push((x + col * (pw + gap), y - r * (ph + gap)))
  }
  (offsets: offsets, rows: rows, cols: c,
   total-w: c * pw + (c - 1) * gap,
   total-h: rows * ph + (rows - 1) * gap)
}

// ---------- 渲染（不返回值）----------

/// 横排过程图：n 个面板，每面板调用一次 render(i, (x, y))。
/// render 由调用方提供，内部用「局部坐标 + 偏移」绘制。
/// labels: 面板编号（none = 用 a/b/c…；array = 自定义）
#let stages-h(n, pw: 4.0, ph: 3.0, gap: 1.5, render, y: 0.0,
              labels: none, label-pos: "bottom", label-fs: none, t: theme) = {
  let info = panel-offsets(n, pw, ph, gap: gap, cols: n, x: 0.0, y: y)
  for i in range(n) {
    let (x, yy) = info.offsets.at(i)
    render(i, (x, yy))
    // 面板编号
    let lab = if labels == none {
      if i < panel-letters.len() { panel-letters.at(i) + "）" } else { str(i + 1) }
    } else if type(labels) == array {
      labels.at(i)
    } else { labels }
    if lab != none {
      let ly = if label-pos == "bottom" { yy - 0.55 } else { yy + ph + 0.35 }
      tag((x + pw / 2, ly), lab, fs: label-fs, weight: "medium", t: t)
    }
  }
  // 面板之间的箭头：只在**同一行相邻两块**之间画。
  // 0.1.0 早期版本无条件给 i 与 i+1 画箭头，多行布局时
  // 会从行末横穿到下一行行首，压住画面。
  let cols = info.cols
  for i in range(n - 1) {
    if calc.rem(i + 1, cols) != 0 {
      let y1 = info.offsets.at(i).at(1)
      let x1 = info.offsets.at(i).at(0) + pw
      let x2 = info.offsets.at(i + 1).at(0)
      stage-arrow((x1 + 0.15, y1 + ph / 2), (x2 - 0.15, y1 + ph / 2), t: t)
    }
  }
}

/// 纵排过程图（单纯形表迭代、Splay 旋转序列这类上下堆叠的）
#let stages-v(n, pw: 5.0, ph: 2.4, gap: 1.0, render, x: 0.0, y: 0.0,
              labels: none, label-fs: none, t: theme) = {
  let info = panel-offsets(n, pw, ph, gap: gap, cols: 1, x: x, y: y)
  for i in range(n) {
    let (xx, yy) = info.offsets.at(i)
    render(i, (xx, yy))
    let lab = if labels == none {
      if i < panel-letters.len() { panel-letters.at(i) + "）" } else { str(i + 1) }
    } else if type(labels) == array {
      labels.at(i)
    } else { labels }
    if lab != none {
      tag((xx - 0.45, yy + ph / 2), lab, anchor: "east", fs: label-fs,
        weight: "medium", t: t)
    }
  }
  for i in range(n - 1) {
    let y1 = info.offsets.at(i).at(1)
    let y2 = info.offsets.at(i + 1).at(1) + ph
    stage-arrow((x + pw / 2, y1 - 0.15), (x + pw / 2, y2 + 0.15), t: t)
  }
}

/// 面板边框（虚线框住每个阶段，可选）
#let panel-frame(pos, pw, ph, dashed: true, color: none, t: theme) = {
  let c = if color == none { t.gray } else { color }
  rect(pos, (rel: (pw, ph)),
    stroke: (paint: c, thickness: t.lw-thin, dash: if dashed { "dashed" } else { none }))
}

// ============================================================
// 状态格：同一张图连画 N 遍，每遍只有"边/格的状态"在变
// ============================================================

/// 阶段总表：把 N 个阶段的差异收进一张表，画的时候只传"当前阶段序号"。
///
/// 这是教科书过程图的真正骨架。`stages-h/v` 要求调用方写一个
/// `render(i, offset)` 闭包，闭包里再按 i 去 `at(i)` 取状态——两份数据
/// 分开写，改一处忘一处；而且闭包里的坐标是局部的，标注也得换算。
/// 实际用起来，作者写的是"三行 table + 每格一个 canvas"，而不是 stages-h。
///
/// 本函数把这件事反过来：**先声明各阶段的状态，再由包负责排成表格**。
///
/// states: 每项是一个字典，键名自由，值由 draw-fn 解释。
/// draw-fn(state, t) 负责画一格，返回 content（canvas / 任意 content 都行）。
/// cap-fn / sub-fn(state, t) 生成该格下面两行小字，可省。
///
/// ```typst
/// #state-strip(
///   (
///     (done: (),                 live: (("a","b"),("a","c")), cap: [$\(a\)$ 进 a]),
///     (done: (("a","b"),),       live: (("a","c"),),           cap: [$\(b\)$ 弹出 a]),
///   ),
///   (s, t) => canvas({ ... }),
///   cap-fn: (s, t) => s.cap,
///   cols: 5,
/// )
/// ```
///
/// 整条必须落在一页里（`breakable: false`）：三行 table 一旦跨页，
/// 会变成"上页只有图、下页只有标注"，读者对不上号。
#let state-strip(states, draw-fn, cap-fn: none, sub-fn: none,
                 cols: none, gutter: 2mm, row-gutter: 0.2mm,
                 cap-fs: 6pt, t: theme) = {
  let c = if cols == none { states.len() } else { cols }
  let n = states.len()
  let rows = calc.ceil(n / c)

  // 单元格按行拼接。table 默认**按列**填格：直接把 9 个 cell 交给
  // columns: 3 会排成 3 列竖着走，第二行的格子落到第三列的下面，
  // 和它自己的 cap 完全错位。所以这里按行切片补齐，右端不足一行的
  // 空位显式塞 []，保证每个 state 的图 / cap / sub 落在同一列。
  let strip = (cells: (), caps: (), subs: ())
  for r in range(rows) {
    let lo = r * c
    let hi = calc.min(lo + c, n)
    for i in range(lo, hi) {
      let s = states.at(i)
      strip.cells.push(draw-fn(s, t))
      strip.caps.push(if cap-fn == none {
        []
      } else {
        let v = cap-fn(s, t)
        // cap-fn 返回 content 时包一层 text 统一字号；返回 none 时留空
        if v == none { [] } else { text(size: cap-fs, v) }
      })
      strip.subs.push(if sub-fn == none {
        []
      } else {
        let v = sub-fn(s, t)
        if v == none { [] } else { text(size: cap-fs, v) }
      })
    }
    // 补齐本行右侧空位
    for _ in range(c - (hi - lo)) {
      strip.cells.push([])
      if cap-fn != none { strip.caps.push([]) }
      if sub-fn != none { strip.subs.push([]) }
    }
  }

  block(breakable: false, table(
    columns: c, stroke: none, align: center,
    column-gutter: gutter, row-gutter: row-gutter,
    ..strip.cells, ..strip.caps, ..strip.subs,
  ))
}

// ============================================================
// 整幅不跨页
// ============================================================

/// 把一组并排的小图连同编号锁成一个整体，禁止跨页拆开。
///
/// `state-strip` 内部已经这么做了（三行 table 拆开就废），但**手写 `grid`
/// 拼出来的并排图没有**：一本 141mm 正文里，两格 55mm 的圆并排放，
/// 排版刚好落在页底，Typst 会把圆切成上下两半 —— 上半页只剩圆弧，
/// 下半页只剩圆弧，中间那行题注还留在上一页。读者拿不到任何信息。
///
/// 用法与 `grid` 完全一致，只是外面套了 `breakable: false` 并按内容居中：
///
/// ```typst
/// #figure(panel-row(2, gutter: 10mm,
///   two-point-circle(), three-point-circle(),
///   [两点定圆],          [三点定圆],
/// ), caption: [...])
/// ```
///
/// 注意：整块高度超过一页时 Typst 无处可放，会溢出而不是拆页。
/// 那种情况应改用 `state-strip`（它同样不可拆，但格子数是固定的）。
// ⚠️ 本模块头部 `#import draw: *` 把 CeTZ 的 `grid` 与 `align` 一并带进作用域，
// 它们的参数表与 Typst 内置同名函数**不同**（缺 `to` 参数，语义也不一样）。
// 所以这里必须写 `std.grid`；直接写 `grid(...)` 会报 `missing argument: to`，
// 报错位置还指向 grid 本身，很难看出是被遮蔽了。
#let panel-row(cols, gutter: 2mm, row-gutter: 0.2mm, ..cells) = block(
  breakable: false,
  std.grid(
    columns: cols, column-gutter: gutter, row-gutter: row-gutter,
    align: center,
    ..cells.pos(),
  ),
)
