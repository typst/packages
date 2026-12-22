#import "theme.typ": ink, muted, rule, klein-blue, preset-color
#import "figure.typ": with-caption
#import "formula.typ": tick-step, tick-range
#import "marker.typ": plot-marker

#let default-color = ":klein-blue"
#let finite(t) = type(t) in (int, float) and calc.abs(t) < float.inf

/// 固定区间使用绝对坐标。端点重合时表示一个事件。
#let interval(first, last, label, color: default-color) = {
  assert(finite(first) and finite(last) and first <= last,
    message: "interval 的起止位置须为非递减的有限数值")
  (first: first, last: last, label: label, fill: preset-color(color))
}

/// 未指定标记时，离散模式填充单格，连续模式绘制实心菱形。
#let event(time, label, color: ":chapter-red", marker: auto, marker-stroke: auto) = {
  let point = interval(time, time, label, color: color)
  if marker in (auto, ":auto") and marker-stroke in (auto, ":auto") { return point }
  (..point, marker: marker, marker-stroke: marker-stroke)
}

// 仅离散模式按格距限制默认尺寸。显式尺寸由共用标记组件解析。
#let event-marker(point, height, pitch: auto) = {
  let shape = point.at("marker", default: auto)
  let spec = point.at("marker-stroke", default: auto)
  let available = if pitch == auto { height } else { calc.min(height, pitch) }
  if shape in (auto, ":auto") { shape = ":diamond-fill" }
  plot-marker(shape, spec, point.fill, default-size: calc.min(3.1mm, available * 2 / 3))
}

// 常规小数时长按十进制相加，避免 0.1 + 0.2 超过 0.3 的边界。
#let advance(cursor, length) = {
  if type(cursor) == int and type(length) == int { return cursor + length }
  let values = (cursor, length)
  if values.all(v => v == 0 or (1e-14 <= calc.abs(v) and calc.abs(v) < 1e14)) {
    return float(decimal(str(cursor)) + decimal(str(length)))
  }
  cursor + length
}

// 离散区间计入末格，连续区间允许共用端点。后续时长接在上一项之后。
#let locate-items(items, start, step) = {
  let cursor = if start == auto { step } else { start }
  let spans = ()
  for item in items {
    let part = if type(item) == array {
      interval(cursor, advance(cursor, item.first()) - step, item.at(1),
        color: item.at(2, default: default-color))
    } else { item }
    spans.push(part)
    cursor = part.last + step
  }
  spans.sorted(key: s => s.first)
}

/// 轨道先于 timeline 构造。两种坐标的终点均可在传入轨道前用于参考线。
#let track(label, start: auto, note: [], ..items) = {
  assert(items.named() == (:), message: "track 的区间与事件须按位置传入")
  assert(start == auto or finite(start), message: "track 的 start 须为 auto 或有限数值")
  let parts = items.pos()
  let integral = start == auto or type(start) == int
  for item in parts {
    if type(item) == array {
      assert(item.len() in (2, 3) and finite(item.first()) and item.first() > 0,
        message: "时长元组须为 (正时长, 标签) 或 (正时长, 标签, 颜色)")
      integral = integral and type(item.first()) == int
    } else {
      assert(type(item) == dictionary and ("first", "last", "fill", "label").all(k => k in item),
        message: "track 接收时长元组、interval 或 event")
      integral = integral and type(item.first) == int and type(item.last) == int
    }
  }

  let segments = locate-items(parts, start, 0)
  let spans = if integral {
    if parts.any(it => type(it) == array) { locate-items(parts, start, 1) } else { segments }
  }
  let next = if spans != none and spans.len() > 0 { spans.last().last + 1 }
  let end = if segments.len() > 0 { calc.max(..segments.map(s => s.last)) }
  let remark(value) = if note != auto { note } else if value == none { [] } else { [#value] }
  (label: label, spans: spans, next: next, note: remark(next),
    segments: segments, end: end, end-note: remark(end))
}

// 将相交区间分配到不同层，返回可用的最上层并更新该层的右端点。
#let reserve(ends, left, right) = {
  let index = ends.position(x => x <= left)
  if index == none {
    index = ends.len()
    ends.push(right)
  } else { ends.at(index) = right }
  (ends, index)
}

// 连续模式按时长分层，事件标签在排版时按实际宽度分层。
#let layers(row) = {
  let ends = ()
  let bars = ()
  let points = ()
  for item in row.segments {
    if item.first == item.last {
      points.push(item)
    } else {
      let level = 0
      (ends, level) = reserve(ends, item.first, item.last)
      bars.push((..item, level: level))
    }
  }
  (label: row.label, note: row.end-note, bars: bars, points: points, levels: calc.max(1, ends.len()))
}

