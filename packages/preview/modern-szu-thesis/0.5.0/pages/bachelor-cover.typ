#import "../utils/datetime-display.typ": datetime-display
#import "../utils/style.typ": 字体, 字号
#import "../utils/custom-cuti.typ": *
#import "../utils/auto-pagebreak.typ": auto-pagebreak

// 本科生封面
#let bachelor-cover(
  // documentclass 传入的参数
  anonymous: false,
  twoside: false,
  fonts: (:),
  info: (:),
  // 其他参数
  stroke-width: 1pt,
  min-title-lines: 2,
  info-inset: (x: 0pt, bottom: 1pt),
  info-key-width: 96pt,
  info-key-font: "黑体",
  info-value-font: "楷体",
  column-gutter: 0pt,
  row-gutter: 14.2pt,
  anonymous-info-keys: (
    "student-id",
    "author",
    "supervisor",
  ),
  bold-info-keys: (
    "title",
    "author",
    "major",
    "department",
    "student-id",
    "supervisor",
  ),
  bold-info-value: (
    "title",
    "author",
    "major",
    "department",
    "student-id",
    "supervisor",
  ),
  bold-level: "bold",
  datetime-display: datetime-display,
) = {
  // 1.  默认参数
  fonts = 字体 + fonts
  info = (
    (
      title: ("基于 Typst 的", "深圳大学学位论文"),
      student-id: "1234567890",
      author: "张三",
      department: "某学院",
      major: "某专业",
      supervisor: ("李四", "教授"),
      submit-date: datetime.today(),
    )
      + info
  )

  // 2.  对参数进行处理
  // 2.1 如果是字符串，则使用换行符将标题分隔为列表
  if type(info.title) == str {
    info.title = info.title.split("\n")
  }
  // 2.2 根据 min-title-lines 填充标题
  info.title = (
    info.title + range(min-title-lines - info.title.len()).map(it => "　")
  )
  // 2.3 处理提交日期
  if type(info.submit-date) == datetime {
    info.submit-date = datetime-display(info.submit-date)
  }

  // 3.  内置辅助函数
  let info-key(body, width: auto, stroke: none) = {
    if stroke == none {
      set align(left)
      rect(width: width, inset: info-inset, stroke: none, text(
        font: fonts.at(info-key-font, default: "黑体"),
        size: 字号.三号,
        body,
      ))
    } else {
      set align(left)
      //让stroke和右侧的value连接上，
      v(1pt)
      rect(
        width: width,
        inset: info-inset,
        stroke: (bottom: stroke-width + black),
        text(
          font: fonts.at(info-key-font, default: "黑体"),
          size: 字号.三号,
          body,
        ),
      )
    }
  }

  let info-width = 272pt

  let value-content(key, body) = {
    let content = if anonymous and (key in anonymous-info-keys) {
      "██████████"
    } else if (key in bold-info-value) {
      text(show-cn-fakebold(body))
    } else {
      body
    }
    text(
      font: fonts.at(info-value-font, default: "宋体"),
      size: 字号.三号,
      weight: if (key in bold-info-keys) { bold-level } else { "regular" },
      bottom-edge: "descender",
      content,
    )
  }

  let info-value(key, body, width: 100%, shift: 0pt) = {
    set align(center)
    rect(
      width: width,
      inset: info-inset,
      stroke: (bottom: stroke-width + black),
      move(dx: -shift, value-content(key, body)),
    )
  }

  let field-row(key-text, key, body) = context {
    let key-cell = info-key(key-text)
    let key-take = measure(key-cell).width + column-gutter + 8pt
    let content-width = measure(value-content(key, body)).width
    // 短内容统一居中到信息栏中轴；长内容放回自己的下划线区域居中，
    // 避免压住左侧标签，同时充分利用右侧空间。
    let shift = if content-width <= info-width - 2 * key-take {
      key-take / 2
    } else {
      0pt
    }
    grid(
      columns: (auto, 1fr),
      column-gutter: column-gutter + 8pt,
      key-cell,
      info-value(key, body, shift: shift),
    )
  }

  let title-rows = ()
  for (i, title) in info.title.enumerate() {
    if i == 0 {
      title-rows.push(field-row("题目：", "title", title))
    } else {
      // 标题后续行占用左侧信息栏空位，下划线横跨整个信息栏宽度
      title-rows.push(info-value("title", title))
    }
  }

  let info-rows = (
    field-row("姓名：", "author", info.author),
    field-row("专业：", "major", info.major),
    field-row("学院（部）：", "department", info.department),
    field-row("学号：", "student-id", info.student-id),
    field-row("指导教师：", "supervisor", info.supervisor.at(0)),
    field-row("职称：", "supervisor", info.supervisor.at(1)),
  )

  // 4.  正式渲染

  auto-pagebreak("bachelor-cover", weak: true, to: if twoside { "odd" })

  // 居中对齐
  set align(center)

  // 匿名化处理去掉封面标识
  if anonymous {
    v(52pt)
  } else {
    v(20pt)
    v(22pt)
    // 封面文字标识（与官方模板的华文行楷字形一致）
    pad(image("../assets/vi/szu.svg", width: 187.24pt), right: 1.4pt)
    v(-3.8pt)
  }

  // 将中文之间的空格间隙从 0.25 em 调整到 0.5 em
  text(
    size: 字号.小一,
    font: fonts.黑体,
    spacing: 200%,
  )[本 科 毕 业 论 文（设计）]

  if anonymous {
    v(155pt)
  } else {
    v(77.2pt)
  }

  align(left, pad(left: 64pt, block(width: info-width, align(left, stack(
    dir: ttb,
    spacing: row-gutter,
    ..title-rows,
    ..info-rows,
  )))))

  // 将提交时间至于页底
  v(1fr)
  set text(
    size: 16pt,
    font: 字体.宋体,
    top-edge: "ascender",
    bottom-edge: "descender",
  )
  pad(bottom: 61pt, info.submit-date)
}

