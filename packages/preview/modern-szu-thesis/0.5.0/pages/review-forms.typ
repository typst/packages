#import "../utils/style.typ": 字体, 字号
#import "../utils/auto-pagebreak.typ": auto-pagebreak

// 表格辅助函数
#let form-cell(body, colspan: 1, rowspan: 1, align: center + horizon, inset: 2pt) = grid.cell(
  colspan: colspan,
  rowspan: rowspan,
  align: align,
  inset: inset,
  body,
)

// 表决区使用五号偏小的 11pt 字号
#let vote-cell(body, colspan: 1, rowspan: 1, align: center + horizon, inset: 2pt) = form-cell(
  text(size: 11pt, body),
  colspan: colspan,
  rowspan: rowspan,
  align: align,
  inset: inset,
)

// 表格中的竖排文字
#let vertical-text(s, size: 12pt, leading: 0pt) = {
  set text(font: 字体.宋体, size: size)
  set par(leading: leading, spacing: 0pt, justify: false)
  s.clusters().join(linebreak())
}

// 表决结果中的方框（直接绘制，避免字体中的 □ 字形过小）
#let checkbox = box(width: 8.5pt, height: 8.5pt, stroke: 0.6pt + black)

// 表单页：按模板位置放置标题和表格，不显示页眉、页脚和页码
#let form-page(
  title-lines,
  table-top: 121.3pt,
  table-width: 480.6pt,
  pagebreak-marker: none,
  body,
) = {
  if pagebreak-marker == none {
    pagebreak(weak: true)
  } else {
    auto-pagebreak(pagebreak-marker, weak: true)
  }
  set page(
    paper: "a4",
    margin: 0pt,
    header: none,
    footer: none,
    numbering: none,
  )
  set text(font: 字体.宋体, size: 字号.小四)
  set par(leading: 3.6pt, spacing: 0pt, justify: false)
  place(top + left, dx: 0pt, dy: 78.4pt, block(width: 100%, align(center,
    text(font: 字体.仿宋, size: 15.5pt, title-lines.at(0))
  )))
  place(top + left, dx: 0pt, dy: 102.3pt, block(width: 100%, align(center,
    text(font: 字体.仿宋, size: 15.5pt, title-lines.at(1))
  )))
  place(top + left, dx: 0pt, dy: table-top, block(width: 100%, align(center,
    block(width: table-width, body)
  )))
}

// 指导教师对研究生学位论文的学术评语（第 1 页）
#let academic-review-page(
  doctype: "master",
  info: (:),
  student-name: auto,
  thesis-title: auto,
  student-id: auto,
  major: auto,
  degree-level: auto,
) = {
  let name = if student-name == auto { info.at("author", default: "") } else { student-name }
  let title = if thesis-title == auto {
    let t = info.at("title", default: "")
    if type(t) == array { t.join("") } else { t }
  } else { thesis-title }
  let sid = if student-id == auto { info.at("student-id", default: "") } else { student-id }
  let major-text = if major == auto { info.at("major", default: "") } else { major }
  let level = if degree-level == auto {
    if doctype == "doctor" { "博士" } else { "硕士" }
  } else { degree-level }

  form-page(
    ("深圳大学", "指导教师对研究生学位论文的学术评语"),
    table-top: 121.3pt,
    table-width: 480.6pt,
    pagebreak-marker: "academic-review",
    {
      align(center, block(width: 480.6pt, grid(
        columns: (65.8pt, 97.5pt, 89.2pt, 86pt, 65.5pt, 76.6pt),
        rows: (43.1pt, 39.8pt, 114.7pt, 441.7pt),
        stroke: 0.5pt + black,
        // 基本信息
        form-cell[研究生 \ 姓名],
        form-cell(name),
        form-cell[论文题目],
        form-cell(title, colspan: 3, align: left + horizon, inset: (x: 4pt, y: 2pt)),
        form-cell[学号],
        form-cell(sid),
        form-cell[专业 \ （领域）名称],
        form-cell(major-text),
        form-cell[学位级别],
        form-cell(level),
        // 评语填写说明
        form-cell(
          colspan: 6,
          inset: (left: 1.6pt, right: 7pt, top: 12.8pt, bottom: 0pt),
          align: left + top,
          {
            set text(size: 字号.小四, tracking: 0.6pt)
            set par(first-line-indent: (amount: 23.7pt, all: true), leading: 11.3pt, spacing: 0pt, justify: true)
            par[对学位论文的学术评语（评价论文的学术水平和实用价值，论文有无新见解，论据是否充分、可靠，运用基础和专业理论、知识的实际能力，所体现的科研能力，论文写作是否严谨、科学，是否有学术不端行为，论文存在的主要缺点和问题等，是否达到学位论文的要求）：]
          },
        ),
        // 评语、评阅结果及签名
        form-cell(
          colspan: 6,
          inset: 0pt,
          align: left + top,
          block(width: 100%, height: 441.7pt, {
            place(top + left, dx: 28.5pt, dy: 274.8pt, text(size: 字号.小四)[指导教师对学位论文的评阅结果：])
            place(top + left, dx: 95.4pt, dy: 326.4pt, text(size: 字号.小四)[指导教师（签名）：])
            place(top + left, dx: 314pt, dy: 326.4pt, text(size: 字号.小四)[日期：])
            place(top + left, dx: 378.7pt, dy: 326.4pt, text(size: 字号.小四)[年])
            place(top + left, dx: 417.2pt, dy: 326.4pt, text(size: 字号.小四)[月])
            place(top + left, dx: 454.4pt, dy: 326.4pt, text(size: 字号.小四)[日])
          }),
        ),
      )))
    },
  )
}