// 两种模式共享刻度高亮与参考线，离散模式只接受整数格号。
#let guide-positions(guide, first, last, continuous: false) = {
  if guide == none { return () }
  let positions = if type(guide) == array { guide } else { (guide,) }
  for n in positions {
    assert(finite(n) and (continuous or type(n) == int) and first <= n and n <= last,
      message: "guide 须位于时间轴范围内，离散模式仅接受整数格号，收到 " + repr(n))
  }
  positions.dedup()
}

#let rule-y = 5.5mm
#let top-y = 9mm
#let widest(items) = calc.max(..items.map(it => measure(it).width))
#let tick-label(value, strong) = text(
  9pt, weight: if strong { 700 } else { 400 },
  fill: if strong { klein-blue } else { muted }, str(value),
)
#let at(x, y, body) = place(top + left, dx: x, dy: y, body)
#let guide-line(x, total, thickness) = at(x, rule-y,
  line(end: (0pt, total - rule-y),
    stroke: (paint: klein-blue, thickness: thickness, dash: (2pt, 1.5pt))),
)

// 方格、刻度和区间文字使用同一格距，避免末端出现累计偏移。
#let track-body(row, first, count, pitch, height, empty) = {
  let colors = (empty,) * count
  let annotations = ()
  for part in row.spans {
    let offset = part.first - first
    let length = part.last - part.first + 1
    if "marker" in part {
      let (symbol, size) = event-marker(part, height, pitch: pitch)
      if symbol != none {
        annotations.push(at((offset + 0.5) * pitch - size / 2, (height - size) / 2, symbol))
      }
    } else {
      for i in range(offset, offset + length) { colors.at(i) = part.fill }
    }
    if part.label != [] {
      let label = text(9pt, fill: ink, part.label)
      let available = length * pitch
      let ratio = calc.min(100%, available / calc.max(1pt, measure(label).width) * 100%)
      annotations.push(at(offset * pitch, height + 1.3mm,
        box(width: available, align(center, scale(x: ratio, y: ratio, reflow: true, label))),
      ))
    }
  }
  let gap = calc.min(0.55mm, pitch * 0.14)
  block(width: count * pitch, height: height + 5.5mm, {
    for (i, fill) in colors.enumerate() {
      at(pitch * i + gap / 2, 0pt,
        rect(width: pitch - gap, height: height, fill: fill, stroke: none))
    }
    for item in annotations { item }
  })
}

// 两侧按最宽文字预留空间。未设置备注时不占列宽。
#let axis-heading(body) = text(9pt, fill: muted, body)
#let row-name(body) = text(weight: 600, body)
#let row-note(body) = text(weight: 600, fill: klein-blue, body)
#let right-at(y, body) = place(top + right, dy: y, body)
#let note-width(rows, notes) = {
  if notes == [] and rows.all(r => r.note == []) { return 0pt }
  widest((axis-heading(notes), ..rows.map(r => row-note(r.note)))) + 3mm
}

#let draw-discrete(area, rows, first, last, unit, ticks, guides, height, notes, empty) = {
  let count = last - first + 1
  let left-w = widest((axis-heading(unit), ..rows.map(r => row-name(r.label)))) + 3mm
  let width = area.width - left-w - note-width(rows, notes)
  assert(width > 0pt, message: "时间轴的轨道名与备注超出版心宽度")
  let pitch = width / count
  let stride = if ticks == auto {
    let mark-w = widest((axis-heading(str(first)), axis-heading(str(last)))) + 0.8mm
    calc.max(1, calc.ceil(mark-w / pitch))
  } else { ticks }
  let step = height + 8.5mm
  let total = top-y + rows.len() * step - 2mm
  let middle(y, body) = y + (height - measure(body).height) / 2
  block(width: 100%, height: total, {
    at(0pt, 0pt, axis-heading(unit))
    right-at(0pt, axis-heading(notes))
    at(0pt, rule-y, line(length: 100%, stroke: 0.6pt + rule))
    if stride != none {
      for i in range(0, count, step: stride) {
        let n = first + i
        let tick = tick-label(n, n in guides)
        at(left-w + (i + 0.5) * pitch - measure(tick).width / 2, 0pt, tick)
      }
    }
    for (i, row) in rows.enumerate() {
      let y = top-y + i * step
      let label = row-name(row.label)
      let remark = row-note(row.note)
      at(0pt, middle(y, label), label)
      at(left-w, y, track-body(row, first, count, pitch, height, empty))
      right-at(middle(y, remark), remark)
    }
    for n in guides {
      guide-line(left-w + (n - first) * pitch, total, 0.8pt)
    }
  })
}

