#import "calendar.typ": _select, _calendar-weeks, _weekdays, _week-dates, _timeline-data, _timeline-bars, _timeline-title, _agenda-data, _agenda-cells

#let mkcalendar(m: datetime.today(), todos: (), week-start: 1) = context {
  let weeks = _calendar-weeks(m, _select(todos), week-start)
  let title = m.display("[month repr:long] [year]")
  let weekdays = _weekdays(weeks.first().start)
  let caption(segment) = link(segment.task.loc)[
    #if segment.before { [← ] }#segment.task.title#if segment.after { [ →] }
  ]
  html.elem("div", attrs: (style: "font-weight:bold;text-align:center;padding:1em;"), title)
  html.elem("div", attrs: (style: "display:grid;grid-template-columns:repeat(7,minmax(0,1fr));text-align:center;"))[
    #for name in weekdays { html.elem("div", name) }
  ]
  for week in weeks {
    let dates = _week-dates(week.start, m.month())
    html.elem("div", attrs: (style: "display:grid;grid-template-columns:repeat(7,minmax(0,1fr));border:1px solid #aaa;gap:.3em 0;padding-bottom:.4em;"))[
      #for date in dates {
        let label = if date.in-month { date.label } else {
          html.elem("span", attrs: (style: "color:gray;"), date.label)
        }
        html.elem("div", attrs: (style: "padding:.3em;border-right:1px solid #ddd;"), label)
      }
      #for (i, lane) in week.lanes.enumerate() {
        for segment in lane {
          html.elem("div", attrs: (style: "grid-row:" + str(i + 2) + ";grid-column:"
            + str(segment.left + 1) + " / span " + str(segment.right - segment.left + 1)
            + ";margin:0 .2em;padding:.3em;overflow-wrap:anywhere;"
            + if segment.point { "" } else { "background:#e5edf2;border-radius:3px;" }), caption(segment))
        }
      }
      #if week.lanes.len() == 0 { html.elem("div", attrs: (style: "grid-column:1 / -1;min-height:2em;"), []) }
    ]
  }
}

#let mkagenda(date: datetime.today(), todos: ()) = context {
  let data = _agenda-data(date, _select(todos))
  let heading(left, right) = {
    html.elem("div", attrs: (style: "display:flex;justify-content:space-between;border-bottom:1px solid;padding:1em 0;"))[
      #html.elem("strong", left)#html.elem("span", right)
    ]
  }
  let rows(items, overdue: false) = {
    if items.len() == 0 { return [No tasks] }
    let cells = _agenda-cells(items, overdue)
    let cells = cells.map(((at, state, task, elapsed)) => (at, state, link(task.loc, task.title), elapsed))
    html.elem("table", attrs: (style: "width:100%;border-collapse:collapse;"))[
      #for row in cells {
        html.elem("tr")[
          #for (i, cell) in row.enumerate() {
            html.elem("td", attrs: (style: if i == 2 { "padding:.4em;width:100%;" }
              else { "padding:.4em;white-space:nowrap;" }), cell)
          }
        ]
      }
    ]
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

#let mktimeline(from, to, todos: (), label-width: 12em) = context {
  assert(type(label-width) == length, message: "label-width must be a length")
  let (window, today, axis, rows) = _timeline-data(from, to, _select(todos))
  let span = window.end - window.start
  let offset(at) = 100 * ((at - window.start) / span)
  let css-percent(n) = str(n) + "%"
  let mark(at, color, dash: "solid") = {
    if at >= window.start and at <= window.end {
      html.elem("span", attrs: (style: "position:absolute;left:" + css-percent(offset(at))
        + ";inset-block:15%;border-left:1px " + dash + " " + color + ";"))
    }
  }
  let show-today = today >= window.start and today < window.end
  let names = str(label-width.to-absolute().pt()) + "pt"
  let columns = ("display:grid;grid-template-columns:" + names
    + " minmax(20em,1fr) 5em;gap:1em;align-items:center;")
  let track = "position:relative;min-height:2em;"
  html.elem("div", attrs: (style: "overflow-x:auto;"))[
    #html.elem("div", attrs: (style: "text-align:center;font-weight:bold;"), _timeline-title(from, to))
    #html.elem("div", attrs: (style: columns))[
      #html.elem("span", "Task")
      #html.elem("div", attrs: (style: track + "border-bottom:1px solid;"))[
        #for pos in axis.ticks {
          let at = window.start + span * pos
          html.elem("span", attrs: (style: "position:absolute;bottom:0;left:" + css-percent(100 * pos)
            + ";font-size:.75em;white-space:nowrap;"), at.display(axis.short-format))
        }
        #if show-today {
          html.elem("span", attrs: (style: "position:absolute;left:" + css-percent(offset(today))
            + ";top:0;font-size:.75em;"), "Today")
        }
      ]
      #html.elem("span", "Duration")
    ]
    #for row in rows {
      let history = row.history
      html.elem("div", attrs: (style: columns))[
        #html.elem("div", link(row.task.loc, row.task.title))
        #html.elem("div", attrs: (style: track))[
          #if show-today { mark(today, "#426b8a", dash: "dotted") }
          #for point in row.points { mark(point, "#426b8a") }
          #if history != none {
            for bar in _timeline-bars(history, window, today) {
              let color = if bar.light { "#b7cbd8" } else { "#426b8a" }
              let style = if bar.waiting { "border-top:2px dashed " + color + ";" }
                else { "height:.45em;background:" + color + ";" }
              html.elem("span", attrs: (style: "position:absolute;top:45%;left:" + css-percent(offset(bar.start))
                + ";width:" + css-percent(offset(bar.end) - offset(bar.start)) + ";" + style))
            }
            if history.deadline != none { mark(history.deadline, "#b47731") }
            if history.start == history.end { mark(history.end, "#426b8a") }
          }
        ]
        #html.elem("span", if history == none or history.days == none { "–" }
          else { str(calc.round(history.days, digits: 2)) + "d" })
      ]
    }
  ]
}
