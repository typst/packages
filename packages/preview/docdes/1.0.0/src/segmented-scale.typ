#import "theme.typ": amber, rule, preset-name, preset-color
#import "figure.typ": with-caption

// 图形在边长为 size 的正方形内绘制，坐标以左上角为原点。
#let star(s) = {
  let d = s.size
  let point(x, y) = (x * d, y * d)
  polygon(
    point(0.5, 0), point(0.64, 0.36), point(1, 0.5), point(0.64, 0.64),
    point(0.5, 1), point(0.36, 0.64), point(0, 0.5), point(0.36, 0.36),
    fill: s.fill, stroke: none,
  )
}

// 正四面体的底面外接圆半径为 1，高为 √2。方位角 12°、仰视 20°，
// 四个顶点正交投影后等比归一化。先铺底色，再覆盖两个侧面以避免白缝。
#let tetrahedron(s) = {
  let point(x, y) = (x * s.size, y * s.size)
  let apex = point(0.56136, 0.04026)
  let near = point(0.68408, 0.62719)
  let west = point(0, 0.88704)
  let east = point(1, 0.95974)
  let face(a, b, c, paint) = place(top + left, polygon(a, b, c, fill: paint, stroke: none))
  box(width: s.size, height: s.size, {
    face(apex, west, east, s.fill.darken(38%))
    face(apex, west, near, s.fill.lighten(22%))
    face(apex, near, east, s.fill)
  })
}

#let symbols = (
  rect: s => rect(width: 100%, height: s.size, stroke: none, fill: s.fill),
  circle: s => circle(radius: s.size / 2, fill: s.fill, stroke: none),
  star: star,
  tetrahedron: tetrahedron,
)

// 图片在调用处加载，文件路径相对于使用者的文档解析。
#let resolve-shape(shape) = {
  if type(shape) == function or (type(shape) == content and shape.func() == image) {
    return shape
  }
  let name = if type(shape) == str { preset-name(shape) }
  assert(name != none and name in symbols,
    message: "刻度图形须为预设（如 \":star\"）、image(...) 或绘制函数，收到 " + repr(shape))
  symbols.at(name)
}

// 图片保留原色，空位保留尺寸。仅矢量预设和自定义函数需要逐格配色。
#let draw-mark(s, shape, paint) = {
  if shape == none { return box(width: s.size, height: s.size) }
  if type(shape) == content {
    return box(width: s.size, height: s.size, {
      set image(width: s.size, height: s.size, fit: "contain")
      shape
    })
  }
  let fill = preset-color(if type(paint) == function { paint(s) } else { paint })
  if fill == none { return box(height: s.size) }
  shape((..s, fill: fill))
}

/// 刻度可独立使用，也可由 table-des 传入同名配置。序号从 1 开始。
#let segmented-scale(
  value, steps: none, shape: ":rect", empty-shape: auto, color: amber, empty-color: rule,
  size: 2.2mm, gap: 0.8mm, format: none, caption: none,
) = {
  show: with-caption.with(caption)
  assert(type(steps) == int and steps > 0, message: "steps 须为正整数")
  assert(type(value) == int and 0 <= value and value <= steps,
    message: "分段刻度只接受 0 到 " + str(steps) + " 之间的整数，收到 " + repr(value))
  assert(size > 0pt and gap >= 0pt, message: "刻度尺寸须为正值，间距不能为负")
  assert(format == none or type(format) == function, message: "format 须为标签格式函数")

  let filled = resolve-shape(shape)
  let empty = if empty-shape != auto {
    resolve-shape(empty-shape)
  } else if type(filled) != content {
    filled
  }

  let strip(width, side) = grid(
    columns: (width,) * steps, column-gutter: gap,
    ..range(1, steps + 1).map(index => {
      let s = (value: value, steps: steps, index: index, size: side, active: index <= value)
      if s.active { draw-mark(s, filled, color) } else { draw-mark(s, empty, empty-color) }
    }),
  )
  let label = if format == none { value } else { format(value) }
  grid(
    columns: (1fr, auto), column-gutter: 3mm, align: horizon + right,
    if filled == symbols.rect and empty == symbols.rect {
      strip(1fr, size)
    } else {
      // 非矩形刻度保持比例。窄列只缩小符号，不改变间距或标签。
      layout(area => {
        let side = calc.min(size, (area.width - gap * (steps - 1)) / steps)
        assert(side > 0pt, message: "刻度空间不足，请减小 gap 或增加列宽")
        strip(side, side)
      })
    },
    text(weight: 700, number-width: "tabular", [#label]),
  )
}