// 极密刻度按整倍数抽取，避免为每个毫秒创建一个不可见的标签。
#let regular-ticks(first, last, ticks, width) = {
  let step = if ticks == auto { tick-step(last - first) } else { ticks }
  assert(finite(step) and step > 0, message: "ticks 须为 auto、none 或正数")
  let label-width = widest((first, last).map(t => text(9pt, str(t)))) + 1mm
  let capacity = calc.max(1, calc.floor(width / label-width))
  let min-step = (last - first) / capacity
  // tick-step 为六个间隔选取十进制步长，抽取后仍落在原刻度上。
  let stride = if step < min-step { calc.ceil(tick-step(6 * min-step) / step) } else { 1 }
  tick-range(first, last, step * stride).filter(t => first < t and t < last)
}

// 优先保留端点和参考时刻的数字。隐藏相撞的刻度文字不改变时间坐标。
#let axis-marks(first, last, ticks, guides, x) = {
  if ticks == none { return () }
  let regular = regular-ticks(first, last, ticks, x(last))
  let marks = ()
  for t in (first, last, ..guides, ..regular).dedup() {
    let strong = t in guides
    let number = tick-label(t, strong)
    let half = measure(number).width / 2
    let center = x(t)
    if marks.all(m => calc.abs(m.x - center) >= half + m.half + 1mm) {
      marks.push((x: center, half: half, number: number, strong: strong))
    }
  }
  marks
}

// 持续段和事件分别按可用宽度缩放文字，持续段还受轨道高度限制。
#let fit-label(body, width, height: none) = {
  let dim = measure(body)
  let ratio = calc.min(1, width / calc.max(1pt, dim.width))
  if height != none { ratio = calc.min(ratio, height / calc.max(1pt, dim.height)) }
  scale(ratio * 100%, reflow: true, body)
}

#let draw-continuous-track(row, x, width, height, paper, empty) = {
  let step = height + 1.2mm
  let depth = (row.levels - 1) * step + height
  let items = ()
  if empty != none {
    for level in range(row.levels) {
      items.push(at(0pt, level * step + height / 2, line(length: width, stroke: 0.6pt + empty)))
    }
  }
  for bar in row.bars {
    let w = x(bar.last) - x(bar.first)
    let label = text(9.5pt, fill: ink, bar.label)
    let paint = bar.fill
    items.push(at(x(bar.first), bar.level * step, rect(
      width: w, height: height, inset: 0pt, radius: calc.min(1mm, w / 4),
      fill: if paint != none { color.mix((paint, 16%), (paper, 84%), space: color.rgb) },
      stroke: if paint != none { 0.85pt + paint },
      align(center + horizon, fit-label(label, w * 0.88, height: height * 0.76)),
    )))
  }

  let label-step = 4.5mm
  let labels = ()
  let bottom = depth
  let ends = ()
  for point in row.points {
    let cx = x(point.first)
    let cy = depth - height / 2
    // 持续段内部的标记移至下边缘，以免遮住段内文字。
    if row.bars.any(b => b.level == row.levels - 1 and b.first < point.first and point.first < b.last) {
      cy = depth
    }
    let (symbol, size) = event-marker(point, height)
    if symbol != none {
      items.push(at(cx - size / 2, cy - size / 2, symbol))
      bottom = calc.max(bottom, cy + size / 2)
    }
    if point.label == [] { continue }
    let content = text(9pt, fill: ink, point.label)
    let label = box(fill: paper, outset: 0.5mm, fit-label(content, width))
    let w = measure(label).width
    let dx = calc.max(0pt, calc.min(cx - w / 2, width - w))
    let level = 0
    (ends, level) = reserve(ends, dx, dx + w + 1mm)
    labels.push(at(dx, level * label-step, label))
  }
  // 标记向下伸出轨道时，标签整体下移，保留标记与文字之间的间距。
  let total = bottom
  if labels.len() > 0 {
    let label-y = calc.max(depth + 2mm, bottom + 0.45mm)
    items.push(at(0pt, label-y, block(width: width, labels.join())))
    total = label-y - 2mm + ends.len() * label-step
  }
  (body: items.join(), depth: depth, total: total)
}

