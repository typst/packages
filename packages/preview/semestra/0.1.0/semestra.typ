// Grade scales: letter grade -> grade points. `none` means the course is shown
// but left out of the average (pass/fail, withdrawn, in progress).
#let scales = (
  us: (
    "A+": 4.0, "A": 4.0, "A-": 3.7,
    "B+": 3.3, "B": 3.0, "B-": 2.7,
    "C+": 2.3, "C": 2.0, "C-": 1.7,
    "D+": 1.3, "D": 1.0, "D-": 0.7,
    "F": 0.0, "P": none, "W": none, "IP": none,
  ),
  ten-point: (
    "O": 10, "A+": 9, "A": 8, "B+": 7, "B": 6, "C": 5, "P": 4,
    "F": 0, "Ab": 0, "W": none,
  ),
)

/// One course. `grade` is a key of the scale, a number of grade points,
/// or `none` for a course without a grade yet.
#let course(title, credits, grade, code: none) = {
  assert(
    type(credits) in (int, float) and credits >= 0,
    message: "semestra: credits of \"" + title + "\" must be a number of at least 0",
  )
  (title: title, credits: credits, grade: grade, code: code)
}

#let points(c, scale) = {
  if type(c.grade) in (int, float) { return c.grade }
  if c.grade == none { return none }
  assert(
    c.grade in scale,
    message: "semestra: grade \"" + str(c.grade) + "\" is not in the scale",
  )
  scale.at(c.grade)
}

/// Credit-weighted average. Returns `none` when no course counts.
#let gpa(courses, scale: scales.us) = {
  let counted = courses.filter(c => points(c, scale) != none)
  let credits = counted.map(c => c.credits).sum(default: 0)
  if credits == 0 { return none }
  counted.map(c => c.credits * points(c, scale)).sum() / credits
}

/// Average over several semesters, weighted by credits and not by semester.
#let cumulative(semesters, scale: scales.us) = {
  gpa(semesters.map(s => s.courses).flatten(), scale: scale)
}

#let show-number(value, digits) = {
  if value == none { return "–" }
  let text = str(calc.round(value, digits: digits))
  if digits == 0 { return text }
  let parts = text.split(".")
  let decimals = parts.at(1, default: "")
  parts.first() + "." + decimals + "0" * (digits - decimals.len())
}

/// Groups courses under a name, for `cumulative` and `transcript`.
#let semester(name, ..courses) = (name: name, courses: courses.pos())

#let default-labels = (
  code: "Code", course: "Course", credits: "Credits",
  grade: "Grade", points: "Points", gpa: "GPA", cumulative: "Cumulative GPA",
)

/// Typesets one table per semester and a cumulative line at the end.
#let transcript(
  ..semesters,
  scale: scales.us,
  digits: 2,
  labels: (:),
  show-cumulative: true,
) = {
  let labels = default-labels + labels
  let semesters = semesters.pos()
  for s in semesters {
    let has-code = s.courses.any(c => c.code != none)
    let left-columns = if has-code { 2 } else { 1 }
    block(breakable: false, width: 100%, {
      strong(s.name)
      v(0.6em, weak: true)
      table(
        columns: if has-code { (auto, 1fr, auto, auto, auto) } else { (1fr, auto, auto, auto) },
        align: (x, _) => if x < left-columns { left } else { right },
        stroke: none,
        table.hline(),
        table.header(
          ..if has-code { (strong(labels.code),) },
          strong(labels.course), strong(labels.credits),
          strong(labels.grade), strong(labels.points),
        ),
        table.hline(stroke: 0.5pt),
        ..for c in s.courses {
          let p = points(c, scale)
          if has-code { (if c.code == none { [] } else { [#c.code] },) }
          (
            [#c.title],
            [#c.credits],
            if c.grade == none { [–] } else { [#c.grade] },
            [#show-number(if p == none { none } else { p * c.credits }, 1)],
          )
        },
        table.hline(stroke: 0.5pt),
        table.cell(colspan: left-columns, strong(labels.gpa)),
        [#s.courses.map(c => c.credits).sum(default: 0)],
        table.cell(colspan: 2, strong(show-number(gpa(s.courses, scale: scale), digits))),
        table.hline(),
      )
    })
  }
  if show-cumulative and semesters.len() > 1 {
    align(right)[
      *#labels.cumulative: #show-number(cumulative(semesters, scale: scale), digits)*
    ]
  }
}
