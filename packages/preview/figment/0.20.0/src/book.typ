// ============================================================
// figment · book
// 技术书常见但不是“算法结构”的图元：文件柱、流程框、弧形箭头、
// 划分条、量纲分式表、珍珠点，以及按自然厘米尺寸排版图的包装器。
//
// 这些函数全部调用 draw.*，因此不返回值；坐标请先用纯函数算好。
// ============================================================
#import "@preview/cetz:0.5.3": canvas, draw
#import draw: *
#import "theme.typ": theme
#import "prim.typ": cell, arrow, tag, draw-ellipse, text-opts
#import "util.typ": seg-dir

/// 带题头的圆角面板：技术书插图的骨架。
/// 一张图通常是 2–4 个这样的面板并排，题头居中写在面板顶部。
/// 内嵌的浅底小面板传 fill: theme.faint、radius: 0.14 即可。
#let panel(pos, w, h, title: none, fill: white, stroke: none, radius: 0.18,
           title-fs: none, title-dy: 0.46, dashed: false, t: theme) = {
  let (x, y) = (pos.at(0), pos.at(1))
  let sc = if stroke == none { t.rule } else { stroke }
  let st = if dashed {
    (paint: sc, thickness: t.lw-thin, dash: "dashed")
  } else {
    t.lw-thin + sc
  }
  rect((x, y), (rel: (w, h)), radius: radius, fill: fill, stroke: st)
  if title != none {
    content((x + w / 2, y + h - title-dy), text(
      size: if title-fs == none { t.fs } else { title-fs },
      fill: t.text,
    )[#title])
  }
}

/// 文件 / 数据库柱：左下角 + 宽高，顶部椭圆，底部下弧。
#let cylinder(pos, w, h, label, size: 8pt, ry: 0.10, fill: white, t: theme) = {
  let (x, y) = (pos.at(0), pos.at(1))
  rect((x, y), (rel: (w, h)), fill: fill, stroke: none)
  line((x, y), (x, y + h), stroke: t.lw + t.line)
  line((x + w, y), (x + w, y + h), stroke: t.lw + t.line)
  let pts = range(13).map(i => {
    let a = calc.pi * i / 12
    (x + w / 2 - w / 2 * calc.cos(a), y - ry * calc.sin(a))
  })
  line(..pts, stroke: t.lw + t.line)
  draw-ellipse((x + w / 2, y + h), w / 2, ry, t: t)
  if label != none {
    content((x + w / 2, y + h * 0.55), text(size: size, fill: t.text)[#label])
  }
}

/// 面板的内容区（纯函数，可返回值）：扣掉题头那一行之后的可画区域。
/// panel() 只画不返回，内边距只能靠 title-dy 反推——子面板顶边贴住题头
/// 这种事就是这样做出来的。要精确摆放就先算这个矩形。
#let panel-inner(pos, w, h, pad: 0.25, title-h: 0.62) = (
  pos.at(0) + pad,
  pos.at(1) + pad,
  w - 2 * pad,
  h - 2 * pad - title-h,
)

/// 盒子结点：**中心 + 宽高** 的方框，和 node() 对称。
/// cell() 给的是左下角，circuit/流程/主线图里十个里有九个想的是「盒心在哪」，
/// 于是每个盒子都要写一遍 cx - w/2。圆角默认 0.02（近直角）。
#let box-node(center, w, h, label: none, r: 0.02, fill: white, stroke: none,
              fs: none, t: theme) = {
  let (x, y) = (center.at(0) - w / 2, center.at(1) - h / 2)
  draw.rect((x, y), (rel: (w, h)), radius: r, fill: fill,
    stroke: (if stroke == none { t.lw } else { stroke }) + t.node)
  if label != none {
    content((x + w / 2, y + h / 2), text(
      size: if fs == none { t.fs } else { fs }, fill: t.text)[#label])
  }
}

/// 流程框：与 cell 同尺寸，居中放一段文字。
#let process-box(pos, w, h, label, size: 8pt, fill: white, t: theme) = {
  cell(pos, w, h, fill: fill, t: t)
  if label != none {
    content((pos.at(0) + w / 2, pos.at(1) + h / 2),
      text(size: size, fill: t.text)[#label])
  }
}

/// 二次弧线箭头：数组格之间、树上「上跳 2^j 步」、流程图回指的通用曲线。
/// rise 是控制点相对两端点较高者的抬高量（正数在上方）；
/// 端点在弦方向上各缩进 trim-a / trim-b，箭头不会扎进圆里。
/// 注意端点是沿**弦**缩进而不是沿曲线切线——弧很弯时把 trim 调大一点。
#let arc-arrow(a, b, rise: 0.45, weight: 0.7pt, color: none,
               trim-a: 0.0, trim-b: 0.0, label: none, label-pos: 0.5,
               label-gap: 0.12, fs: none, mark-scale: 1.14, t: theme) = {
  let c = if color == none { t.line } else { color }
  let steps = 18
  let (ux, uy) = seg-dir(a, b)
  let p0 = (a.at(0) + ux * trim-a, a.at(1) + uy * trim-a)
  let p1 = (b.at(0) - ux * trim-b, b.at(1) - uy * trim-b)
  let (ax, ay) = (p0.at(0), p0.at(1))
  let (bx, by) = (p1.at(0), p1.at(1))
  let cx = (ax + bx) / 2
  let cy = calc.max(ay, by) + rise
  let pts = range(steps + 1).map(i => {
    let u = 1 - i / steps
    let v = i / steps
    (u * u * ax + 2 * u * v * cx + v * v * bx,
     u * u * ay + 2 * u * v * cy + v * v * by)
  })
  line(..pts, stroke: weight + c,
    mark: (end: "stealth", fill: c, scale: mark-scale))
  if label != none {
    let idx = calc.clamp(int(steps * label-pos), 0, steps)
    let lp = pts.at(idx)
    content((lp.at(0), lp.at(1) + label-gap), text(..((
      size: if fs == none { t.fs-sm } else { fs }, fill: t.text) + text-opts(none, t)))[#label])
  }
}

/// 划分条：segments = ((宽度, 标签), …)，marks = ((比例, 标签), …)。
/// 比例 0..1 相对整条长度；指针从条下方引出。
#let partition-bar(pos, segments, marks: (), h: 0.58, fs: 8pt, t: theme) = {
  let (x0, y0) = (pos.at(0), pos.at(1))
  let total = segments.fold(0.0, (a, s) => a + s.at(0))
  let x = x0
  for (w, label) in segments {
    rect((x, y0), (rel: (w, h)), fill: white, stroke: 0.7pt + t.line)
    if label != none {
      content((x + w / 2, y0 + h / 2), text(size: fs, fill: t.text)[#label])
    }
    x += w
  }
  for (fx, label) in marks {
    let mx = x0 + fx * total
    arrow((mx, y0 - 0.03), (mx, y0 - 0.42), t: t)
    if label != none {
      content((mx, y0 - 0.60), text(size: fs * 0.95, fill: t.text)[#label])
    }
  }
}

/// 上下两行的分式表（量纲分析、单位换算）。
/// widths 为各列宽度；top/bottom 中的 none 表示空格。
#let fraction-table(pos, widths, top, bottom, h: 0.66, fs: 7.4pt, t: theme) = {
  let (x, y) = (pos.at(0), pos.at(1))
  let total = widths.fold(0.0, (a, b) => a + b)
  line((x, y), (x + total, y), stroke: 0.6pt + t.line)
  line((x, y + h / 2), (x + total, y + h / 2), stroke: 0.6pt + t.line)
  line((x, y + h), (x + total, y + h), stroke: 0.6pt + t.line)
  let acc = x
  for (i, w) in widths.enumerate() {
    if i > 0 {
      line((acc, y), (acc, y + h), stroke: 0.6pt + t.line)
    }
    let a = if i < top.len() { top.at(i) } else { none }
    let b = if i < bottom.len() { bottom.at(i) } else { none }
    if a != none { content((acc + w / 2, y + h * 0.72), text(size: fs, fill: t.text)[#a]) }
    if b != none { content((acc + w / 2, y + h * 0.27), text(size: fs, fill: t.text)[#b]) }
    acc += w
  }
  line((acc, y), (acc, y + h), stroke: 0.6pt + t.line)
}

/// 珍珠：深色底圆 + 珠体 + 左上高光 + 右下暗点。
#let bead(center, r, base: rgb("#F2EEE4"), shade: rgb("#C9C2B4"),
          edge: rgb("#CFC7B8"), t: theme) = {
  let (x, y) = (center.at(0), center.at(1))
  circle((x + 0.05, y - 0.08), radius: r, fill: shade, stroke: none)
  circle((x, y), radius: r, fill: base, stroke: 0.5pt + edge)
  circle((x - r * 0.28, y + r * 0.32), radius: r * 0.42, fill: white, stroke: none)
  circle((x + r * 0.30, y - r * 0.25), radius: r * 0.18, fill: shade, stroke: none)
}

/// 按“自然厘米”排版：body 里的 1 单位 = 1cm，不做坐标缩放。
/// 这是给技术书插图的推荐入口，避免“坐标缩小、字号不变”的挤压。
#let natural-figure(width, body) = align(center,
  block(width: width, canvas(length: 1cm, body)))