#let draw-continuous(area, rows, first, last, unit, ticks, guides, height, notes, empty) = {
  let heading = axis-heading(unit)
  let names = rows.map(row => row-name(row.label))
  let margin(t) = calc.max(2mm, measure(text(9pt, str(t))).width / 2)
  let start-x = widest(names + (heading,)) + 3mm + margin(first)
  let width = area.width - start-x - margin(last) - note-width(rows, notes)
  assert(width > 0pt, message: "时间轴的轨道名与备注超出版心宽度")
  let x(t) = (t - first) / (last - first) * width
  let marks = axis-marks(first, last, ticks, guides, x)
  let paper = if type(page.fill) == color { page.fill } else { white }
  let bodies = rows.map(row => draw-continuous-track(row, x, width, height, paper, empty))
  let gap = 4mm
  let total = top-y + bodies.map(b => b.total + gap).sum() - gap
  block(width: 100%, height: total, {
    at(0pt, 0pt, heading)
    right-at(0pt, axis-heading(notes))
    at(0pt, rule-y, line(length: 100%, stroke: 0.6pt + rule))
    for m in marks {
      at(start-x + m.x - m.half, 0pt, m.number)
      if not m.strong {
        at(start-x + m.x, rule-y, line(end: (0pt, total - rule-y), stroke: 0.4pt + rule.lighten(20%)))
      }
    }
    for t in guides {
      guide-line(start-x + x(t), total, 0.75pt)
    }
    let y = top-y
    for (i, (name, row)) in names.zip(bodies).enumerate() {
      let remark = row-note(rows.at(i).note)
      right-at(y + (row.depth - measure(remark).height) / 2, remark)
      at(0pt, y + (row.depth - measure(name).height) / 2, name)
      at(start-x, y, block(width: width, height: row.total, row.body))
      y += row.total + gap
    }
  })
}

/// 离散模式的 N 表示第 1 至 N 格，连续模式的 T 表示从 0 至 T 的时长。
#let timeline(
  bounds, mode: ":discrete", unit: auto, ticks: auto, guide: none, height: 7mm,
  notes: [], empty: auto, caption: none, ..tracks,
) = {
  show: with-caption.with(caption)
  assert(mode in (":discrete", ":continuous"), message: "timeline 的 mode 须为 \":discrete\" 或 \":continuous\"")
  let continuous = mode == ":continuous"
  let rows = tracks.pos()
  assert(tracks.named() == (:) and rows.len() > 0, message: "时间轴至少需要一条轨道")
  assert(height > 0pt, message: "时间轴轨道高度须为正值")
  if finite(bounds) { bounds = (if continuous { 0 } else { 1 }, bounds) }
  assert(type(bounds) == array and bounds.len() == 2 and bounds.all(finite),
    message: "timeline 的范围须为正数或起止数值对")
  let (first, last) = bounds
  if unit == auto { unit = if continuous { [ms] } else { [] } }

  if continuous {
    assert(first < last, message: "连续时间轴的终点须大于起点")
  } else {
    assert(bounds.all(n => type(n) == int) and first <= last,
      message: "离散时间轴须指定正整数或整数闭区间")
    assert(ticks in (auto, none) or (type(ticks) == int and ticks > 0),
      message: "离散模式的 ticks 须为 auto、none 或正整数")
  }
  for row in rows {
    assert(type(row) == dictionary and ("label", "spans", "segments", "note", "end-note").all(k => k in row),
      message: "时间轴的轨道须由 track 定义")
    let spans = if continuous { row.segments } else { row.spans }
    assert(spans != none, message: "离散模式的起点、时长和事件位置须为整数")
    assert(spans.all(s => first <= s.first and s.last <= last),
      message: "轨道区间或事件超出时间轴范围")
    if not continuous {
      for i in range(1, spans.len()) {
        assert(spans.at(i - 1).last < spans.at(i).first,
          message: "同一离散轨道的区间不能重叠")
      }
    }
  }
  if continuous { rows = rows.map(layers) }
  if empty == auto { empty = if continuous { rule } else { rgb("#dce5eb") } }
  let draw = if continuous { draw-continuous } else { draw-discrete }
  let guides = guide-positions(guide, first, last, continuous: continuous)
  block(width: 100%, breakable: false, layout(area => {
    set par(justify: false, leading: 0pt)
    set text(size: 10.5pt, fill: ink, number-width: "tabular")
    draw(area, rows, first, last, unit, ticks, guides, height, notes, preset-color(empty))
  }))
}
