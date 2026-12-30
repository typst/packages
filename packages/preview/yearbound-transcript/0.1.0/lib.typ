// One-page homeschool high school transcript. Credits and GPA are added up for you.
// By Yearbound (https://yearbound.org). License: MIT-0.

#let ink = rgb("#12372B")
#let soft = rgb("#44584F")
#let pale = rgb("#EEF6F2")

#let us-points = (
  "A+": 4.0, "A": 4.0, "A-": 3.7,
  "B+": 3.3, "B": 3.0, "B-": 2.7,
  "C+": 2.3, "C": 2.0, "C-": 1.7,
  "D+": 1.3, "D": 1.0, "D-": 0.7,
  "F": 0.0,
)

// "P" (pass) earns its credit and stays out of the GPA.
#let totals(courses, points) = {
  let earned = 0.0
  let graded = 0.0
  let quality = 0.0
  for (name, grade, credit) in courses {
    assert(grade == "P" or grade in points, message: "Unknown grade \"" + grade + "\" for " + name)
    if grade != "F" { earned += float(credit) }
    if grade != "P" {
      graded += float(credit)
      quality += points.at(grade) * credit
    }
  }
  (earned: earned, graded: graded, quality: quality)
}

#let decimals(value, places) = {
  let scale = calc.pow(10, places)
  let n = int(calc.round(value * scale))
  let rest = str(calc.rem(n, scale))
  str(calc.quo(n, scale)) + "." + "0" * (places - rest.len()) + rest
}

#let gpa(t) = if t.graded > 0 { decimals(t.quality / t.graded, 2) } else { "none" }

#let year-block(year, points) = {
  let t = totals(year.courses, points)
  let row = (name, mark, amount) => block(
    width: 100%, inset: (x: 8pt), spacing: 0pt,
    grid(columns: (1fr, 34pt, 34pt), align: (left, center, right), name, mark, amount),
  )
  block(breakable: false, width: 100%, spacing: 0pt, {
    block(width: 100%, fill: pale, radius: 6pt, inset: 8pt, spacing: 0pt, {
      text(size: 11pt, weight: 500, year.grade)
      h(1fr)
      text(fill: soft, year.years)
    })
    v(8pt)
    row(text(fill: soft)[Course], text(fill: soft)[Grade], text(fill: soft)[Credit])
    for (name, grade, credit) in year.courses {
      v(7pt)
      row(name, grade, decimals(credit, 1))
    }
    v(10pt)
    row(text(weight: 600)[Year GPA #gpa(t)], [], text(weight: 600, decimals(t.earned, 1)))
  })
}

#let transcript(
  student: "",
  born: "",
  graduation: "",
  school: "",
  address: "",
  contact: "",
  years: (),
  points: us-points,
  scale-note: [Unweighted 4.0 scale: A = 4, B = 3, C = 2, D = 1, F = 0. A plus adds 0.3 and a minus takes 0.3 away; A+ counts as 4.],
  statement: [This transcript was prepared by the student's parent, who is responsible for the education recorded here.],
  paper: "us-letter",
  font: ("Inter", "Libertinus Serif"),
  body,
) = {
  set document(title: "High school transcript: " + student)
  set page(paper: paper, margin: (x: 0.75in, y: 0.7in))
  set text(font: font, size: 9.5pt, fill: ink)
  set par(leading: 0.55em)

  text(size: 24pt, weight: 500, tracking: -0.4pt)[High school transcript]
  v(16pt)
  grid(
    columns: (auto, 1fr, auto, 1.5fr),
    column-gutter: (12pt, 24pt, 12pt),
    row-gutter: 8pt,
    text(fill: soft)[Student], student, text(fill: soft)[School], school,
    text(fill: soft)[Date of birth], born, text(fill: soft)[Address], address,
    text(fill: soft)[Graduation], graduation, text(fill: soft)[Contact], contact,
  )
  v(24pt)

  grid(
    columns: (1fr, 1fr),
    column-gutter: 24pt,
    row-gutter: 24pt,
    ..years.map(year => year-block(year, points)),
  )
  v(24pt)

  let all = totals(years.map(year => year.courses).join(), points)
  let figure-of = (value, label) => {
    text(size: 24pt, weight: 500, value)
    h(8pt)
    text(fill: soft, label)
  }
  block(width: 100%, fill: pale, radius: 8pt, inset: 16pt, spacing: 0pt, {
    grid(
      columns: (1fr, 1fr),
      figure-of(decimals(all.earned, 1), [total credits]),
      figure-of(gpa(all), [cumulative GPA]),
    )
    v(12pt)
    text(fill: soft, size: 8.5pt, scale-note)
  })

  body

  v(1fr)
  statement
  v(36pt)
  grid(
    columns: (1fr, 1.8in),
    column-gutter: 24pt,
    row-gutter: 8pt,
    line(length: 100%, stroke: 0.6pt + ink), line(length: 100%, stroke: 0.6pt + ink),
    [Parent signature], [Date],
  )
}
