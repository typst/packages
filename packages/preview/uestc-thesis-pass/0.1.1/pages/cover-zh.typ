#import "../utils/style.typ": mixed-font
#import "../utils/config.typ": university, university-en, discipline
#import "../utils/metrics.typ": texpt
#import "../utils/cover.typ": form-text, form-rule, form-at, wrap-lines

#let chinese-cover(config, fonts) = {
  let info = config.info
  let bachelor = config.doctype == "bachelor"
  let unit = if bachelor { texpt } else { 1pt }
  let form-text = form-text.with(
    bold-stroke: if bachelor { 0.0217em } else { 0.15pt },
  )
  set text(font: mixed-font(fonts))
  if info.secrecy != "公开" {
    form-text(360pt, 65pt, 150pt, info.secrecy, size: 10.5pt, alignment: right)
  }
  if bachelor {
    form-at(
      179pt,
      90pt,
      237.3pt,
      image("../assets/uestc-banner.pdf", width: 237.3pt),
    )
  } else {
    form-text(
      85pt,
      130.2pt,
      425.3pt,
      text(tracking: 10pt, university),
      size: 22pt,
      alignment: center,
    )
  }
  form-text(
    85pt,
    if bachelor { 140.07pt } else { 147.7pt },
    425.3pt,
    upper(university-en),
    size: 12 * unit,
    alignment: center,
  )
  form-text(
    85pt,
    if bachelor { 230.61pt } else { 241.3pt },
    425.3pt,
    config.labels.title,
    size: 42 * unit,
    weight: if bachelor { "bold" } else { "regular" },
    alignment: center,
  )
  form-text(
    85pt,
    if bachelor { 276.78pt } else { 268.3pt },
    425.3pt,
    config.labels.cover-en,
    size: 16 * unit,
    alignment: center,
  )
  let logo-size = if bachelor { 180pt } else { 141.7pt }
  form-at(
    (595.28pt - logo-size) / 2,
    if bachelor { 325.95pt } else { 320.48pt },
    logo-size,
    image(
      "../assets/uestc-logo.pdf",
      width: logo-size,
      height: if bachelor { auto } else { logo-size },
    ),
  )
  let title-y = if bachelor { 559.4pt } else { 526.03pt }
  let title-x = if bachelor { 168.73pt } else { 170.18pt }
  let title-width = if bachelor { 314.35pt } else { 297.8pt }
  let title-step = if bachelor { 26.42pt } else { 28.8pt }
  let title-font = mixed-font(
    fonts,
    chinese: if bachelor { "song" } else { "cover" },
  )
  form-text(
    91.58pt,
    title-y,
    75pt,
    text(font: title-font)[论文题目],
    size: 18 * unit,
    weight: "bold",
  )
  context {
    let rows = wrap-lines(
      info.title,
      title-width,
      title-font,
      size: 18 * unit,
    )
    assert(
      rows.len() <= 3,
      message: "The cover title exceeds three lines; shorten title",
    )
    for i in range(calc.max(rows.len(), if bachelor { 2 } else { 1 })) {
      form-text(
        title-x,
        title-y + i * title-step,
        title-width,
        text(font: title-font, rows.at(i, default: "")),
        size: 18 * unit,
        weight: "bold",
        alignment: center,
      )
      form-rule(
        title-x,
        title-y + i * title-step + if bachelor { 5.62pt } else { 7.32pt },
        title-width,
      )
    }
  }
  let fields = if bachelor {
    (
      ([学#h(2em)院], info.school),
      ([专#h(2em)业], info.major),
      ([学#h(2em)号], info.student-id),
      ([作者姓名], info.author),
      ([指导老师], info.supervisor + "　" + info.supervisor-title),
    )
  } else {
    (
      (config.labels.major-label, discipline(config)),
      ([学#h(2em)号], info.student-id),
      ([作者姓名], info.author),
      ([指导教师], info.supervisor + "　" + info.supervisor-title),
      ([学#h(2em)院], info.school),
    )
  }
  let x = if bachelor { 180.35pt } else { 212.69pt }
  let width = if bachelor { 283.4pt } else { 255.29pt }
  context {
    let y = if bachelor { 635.43pt } else { 628.63pt }
    let step = if bachelor { 26.43pt } else { 28.88pt }
    for (i, (name, value)) in fields.enumerate() {
      let rows = wrap-lines(value, width, mixed-font(fonts), size: 16 * unit)
      let last-y = y + (rows.len() - 1) * step
      assert(
        last-y < 805pt,
        message: "The cover fields exceed the page; shorten school or major",
      )
      form-text(
        if bachelor { 110.61pt } else { 137.9pt },
        y,
        73pt,
        name,
        size: (if i == 0 and config.degree == "professional" { 12 } else { 16 })
          * unit,
        weight: "bold",
      )
      for (j, row) in rows.enumerate() {
        form-text(
          x,
          y + j * step,
          width,
          row,
          size: 16 * unit,
          weight: "bold",
          alignment: center,
        )
      }
      // Wrapped fields share one underline.
      form-rule(x, last-y + if bachelor { 5.61pt } else { 4.92pt }, width)
      y = last-y + step
    }
  }
  box(height: 225mm)
}