// 答辩委员会决议书（含出席名单、决议两页）
#let defense-resolution-page(
  doctype: "master",
  info: (:),
  student-name: auto,
  thesis-title: auto,
  student-id: auto,
  major: auto,
  degree-level: auto,
) = {
  let name = if student-name == auto { info.at("author", default: "") } else { student-name }
  let title = if thesis-title == auto {
    let t = info.at("title", default: "")
    if type(t) == array { t.join("") } else { t }
  } else { thesis-title }
  let sid = if student-id == auto { info.at("student-id", default: "") } else { student-id }
  let major-text = if major == auto { info.at("major", default: "") } else { major }
  let level = if degree-level == auto {
    if doctype == "doctor" { "博士" } else { "硕士" }
  } else { degree-level }
  let title-lines = ("深圳大学研究生学位(毕业)论文", "答辩委员会决议书")

  // 第 1 页：答辩委员会出席名单
  form-page(title-lines, table-top: 125.1pt, table-width: 467.7pt, pagebreak-marker: "defense-resolution", {
    align(center, block(width: 467.7pt, grid(
      columns: (30.4pt, 18.5pt, 27.9pt, 67.9pt, 81pt, 125.3pt, 38.4pt, 78.3pt),
      rows: (43.7pt, 42.9pt, 43.5pt, 42.9pt, 43.5pt, 43.4pt, 44pt, 43pt, 43.4pt, 43.5pt, 43.4pt, 42.5pt, 44pt, 43.2pt),
      stroke: 0.5pt + black,
      // 基本信息
      form-cell(colspan: 2)[研究生 \ 姓名],
      form-cell(name, colspan: 2),
      form-cell[论文题目],
      form-cell(title, colspan: 3, align: left + horizon, inset: (x: 4pt, y: 2pt)),
      form-cell(colspan: 2)[学号],
      form-cell(sid, colspan: 2),
      form-cell[专业 \ （领域）名称],
      form-cell(major-text),
      form-cell[学位级别],
      form-cell(level),
      // 答辩委员会名单
      form-cell(
        vertical-text("论文答辩委员会出席名单"),
        rowspan: 10,
        align: center + top,
        inset: (top: 160.7pt, left: 0pt, right: 0pt, bottom: 0pt),
      ),
      form-cell(colspan: 2)[委员会 \ 成员],
      form-cell[姓名],
      form-cell[职称],
      form-cell[工作单位],
      form-cell(colspan: 2)[本人签名],
      form-cell(colspan: 2)[主席],
      form-cell(""),
      form-cell(""),
      form-cell(""),
      form-cell("", colspan: 2),
      form-cell(colspan: 2, rowspan: 7)[委员],
      ..range(7).map(_ => (
        form-cell(""),
        form-cell(""),
        form-cell(""),
        form-cell("", colspan: 2),
      )).flatten(),
      form-cell(colspan: 2)[秘书],
      form-cell(""),
      form-cell(""),
      form-cell(""),
      form-cell("", colspan: 2),
      // 答辩日期、地点
      form-cell(colspan: 3)[答辩日期],
      form-cell(
        colspan: 5,
        inset: 0pt,
        align: left + top,
        block(width: 100%, height: 44pt, {
          place(top + left, dx: 68.3pt, dy: 21.1pt, text(size: 字号.小四)[年])
          place(top + left, dx: 110.3pt, dy: 21.1pt, text(size: 字号.小四)[月])
          place(top + left, dx: 152.3pt, dy: 21.1pt, text(size: 字号.小四)[日])
        }),
      ),
      form-cell(colspan: 3)[答辩地点],
      form-cell("", colspan: 5),
    )))
  })

  // 第 2 页：答辩委员会决议
  form-page(title-lines, table-top: 124.6pt, table-width: 473.2pt, {
    align(center, block(width: 473.2pt, grid(
      columns: (76.8pt, 27.9pt, 81.4pt, 67.4pt, 10.6pt, 41.9pt, 50.3pt, 61.5pt, 55.4pt),
      rows: (28.8pt, 35.6pt, 28.8pt, 322.9pt, 28pt, 28.8pt, 28.9pt, 28.8pt, 28.9pt, 33.7pt, 39.7pt),
      stroke: 0.5pt + black,
      // 基本信息
      form-cell(colspan: 2)[研究生姓名],
      form-cell(name),
      form-cell(colspan: 2)[论文题目],
      form-cell(title, colspan: 4, align: left + horizon, inset: (x: 4pt, y: 2pt)),
      form-cell(colspan: 2)[学号],
      form-cell(sid),
      form-cell(colspan: 2)[专业 \ （领域）名称],
      form-cell(major-text, colspan: 2),
      form-cell[学位级别],
      form-cell(level),
      form-cell(colspan: 2)[答辩日期],
      form-cell("", colspan: 7),
      // 评语及结论意见
      form-cell(
        colspan: 9,
        inset: 0pt,
        align: left + top,
        {
          set text(size: 11pt)
          set par(leading: 16.3pt, spacing: 0pt)
          pad(left: 5.2pt, top: 18.9pt)[答辩委员会对学位论文及答辩情况的评语及明确的结论意见(850 字以内):]
        },
      ),
      // 表决结果
      form-cell(
        vertical-text("答辩委员", size: 11pt, leading: 5.2pt),
        rowspan: 6,
        align: left + top,
        inset: (left: 29pt, top: 68.4pt, right: 0pt, bottom: 0pt),
      ),
      vote-cell(colspan: 5)[表决项目],
      vote-cell[计票],
      vote-cell(colspan: 2)[结论],
      vote-cell(colspan: 3, rowspan: 2)[毕业论文(准予毕业)],
      vote-cell(colspan: 2)[通过],
      vote-cell(""),
      vote-cell(colspan: 2, rowspan: 2, {
        set par(leading: 10.5pt, spacing: 0pt)
        [通过#h(1.2pt)#checkbox \ 未通过#h(1.2pt)#checkbox]
      }),
      vote-cell(colspan: 2)[未通过],
      vote-cell(""),
      vote-cell(colspan: 3, rowspan: 2)[学位论文(建议授予学位)],
      vote-cell(colspan: 2)[同意],
      vote-cell(""),
      vote-cell(colspan: 2, rowspan: 2, {
        set par(leading: 10.5pt, spacing: 0pt)
        [通过#h(1.2pt)#checkbox \ 未通过#h(1.2pt)#checkbox]
      }),
      vote-cell(colspan: 2)[不同意],
      vote-cell(""),
      form-cell(
        colspan: 8,
        inset: 0pt,
        align: left + top,
        {
          set text(size: 11pt)
          pad(left: 11.6pt, top: 14.5pt)[学位论文答辩不通过，允许其修改论文后重新申请一次答辩#h(28.2pt)票。]
        },
      ),
      // 秘书、主席签名
      form-cell(
        colspan: 9,
        inset: 0pt,
        align: left + top,
        block(width: 100%, height: 39.7pt, {
          place(top + left, dx: 23.1pt, dy: 14.4pt, text(size: 11pt)[秘书（签名）：])
          place(top + left, dx: 235.8pt, dy: 14.4pt, text(size: 11pt)[主席（签名）：])
        }),
      ),
    )))
  })
}
