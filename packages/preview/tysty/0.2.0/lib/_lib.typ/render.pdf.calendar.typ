#import "calendar.typ": _select, _calendar-weeks, _weekdays, _week-dates, _timeline-data, _timeline-bars, _timeline-title, _agenda-data, _agenda-cells

#let mkcalendar(m: datetime.today(), todos: (), week-start: 1) = context {
  let weeks = _calendar-weeks(m, _select(todos), week-start)
  let title = m.display("[month repr:long] [year]")
  let weekdays = _weekdays(weeks.first().start)
  let ink = rgb("426b8a")
  let caption(segment) = link(segment.task.loc)[
    #if segment.before { [← ] }#segment.task.title#if segment.after { [ →] }
  ]
  align(center, strong(title))
  grid(columns: (1fr,) * 7, ..weekdays.map(name => align(center, name)))
  for week in weeks {
    let dates = _week-dates(week.start, m.month())
    let dates = dates.map(date => if date.in-month { date.label } else { text(fill: gray, date.label) })
    let cells = dates
    for lane in week.lanes {
      let column = 0
      for segment in lane {
        while column < segment.left { cells.push([]); column += 1 }
        cells.push(table.cell(colspan: segment.right - segment.left + 1)[
          #block(width: 100%, inset: 0.3em, radius: 2pt,
            fill: if segment.point { none } else { ink.lighten(88%) }, caption(segment))
        ])
        column = segment.right + 1
      }
      while column < 7 { cells.push([]); column += 1 }
    }
    if week.lanes.len() == 0 { cells += ([],) * 7 }
    block(breakable: false, above: 0pt, below: 0pt)[
      #table(columns: (1fr,) * 7, stroke: (x: 0.4pt + luma(75%), y: none),
        inset: 0.3em, table.hline(stroke: 0.4pt + luma(75%)), ..cells,
        table.hline(stroke: 0.4pt + luma(75%)))
    ]
  }
}

#let mktimeline(from, to, todos: (), label-width: 12em) = context {
  assert(type(label-width) == length, message: "label-width must be a length")
  let (window, today, axis, rows) = _timeline-data(from, to, _select(todos))
  layout(size => {
    let names = label-width.to-absolute()
    let width = size.width - names - (7em).to-absolute()
    assert(width > 0pt, message: "timeline has no room for the time axis")
    let x(t) = names + 1em + width * ((t - window.start) / (window.end - window.start))
    let header = 5em
    let row-height = 2em
    let height = header + rows.len() * row-height + 0.5em
    let ink = rgb("426b8a")
    let visible(t) = t >= window.start and t < window.end
    let marker(t, y, color) = {
      if t >= window.start and t <= window.end { place(top + left, dx: x(t), dy: y - 0.35em,
        line(start: (0pt, 0pt), end: (0pt, 0.7em), stroke: color + 0.8pt)) }
    }
    block(width: 100%, height: height, breakable: false)[
      #place(top + left, dx: names + 1em, block(width: width)[
        #align(center, text(weight: "bold", _timeline-title(from, to)))
      ])
      #place(top + left, dx: names + 1em, dy: header - 0.5em, line(length: width, stroke: 0.5pt))
      #for pos in axis.ticks {
        let at = window.start + (window.end - window.start) * pos
        place(top + left, dx: x(at) - 2em, dy: header - 1.9em,
          block(width: 4em, align(center, text(size: 8pt, at.display(axis.short-format)))))
        place(top + left, dx: x(at), dy: header - 0.75em,
          line(start: (0pt, 0pt), end: (0pt, 0.5em), stroke: 0.5pt))
      }
      #place(top + right, dy: header - 1.9em, text(size: 8pt, "Duration"))
      #for (i, row) in rows.enumerate() {
        let y = header + i * row-height + row-height / 2
        place(top + left, dy: y - 0.6em, block(width: names, clip: true, height: 1.4em,
          link(row.task.loc, row.task.title)))
        for point in row.points { marker(point, y, ink) }
        if row.history != none {
          let history = row.history
          for bar in _timeline-bars(history, window, today) {
            let color = if bar.light { ink.lighten(65%) } else { ink }
            if bar.waiting {
              place(top + left, dx: x(bar.start), dy: y, line(length: x(bar.end) - x(bar.start),
                stroke: (paint: color, thickness: 1.2pt, dash: "dashed")))
            } else {
              place(top + left, dx: x(bar.start), dy: y - 0.22em,
                rect(width: x(bar.end) - x(bar.start), height: 0.44em, fill: color, stroke: none))
            }
          }
          if history.deadline != none { marker(history.deadline, y, rgb("b47731")) }
          if history.start == history.end { marker(history.end, y, ink) }
          place(top + right, dy: y - 0.6em, text(size: 9pt,
            if history.days == none { "–" } else { str(calc.round(history.days, digits: 2)) + "d" }))
        } else { place(top + right, dy: y - 0.6em, [–]) }
      }
      #if visible(today) {
        place(top + left, dx: x(today) - 2em, dy: 1.5em,
          block(width: 4em, align(center, text(size: 8pt, [Today \ ▾]))))
        place(top + left, dx: x(today), dy: header - 0.5em,
          line(start: (0pt, 0pt), end: (0pt, height - header + 0.5em),
            stroke: (paint: ink, thickness: 0.6pt, dash: "dotted")))
      }
    ]
  })
}

#let mkagenda(date: datetime.today(), todos: ()) = context {
  let data = _agenda-data(date, _select(todos))
  let heading(left, right) = {
    block(width: 100%, above: 1em, below: 0.8em)[
      #grid(columns: (1fr, auto), strong(left), right)
      #v(0.5em)
      #line(length: 100%, stroke: 0.5pt)
    ]
  }
  let rows(items, overdue: false) = {
    if items.len() == 0 { return [No tasks] }
    let cells = _agenda-cells(items, overdue)
    let cells = cells.map(((at, state, task, elapsed)) => (at, state, link(task.loc, task.title), elapsed))
    table(columns: (5em, auto, 1fr, auto), stroke: none,
      inset: (x: 0.5em, y: 0.4em), align: (left, left, left, right), ..cells.flatten())
  }
  heading([AGENDA], date.display("[month repr:long] [day padding:none], [year]"))
  heading([OVERDUE], str(data.overdue.len()) + if data.overdue.len() == 1 { " task" } else { " tasks" })
  rows(data.overdue, overdue: true)
  for (i, name) in ("TODAY", "TOMORROW").enumerate() {
    let at = date + duration(days: i)
    heading(name, at.display("[weekday repr:long], [month repr:long] [day padding:none]"))
    rows(data.daily.at(i))
  }
}
