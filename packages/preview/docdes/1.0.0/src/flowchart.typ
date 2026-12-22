#import "theme.typ": ink, klein-blue, muted, preset-name, preset-color
#import "figure.typ": with-caption

// 节点只用圆角矩形。色彩表示它在玩法循环中的作用。
#let styles = (
  action: (fill: none, stroke: klein-blue, color: ink),
  reward: (fill: rgb("#FDF6E3"), stroke: rgb("#C69B42"), color: ink),
  goal: (fill: rgb("#dbe5ff"), stroke: klein-blue, color: ink),
)

#let node(id, body, kind: ":action", pos: auto, fill: auto, stroke: auto) = {
  kind = preset-name(kind)
  assert(type(id) == str and id != "", message: "节点 ID 须为非空字符串")
  assert(kind in styles, message: "未知节点类型 " + repr(kind))
  let style = styles.at(kind)
  (id: id, body: body, pos: pos, color: style.color,
    fill: if fill == auto { style.fill } else { preset-color(fill) },
    stroke: if stroke == auto { style.stroke } else { preset-color(stroke) })
}

#let edge(from, to, label: none, arrow: ":end", dashed: false, color: klein-blue) = {
  arrow = preset-name(arrow)
  assert(arrow in ("end", "start", "both", "none"), message: "未知箭头类型 " + repr(arrow))
  (from: from, to: to, label: label, arrow: arrow, dashed: dashed, color: preset-color(color))
}

#let branch(from, to, condition, color: muted) = edge(
  from, to, label: condition, dashed: true, color: color,
)

#let shift(p, v, k) = (p.first() + v.first() * k, p.last() + v.last() * k)
#let diff(a, b) = (a.first() - b.first(), a.last() - b.last())
#let at(p, body) = place(top + left, dx: p.first(), dy: p.last(), body)

// 在直线或椭圆上找出离开矩形的位置。起点和终点可共用同一算法。
#let exit-point(path, inside, outside, half-size) = {
  let center = path(inside)
  for _ in range(14) {
    let t = (inside + outside) / 2
    let (x, y) = diff(path(t), center)
    if calc.abs(x) < half-size.first() and calc.abs(y) < half-size.last() {
      inside = t
    } else { outside = t }
  }
  outside
}

#let tip(p, v, paint) = {
  let (dx, dy) = v
  let length = calc.sqrt(calc.pow(dx / 1pt, 2) + calc.pow(dy / 1pt, 2)) * 1pt
  let base = shift(p, v, -3mm / length)
  let side = (-dy, dx)
  at((0pt, 0pt), polygon(p, shift(base, side, 1.35mm / length),
    shift(base, side, -1.35mm / length), fill: paint))
}

#let connect(e, path, tangent, box-size, arc: 0deg) = context {
  let stroke = (paint: e.color, thickness: 1.15pt)
  if e.dashed { stroke.insert("dash", (3.5pt, 3pt)) }
  let clearance = box-size.map(d => d / 2 + 1.6mm)
  let a = exit-point(path, 0, 1, clearance)
  let b = exit-point(path, 1, 0, clearance)
  assert(a < b, message: "节点过近，请增大间距或缩小节点")

  let segment(s, t) = {
    let p = path(s)
    let q = path(t)
    at((0pt, 0pt), if arc == 0deg {
      line(start: p, end: q, stroke: stroke)
    } else {
      // 以两端的切线拟合椭圆弧，箭头沿切线落在节点前。
      let k = 4 / 3 * calc.tan(arc * (t - s) / 4)
      curve(curve.move(p), curve.cubic(shift(p, tangent(s), k),
        shift(q, tangent(t), -k), q), stroke: stroke)
    })
  }
  if e.label == none {
    segment(a, b)
  } else {
    // 为标签断开连线，让底色直接透出。
    let label = text(0.88em, fill: e.color, top-edge: "bounds", bottom-edge: "bounds", e.label)
    let size = measure(label)
    let gap = (size.width / 2 + 1.5mm, size.height / 2 + 1mm)
    let mid = (a + b) / 2
    let l = exit-point(path, mid, a, gap)
    let r = exit-point(path, mid, b, gap)
    assert(l > a and r < b, message: "连线标签过长，请缩短文字或增大间距")
    segment(a, l)
    segment(r, b)
    at(diff(path(mid), (size.width / 2, size.height / 2)), label)
  }
  if e.arrow in ("start", "both") { tip(path(a), tangent(a).map(d => -d), e.color) }
  if e.arrow in ("end", "both") { tip(path(b), tangent(b), e.color) }
}

