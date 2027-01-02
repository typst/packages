#import "../utils/custom-cuti.typ": *
#import "../utils/datetime-display.typ": (
  datetime-en-display, datetime-master-display, datetime-master-cover-display,
)
#import "../utils/justify-text.typ": justify-text
#import "../utils/style.typ": 字体, 字号
#import "../utils/auto-pagebreak.typ": auto-pagebreak

// 硕士研究生封面（内封）
#let graduate-cover(
  // documentclass 传入的参数
  doctype: "master",
  degree: "academic",
  anonymous: false,
  twoside: false,
  fonts: (:),
  info: (:),
  // 其他参数
  stroke-width: 1pt,
  min-title-lines: 2,
  min-reviewer-lines: 5,
  info-inset: (left: 37.4pt, bottom: 9.4pt, top: 0pt, right: 0pt),
  info-key-width: 130.1pt,
  info-column-gutter: 5.4pt,
  info-row-gutter: 21.3pt,
  meta-info-inset: (left: 5.4pt, bottom: 2pt, top: 0pt, right: 0pt),
  meta-info-font-size: 字号.小四,
  anonymous-info-keys: (
    "student-id",
    "author",
    "supervisor",
  ),
  datetime-display: datetime-master-cover-display,
  datetime-en-display: datetime-en-display,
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
  if type(info.title-en) == str {
    info.title-en = info.title-en.split("\n")
  }
  // 2.2 根据 min-title-lines 填充标题
  info.title = (
    info.title + range(min-title-lines - info.title.len()).map(it => "　")
  )
  // 2.3 处理日期
  assert(
    type(info.submit-date) == datetime,
    message: "submit-date must be datetime.",
  )
  let black-font = fonts.at("黑体_中文数字", default: fonts.黑体)
  let song-font = fonts.at("宋体", default: fonts.宋体)

  // 3.  内置辅助函数
  let meta-key(body) = block(width: 100%, height: 22.5pt, {
    place(top + left, dy: 5pt, text(
      font: black-font,
      size: meta-info-font-size,
      body,
    ))
  })

  let meta-value(key, body) = block(width: 100%, height: 22.5pt, {
    place(top + left, dy: 5pt, dx: 5.4pt, text(
      font: black-font,
      size: meta-info-font-size,
      if anonymous and (key in anonymous-info-keys) {
        "█████"
      } else {
        body
      },
    ))
    place(bottom + left, dy: -1.5pt, line(length: 100%, stroke: 1pt))
  })

  let info-key(body) = block(width: info-key-width, height: 23.2pt, {
    place(top + left, dy: 0pt, text(
      font: song-font,
      size: 字号.三号,
      weight: "regular",
      justify-text(with-tail: false, body),
    ))
  })

  let info-value(key, body) = block(width: 100%, height: 23.2pt, {
    rect(
      width: 100%,
      height: 100%,
      inset: (left: 37.4pt, bottom: 0pt, top: 0pt, right: 0pt),
      stroke: (bottom: stroke-width + black),
      align(
        top + left,
        text(
          font: song-font,
          size: 字号.三号,
          weight: "regular",
          if anonymous and (key in anonymous-info-keys) {
            "██████████"
          } else {
            body
          },
        ),
      ),
    )
  })

  // 4.  正式渲染
  show: show-cn-fakebold
  auto-pagebreak("graduate-cover", weak: true, to: if twoside { "odd" })

  // 顶部分类号、学校代码、UDC、密级
  v(3pt)
  align(center, block(width: 428.2pt, grid(
    columns: (41.1pt, 78.1pt, 1fr, 60.3pt, 70.7pt),
    column-gutter: 0pt,
    meta-key("分类号"),
    meta-value("clc", info.clc),
    [],
    meta-key("学校代码"),
    meta-value("school-code", info.school-code),
    meta-key("UDC"),
    meta-value("udc", info.udc),
    [],
    meta-key("密　　级"),
    meta-value("secret-level", info.secret-level),
  )))

  v(43.1pt)

  // 居中对齐
  set align(center)

  text(
    size: 字号.小初,
    font: black-font,
    weight: "bold",
    if doctype == "doctor" { "博士学位论文" } else if doctype == "master" {
      "硕士学位论文"
    } else {
      panic("This doctype has not yet been supported.")
    },
  )

  v(12.4pt)

  // 论文题目
  block(width: 100%, grid(
    columns: (1fr,),
    row-gutter: 17.7pt,
    ..info.title.map(line => text(
      font: black-font,
      size: 字号.小二,
      weight: "bold",
      align(center, line),
    )),
  ))

  v(81.8pt)

  // 学位申请人信息
  align(left, pad(left: 35.3pt, block(width: 350.3pt, grid(
    columns: (info-key-width + 5.4pt, 1fr),
    column-gutter: 0pt,
    align: top,
    row-gutter: info-row-gutter,
    info-key("学位申请人姓名"),
    info-value("author", info.author),
    info-key("学位申请人学号"),
    info-value("student-id", info.student-id),
    ..(
      if degree == "academic" {
        (
          info-key("专业名称"),
          info-value("major", info.major),
          info-key("学科门类"),
          info-value("field", info.major-categories),
        )
      } else if degree == "professional" {
        (
          info-key("专业（领域）名称"),
          info-value("major", info.major),
          info-key("学科门类"),
          info-value("field", info.major-categories),
        )
      } else {
        panic("This degree type has not yet been supported.")
      }
    ),
    info-key("学院（部、研究院）"),
    info-value("department", info.department),
    info-key("导师姓名"),
    info-value("supervisor", info.supervisor.intersperse(" ").sum()),
  ))))

  v(2.1pt)

  text(
    font: song-font,
    size: 字号.三号,
    datetime-display(info.submit-date),
  )
}
