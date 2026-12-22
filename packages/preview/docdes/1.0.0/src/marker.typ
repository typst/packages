#import "theme.typ": preset-color

#let default-marker-size = 4.8pt

// marker-stroke 的长度指定标记整体尺寸，颜色和尺寸可分别省略。
#let marker-appearance(spec, base-color, default-size: default-marker-size) = {
  if spec in (auto, ":auto") { return (base-color, default-size) }
  let value = preset-color(spec)
  if value == none { return (none, 0pt) }
  let pen = if type(value) == stroke { value } else { stroke(value) }
  let size = if pen.thickness == auto { default-size } else { pen.thickness }
  let paint = if pen.paint == auto { base-color } else { pen.paint }
  assert(size > 0pt, message: "marker-stroke 的标记尺寸须为正长度")
  (paint, size)
}

// 内外路径反向闭合，保留透明中心，避免 PDF 渲染器分别取整四条细描边。
#let hollow-square(size, rim, paint) = {
  let inner = size - rim
  curve(
    curve.move((0pt, 0pt)), curve.line((size, 0pt)),
    curve.line((size, size)), curve.line((0pt, size)), curve.close(),
    curve.move((rim, rim)), curve.line((rim, inner)),
    curve.line((inner, inner)), curve.line((inner, rim)), curve.close(),
    fill: paint, stroke: none,
  )
}

// 正五角星的内外顶点交替排列，首个外顶点朝上。
#let star-vertices(radius) = {
  let ratio = (3 - calc.sqrt(5)) / 2
  range(10).map(i => {
    let angle = i * 36deg
    let r = if calc.even(i) { radius } else { radius * ratio }
    (radius + r * calc.sin(angle), radius - r * calc.cos(angle))
  })
}

// 曲线、图例与时间轴事件共用同一组形状和尺寸规则。
#let plot-marker(shape, spec, base-color, default-size: default-marker-size) = {
  if shape in (auto, ":auto", ":empty", none) { return (none, 0pt) }
  assert(type(shape) == str, message: "marker 须为标记名称或 auto")
  let kind = shape.trim("-fill", at: end, repeat: false)
  let solid = kind != shape
  let (paint, size) = marker-appearance(spec, base-color, default-size: default-size)
  if paint == none { return (none, 0pt) }

  // 描边中心向内收半个线宽，使空心与实心标记共用相同的外部尺寸。
  let rim = if solid { 0pt } else { 0.11 * size }
  let side = size - rim
  let fill = if solid { paint }
  let outline = if not solid { (paint: paint, thickness: rim, join: "round") }
  let symbol = if kind == ":circle" {
    circle(radius: side / 2, fill: fill, stroke: outline)
  } else if kind == ":tri" {
    let height = calc.sqrt(3) / 2 * side
    polygon((side / 2, 0pt), (side, height), (0pt, height), fill: fill, stroke: outline)
  } else if kind == ":star" {
    polygon(..star-vertices(side / 2), fill: fill, stroke: outline)
  } else if kind == ":diamond" {
    let r = side / 2
    polygon((r, 0pt), (side, r), (r, side), (0pt, r), fill: fill, stroke: outline)
  } else if kind == ":square" {
    if solid { square(size: size, fill: paint, stroke: none) }
    else { hollow-square(size, rim, paint) }
  } else { panic("未知的标记形状 " + repr(shape)) }
  (box(width: size, height: size, place(center + horizon, symbol)), size)
}
