#import "theme.typ": ink, muted, rule, klein-blue, preset-color, equation-number
#import "figure.typ": with-caption
#import "marker.typ": plot-marker, marker-appearance, hollow-square, star-vertices

// 两侧预留相同的编号空间。过宽时仅缩小公式，变量说明保持原字号。
#let numbered-formula(body, size) = layout(area => {
  set math.equation(numbering: none)
  let natural = measure(text(size, body)).width
  let margin = measure(text(size, [(00)])).width + 1.5mm
  let factor = calc.min(1, area.width / (natural + 2 * margin))
  set math.equation(numbering: equation-number)
  text(size * factor, fill: ink, body)
})

/// 公式正文使用 Typst 数学模式。每个符号与说明组成一对，按传入顺序排列。
#let formula(body, terms: (), columns: 3, size: 16pt) = block(
  width: 100%, breakable: false, above: 4mm, below: 4mm,
  stroke: (top: 0.6pt + rule, bottom: 0.6pt + rule),
  inset: (y: 4mm),
  {
    numbered-formula(body, size)
    if terms.len() > 0 {
      v(3mm)
      set par(justify: false, leading: 0.45em)
      grid(
        columns: (1fr,) * calc.min(columns, terms.len()), gutter: 3mm,
        ..terms.map(((symbol, description)) => grid(
          columns: (auto, 1fr), column-gutter: 2mm, align: horizon,
          text(12pt, fill: klein-blue, symbol), text(10pt, fill: muted, description),
        )),
      )
    }
  },
)

// 刻度首尾决定显示范围。显式检查范围，避免采样点越过坐标轴。
#let check-axis(values, name, ordered: true) = {
  assert(type(values) == array and values.all(v => type(v) in (int, float)), message: name + "须为数值数组")
  assert(values.len() > 0, message: name + "不能为空")
  if not ordered { return }
  assert(values.len() >= 2, message: name + "至少需要两个数值")
  for i in range(1, values.len()) {
    assert(values.at(i) > values.at(i - 1), message: name + "须严格递增")
  }
}

// 整数指定相邻主刻度间的次刻度数。显式坐标中与主刻度重合的项自动略过。
#let minor-positions(ticks, minor) = {
  if type(minor) == array {
    assert(minor.all(v => ticks.first() <= v and v <= ticks.last()),
      message: "次刻度须在坐标轴范围内")
    return minor.dedup().filter(v => v not in ticks)
  }
  assert(type(minor) == int and minor >= 0, message: "次刻度须为非负整数或坐标数组")
  let positions = ()
  for i in range(1, ticks.len()) {
    let start = ticks.at(i - 1)
    let step = (ticks.at(i) - start) / (minor + 1)
    for j in range(1, minor + 1) { positions.push(start + j * step) }
  }
  positions
}

// 按数据跨度选择接近六个区间的 1、2、5 倍十进制步长。
#let tick-step(span) = {
  let target = span / 6
  let unit = calc.pow(10, calc.floor(calc.log(target)))
  (1, 2, 5, 10).find(n => n * unit >= target) * unit
}

// 十进制间隔按整数倍定位，避免出现 0.30000000000000004 或重复的端点。
#let tick-range(low, high, step) = {
  let unit = decimal(str(step))
  let first = calc.floor(decimal(str(low)) / unit)
  let last = calc.ceil(decimal(str(high)) / unit)
  range(first, last + 1).map(i => {
    let value = i * unit
    if value == calc.floor(value) { int(value) } else { float(value) }
  })
}

