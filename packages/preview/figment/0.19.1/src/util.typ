// ============================================================
// figment · util
// 纯算术工具。⚠️ 本文件不调用任何 draw.*，所有函数都可安全返回值。
// （CeTZ 里调用过 rect/line 的函数无法返回值，见包文档）
// ============================================================

// ---------- 区间 / 编号 ----------
/// 树状数组的 lowbit。
/// i ≤ 0 时返回 0：0 会让 while 循环永远除不尽（calc.rem(0,2) == 0），
/// 早期版本传 0 直接爆栈，而「0 号下标」在题面里并不罕见。
#let lowbit(i) = {
  if i <= 0 { return 0 }
  let k = 1
  let v = i
  while calc.rem(v, 2) == 0 { v = calc.quo(v, 2); k = k * 2 }
  k
}

/// lowbit 对应的层号（1 起）
#let lowbit-level(i) = {
  let lb = lowbit(i)
  let k = 0
  let v = lb
  while v > 1 { v = calc.quo(v, 2); k += 1 }
  k + 1
}

/// 以 2 为底的整数层号（0 起）：1→0, 2..3→1, 4..7→2
#let depth-of(i) = {
  let d = 0
  let v = i
  while v > 1 { v = calc.quo(v, 2); d += 1 }
  d
}

// ---------- 排布算术 ----------
/// 从左端起排一串格子，返回每格左边界与总宽
/// → (starts: (x0, x1, ...), total: 总宽)
#let seq-starts(x, widths) = {
  let starts = ()
  let acc = x
  for w in widths {
    starts.push(acc)
    acc = acc + w
  }
  (starts: starts, total: acc - x)
}

/// 等宽格子排列：n 个、每个宽 w
#let even-starts(x, n, w) = {
  let starts = ()
  for i in range(n) { starts.push(x + i * w) }
  (starts: starts, total: n * w)
}

/// 一行的中心坐标：给定首格左边界、n、格宽
#let row-center(x, n, w) = x + n * w / 2

/// 区间 [a, b] 的中心（闭合，按格号）
#let span-center(a, b, cellw) = (a + b + 1) / 2 * cellw

// ---------- 范围判断 ----------
/// 归一化高亮参数：支持单个整数、数组、range
/// 统一返回数组，供 `i in hl` 判断
#let as-indices(hl) = {
  // 注意：Typst 0.13 起 range() 直接返回数组，type(h) == range 已经是死分支；
  // 但老版本还在用真 range，两个分支都留着，能兼容 0.12 起的编译器。
  if hl == none { () }
  else if type(hl) == int { (hl,) }
  else if type(hl) == range { hl.map(i => i) }
  else if type(hl) == array {
    let out = ()
    for h in hl {
      if type(h) == int { out.push(h) }
      else if type(h) == range { out += h.map(i => i) }
      // 混写 (1, range(3,5)) 时 range 已是数组：只摊开「全整数」的数组，
      // 这样既不会把 (行, 列) 那种坐标对摊平，也能让混写生效
      else if type(h) == array and h.all(i => type(i) == int) { out += h }
      else { out.push(h) }
    }
    out
  }
  else { () }
}

// ---------- 数值映射 ----------
/// 把数据值映射到画布坐标（用于曲线图）
/// domain: (min, max) 数据范围；span: (x0, x1) 画布区间
#let mapper(domain, span) = {
  let (d0, d1) = domain
  let (s0, s1) = span
  let k = if d1 == d0 { 0.0 } else { (s1 - s0) / (d1 - d0) }
  (v: v => s0 + (v - d0) * k)
}

// ---------- 字典键 ----------
/// 边/结点对 → 字典键。Typst 字典的键必须是字符串，不能直接用元组。
#let pair-key(a, b) = str(a) + "→" + str(b)

/// 单键（结点名统一转字符串）
#let nkey(k) = str(k)

/// 无向查表：先按 (a,b)，再按 (b,a) 回退。
/// pair-key 是有方向的，边写成 (2,1) 而标注表里键是 "1→2" 时，
/// draw-graph / draw-tree 会静默丢掉标注——这个回退就是补那个坑。
/// 也接受数组（dashed-edges 那种 ((a,b), …) 列表）。
#let edge-get(table, a, b, default: none) = {
  let k1 = pair-key(a, b)
  let k2 = pair-key(b, a)
  if type(table) == dictionary {
    if k1 in table { table.at(k1) }
    else if k2 in table { table.at(k2) }
    else { default }
  } else if type(table) == array {
    if (a, b) in table or (b, a) in table { true } else { default }
  } else { default }
}

// ---------- 序列生成 ----------
/// range(start, stop+1) 的显式数组版（Typst 的 range 不含末端，容易搞错）
#let ints(from, to) = range(from, to + 1).map(i => i)

