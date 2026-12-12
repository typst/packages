#import "../utils/config.typ": discipline, university-en
#import "../utils/cover.typ": form-text, form-rule, wrap-lines

#let english-title(config, fonts) = {
  let info = config.info
  set text(font: fonts.latin, lang: "en", size: 16pt)
  context {
    set text(size: 18pt, weight: "bold")
    let rows = wrap-lines(info.title-en, 425.23pt, fonts.latin, size: 18pt)
    assert(
      rows.len() <= 6,
      message: "The English title exceeds six lines; shorten title-en",
    )
    for (i, row) in rows.enumerate() {
      form-text(
        85.1pt,
        152.06pt + i * 20.64pt,
        425.23pt,
        row,
        size: 18pt,
        weight: "bold",
        alignment: center,
      )
    }
  }
  form-text(
    85.1pt,
    334.01pt,
    425.23pt,
    [A #config.labels.english Submitted to],
    size: 15pt,
    alignment: center,
  )
  form-text(
    85.1pt,
    357.29pt,
    425.23pt,
    university-en,
    size: 15pt,
    alignment: center,
  )
  context {
    set text(size: 16pt, weight: "bold")
    let fields = (
      (
        ("Discipline", discipline(config, english: true)),
        ("Student ID", info.student-id),
        ("Author", info.author-en),
        ("Supervisor", info.supervisor-en),
      )
        + info.co-supervisors.map(p => ("Co-supervisor", p.en))
        + (("School", info.school-en),)
    )
    let rows = fields.map(((name, value)) => (
      name,
      wrap-lines(value, 338.11pt, fonts.latin),
    ))
    let count = rows.map(row => row.at(1).len()).sum()
    let step = calc.min(34.5pt, 235pt / calc.max(count - 1, 1))
    assert(
      step >= 20pt,
      message: "English title-page fields are too long; shorten names or affiliations",
    )
    let y = 518.11pt
    for (name, lines) in rows {
      form-text(
        85.1pt,
        y,
        80pt,
        name,
        size: if name == "Co-supervisor" { 12pt } else { 16pt },
        alignment: right,
      )
      for row in lines {
        form-text(
          172.22pt,
          y,
          338.11pt,
          row,
          size: 16pt,
          weight: "bold",
          alignment: center,
        )
        form-rule(172.22pt, y + 3.72pt, 338.11pt)
        y += step
      }
    }
  }
  box(height: 230mm)
}