// 横轴保留采样端点，纵轴向外取整。截短的首尾区间仍沿用完整区间的次刻度间距。
#let plot-axis(
  values, horizontal: false, has-markers: false, label: [], position: ":center",
  ticks: auto, minor: 4, major-ticks: true, minor-ticks: true,
) = {
  assert(position in (":center", ":end"), message: "坐标轴标题位置须为 \":center\" 或 \":end\"")
  for flag in (major-ticks, minor-ticks) {
    assert(flag in (true, false, none), message: "major-ticks 和 minor-ticks 须为 true、false 或 none")
  }
  // 刻度线的显隐与数字、网格和坐标范围独立。
  let show-major = ticks != none and major-ticks == true
  let show-minor = ticks != none and minor-ticks == true
  if ticks == none { ticks = auto }
  let low = calc.min(..values)
  let high = calc.max(..values)
  let divisions = ticks
  if type(ticks) == array {
    check-axis(ticks, "主刻度")
    assert(ticks.first() <= low and high <= ticks.last(), message: "主刻度范围须覆盖全部数据")
  } else {
    assert(ticks == auto or (type(ticks) in (int, float) and ticks > 0),
      message: "ticks 须为 none、auto、正数间隔或递增的刻度数组")
    // 自动刻度下给标记留出边距，避免标记与边框重合。
    let padding = if has-markers and ticks == auto { (high - low) * 0.04 } else { 0 }
    if low == high {
      let pad = if ticks == auto { 1 } else { ticks }
      low -= pad
      high += pad
    }
    let step = if ticks == auto { tick-step(high - low) } else { ticks }
    divisions = tick-range(low - padding, high + padding, step)
    ticks = if horizontal and padding == 0 {
      (low, ..divisions.filter(t => low < t and t < high), high)
    } else { divisions }
  }
  let small = if not show-minor { () } else if type(minor) == array {
    minor-positions(ticks, minor)
  } else {
    minor-positions(divisions, minor).filter(t => ticks.first() < t and t < ticks.last())
  }
  (label: label, position: position, ticks: ticks, minor: small, show-major: show-major)
}

#let plot-colors = (klein-blue, rgb("#e0521d"), rgb("#008577"), rgb("#992a96"))
#let plot-styles = (":solid", ":dash", ":dashdot", ":dots")

// 单值统一应用，数组逐项对应，auto 按字典的插入顺序循环分配。
#let series-options(option, count, defaults, name) = {
  if option == auto { return range(count).map(i => defaults.at(calc.rem(i, defaults.len()))) }
  if type(option) != array { return (option,) * count }
  assert(option.len() == count, message: name + " 的元素数量须与数据组数一致")
  option
}

// 线型独立于采样点的连接方式。曲线和图例共用同一画笔。
#let plot-stroke(paint, style) = {
  let pen = (paint: paint, thickness: 1.45pt)
  if style == ":empty" { none }
  else if style in (":-", ":solid") { pen }
  else if style in (":--", ":dash") { (..pen, dash: (6pt, 3pt)) }
  else if style in (":-.", ":dashdot") { (..pen, cap: "round", dash: (5pt, 3.5pt, 0pt, 3.5pt)) }
  else if style in (":..", ":dots") { (..pen, cap: "round", dash: (0pt, 3.6pt)) }
  else { panic("未知的曲线线型 " + repr(style)) }
}

#let plot-values(samples, source) = {
  let values = if type(source) == function { samples.map(source) } else { source }
  assert(type(values) == array and values.all(v => type(v) in (int, float)),
    message: "每组数据须提供数值数组或返回数值的函数")
  assert(values.len() == samples.len(), message: "每组数据的长度须与采样点数量一致")
  values
}

// 等宽分组，内部边界归入右组，最大值归入最后一组。
#let histogram(values, bins: auto) = {
  check-axis(values, "直方图数据", ordered: false)
  assert(values.all(v => calc.abs(v) < float.inf), message: "直方图数据须为有限数值")
  let low = calc.min(..values)
  let high = calc.max(..values)
  if bins == auto { bins = if low == high { 1 } else { calc.ceil(calc.sqrt(values.len())) } }
  assert(type(bins) == int and bins > 0, message: "bins 须为 auto 或正整数")
  if low == high {
    low -= 0.5
    high += 0.5
  }
  let span = high - low
  let edges = (..range(bins).map(i => low + span * i / bins), high)
  let counts = (0,) * bins
  for value in values {
    let index = calc.min(bins - 1, calc.floor((value - low) * bins / span))
    counts.at(index) += 1
  }
  (edges: edges, frequencies: counts.map(n => n / values.len()))
}

#let plot-lines(samples, data, color, style, marker, marker-stroke) = {
  let named = type(data) == dictionary
  let sources = if named { data.values() } else { (data,) }
  let labels = if named { data.keys() } else { (none,) }
  let count = sources.len()
  assert(count > 0, message: "至少需要一组数据")
  let colors = series-options(color, count, plot-colors, "color")
  let styles = series-options(style, count, plot-styles, "style")
  let markers = series-options(marker, count, (":empty",), "marker")
  let strokes = series-options(marker-stroke, count, (auto,), "marker-stroke")
  // 纯散点图按原始下标配对，允许单点、重复或无序的横坐标。
  check-axis(samples, "采样点", ordered: styles.any(s => s != ":empty"))
  sources.enumerate().map(((i, source)) => {
    let paint = preset-color(colors.at(i))
    let pen = plot-stroke(paint, styles.at(i))
    let (symbol, size) = plot-marker(markers.at(i), strokes.at(i), paint)
    let values = plot-values(samples, source)
    (values: values, label: labels.at(i), pen: pen, marker: symbol, size: size)
  })
}

