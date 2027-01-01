#import "../utils/config.typ": discipline, date-text, university
#import "../utils/style.typ": mixed-font
#import "../utils/cover.typ": form-text, form-rule, wrap-lines

#let chinese-title(config, fonts) = {
  let info = config.info
  set text(font: mixed-font(fonts))
  let entry(x, y, width, value, size: 14pt) = {
    form-text(x, y, width, value, size: size, weight: "bold", alignment: center)
    form-rule(x, y + 3.75pt, width)
  }
  form-text(85.1pt, 104.3pt, 42pt, [分类号])
  entry(127.7pt, 104.3pt, 170.18pt, info.clc, size: 12pt)
  form-text(310pt, 104.3pt, 30pt, [密级])
  entry(340.75pt, 104.3pt, 169.58pt, info.secrecy, size: 12pt)
  form-text(85.1pt, 127.46pt, 42pt, [UDC#super[注1]])
  entry(127.7pt, 127.46pt, 170.18pt, info.udc, size: 12pt)
  form-text(
    85.1pt,
    188.06pt,
    425.23pt,
    text(font: mixed-font(fonts, chinese: "cover"))[学 位 论 文],
    size: 36pt,
    alignment: center,
  )
  context {
    set text(
      font: mixed-font(fonts, chinese: "cover"),
      size: 18pt,
      weight: "bold",
    )
    let rows = wrap-lines(
      info.title,
      425.23pt,
      mixed-font(fonts, chinese: "cover"),
      size: 18pt,
    )
    assert(
      rows.len() <= 2,
      message: "The Chinese title page allows two lines; shorten title",
    )
    for (i, row) in rows.enumerate() {
      form-text(
        85.1pt,
        239.42pt + i * 26.64pt,
        425.23pt,
        row,
        size: 18pt,
        weight: "bold",
        alignment: center,
      )
    }
    form-rule(85.1pt, 246.74pt + (rows.len() - 1) * 26.64pt, 425.23pt)
  }
  form-text(85.1pt, 289.37pt, 425.23pt, [（题名和副题名）], alignment: center)
  entry(226.73pt, 334.25pt, 141.98pt, info.author, size: 16pt)
  form-text(85.1pt, 355.01pt, 425.23pt, [（作者姓名）], alignment: center)
  let supervisors = (
    (
      (
        name: info.supervisor,
        title: info.supervisor-title,
        unit: info.supervisor-unit,
        city: info.supervisor-city,
      ),
    )
      + info.co-supervisors
  )
  for (i, person) in supervisors.enumerate() {
    let y = 419.81pt + i * 51.84pt
    form-text(
      114.74pt,
      y + 1.2pt,
      48pt,
      if i == 0 { [指导教师] } else { [合作导师] },
    )
    entry(162.74pt, y, 276.9pt, person.name + "　" + person.title, size: 16pt)
    entry(
      162.74pt,
      y + 25.92pt,
      276.9pt,
      person.unit + "　" + person.city,
      size: 16pt,
    )
  }
  form-text(
    162.74pt,
    478.15pt + (supervisors.len() - 1) * 51.84pt,
    276.9pt,
    [（姓名、职称、单位名称）],
    alignment: center,
  )
  let shift = if supervisors.len() == 3 { 36pt } else { 0pt }
  let y = 566.47pt + shift
  form-text(85.1pt, y, 77pt, [申请学位级别])
  entry(162.74pt, y, 128.18pt, config.labels.name)
  form-text(296pt, y, 72pt, config.labels.major-label)
  entry(368.71pt, y, 141.62pt, discipline(config))
  if config.degree == "professional" and info.field != "" {
    y += 26.04pt
    form-text(85.1pt, y, 77pt, [专业学位领域])
    entry(162.74pt, y, 347.59pt, info.field)
  }
  y += 26.04pt
  form-text(85.1pt, y, 77pt, [提交论文日期])
  entry(162.74pt, y, 128.18pt, date-text(info.submit-date))
  form-text(296pt, y, 72pt, [论文答辩日期])
  entry(368.71pt, y, 141.62pt, date-text(info.defend-date))
  y += 26.04pt
  form-text(85.1pt, y, 114pt, [学位授予单位和日期])
  entry(200.21pt, y, 310.12pt, university + "　" + date-text(info.confer-date))
  y += 26.04pt
  form-text(85.1pt, y, 90pt, [答辩委员会主席])
  entry(177.02pt, y, 333.31pt, info.chairman)
  y += 26.04pt
  form-text(85.1pt, y, 42pt, [评阅人])
  entry(127.7pt, y, 382.63pt, info.reviewers.join("、"))
  form-text(
    85.1pt,
    y + 43.44pt,
    425.23pt,
    [注1：注明《国际十进分类法UDC》的类号。],
    size: 10.5pt,
  )
  box(height: 230mm)
}