// 保留节点的声明顺序，环形布局按此顺序连接相邻节点。
#let collect-items(items, loop) = {
  let nodes = (:)
  let edges = ()
  assert(items.named().len() == 0, message: "未识别的流程图参数 " + repr(items.named().keys()))
  for item in items.pos() {
    if "id" in item {
      assert(item.id not in nodes, message: "重复的节点 ID " + item.id)
      assert(loop == (item.pos == auto), message: "flowchart 需要 pos 坐标，game-loop 自动定位")
      nodes.insert(item.id, item)
    } else { edges.push(item) }
  }
  let count = nodes.len()
  assert(count >= (if loop { 3 } else { 1 }), message: "循环至少需要三个节点，普通图至少需要一个节点")
  (nodes, edges)
}

// 手动布局按节点位置取边界，环形布局为完整的椭圆弧留出空间。
#let chart-frame(nodes, box-size, orbit, loop) = {
  let (rx, ry) = orbit
  let (w, h) = box-size
  let count = nodes.len()
  let step = 360deg / count
  let ellipse(t) = (rx * calc.sin(t * step), -ry * calc.cos(t * step))
  let coords = if loop { range(count).map(ellipse) } else { nodes.values().map(n => n.pos) }
  let xs = if loop { (-rx, rx) } else { coords.map(p => p.first()) }
  let ys = if loop { (-ry, ry) } else { coords.map(p => p.last()) }
  let left-x = calc.min(..xs) - w / 2 - 1mm
  let top-y = calc.min(..ys) - h / 2 - 1mm
  let total-w = calc.max(..xs) + w / 2 + 1mm - left-x
  let total-h = calc.max(..ys) + h / 2 + 1mm - top-y
  let point(p) = diff(p, (left-x, top-y))
  let centers = nodes.keys().zip(coords.map(point)).to-dict()
  let arc-point(t) = point(ellipse(t))
  let arc-tangent(t) = (rx * calc.cos(t * step), ry * calc.sin(t * step))
  (width: total-w, height: total-h, centers: centers,
    arc-point: arc-point, arc-tangent: arc-tangent, step: step)
}

#let draw-edges(edges, frame, box-size, loop) = {
  let centers = frame.centers
  if loop {
    let ids = centers.keys()
    let count = ids.len()
    let arc-point = frame.arc-point
    let arc-tangent = frame.arc-tangent
    for i in range(count) {
      let next = calc.rem(i + 1, count)
      let start = ids.at(i)
      let end = ids.at(next)
      // 显式指定相邻连线时，用它覆盖默认弧线的样式和标签。
      let index = edges.position(e => e.from == start and e.to == end)
      let e = if index == none { edge(start, end) } else { edges.remove(index) }
      connect(e, t => arc-point(i + t), t => arc-tangent(i + t), box-size, arc: frame.step)
    }
  }
  for e in edges {
    for id in (e.from, e.to) {
      assert(id in centers, message: "连线引用了不存在的节点 " + repr(id))
    }
    let p = centers.at(e.from)
    let v = diff(centers.at(e.to), p)
    assert(v != (0pt, 0pt), message: "连线两端必须位于不同位置")
    connect(e, t => shift(p, v, t), t => v, box-size)
  }
}

/// 默认按 pos 给出的物理坐标排布。开启 loop 后按声明顺序自动连成一圈。
#let flowchart(width: 100%, box-size: (36mm, 14mm), radius: 3mm, font-size: 12pt,
               loop: false, orbit: (59mm, 55mm), caption: none, ..items) = {
  show: with-caption.with(caption)
  let (rx, ry) = orbit
  let (w, h) = box-size
  assert(w > 0pt and h > 0pt and rx > 0pt and ry > 0pt, message: "节点尺寸和环半径须为正数")
  let (nodes, edges) = collect-items(items, loop)
  let frame = chart-frame(nodes, box-size, orbit, loop)

  set par(justify: false, leading: 0.35em)
  set text(size: font-size, fill: ink)
  let picture = block(width: frame.width, height: frame.height, breakable: false, {
    draw-edges(edges, frame, box-size, loop)
    for (id, n) in nodes {
      at(diff(frame.centers.at(id), (w / 2, h / 2)), block(
        width: w, height: h, radius: radius, fill: n.fill, stroke: 1pt + n.stroke,
        align(center + horizon, text(fill: n.color, n.body)),
      ))
    }
  })
  block(width: width, breakable: false, layout(size => {
    let ratio = calc.min(100%, size.width / frame.width * 100%)
    align(center, scale(x: ratio, y: ratio, reflow: true, picture))
  }))
}

#let game-loop = flowchart.with(loop: true)