// 图例与绘图区共用线型和标记，标记位于线段中央。
#let legend-sample(s) = {
  let width = calc.max(2 * text.size, s.size.to-absolute())
  box(width: width, height: s.size, {
    if s.pen != none { place(center + horizon, line(length: width, stroke: s.pen)) }
    if s.marker != none { place(center + horizon, s.marker) }
  })
}

// 线样和间距随字号变化，仅在空间不足时整体缩小图例。
#let plot-legend(entries, width, height, outside: false) = {
  let visible = entries.filter(s => s.pen != none or s.marker != none)
  if visible.len() == 0 { return none }
  let items = visible.map(s => grid(
    columns: (auto, auto), align: horizon, column-gutter: 0.6em,
    legend-sample(s),
    text(fill: ink, s.label),
  ))
  let body = if outside {
    grid(columns: (auto,) * items.len(), column-gutter: 1.5em, align: horizon, ..items)
  } else {
    let paper = if type(page.fill) == color { page.fill } else { white }
    box(fill: paper.transparentize(10%), inset: 0.3em, radius: 0.3em,
      stack(dir: ttb, spacing: 0.5em, ..items))
  }
  let natural = measure(body)
  if natural.width <= width and natural.height <= height { return body }
  let fit = calc.min(width / natural.width, height / natural.height) * 100%
  scale(x: fit, y: fit, reflow: true, box(width: natural.width, body))
}

// 阶梯线先水平延伸至下一个采样点的横坐标，再切换到新值。
#let plot-path(points, mode, pen) = {
  let segments = (curve.move(points.first()),)
  for i in range(1, points.len()) {
    let point = points.at(i)
    if mode == ":step" {
      segments.push(curve.line((point.first(), points.at(i - 1).last())))
    }
    segments.push(curve.line(point))
  }
  curve(..segments, stroke: pen)
}

#let plot-at(x, y, body) = place(top + left, dx: x, dy: y, body)