/// 折叠求累积（替代不存在的 var）
#let accumulate(init, n, fn) = range(n).fold(init, (acc, i) => fn(acc, i))

// ---------- 边的几何（纯算术，返回值） ----------
// 标注权重/容量时几乎每次都要「取边上某点再沿法线挪一点」，
// 之前 6 张图各自重写了 dx/len、dy/len 这套三角计算。

/// 线段 a→b 上参数 t 处的点（t=0 为 a，t=1 为 b）。
#let lerp(a, b, t) = (
  a.at(0) + (b.at(0) - a.at(0)) * t,
  a.at(1) + (b.at(1) - a.at(1)) * t,
)

/// 线段 a→b 的长度
#let seg-len(a, b) = calc.sqrt(
  calc.pow(b.at(0) - a.at(0), 2) + calc.pow(b.at(1) - a.at(1), 2),
)

/// 线段 a→b 的单位方向向量
#let seg-dir(a, b) = {
  let len = seg-len(a, b)
  if len < 1e-9 { (0.0, 0.0) } else {
    ((b.at(0) - a.at(0)) / len, (b.at(1) - a.at(1)) / len)
  }
}

/// 边 a→b 上、参数 t 处、沿**左法线**偏移 k 的点。
/// k > 0 在一侧、k < 0 在另一侧，正是给弧标权重时的摆放位置。
#let at-perp(a, b, k, t: 0.5) = {
  let (ux, uy) = seg-dir(a, b)
  let p = lerp(a, b, t)
  (p.at(0) - uy * k, p.at(1) + ux * k)
}

/// 把线段两端各缩进 r（供结点圆心连边时不压到圆上）。
/// → (起点, 终点)
#let trim(a, b, r: 0.0, ra: none, rb: none) = {
  let (ux, uy) = seg-dir(a, b)
  let la = if ra == none { r } else { ra }
  let lb = if rb == none { r } else { rb }
  (
    (a.at(0) + ux * la, a.at(1) + uy * la),
    (b.at(0) - ux * lb, b.at(1) - uy * lb),
  )
}

// ---------- 几何摆放（纯函数） ----------
/// 沿方向 ang 走 len 得到的点
#let along(p, ang, len) = (
  p.at(0) + len * calc.cos(ang),
  p.at(1) + len * calc.sin(ang),
)

/// 按「长度 = 权」摆一串点。steps = (("A", 0), ("B", 20), ("C", 15), …)：
/// 每一项是 (键, 从上一点走到它的距离[, 方向])。第一个点的距离就是起点偏移（通常 0），
/// 之后每个数就是一条边的**权**，于是边长自动成比例，不必手写前缀和。
/// 方向缺省用 ang（同一方向排下去），给了就按绝对角度拐弯。
/// 树网、前缀和、时间轴这类「长度有语义」的图靠它一次排完。
#let chain-pos(start, steps, ang: 0deg) = {
  let pos = (:)
  let p = start
  for st in steps {
    let k = st.at(0)
    let len = if st.len() > 1 { st.at(1) } else { 0.0 }
    let a = if st.len() > 2 { st.at(2) } else { ang }
    p = along(p, a, len)
    pos.insert(str(k), p)
  }
  pos
}

/// 整体平移：接受「键 → 点」的字典，也接受点数组。
/// 布局函数只给 cx（现在也给了 cy），但把一棵树塞进面板里仍常要整体挪，
/// 以前每个人都在调用点重写一遍字典遍历。
#let translate(shape, dx: 0.0, dy: 0.0) = {
  if type(shape) == dictionary {
    let out = (:)
    for (k, p) in shape {
      out.insert(k, (p.at(0) + dx, p.at(1) + dy))
    }
    out
  } else if type(shape) == array {
    shape.map(p => (p.at(0) + dx, p.at(1) + dy))
  } else {
    (shape.at(0) + dx, shape.at(1) + dy)
  }
}

/// 把一组点（字典或点数组）整体挪到以 (cx, cy) 为中心，保持相对位置。
/// 布局函数各自从 (0,0) 起排，塞进面板居中时每个人都得算一遍包围盒。
#let center-pos(shape, cx: 0.0, cy: 0.0) = {
  let pts = if type(shape) == dictionary { shape.values() } else { shape }
  if pts.len() == 0 { return shape }
  let xs = pts.map(p => p.at(0))
  let ys = pts.map(p => p.at(1))
  let mx = (calc.min(..xs) + calc.max(..xs)) / 2
  let my = (calc.min(..ys) + calc.max(..ys)) / 2
  translate(shape, dx: cx - mx, dy: cy - my)
}
