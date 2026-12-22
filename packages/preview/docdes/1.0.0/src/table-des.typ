#import "theme.typ": chapter-red
#import "figure.typ": with-caption
#import "segmented-scale.typ": segmented-scale

// 自动配色按原始字段顺序循环，浅底色保证正文颜色仍然清晰。
#let column-palette = (
  rgb("#e0ebfc"), rgb("#e1f3ea"), rgb("#fff0cf"), rgb("#fce2e3"),
  rgb("#ede5fa"), rgb("#d9f1f3"), rgb("#fbe6d6"), rgb("#eaf0d6"),
)

#let column-fills(fill, count) = {
  let fills = if type(fill) == array { fill } else { (fill,) * count }
  assert(fills.len() == count, message: "column-fill 须为每个原始字段提供一个底色")
  fills.enumerate().map(((i, paint)) => {
    if paint == auto { return column-palette.at(calc.rem(i, column-palette.len())) }
    assert(paint == none or type(paint) in (color, gradient),
      message: "第 " + str(i + 1) + " 列底色须为颜色、渐变、auto 或 none")
    paint
  })
}

// 格式规则按列名绑定，重新排列或转置时仍指向同一字段。
#let resolve-formats(headers, rules) = {
  let formats = (none,) * headers.len()
  for (name, spec) in rules {
    let matches = range(headers.len()).filter(i => headers.at(i) in (name, [#name]))
    assert(matches.len() > 0, message: "表头中没有列名“" + name + "”，column-format 中的字段名须与表头一致")
    assert(matches.len() == 1, message: "表头中的列名“" + name + "”重复，column-format 无法唯一匹配")
    if type(spec) == dictionary {
      let steps = spec.at("steps", default: none)
      assert(type(steps) == int and steps > 0, message: name + " 的 steps 须为正整数")
    } else {
      assert(type(spec) == function, message: name + " 须提供格式函数或分段刻度")
    }
    formats.at(matches.first()) = spec
  }
  formats
}

#let display-cell(value, spec, numeric) = {
  if value == none { return [—] }
  if type(spec) == dictionary { return segmented-scale(value, ..spec) }
  let body = if spec == none { value } else { spec(value) }
  if numeric {
    text(weight: 700, number-width: "tabular", [#body])
  } else { [#body] }
}

// 在原始数据上判断列类型，忽略缺失值和格式函数添加的单位。
#let numeric-columns(rows, count) = range(count).map(column => {
  rows.all(row => {
    let value = row.at(column)
    value == none or type(value) in (int, float)
  })
})

// 表头也参与转置，使字段名从首行移到首列。
#let transpose-rows(matrix) = range(matrix.first().len()).map(column => {
  matrix.map(row => row.at(column))
})

// 保留前导零和长编号。整数限制为 18 个字符，避免转换时超出整数范围。
#let csv-integer = regex("^-?(0|[1-9][0-9]*)$")
#let csv-decimal = regex("^-?(0|[1-9][0-9]*)[.][0-9]+$")

#let csv-value(value) = {
  if value == "" { return none }
  if value.len() <= 18 and value.contains(csv-integer) { return int(value) }
  if value.contains(csv-decimal) { return float(value) }
  value
}

// 列名同时用作记录的键。输出字段可以省略筛选或排序所用的列。
#let csv-fields(headers, fields) = {
  assert(type(headers) == array and headers.len() > 0 and headers.all(
    name => type(name) == str and name.trim() != ""
  ), message: "CSV 首行须包含非空列名")
  assert(headers.dedup().len() == headers.len(), message: "CSV 列名不能重复")
  if fields == auto { return headers }
  assert(type(fields) == array and fields.len() > 0, message: "fields 须为非空列名数组")
  for name in fields {
    assert(name in headers, message: "CSV 找不到字段 " + repr(name))
  }
  fields
}

// 不同类型的值分组排序，空字段保留原始顺序并排在末尾。
#let sort-records(records, field) = {
  let key(row) = row.at(field)
  let numbers = ()
  let strings = ()
  let missing = ()
  for row in records {
    let value = key(row)
    if value == none { missing.push(row) }
    else if type(value) == str { strings.push(row) }
    else { numbers.push(row) }
  }
  numbers.sorted(key: key) + strings.sorted(key: key) + missing
}