// 按当前字号测量轴标题和图例，确定坐标框、标题位置及整图高度。
#let plot-frame(area, size, x-axis, y-axis, lines, position, min-top: 0pt) = {
  let (frame-width, height) = size
  let x-title = text(fill: ink, weight: 600, x-axis.label)
  let y-title = text(fill: ink, weight: 600, y-axis.label)
  let x-size = measure(x-title)
  let y-size = measure(y-title)
  let side = if y-axis.position == ":center" and y-size.width > 0pt {
    y-size.width + 3mm
  } else { 0pt }
  let left-space = side + calc.max(..y-axis.ticks.map(t => measure([#t]).width)) + 4mm
  let right-space = measure([#(x-axis.ticks.last())]).width / 2 + 1mm
  let available = area.width - left-space - right-space
  assert(available > 0pt, message: "绘图区宽度不足")
  let width = measure(block(width: frame-width), width: available).width
  assert(width > 0pt and width <= available, message: "坐标框宽度须为正值且不能超过可用宽度")
  let offset = (available - width) / 2
  let left-pad = offset + left-space
  let right-edge = left-pad + width

  let outside = position in (":outside", ":outside-bottom")
  let inset = calc.min(0.9 * text.size, width / 10, height / 10)
  let legend = if position != none {
    let margin = if outside { 0pt } else { 2 * inset }
    plot-legend(lines, width - margin, height - margin, outside: outside)
  }
  let bounds = measure(legend)
  let top-pad = calc.max(min-top, if y-axis.position == ":end" { 8mm } else { 3mm })
  let legend-y = 0pt
  if position == ":outside" {
    // 纵轴标题在上端且与图例相交时，图例另占一行。
    if y-axis.position == ":end" and y-size.width > 0pt and (
      bounds.width + calc.max(y-size.width / 2, y-size.width - left-space) + 3mm > width
    ) { legend-y = y-size.height + 2mm }
    top-pad = calc.max(top-pad, legend-y + bounds.height + 4mm)
  }
  let bottom = top-pad + height
  let total = bottom + 14mm
  let legend-x = right-edge - bounds.width
  if position == ":outside-bottom" {
    legend-y = total + 1mm
    total = legend-y + bounds.height + 1mm
  } else if position != none and not outside {
    legend-x = if position.ends-with("left") { left-pad + inset } else { legend-x - inset }
    legend-y = if position.starts-with(":top") { top-pad + inset } else { bottom - inset - bounds.height }
  }

  let titles = {
    let title-x = if x-axis.position == ":center" {
      left-pad + (width - x-size.width) / 2
    } else { right-edge - x-size.width }
    plot-at(title-x, bottom + 9mm, x-title)
    if y-axis.position == ":center" {
      plot-at(offset, top-pad + (height - y-size.height) / 2, y-title)
    } else {
      plot-at(calc.max(offset, left-pad - y-size.width / 2), 0pt, y-title)
    }
  }
  (
    left: left-pad, right: right-edge, top: top-pad, bottom: bottom,
    width: width, height: height, total: total, titles: titles, offset: offset,
    legend: if position != none { plot-at(legend-x, legend-y, legend) },
  )
}

#let draw-histogram(bars, px, py, segment) = {
  let edges = bars.edges.map(px)
  let tops = bars.frequencies.map(py)
  let baseline = py(0)
  for (i, frequency) in bars.frequencies.enumerate() {
    if frequency == 0 { continue }
    let start = edges.at(i)
    let top = tops.at(i)
    plot-at(start, top, rect(
      width: edges.at(i + 1) - start, height: baseline - top, fill: bars.paint, stroke: none,
    ))
  }
  // 全部填色后再绘制相邻柱的公共边，避免后绘制的柱遮挡分隔线。
  let divider = calc.min(1pt, (edges.at(1) - edges.first()) / 10) + white
  for i in range(1, tops.len()) {
    let pos = edges.at(i)
    let top = calc.max(tops.at(i - 1), tops.at(i))
    if top < baseline { segment((pos, top), (pos, baseline), divider) }
  }
}

// 网格、刻度和曲线共用同一坐标变换。图例最后绘制，避免曲线覆盖文字。
#let draw-plot(frame, x-axis, y-axis, samples, lines, grid, mode, field: none, bars: none) = {
  let left-pad = frame.left
  let right-edge = frame.right
  let top-pad = frame.top
  let bottom = frame.bottom
  let width = frame.width
  let height = frame.height
  // 温度图的端点位于首尾单元格中心，留白宽度随各轴的采样间距变化。
  let (dx, dy) = if field == none { (0, 0) } else { field.spacing }
  let ratio(v, ticks, step) = (v - ticks.first() + step / 2) / (ticks.last() - ticks.first() + step)
  let px(x) = left-pad + width * ratio(x, x-axis.ticks, dx)
  let py(y) = top-pad + height * (1 - ratio(y, y-axis.ticks, dy))
  let segment(a, b, pen) = plot-at(0pt, 0pt, line(start: a, end: b, stroke: pen))
  let major = 1.6mm
  let minor = major / 2
  let grid-pen = 0.4pt + rule.lighten(26%)
  // 保留封闭边框，主、次刻度只从左边和底边向外延伸。
  let x-tick(x, length, pen) = {
    let pos = px(x)
    segment((pos, bottom), (pos, bottom + length), pen)
  }
  let y-tick(y, length, pen) = {
    let pos = py(y)
    segment((left-pad, pos), (left-pad - length, pos), pen)
  }
  block(width: 100%, height: frame.total, breakable: false, {
    frame.titles
    if field != none { plot-at(left-pad, top-pad, field.image) }
    // 网格只覆盖内部主刻度，边界由封闭外框单独绘制。
    if grid in (true, ":horizontal") {
      for y in y-axis.ticks.slice(1, -1) {
        segment((left-pad, py(y)), (right-edge, py(y)), grid-pen)
      }
    }
    if grid in (true, ":vertical") {
      for x in x-axis.ticks.slice(1, -1) {
        segment((px(x), top-pad), (px(x), bottom), grid-pen)
      }
    }
    if bars != none { draw-histogram(bars, px, py, segment) }
    plot-at(left-pad, top-pad, rect(width: width, height: height, stroke: 0.7pt + muted))
    for y in y-axis.minor { y-tick(y, minor, 0.45pt + muted) }
    for x in x-axis.minor { x-tick(x, minor, 0.45pt + muted) }
    for y in y-axis.ticks {
      let label = [#y]
      let bounds = measure(label)
      plot-at(left-pad - 3.3mm - bounds.width, py(y) - bounds.height / 2, label)
      if y-axis.show-major { y-tick(y, major, 0.6pt + muted) }
    }
    for x in x-axis.ticks {
      let label = [#x]
      plot-at(px(x) - measure(label).width / 2, bottom + 3.2mm, label)
      if x-axis.show-major { x-tick(x, major, 0.6pt + muted) }
    }

    for s in lines {
      // 连线与标记共用同一组坐标。阶梯线的拐点不属于采样点。
      let points = samples.zip(s.values).map(((x, y)) => (px(x), py(y)))
      if s.pen != none { plot-at(0pt, 0pt, plot-path(points, mode, s.pen)) }
      if s.marker != none {
        let radius = s.size / 2
        for (x, y) in points {
          plot-at(x - radius, y - radius, s.marker)
        }
      }
    }
    frame.legend
  })
}

#let plot-size(size, default-height) = {
  if size == auto { return (100%, default-height) }
  assert(type(size) == array and size.len() == 2, message: "size 须为 (宽度, 高度)")
  let (frame-width, height) = size
  assert(type(frame-width) in (length, ratio, relative) and type(height) == length,
    message: "坐标框宽度须为长度或百分比，高度须为长度")
  assert(height > 0pt, message: "绘图区高度须为正值")
  size
}

/// 曲线支持多组数据。直方图对一组函数值或观测值计算相对频率。
#let plot-des(
  samples, data, x: (:), y: (:), color: auto, style: auto,
  marker: auto, marker-stroke: auto,
  legend: ":outside", size: auto, grid: true, mode: ":line", bins: auto, caption: none,
) = {
  show: with-caption.with(caption)
  assert(legend in (
    ":top-left", ":top-right", ":bottom-left", ":bottom-right",
    ":outside", ":outside-bottom", none,
  ), message: "未知的图例位置")
  let (frame-width, height) = plot-size(size, 70mm)
  assert(grid in (true, false, ":horizontal", ":vertical"),
    message: "grid 须为布尔值、\":horizontal\" 或 \":vertical\"")
  assert(mode in (":line", ":step", ":hist"), message: "mode 须为 \":line\"、\":step\" 或 \":hist\"")
  assert(mode == ":hist" or bins == auto, message: "bins 仅用于直方图")
  assert(type(x) == dictionary and type(y) == dictionary, message: "x 和 y 须为坐标轴配置字典")
  let (x-axis, y-axis, lines, bars) = if mode == ":hist" {
    check-axis(samples, "采样点", ordered: false)
    let distribution = histogram(plot-values(samples, data), bins: bins)
    let paint = if color == auto { plot-colors.first() } else { preset-color(color) }
    let defaults = (minor-ticks: false)
    let peak = calc.max(..distribution.frequencies)
    // 自动范围为最高柱留出空间，显式刻度数组则直接限定纵轴。
    let limit = if type(y.at("ticks", default: auto)) == array { peak } else { peak * 1.05 }
    let x-axis = plot-axis(distribution.edges, ..(defaults + x))
    let y-axis = plot-axis((0, limit), ..(defaults + y))
    (x-axis, y-axis, (), (..distribution, paint: paint))
  } else {
    let lines = plot-lines(samples, data, color, style, marker, marker-stroke)
    let has-markers = lines.any(s => s.marker != none)
    let x-axis = plot-axis(samples, horizontal: true, has-markers: has-markers, ..x)
    let y-axis = plot-axis(lines.map(s => s.values).flatten(), has-markers: has-markers, ..y)
    (x-axis, y-axis, lines, none)
  }
  let position = if type(data) == dictionary { legend }

  // 先确定统一字号，再在相同的文字环境下测量刻度、标题与图例。
  block(width: 100%, breakable: false, layout(area => {
    let span = measure(block(width: frame-width), width: area.width).width
    let scale = calc.min(span / 145mm, height / 66mm)
    let font-size = 10pt * calc.clamp(calc.sqrt(calc.max(scale, 0)), 0.75, 1.2)
    set text(font-size, fill: muted, number-width: "tabular")
    set par(justify: false)
    context {
      let frame = plot-frame(area, (frame-width, height), x-axis, y-axis, lines, position)
      draw-plot(frame, x-axis, y-axis, samples, lines, grid, mode, bars: bars)
    }
  }))
}

// 温度图的两轴均保留区间端点，默认只显示主刻度线。
#let heat-axis(bounds, options) = {
  let axis = plot-axis(bounds, horizontal: true, ..((minor-ticks: false) + options))
  assert(axis.ticks.first() == bounds.first() and axis.ticks.last() == bounds.last(),
    message: "温度图的首尾刻度须与采样区间端点一致")
  axis
}

// 自动采样保留整数坐标。显式指定点数时，两端均参与求值。
#let heat-samples(bounds, count) = {
  check-axis(bounds, "采样区间")
  assert(bounds.len() == 2, message: "采样区间须包含两个端点")
  let (low, high) = bounds
  let integers = type(low) == int and type(high) == int
  if count == auto { count = if integers { high - low + 1 } else { 128 } }
  assert(type(count) == int and count >= 2, message: "每轴采样数须为 auto 或不小于 2 的整数")
  let step = (high - low) / (count - 1)
  if integers and step == calc.floor(step) { step = int(step) }
  let points = range(count).map(i => if i == count - 1 { high } else { low + i * step })
  (points: points, step: step)
}

#let heat-colors = (
  docdes: (
    rgb("#17285b"), rgb("#414db5"), rgb("#9147ae"),
    rgb("#da506e"), rgb("#fc8e43"), rgb("#ffe681"),
  ),
  viridis: color.map.viridis, inferno: color.map.inferno,
  magma: color.map.magma, plasma: color.map.plasma,
  cividis: color.map.cividis, mako: color.map.mako, turbo: color.map.turbo,
  coolwarm: color.map.coolwarm, icefire: color.map.icefire,
  gray: (black, white),
)

