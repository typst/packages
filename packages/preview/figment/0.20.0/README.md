# figment

Data-driven figure toolkit for algorithm and data-structure diagrams, built on
[CeTZ](https://github.com/cetz-package/cetz) 0.5.3.

Originally written to re-typeset the 121 figures of a Chinese competitive-programming
reference book, so every primitive here corresponds to a diagram that actually appears
in algorithm textbooks: trees, graphs, arrays, linked lists, stacks and queues,
multi-stage process sequences, complexity curves, and computational geometry.

```typst
#import "@preview/cetz:0.5.3": canvas
#import "@preview/figment:0.20.0": *

#canvas({
  let pos = binary-pos(7)          // layout: returns coordinates
  draw-tree(pos, binary-edges(7))  // render: returns nothing
  badge(pos.at("1"), [1])          // keep using pos afterwards
})
```

## Why

Hand-writing coordinates collapses as soon as the data grows. A 19-node segment tree
in the book once had all 19 node positions and 18 edges typed out by hand; a pair of
mirrored rotation diagrams had every x coordinate flipped manually. Declaring only the
*structure* and letting the package place it cuts those figures to a dozen lines each.

## Installation

### As a local package

Put the directory under `packages/local/` in your project and compile with
`--package-path packages`:

```bash
typst compile --package-path packages --root . main.typ output/main.pdf
```

```typst no-run
#import "@local/figment:0.20.0": *
```

### From the preview namespace

Once published to Typst Universe, no `--package-path` is needed:

```typst
#import "@preview/figment:0.20.0": *
```

## Preview

`examples/showcase.typ`
renders every capability on two pages:

<p align="center">
  <img src="preview-1.png" width="48%" alt="trees, graphs, arrays, stacks, grids, process sequences">
  <img src="preview-2.png" width="48%" alt="plots, convex hull, low-level primitives">
</p>

```bash
gh repo clone wylovecat/figment && cd figment
typst compile --root . examples/showcase.typ "docs/preview-{p}.png"
```

The captions are Chinese, so whoever regenerates these images needs a CJK font
installed. Typst does **not** fail on a missing glyph — it draws a `.notdef` box
and still exits 0 — so a fontless machine happily publishes previews that look
corrupted while the source is fine. `tests/run.sh` catches that (see
[Tests](#tests)); install a font such as Noto Sans CJK SC before re-rendering.

## Requirements

- Typst 0.15.0 or newer (the minimum required by its CeTZ 0.5.3 dependency).
- No other dependencies. Figure text uses whatever document font you set, so a
  figure with Chinese labels needs a CJK font installed — see [Preview](#preview).

## Naming convention

Two rules keep the API predictable:

- **Layout functions return, render functions don't.** See the next section.
- **Nothing shadows a Typst builtin.** `line` / `rect` / `circle` / `content` / `ellipse`
  are builtin names. The package exports the `draw` namespace instead, and its own
  ellipse is called `draw-ellipse`. Likewise the plain-text helper is `label-at`
  (not `label`) and the crossed-out edge is `strike-edge` (not `strike`), so
  `import *` never breaks `#label("my-fig")`, `#strike[lala]` or
  `type(x) == content`.

## The one rule you must know

**Layout functions return values; render functions return nothing. Never mix the two.**

`#canvas({...})` collects drawing elements. Any function that has called `rect()` / `line()`
is treated as part of that element stream, so returning a dictionary from it fails with
`cannot join array with dictionary`. The package therefore splits every module into:

```typst
#import "@preview/figment:0.20.0": *

#canvas({
  let pos = binary-pos(11)        // 纯计算：可以返回值
  draw-tree(pos, binary-edges(11)) // 绘制：不返回值
  badge(pos.at("1"), [1])          // 还能继续用 pos 补标注
})
```

Keeping the coordinates in hand is what makes post-layout annotation possible — level
numbers, visit order, subtree highlights. It is also why this package does not use
CeTZ's own `tree.tree`: its node anchors cannot be looked up by name afterwards, which
makes such annotation impossible.

## API reference

### theme — colors and sizes

```typst
theme.line / .node / .fill / .fill2 / .accent / .gray / .rule / .faint / .text
theme.visited / .current / .answer        // 语义色
theme.lw / .lw-thin / .r / .fs / .fs-sm   // 尺寸
theme.arrow-scale                          // 箭头头部倍数（print-theme 为 0.85）
theme.cw / .ch / .dx / .dy                // 默认格宽高、层间距
```

Override individual keys: `let t = with-theme(theme, (accent: red))`, then pass it as the `t:` argument.
`with-theme` asserts that every patch key exists in the base theme, so a typo
such as `fssm:` fails loudly with `figment: unknown theme key fssm` instead of
being silently ignored. For print books use `print-theme` (black/grey, 6.2 pt
figure type).

### tree — layout and render trees

```typst
binary-pos(n, dx:, dy:, cx:, cy:)   // 层序二叉堆布局 → ("1": (x,y), …)
binary-edges(n)                     // 完全二叉树的父子边
tree-pos(children, root:, dx:, dy:, cy:) // 通用树布局 → (pos: …, depth: …)
tree-edges(children)                // 展开全部父子边

draw-tree(pos, edges, labels:, fills:, badges:, edge-labels:, badge-dir:)
draw-tree-numbered(pos, edges, numbered, values:)
draw-heap(values, highlight:, labels:, dx:, dy:, cx:, cy:, r:, fs:)   // 层序二叉堆

tree-chain(items, labels:, gap:, …)   // 一串树并排，相邻之间画箭头
tree-pair(before, before-root, after, after-root, arrow-label:, …)  // 旋转前 / 旋转后
```

`children` looks like `("A": ("B", "C"), "B": ("D",), …)`. Leaves are laid out left to right; each parent is centred over its subtree span.

`tree-pair` / `tree-chain` cover the balance-tree rotation figure, one template
repeated across a whole chapter (a zig-zig needs three trees, a single rotation
two). Each tree is laid out by its own `tree-pos` and then concatenated by its
actual bounding box, so trees with different leaf counts do not drift out of
alignment the way hand-flipped coordinates do.

```typst
#import "@preview/figment:0.20.0": *

#canvas({
  tree-pair(
    ("k": ("o", "b"), "o": ("a", "x")), "k",     // before
    ("o": ("a", "k"), "k": ("x", "b")), "o",     // after
    arrow-label: [左旋],
  )
})
```

These render, so — like every other `draw-*` — they must be called **inside**
`#canvas({...})`. Called at document level they print their argument tuples.

### graph — graphs

```typst
circle-pos(n, r:, start:, base:)  // 环形布局（base: 1 → 键 "1".."n"）
grid-pos(cols, rows, dx:, dy:, origin: "sw") // 网格布局；sw = 第 0 行在下
layered-pos(layers, dx:, dy:, cy:)  // 分层布局

draw-graph(pos, edges, directed:, labels:, fills:, edge-class:, weights:,
           dashed-edges:, edge-styles:, label-off:, r:, trim-r:)
draw-vertices(pos, labels:, fills:)
draw-arc(pos, a, b, r-a:, r-b:, dashed:, color:, weight:)  // 从结点边缘出发，箭头不扎进圆里
draw-path(pos, ("1","3","4"), color:, width:, arrow-end:)  // 高亮一条结点路径
```

`edge-class` classifies DFS edges: `"T"` tree / `"B"` back / `"F"` forward / `"C"` cross. It colours and labels them automatically:

```typst
draw-graph(V, E, directed: true, edge-class: (
  pair-key("1","2"): "T", pair-key("4","2"): "B", …
))
```

Each `edge-styles` entry accepts `paint`, `thickness`, `dash` and `side`.
`side` is `+1` (default, the left-normal side of `a → b`) or `-1`; use `-1`
when a weight on the usual side would collide with another edge or label:

```typst
draw-graph(V, E, weights: (pair-key("a","b"): 3, …),
  edge-styles: (pair-key("a","b"): (side: -1,)))
```

The edge-class letter automatically moves to the opposite side of the weight.

### array — arrays, linked lists, stacks, queues

```typst
array-pos(n, x:, y:, cw:, ch:)           // 格位表
array-pos-centered(n, cx:, y:)           // 居中版

draw-array(pos, values, highlight:, pivot:, index:, …)
draw-records(pos, records, fields:, widths:, highlight:,
             terminator:, terminator-inside:, terminator-pad:)   // data|next 多域结点
draw-stack(pos, items, w:, h:, label-top:, label-bottom:)
draw-queue(pos, items, cw:, ch:, out-label:, in-label:)
draw-deque-stack(pos, n, left-used:, right-used:)          // 双端栈
```

`pivot` circles a cell (quicksort pivot), `index` adds an index row, `highlight` accepts `int` / `array` / `range`.

`draw-records` appends the null pointer to the last record: a diagonal slash plus
the label outside the node by default, or the label *inside* the last field with
`terminator-inside: true`. The inside variant measures the label against the field
width and shrinks the type to fit, so a `next` field narrower than the word still
cannot spill over the border — but a field that forces the type below ~5 pt is
unreadable, so give the last field room for the word (`NULL` is ≈0.59 cm at 8 pt).
`terminator-pad` is the margin kept on each side.

### table — 2-D grids (boards, cell maps)

```typst
grid-cells(rows, cols, x:, y:, cw:, ch:)   // 可直传 draw-grid()
draw-grid(pos, rows, highlight:, header:, marks:,
          row-labels:, col-labels:, row-label-side:, col-label-side:)
cell-map(map, colors)              // 字符串行 → 每格的底色与标记
draw-cell-map(map, colors, cw:, ch:,
              row-labels:, col-labels:, label-fs:, label-gap:)
draw-neighborhood(pos, dirs, s:)   // 四/八邻域
draw-board-row(pos, states, highlight:)  // 棋盘行状态
```

Intended for cell maps (mazes, boards), simplex tableau, neighbourhood diagrams
and board-state rows.

`grid-cells()` and `draw-grid()` accept the same `row-labels` / `col-labels`
arrays; row labels go on the left (`row-label-side: "right"` for the other
side) and column labels above (`col-label-side: "bottom"` for below). This puts
the 1..6 index ring around a grid or a character map without hand-computing
`x - 0.5 * cw`:

```typst
#import "@preview/figment:0.20.0": *

#canvas({
  draw-cell-map(
    ("o..", ".o.", "..o"),
    ("o": (fill: theme.fill, mark: "dot"), ".": theme.faint),
    row-labels: range(1, 4).map(str),
    col-labels: range(1, 4).map(str),
  )
})
```

`draw-cell-map` now falls back to `theme.cw` exactly like `draw-grid` (so the
two no longer silently disagree between 0.34 and 0.66). `ch` defaults to `cw`.
The map is validated first: every row must be a string of the same length,
otherwise compilation stops with e.g. `figment: cell map row 1 has 1 chars,
expected 3`. (Row numbers in that message are 0-based, matching `cell-map`'s
`row` field.)

`cell-map` values may be either a colour or a dictionary
`(fill: …, mark: "dot")`; `mark` accepts `"dot"` / `"circle"`, `"square"`,
`"diamond"`, `"cross"` / `"x"`, or any content such as `[√]`, and optionally
`mark-color` / `mark-size` / `mark-shape`. `draw-cell-map` draws the mark at the
cell centre, so a single character map expresses both background and marker.

### matrix — tables with axis labels (DP tables, LCS, doubling tables)

```typst
mx-cells(rows, cols, cw:, ch:, gap:)      // 纯布局，行 0 在最上面
draw-matrix(pos, values, row-labels:, row-header:, col-labels:, col-header:,
            row-title:, col-title:, highlight:, cell-text:,
            right-labels:, right-gap:, header-fs:, right-fs:, frame:)  // 两档轴标签
draw-cell-arrows(pos, arrows)     // 这格的值取自那格
draw-row-slashes(pos, pairs)      // 相邻两行之间的拼接斜线
draw-cursors(pos, row, items, side:)  // i=0 / j=3 游标箭头
draw-cell-marks(pos, row, items, side:)  // 格下/格上的 √ × 逐位判定
draw-node-notes(pos, notes)       // 结点旁挂小注记
```

For figures where the grid's values matter less than the axis around it
(row indices, the characters of `X` and `Y`, `w_i = 2, v_i = 6`) and the
annotations over it. `gap` on `mx-cells` is the empty band between rows — needed
whenever `draw-row-slashes` or an in-table `draw-cursors` has to draw there.

Three parameters that exist for a specific figure and are easy to miss:
`right-labels` puts a second label column on the right (knapsack traceback's
`x_1 = 1 … x_4 = 0`); `frame: false` plus `none` as a cell value means **no cell
at all**, which is how a row shorter than the grid avoids rendering empty boxes;
and `header-fs` / `right-fs` size the second, annotative label tier separately
from the first. `draw-cell-marks` differs from `draw-cursors`: a cursor *points*
at a cell and names an index, a mark just puts a `√` / `×` under it.

### process — 过程图

```typst
state-strip(states, draw-fn, cap-fn:, sub-fn:, cols:)   // 状态表 → 一格一阶段的横排图
panel-row(cols, gutter:, ..cells)  // 并排小图，整幅不跨页
stages-h(n, render, pw:, ph:, gap:, labels:)
stages-v(n, render, pw:, ph:, gap:, labels:)
panel-offsets(n, pw, ph, gap:, cols:)   // 纯函数：各面板左下角
panel-frame(pos, pw, ph, dashed:)
panel-letters                            // ("a", "b", … ) 面板编号，超出后退回数字
```

`state-strip` is the one to reach for first. A textbook process figure (BFS 的
拓扑排序、Dinic 增广、Splay 旋转) is the same drawing repeated N times with only
the *state* changing. Declare the states, write the drawing once:

```typst
#import "@preview/figment:0.20.0": *

#let pos = ("a": (0.0, 1.1), "b": (1.3, 1.1), "c": (0.0, 0.0), "d": (1.3, 0.0))

#state-strip(
  (
    (done: (),                  live: (("a","b"),("a","d")), cap: [(a) 进 a]),
    (done: (("a","b"),),        live: (("a","d"),),           cap: [(b) 弹出 a]),
  ),
  (s, t) => canvas({
    for (u, v) in s.done {
      draw-arc(pos, u, v, r-a: t.r, r-b: t.r, dashed: true, color: t.gray, t: t)
    }
    for (u, v) in s.live { draw-arc(pos, u, v, r-a: t.r, r-b: t.r, t: t) }
    draw-vertices(pos, t: t)
  }),
  cap-fn: (s, t) => s.cap,
)
```

The strip is `breakable: false`: when a three-row table splits across a page you
get "figure on one page, the `Q={…}` labels on the next", which the reader cannot
match up. `stages-h/v` remain for panels that genuinely differ in content — they
take a `render(i, offset)` closure, which is the right shape when each panel is a
different drawing rather than a different state of one drawing.

### plot — axes and curves

```typst
axes-map(domain-x, domain-y, span-x, span-y)   // 数据 → 画布映射
sample-fn(fn, domain-x, domain-y, span-x, span-y)  // 采样（超界自动截断）

draw-axes(pos, w, h, x-max:, y-max:, x-label:, y-label:)
draw-curve(pts, color, dashed:)
draw-legend(pos, items)             // 曲线图例：((标签, 颜色), …)；也接受新式 swatch 项
draw-plot-point(p, label:, off:)
draw-line-through(a, b, extend:, dashed:)   // 切线 / 可行域边界
draw-interval-bars(items, unit:, clash-size:)  // 每行一条横条，可从右端打 × 标冲突
```

For mixed legends (a filled swatch, a line, a dot) use the generic `legend()`
from the primitives section (or pass the same `(swatch:, label:)` items to
`draw-legend`, which delegates to it).

`draw-interval-bars` takes `(标签, 开始, 结束, 是否冲突)` rows — the interval
scheduling / greedy-scheduling figure. Writing it by hand re-derives the same
offset arithmetic per figure, and the off-by-one (is the bar's start `start*w`
or `(start-1)*w`?) depends on whether the intervals are 0- or 1-based.

### geo — computational geometry

```typst
cross2(o, a, b)                      // 叉积
clip-halfplane(poly, a, b, side:)     // 用一条半平面裁凸多边形
halfplane-intersect(planes)           // 多条半平面依次裁切 → 可行域
line-intersect(a1, b1, a2, b2)        // 两线交点（平行给 none）
side-of(p, a, b)                      // 点在有向直线的哪一侧
signed-area2(poly)                   // 有向面积 ×2
convex-hull(pts)                     // 凸包（Andrew 单调链）
clip-line-convex(poly, o, d)         // 凸多边形裁剪直线 → 线段 | none
hatch-segments(poly, angle:, gap:)   // 裁剪到多边形内的斜线族

draw-polygon(pts, fill:, dashed-edges:)
draw-hatch(segs)
draw-infinite-line(a, b, extend:)
draw-halfplane-arrow(a, b, at:)      // 半平面的保留侧箭头
draw-halfplane-lines(lines, frame)    // 成组画半平面边界线：裁切+箭头+编号
draw-points(pts, labels:)
```

### book — textbook figures

```typst
panel(pos, w, h, title:, fill:, radius:, title-dy:)   // 带题头的圆角面板
panel-inner(pos, w, h, pad:, title-h:)   // 纯函数：题头以下的内容区
box-node(center, w, h, label:, r:, fill:)   // 盒心 + 宽高的方框
cylinder(pos, w, h, label, size:, ry:)        // 文件/数据库柱
process-box(pos, w, h, label, size:)          // 流程框
arc-arrow(a, b, rise:)                        // 数组格之间的弧形箭头
partition-bar(pos, segments, marks:)          // 划分条：((宽,标签),…), ((比例,标签),…)
fraction-table(pos, widths, top, bottom)      // 两行分式/量纲表
bead(center, r)                               // 珍珠（封面装饰）
natural-figure(width, body)                   // 1 单位 = 1cm，按自然尺寸居中
```

`natural-figure` is the recommended wrapper for book figures. It does **not**
scale coordinates: a canvas designed in centimetres stays at that size, so the
6–8 pt labels keep their proportions.

```typst
#import "@preview/figment:0.20.0": *

#natural-figure(55mm, {
  cylinder((0.0, 0.0), 1.8, 0.8, [输入文件])
  process-box((2.2, 0.1), 1.4, 0.7, [排序])
  arrow((1.82, 0.4), (2.18, 0.4))
})
```

### prim — low-level primitives

```typst
node(pos, label, r:, fill:, stroke-color:, font:)   cell(pos, w, h, label:, fill:)
cell-mid(pos, w, h, dir)      // 格子四边中点；dir 接受 "n"/"s"/"e"/"w" 与 "u"/"d"/"l"/"r"
draw-ellipse(center, rx, ry, fill:)   // CeTZ 没有 ellipse，这里补上（四段 bezier）
arrow(a, b, scale:)   edge(a, b)   poly(..pts, scale:)   ortho-link(a, b)
label-at(pos, body, fs:, fill:, anchor:, font:)   // 纯文字，无底板（原 label，避开内建名）
tag(pos, body, anchor:, fill:, color:, stroke:)
strike-edge(a, b, at:, size:)   // 在边上打 ×：该边被否决（原 strike，避开内建名）
edge-label-pair(a, b, left, right, k:, at-t:)  // 边的两侧各一个标注
badge(pos, body, dir:)   edge-label(a, b, body, off:, k:)   // k = 沿左法线让开的距离
subtree(pos, label, dashed:)   brace(a, b, label:)   bracket(x1, x2, y, label:)
rotate-arc(center, radius:, from:, to:, label:)   stage-arrow(from, to, label:)
cross(p, size:, weight:)   // 叉号：删掉的边 / 不可行
halo(p, r:, gap:, color:)  // 结点外的第二道圈
marker(p, shape:, size:, fill:)  // 实心/空心 圆、方块、菱形
point(p, r:, color:)  // 实心小点（原 dot：与数学里的 dot 符号同名，0.3.0 改名）
right-angle(corner, one, two, size:)  // 直角小方块：垂直 / 正交标记
draw-bezier-arc(left, cw, base, from-i, to-i, drop:)  // 两格之间的跨格弧
cell-swatch / box-swatch(fill:, stroke:, w:, h:)   // 色块图例项
line-swatch(color:, length:, weight:, dashed:)  // 线段图例项
dot-swatch(color:, size:, shape:)   // 实心点图例项
legend(pos, ((swatch: cell-swatch(…), label: […] ), …))  // 通用图例
```

`label-at` and `strike-edge` keep the old behaviour but are renamed so that
`import *` does not shadow Typst's built-in `label()` / `strike[…]`. The
generic `legend` lays out `(swatch:, label:)` rows from `pos` downward and can
draw a white plate with `frame: true` (add `frame-w:` for a precise width). The
three swatch constructors are pure descriptors:

```typst
#import "@preview/figment:0.20.0": *

#canvas({
  legend((0.2, 2.0), (
    (swatch: cell-swatch(fill: theme.fill, stroke: theme.lw-thin + theme.node),
     label: [看得见]),
    (swatch: line-swatch(color: theme.accent, dashed: true), label: [对角线]),
    (swatch: dot-swatch(color: theme.line), label: [可见格]),
  ), frame: true)
})
```

`bracket` is the scalar form of `brace` — give it two x's and a height instead of
two points, which sidesteps the "is this a centre or an edge?" mistake that
`brace` invites on node circles. `right-angle(corner, one, two)` draws the small
square at `corner` between the rays toward `one` and `two` (perpendicular foot,
projection, midpoint of a symmetric pair — the same three lines were re-derived
by hand three times before it existed). `draw-bezier-arc` routes an arc between
two array cells by cell index, so arc height and arrow position follow the cell
width instead of being recomputed per figure.

**`tag()`: `fill` is a plate, not a text colour.** `plate:` is an alias for it;
prefer `plate: white` when reading the call aloud. To put a label on top of a line,
write `tag(p, [c=10], fill: white)` — the plate hides the line while the text keeps the
body colour. Use `color:` for the text. Before 0.1.0 `fill` *was* the text colour, so
`tag(fill: white)` produced white-on-white and the line still ran through the label.

**Raw drawing** uses the exported `draw` namespace: `draw.line`, `draw.rect`,
`draw.circle`, `draw.bezier`, `draw.content`. These are deliberately **not** re-exported
under their bare names, because `line` / `rect` / `circle` / `content` are Typst builtins
and `content` in particular is a *type* — shadowing it breaks `type(x) == content`.

### util — pure arithmetic

```typst
lowbit(i)  lowbit-level(i)  depth-of(i)
seq-starts(x, widths)  even-starts(x, n, w)  row-center(...)  span-center(...)
as-indices(hl)  mapper(domain, span)  ints(from, to)  accumulate(...)
pair-key(a, b)  nkey(k)

lerp(a, b, t)              // 线段上参数 t 处的点
along(p, ang, len)         // 沿方向走一段
chain-pos(start, steps)    // 按边权成比例摆一串点
translate(pos, dx:, dy:)   // 整体平移（字典或点数组）
edge-get(table, a, b)      // 无向查表（pair-key 是单向的）
seg-len(a, b)  seg-dir(a, b)   // 长度、单位方向
at-perp(a, b, k, t: 0.5)   // 边上一点沿左法线偏移 k —— 给弧标权重
trim(a, b, r:)             // 两端各缩进 r，结点连边不压圆
center-pos(shape, cx:, cy:)  // 把一组点整体挪到 (cx, cy) 为中心
```

`pair-key` builds dictionary keys for edge annotations — Typst dict keys must be strings, tuples do not work.

`center-pos` exists because every layout starts at `(0, 0)`, so dropping one into
a panel or beside another figure means recomputing its bounding box by hand each
time. It accepts a `pos` dictionary or an array of points and keeps the relative
arrangement.

`at-perp` + `trim` replace the `dx/len`, `dy/len` trigonometry that six figures in the source book each re-derived:

```typst
let (p, q) = trim(a, b, r: theme.r)
edge(p, q)
tag(at-perp(p, q, 0.42), [c=10], fill: white)   // 一侧
tag(at-perp(p, q, -0.42), [w=2], fill: white)   // 另一侧
```

## Tests

The test suite lives in the [repository](https://github.com/wylovecat/figment),
not in the distributed package:

```bash
git clone https://github.com/wylovecat/figment && cd figment
sh tests/run.sh
```

`tests/pure-functions.typ` is an assertion sheet: 25 checks over the pure functions
(`cross2`, `signed-area2`, `convex-hull`, `seg-len`, `at-perp`, `trim`, `lowbit`, …),
each comparing against a hand-computed value. `examples/showcase.typ` renders every
capability on two pages and doubles as a compile smoke test.

`tests/cjk-probe.typ` is a font guard, not a figure. It is the last check `run.sh`
reports: it renders the probe twice — normally and with `--ignore-system-fonts` —
and fails if the two images come out byte-identical, which can only happen when
this machine cannot draw those characters at all. Typst reports a missing glyph by
drawing a `.notdef` box and exiting 0, so without this check a fontless machine
regenerates the README previews as a page of boxes and nothing complains.

Pure functions deserve special attention: when a module is only *available* but not
*used* by a given document, its bugs stay invisible. `convex-hull` once carried three
stacked defects — a multi-line expression silently split into two statements, a `let`
bound function referenced recursively (not allowed in Typst), and `pop()` whose return
value leaked into the outer expression. All three surfaced only when the assertion
sheet first called it.

## A canvas grows to hold whatever you draw

`#canvas({...})` sizes itself to the union of its elements — a background
`rect` sets the *minimum* size, not a clip. One label anchored `center` with its
left half outside the figure silently shifts the whole drawing right and crops
the left edge, because the bounding box grew to the left of the intended origin.
Keep labels inside, or pass `anchor: "west"` on left-edge annotations.

When labels sit on the outer edge (a `north`-anchored column header, a
`south`-anchored caption row), the canvas bbox ends exactly at the text, so the
figure caption or surrounding body text can touch it. Give the canvas breathing
room with CeTZ's own padding instead of wrapping the whole figure in `pad`:

```typst
#import "@preview/figment:0.20.0": *

#canvas(padding: (top: 5pt, bottom: 6pt), {
  // 图的内容；外沿标注不再贴住边界
})
```

`theme.with-theme(base, patch)` asserts that every key in `patch` already
exists in `base`, so a misspelled key (`fs-sm` written as `fssm`) now fails at
compile time with `figment: unknown theme key fssm` instead of being accepted
and ignored. Check the rendered figure only for layout, not for typos.

`dict.map(f)` passes **values only** — `pos.map((k, v) => …)` fails with
`missing argument: v`; write `pos.map(v => …)` or loop over `pos.pairs()`.

## CeTZ canvas scope shadows a few builtins

Inside `#canvas({...})` the body is evaluated in CeTZ's scope, which defines its
own `line` / `rect` / `circle` / `content` **and** — less obviously — `range`.
CeTZ's `range` takes `(a, b)` and returns an array, so:

- `range(0, 6, step: 2)` fails with `unexpected argument`; write
  `std.range(0, 6, step: 2)`.
- **`grid` and `align` too.** CeTZ exports both, with different signatures.
  Inside a module or function that did `#import draw: *`, `grid(...)` fails with
  `missing argument: to` — an error that points at the `grid` call and reads as
  if Typst itself were broken. Write `std.grid` / `std.align`. This bites
  figment's own `src/process.typ`; it will bite yours.
- `range(3, 5)` is an **array**, not a range object: `.start` / `.end` do not
  exist, and `type(x) == range` is already false on Typst ≥ 0.13 anyway.

figment's own pure functions accept both shapes (`as-indices` flattens integer
arrays), but hand-written figure code inside a canvas should prefer `std.range`
or plain arrays when the distinction matters.

## Known limitations

- No label placement/collision avoidance. `badge` and `edge-label` place text at
  a requested direction and nothing checks whether that lands on a line, another
  label or a node edge. Figures with many annotations still need a human pass.
- No axis/timeline primitive. DFS-order bands, prefix sums and number lines are
  drawn with a raw `line` plus manual ticks (three callers in the source book).
- `pair-key` is directional. `draw-graph` / `draw-tree` now fall back to the
  reversed key (`edge-get`), but hand-written dict lookups still are not.

- Requires the `draw` namespace of CeTZ 0.5.3; upgrading CeTZ needs a regression pass.
- Layout covers common shapes only (binary-heap level order, generic tree, circular /
  grid / layered graphs). Arbitrary graphs still need explicit coordinates.
- `stages-h/v` assume all panels share one size. When they don't, write coordinates directly —
  that is what the sequence figures in the source book do.
- `convex-hull` sorts with `key:`, which is fine at textbook scale but not for 10⁴+ points.
- `tag(fill:)` puts a **plate** behind the text (to hide a line crossing it); use `color:`
  to change the text colour. These were the same parameter before 0.1.0 and that was a bug.
