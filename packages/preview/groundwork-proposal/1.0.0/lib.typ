/// Page setup and title block for a research proposal.
#let proposal(
  title: "Untitled proposal",
  author: none,
  programme: none,
  supervisor: none,
  date: none,
  accent: rgb("#1f4e79"),
  body,
) = {
  set document(title: title, author: if author == none { () } else { author })
  set page(paper: "a4", margin: 2.5cm, numbering: "1 / 1")
  set text(size: 11pt, lang: "en", region: "GB")
  set par(justify: true, leading: 0.75em, spacing: 1.2em)
  set heading(numbering: "1.1")
  show heading: set text(fill: accent)
  show heading: set block(above: 1.6em, below: 0.9em)

  block(width: 100%, below: 2em, {
    set par(justify: false)
    text(size: 20pt, weight: "bold", fill: accent, title)
    v(0.4em)
    let line-items = (author, programme).filter(x => x != none)
    if line-items.len() > 0 { line-items.join(" · ") }
    let details = ()
    if supervisor != none { details.push([Supervisor: #supervisor]) }
    if date != none { details.push(date) }
    if details.len() > 0 {
      linebreak()
      details.join(" · ")
    }
    v(0.2em)
    line(length: 100%, stroke: 0.8pt + accent)
  })
  body
}

/// Table that ties each research question to its data and analysis.
/// Each row is a dictionary with the keys `question`, `data` and `analysis`.
#let alignment-table(accent: rgb("#1f4e79"), ..rows) = {
  show table.cell.where(y: 0): set text(fill: white, weight: "bold")
  set par(justify: false)
  table(
    columns: (auto, 2fr, 1.5fr, 1.5fr),
    inset: 7pt,
    stroke: 0.5pt + luma(180),
    align: left,
    fill: (_, y) => if y == 0 { accent },
    table.header([], [Research question], [Data], [Analysis]),
    ..rows.pos().enumerate().map(((i, r)) => ([RQ#(i + 1)], r.question, r.data, r.analysis)).flatten()
  )
}

/// Bar timeline. Each task is `(name, first, last)` in whole periods, counted from 1.
#let timeline(periods: 12, unit: "Week", accent: rgb("#1f4e79"), ..tasks) = {
  set par(justify: false)
  let cells = ()
  for (name, first, last) in tasks.pos() {
    assert(
      1 <= first and first <= last and last <= periods,
      message: "timeline: \"" + name + "\" must fall between 1 and " + str(periods),
    )
    cells.push(name)
    for p in range(1, periods + 1) {
      cells.push(table.cell(fill: if first <= p and p <= last { accent }, []))
    }
  }
  table(
    columns: (3fr,) + (1fr,) * periods,
    inset: 5pt,
    stroke: 0.5pt + luma(200),
    align: (x, _) => if x == 0 { left } else { center },
    table.header(
      strong(unit),
      ..range(1, periods + 1).map(n => text(size: 8pt, str(n))),
    ),
    ..cells,
  )
}