// 图面和色标共用同一组色阶。反转颜色不改变刻度的位置。
#let heat-palette(spec, reverse: false) = {
  if type(spec) == str {
    let name = spec.trim(":", at: start, repeat: false)
    assert(spec.starts-with(":") and name in heat-colors, message: "未知的温度图配色 " + repr(spec))
    spec = heat-colors.at(name)
  }
  if type(spec) == array {
    let stops = spec.map(preset-color)
    assert(stops.len() >= 2 and stops.all(c => type(c) == color),
      message: "自定义色带至少需要两种颜色")
    spec = gradient.linear(..stops)
  }
  assert(type(spec) == gradient, message: "color 须为预设色带、颜色数组或渐变")
  let levels = 256
  let palette = range(levels).map(i => {
    let c = rgb(spec.sample(i / (levels - 1) * 100%))
    c.components().slice(0, 3).map(v => int(calc.round(v / 100% * 255)))
  })
  if reverse { palette.rev() } else { palette }
}

#let heat-image(pixels, cols, rows, width, height) = image(
  bytes(pixels.flatten()), format: (encoding: "rgb8", width: cols, height: rows),
  width: width, height: height, fit: "stretch", scaling: "pixelated",
)

// 显式范围优先，其次采用刻度数组的首尾值。常量场也须有非零色标跨度。
#let heat-range(data, bounds, ticks, norm) = {
  if type(ticks) == array { check-axis(ticks, "色标刻度") }
  if bounds == auto and type(ticks) == array { bounds = (ticks.first(), ticks.last()) }
  if bounds != auto {
    check-axis(bounds, "色标范围")
    assert(bounds.len() == 2, message: "色标范围须包含两个端点")
    return bounds
  }
  let low = calc.min(..data.map(row => calc.min(..row)))
  let high = calc.max(..data.map(row => calc.max(..row)))
  if low != high { (low, high) }
  else if norm == ":log" { (low / 10, low * 10) }
  else { (low - 1, high + 1) }
}

