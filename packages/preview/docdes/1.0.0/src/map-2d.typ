#import "theme.typ": ink, klein-blue, preset-color, preset-name
#import "figure.typ": with-caption

#let paint(value) = {
  value = preset-color(value)
  assert(value == none or type(value) in (color, gradient),
    message: "底色须为颜色、渐变、预设色名或 none")
  value
}

// Typst 把相加的图片拼成内容序列。只拆解图片和色名的组合，普通内容整体保留。
#let layers(value) = {
  let fill = none
  if type(value) == array {
    assert(value.len() == 2 and type(value.first()) == content,
      message: "叠加地块的写法是 (图片或图片组合, 底色)")
    fill = paint(value.last())
    value = value.first()
  }
  if type(value) != content { return (images: (), fill: paint(value)) }
  let single = (images: (value,), fill: fill)
  if not value.has("children") { return single }

  let parts = value.children
  let images = parts.filter(p => p.func() == image)
  let colors = parts.filter(p => p.func() == text and p.text.starts-with(":"))
  if images.len() == 0 or images.len() + colors.len() != parts.len() {
    return single
  }

  assert(colors.len() <= 1 and (colors.len() == 0 or fill == none),
    message: "同一格只能指定一种底色")
  if colors.len() == 1 { fill = paint(colors.first().text) }
  (images: images, fill: fill)
}

// 先校验地图并按首次出现的顺序缓存地块，图例与地图复用同一份解析结果。
#let parse-map(tiles, rows, overlay) = {
  let valid-rows(data) = type(data) == array and data.all(row => type(row) == str)
  assert(valid-rows(rows) and rows.len() > 0, message: "地图需要非空的字符串数组，每个字符串代表一行")
  assert(overlay == none or (valid-rows(overlay) and overlay.len() == rows.len()),
    message: "overlay 必须是与地图行数相同的字符串数组")

  let cols = rows.first().clusters().len()
  assert(cols > 0, message: "地图至少需要一列")
  let empty-row = (".",) * cols
  let tiles = (".": none) + tiles
  let cells = ()
  let used = (:)

  for (i, row) in rows.enumerate() {
    let base-row = row.clusters()
    let top-row = if overlay == none { empty-row } else { overlay.at(i).clusters() }
    let row-info = "第 " + str(i + 1) + " 行应有 " + str(cols) + " 格"
    assert(base-row.len() == cols, message: "地图" + row-info)
    assert(top-row.len() == cols, message: "overlay " + row-info)

    for (base, top) in base-row.zip(top-row) {
      let keys = if top == "." { (base,) } else { (base, top) }
      for key in keys {
        assert(key in tiles, message: "地图第 " + str(i + 1) + " 行包含未知字符 " + repr(key))
        if key not in used { used.insert(key, layers(tiles.at(key))) }
      }
      cells.push(keys.map(key => used.at(key)))
    }
  }
  (cols: cols, rows: rows.len(), cells: cells, used: used)
}

// 单元格和图例负责绘制底色，避免图片盖住格线。这里依次叠放前景。
#let draw-stack(stack, side, fit) = {
  set image(width: side, height: side, fit: fit)
  block(width: side, height: side, breakable: false, clip: true, {
    for (i, layer) in stack.enumerate() {
      if i > 0 and layer.fill != none {
        place(top + left, rect(width: side, height: side, fill: layer.fill, stroke: none))
      }
      for img in layer.images { place(center + horizon, img) }
    }
  })
}

#let with-axes(board, cols, rows, side, axis) = {
  let coord(label) = text(10pt, weight: "bold", fill: klein-blue, label)
  let letters = grid(
    columns: (side,) * cols, align: center,
    ..range(cols).map(i => coord(numbering("A", i + 1))),
  )
  let numbers = grid(
    rows: (side,) * rows, align: center + horizon,
    ..range(rows).map(i => coord(str(i + 1))),
  )
  grid(
    columns: (axis, side * cols), rows: (axis, side * rows), align: center + horizon,
    [], letters,
    numbers, board,
  )
}

#let draw-legend(legend, used, stroke, fit) = {
  if legend == false { return }
  let names = if legend == true { used.keys().map(k => (k, k)).to-dict() } else { legend }
  let keys = names.keys().filter(k => k in used)
  if keys.len() == 0 { return }

  v(4mm)
  set text(size: 10pt, fill: ink)
  align(center, keys.map(key => {
    let tile = used.at(key)
    box(grid(
      columns: (auto, auto), column-gutter: 1.7mm, align: horizon,
      block(stroke: stroke, fill: tile.fill, draw-stack((tile,), 7mm, fit)),
      names.at(key),
    ))
  }).join(h(4mm, weak: true)))
}

/// overlay 与底图共用映射字典，尺寸必须相同。上层的点号始终留空。
#let map2d(
  tiles, rows, overlay: none, cell-size: 18mm, axes: true, legend: false,
  fit: ":contain", stroke: 0.6pt + rgb("#859d9a"), caption: none,
) = {
  show: with-caption.with(caption)
  fit = preset-name(fit)
  assert(type(tiles) == dictionary, message: "第一个参数应为字符到地块的字典")
  assert(type(legend) in (bool, dictionary), message: "legend 应为布尔值或图例名称字典")
  assert(cell-size > 0pt, message: "格子边长须为正值")
  let data = parse-map(tiles, rows, overlay)

  block(width: 100%, breakable: false, layout(size => {
    // 右侧预留与行号等宽的空隙，保证地图本身在版心居中。
    let axis = if axes { 7mm } else { 0pt }
    let side = calc.min(cell-size, (size.width - 2 * axis - 1pt) / data.cols)
    let board = table(
      columns: (side,) * data.cols, rows: (side,) * data.rows,
      inset: 0pt, stroke: stroke, align: center + horizon,
      ..data.cells.map(stack => table.cell(fill: stack.first().fill, draw-stack(stack, side, fit))),
    )
    set par(justify: false)
    align(center, block(width: data.cols * side + axis * 2, {
      if axes { with-axes(board, data.cols, data.rows, side, axis) } else { board }
    }))
    draw-legend(legend, data.used, stroke, fit)
  }))
}