// 先对完整记录执行筛选、排序和截取，再按展示顺序生成表头与数据行。
#let csv-table-data(data, fields: auto, filter: none, sort-by: none, limit: none) = {
  assert(data.len() > 0, message: "CSV 缺少表头")
  let headers = data.first()
  let selected = csv-fields(headers, fields)
  let records = data.slice(1).enumerate().map(((i, row)) => {
    assert(row.len() == headers.len(), message: "CSV 第 " + str(i + 2) + " 行的列数不符")
    let record = (:)
    for (name, value) in headers.zip(row) { record.insert(name, csv-value(value)) }
    record
  })

  if filter != none { records = records.filter(filter) }
  if sort-by != none {
    assert(sort-by in headers, message: "CSV 找不到排序字段 " + sort-by)
    records = sort-records(records, sort-by)
  }
  if limit != none {
    assert(type(limit) == int and limit >= 0, message: "limit 须为非负整数")
    records = records.slice(0, calc.min(limit, records.len()))
  }
  let rows = records.map(row => selected.map(name => row.at(name)))
  (selected, rows)
}

// 列样式跟随原始字段，widths 对应最终版面的列。
#let render-table(
  headers, rows,
  widths: auto, inset: (x: 3mm, y: 1.55mm), transpose: false,
  column-format: (:),
  column-fill: none, title-fill: luma(224), title-color: chapter-red,
) = context {
  assert(type(transpose) == bool, message: "transpose 须为 true 或 false")
  let count = headers.len()
  assert(count > 0, message: "表头至少需要一列")
  let columns = if transpose { rows.len() + 1 } else { count }
  assert(widths == auto or widths.len() == columns, message: "列宽数量须与排版后的列数一致")
  for (i, row) in rows.enumerate() {
    assert(row.len() == count, message: "第 " + str(i + 1) + " 行的列数与表头不一致")
  }

  let fills = column-fills(column-fill, count)
  let formats = resolve-formats(headers, column-format)
  let numeric = numeric-columns(rows, count)
  let titles = headers.map(title => text(fill: title-color, weight: 700, title))
  let cells = rows.map(row => row.enumerate().map(((column, value)) => {
    display-cell(value, formats.at(column), numeric.at(column))
  }))

  // 从版面坐标找回原始字段，确保转置后底色和对齐方式仍与数据一致。
  let matrix = (titles,) + cells
  let lines = if transpose { transpose-rows(matrix) } else { matrix }
  let field(x, y) = if transpose { y } else { x }
  let is-title(x, y) = if transpose { x == 0 } else { y == 0 }
  let cell-align(x, y) = {
    if transpose and x == 0 { return horizon + left }
    if (transpose and y == 0) or numeric.at(field(x, y)) { return horizon + center }
    horizon + left
  }

  // 转置后的第一行是实例 ID，沿用正文色，避免套用模板的普通表头色。
  let foreground = text.fill
  show table.cell.where(y: 0): set text(fill: foreground)
  let frame = 1.1pt + black
  table(
    columns: if widths == auto { (1fr,) * columns } else { widths },
    align: cell-align,
    inset: inset,
    stroke: 0.35pt + black,
    fill: (x, y) => if is-title(x, y) { title-fill } else { fills.at(field(x, y)) },
    table.vline(x: 0, stroke: frame),
    table.vline(x: columns, stroke: frame),
    table.header(repeat: true, table.hline(stroke: frame), ..lines.first()),
    ..lines.slice(1).flatten(),
    table.hline(stroke: frame),
  )
}

/// 支持 table-des(表头, 数据行) 和 table-des(csv(...))。两种写法共用排版参数。
#let table-des(
  source, fields: auto, filter: none, sort-by: none, limit: none, caption: auto, ..args,
) = {
  show: with-caption.with(caption, kind: table)
  if args.pos().len() > 0 {
    assert(fields == auto and filter == none and sort-by == none and limit == none,
      message: "fields、filter、sort-by 和 limit 用于 CSV 模式")
    render-table(source, ..args)
  } else {
    let (headers, rows) = csv-table-data(
      source, fields: fields, filter: filter, sort-by: sort-by, limit: limit,
    )
    render-table(headers, rows, ..args)
  }
}