// 自动刻度保留端点，在归一化后的色条上预留至少 8% 的标注间隔。
#let heat-ticks(low, high, ticks, norm, normalize) = {
  if ticks == none { return () }
  if type(ticks) == array {
    assert(low <= ticks.first() and ticks.last() <= high, message: "色标刻度须在色标范围内")
    return ticks
  }
  if ticks != auto {
    assert(type(ticks) in (int, float) and ticks > 0, message: "色标刻度须为 auto、正数、递增数组或 none")
    return (low, ..tick-range(low, high, ticks).filter(v => low < v and v < high), high)
  }

  let marks = if norm == ":log" and high / low >= 10 {
    tick-range(calc.log(low), calc.log(high), 1).map(i => calc.pow(10, i))
  } else { tick-range(low, high, tick-step(high - low)) }
  let gap = 0.08
  let positions = (low,)
  let previous = normalize(low)
  for value in marks {
    if value <= low or value >= high { continue }
    let pos = normalize(value)
    if pos - previous >= gap and pos <= 1 - gap {
      positions.push(value)
      previous = pos
    }
  }
  (..positions, high)
}

// 归一化方式与色带方向分别解析。单独使用 :rev 时沿用线性映射。
#let heat-norm(spec) = {
  if spec == ":rev" { return (":linear", true) }
  let reverse = type(spec) == array
  if reverse {
    assert(spec.len() == 2 and spec.last() == ":rev",
      message: "norm 数组须为 (映射方式, \":rev\")")
  }
  let mode = if reverse { spec.first() } else { spec }
  assert(mode in (":linear", ":sqrt", ":log"),
    message: "norm 支持 \":linear\"、\":sqrt\"、\":log\" 和反向色带标记 \":rev\"")
  (mode, reverse)
}

