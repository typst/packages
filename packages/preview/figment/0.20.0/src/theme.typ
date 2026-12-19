// ============================================================
// figment · theme
// 配色与尺寸常量。全部可被 set-theme() 覆盖，单独使用时可整体替换。
// ============================================================

#let theme = (
  // ---- 颜色 ----
  line: rgb("#1f3a5f"),        // 主线条（深蓝黑）
  node: rgb("#2b5f8e"),        // 结点描边
  fill: rgb("#dbe9f7"),        // 浅蓝填充（高亮/已访问）
  fill2: rgb("#eef4fb"),       // 更浅填充（数组格底）
  accent: rgb("#c8452f"),      // 强调（当前结点/答案）
  gray: rgb("#8b98a5"),        // 辅助线/虚边
  rule: rgb("#c4c4c4"),        // 面板/框线（比 gray 更浅，压不住内容）
  faint: rgb("#f7f7f5"),       // 浅底（内嵌小面板、表头）
  text: rgb("#1a1a1a"),
  visited: rgb("#dbe9f7"),     // 已访问
  current: rgb("#f6d9d2"),     // 当前处理
  answer: rgb("#e3f0dc"),      // 答案路径
  font: none,                 // 图内字族；none = 沿用文档字体
  // ---- 尺寸 ----
  lw: 0.85pt,                  // 主线条宽
  lw-thin: 0.6pt,              // 辅助线宽
  r: 0.30,                     // 结点半径
  fs: 8pt,                     // 图内字号
  fs-sm: 7pt,                  // 小字
  cw: 0.66,                    // 数组格宽
  ch: 0.62,                    // 数组格高
  dx: 1.40,                    // 层间横向间距
  dy: 1.10,                    // 层间纵向间距
  // 箭头头部相对线宽的倍数。1.45 在 8pt 屏显下正常，
  // 但在 6-7pt 的书版里会变成一个压住圆环的黑三角。
  arrow-scale: 1.45,
)

// 允许整体替换主题（返回新字典，不改全局）。
// patch 里出现 base 没有的键时直接断言：拼错一个 fssm 本来会静默无效，
// 图照样能编，只有肉眼比对才发现字号没变。
#let with-theme(base, patch) = {
  for (k, v) in patch {
    assert(k in base,
      message: "figment: unknown theme key " + str(k))
  }
  base + patch
}

/// 技术书黑白主题：深灰线条、浅灰填充、红色强调。
#let print-theme = theme + (
  line: rgb("#222222"),
  node: rgb("#333333"),
  fill: rgb("#e9e9e9"),
  fill2: rgb("#f4f4f4"),
  accent: rgb("#9C2B23"),
  gray: rgb("#7a7a7a"),
  rule: rgb("#b5b5b5"),
  faint: rgb("#f7f7f5"),
  text: rgb("#111111"),
  font: none,
  lw: 0.7pt,
  lw-thin: 0.5pt,
  r: 0.17,
  fs: 6.2pt,
  fs-sm: 5.8pt,
  cw: 0.50,
  ch: 0.50,
  dx: 0.55,
  dy: 0.62,
  arrow-scale: 0.85,
)