// 颜色和刻度共用同一个归一化函数，刻度文字始终显示原始数值。
#let heat-scale(data, norm, range: auto, ticks: auto, label: []) = {
  let (mode, reverse) = heat-norm(norm)
  let (low, high) = heat-range(data, range, ticks, mode)
  let span = high - low
  let normalize = if mode == ":log" {
    assert(low > 0 and data.all(row => row.all(v => v > 0)), message: "对数色标的范围和采样值须为正数")
    let start = calc.log(low)
    let width = calc.log(high) - start
    v => (calc.log(v) - start) / width
  } else if mode == ":sqrt" {
    v => calc.sqrt((v - low) / span)
  } else { v => (v - low) / span }

  (
    label: label, reverse: reverse,
    ticks: heat-ticks(low, high, ticks, mode, normalize),
    normalize: v => normalize(calc.clamp(v, low, high)),
  )
}

// 预览色带与图面按相同的舍入规则选取色阶。
#let heat-row(values, normalize, palette) = {
  let last = palette.len() - 1
  values.map(v => palette.at(int(calc.round(normalize(v) * last))))
}

// 标题与最上方的刻度文字之间保留 2 mm 间距。
#let heat-title(label, ticks) = {
  let body = text(fill: ink, weight: 600, label)
  let size = measure(body)
  let space = if size.height > 0pt {
    let upper = if ticks.len() > 0 { measure([#(ticks.last())]).height / 2 } else { 0pt }
    size.height + 2mm + upper
  } else { 0pt }
  (body: body, width: size.width, space: space)
}

// 色标标题居中，刻度文字排在右侧。隐藏色标时坐标框使用全部可用宽度。
#let heat-frame(area, size, x-axis, y-axis, bar, palette, min-top: 0pt) = {
  if bar == none {
    return plot-frame(area, size, x-axis, y-axis, (), none, min-top: min-top) + (colorbar: none)
  }
  let title = heat-title(bar.label, bar.ticks)
  let bar-width = 4mm
  let label-gap = 2.5mm
  let tick-width = calc.max(0pt, ..bar.ticks.map(v => measure([#v]).width))
  let margin = calc.max(19mm, bar-width + label-gap + tick-width, (title.width + bar-width) / 2)
  let available = area.width - margin - 3mm
  let frame = plot-frame((width: available), size, x-axis, y-axis, (), none,
    min-top: calc.max(min-top, title.space))
  let bar-x = area.width - margin - frame.offset
  let right-edge = bar-x + bar-width
  let normalize = bar.normalize
  let colorbar = {
    if title.space > 0pt {
      let title-x = bar-x + (bar-width - title.width) / 2
      plot-at(title-x, frame.top - title.space, title.body)
    }
    plot-at(bar-x, frame.top, heat-image(palette.rev(), 1, palette.len(), bar-width, frame.height))
    for value in bar.ticks {
      let pos = frame.bottom - frame.height * normalize(value)
      plot-at(right-edge, pos, line(length: 1.2mm, stroke: 0.5pt + muted))
      plot-at(right-edge + label-gap, pos - measure([#value]).height / 2, [#value])
    }
  }
  frame + (colorbar: colorbar)
}

/// 在两个闭区间上计算 f(x, y)，按从上到下的顺序写入像素。
#let heatmap-des(
  xs, ys, f, x: (:), y: (:), samples: auto, color: ":docdes",
  norm: ":linear", colorbar: auto, title: [], size: auto, caption: none,
) = {
  show: with-caption.with(caption)
  let dimensions = plot-size(size, 94mm)
  if type(samples) != array { samples = (samples, samples) }
  assert(samples.len() == 2, message: "samples 须为 auto、整数或横纵采样数对")
  let cols = heat-samples(xs, samples.first())
  let rows = heat-samples(ys, samples.last())
  let x-axis = heat-axis(xs, x)
  let y-axis = heat-axis(ys, y)

  assert(type(colorbar) == dictionary or colorbar in (auto, none), message: "colorbar 须为 auto、字典或 none")
  let options = if type(colorbar) == dictionary { colorbar } else { (:) }
  let data = rows.points.rev().map(j => cols.points.map(i => f(i, j)))
  assert(data.all(row => row.all(v => type(v) in (int, float) and calc.abs(v) < float.inf)),
    message: "温度图采样函数须返回有限数值")
  let bar = heat-scale(data, norm, ..options)
  let palette = heat-palette(color, reverse: bar.reverse)
  let pixels = data.map(row => heat-row(row, bar.normalize, palette))
  let visible-bar = if colorbar != none { bar }

  set text(size: 10pt, fill: muted, number-width: "tabular")
  layout(area => context {
    // 整图标题以包含坐标轴与色标的完整宽度居中。
    let heading = heat-title(title, y-axis.ticks)
    let frame = heat-frame(area, dimensions, x-axis, y-axis, visible-bar, palette, min-top: heading.space)
    let field = (
      image: heat-image(pixels, cols.points.len(), rows.points.len(), frame.width, frame.height),
      spacing: (cols.step, rows.step),
    )
    block(width: 100%, height: frame.total, breakable: false, {
      if heading.space > 0pt { place(top + center, heading.body) }
      frame.colorbar
      draw-plot(frame, x-axis, y-axis, (), (), false, ":line", field: field)
    })
  })
}

// 每个横坐标独立归一化。纵坐标从小到大传入，绘制时高值在上。
#let density-columns(xs, ys, weight) = {
  check-axis(xs, "密度图横坐标", ordered: xs.len() > 1)
  check-axis(ys, "密度图纵坐标", ordered: ys.len() > 1)
  xs.map(x => {
    let values = ys.map(y => weight(x, y))
    assert(values.all(v => type(v) in (int, float) and 0 <= v and v < float.inf),
      message: "密度图权重须为非负有限数值")
    let total = values.sum()
    assert(total > 0, message: "密度图每列至少需要一个正权重")
    values.map(v => v / total)
  })
}

// 区分不可达的取值与舍入后接近零的概率。
#let density-percent(p) = {
  if p == 0 { return "0%" }
  if p < 0.001 { return "<0.1%" }
  let tenths = int(calc.round(p * 1000))
  if tenths == 1000 and p < 1 { return ">99.9%" }
  let digit = calc.rem(tenths, 10)
  str(calc.quo(tenths, 10)) + (if digit == 0 { "" } else { "." + str(digit) }) + "%"
}

// 各列共用固定色标，零概率单独使用灰色。
#let density-colors = gradient.linear(
  (rgb("#e3f1f5"), 0%), (rgb("#8ddcd0"), 10%), (rgb("#208bab"), 25%),
  (rgb("#2249ab"), 50%), (rgb("#102353"), 100%),
)

#let density-tile(p, font-size) = {
  let fill = if p == 0 { rgb("#e9eef2") } else { density-colors.sample(p * 100%) }
  let paint = if p == 0 { rgb("#8699a8") } else if p >= 0.25 { white } else { ink }
  grid.cell(
    fill: fill, stroke: 0.45pt + white,
    text(size: font-size, fill: paint, density-percent(p)),
  )
}

/// 离散条件分布。方格中的百分比与颜色均表示当前列内的概率。
#let density-des(xs, ys, weight, x: [], y: [], cell: 12mm, caption: none) = {
  show: with-caption.with(caption)
  let columns = density-columns(xs, ys, weight)
  let font-size = calc.min(10pt, 0.27 * cell)
  set text(size: 10pt, fill: muted, number-width: "tabular")
  let axis-title(label) = text(fill: ink, weight: 600, label)
  align(center, grid(
    columns: (auto, 9mm, ..(cell,) * xs.len()),
    rows: (..(cell,) * ys.len(), 8mm, 6mm), align: center + horizon,
    grid.cell(rowspan: ys.len(), axis-title(y)),
    ..range(ys.len()).rev().map(i => (
      [#(ys.at(i))], ..columns.map(column => density-tile(column.at(i), font-size)),
    )).flatten(),
    grid.cell(colspan: 2)[], ..xs.map(v => [#v]),
    grid.cell(colspan: 2)[], grid.cell(colspan: xs.len(), axis-title(x)),
  ))
}
