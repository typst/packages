#import "util.typ": _match
#import "record.typ": record
#import "todo.typ": todos as _todos
#import "time.typ": _range, month, occurrences, overlaps, scale, stamp

#let _entry = record(
  label: label,
  interval: _range,
)

#let _select(labels) = {
  assert(_match(array, labels), message: "todos must be an array of task labels")
  let available = _todos()
  labels
    .dedup()
    .map(id => {
      assert(_match(label, id), message: "todos must contain labels")
      let matches = available.filter(task => task.label == id)
      assert(matches.len() == 1, message: "expected exactly one task for " + repr(id))
      matches.first()
    })
}

#let _entries(tasks, window) = {
  let entries = ()
  for task in tasks {
    let kind = task.kind
    if kind.variant == "summary" { continue }
    if kind.variant == "repeated" {
      let rule = kind.payload
      for occurrence in occurrences(rule.start, rule.freq, rule.times, window) {
        let at = occurrence.at
        entries.push((_entry.new)(label: task.label, interval: (_range.new)(
          start: at,
          end: at,
        )))
      }
    } else {
      let state = kind.payload.status
      let data = state.payload
      let start = if state.variant in ("done", "failed", "cancelled") { data.closed } else if (
        state.variant == "restart"
      ) { data.opened } else if state.variant == "todo" { data.scheduled } else { data.started }
      let end = if state.variant in ("done", "failed", "cancelled", "restart") { start } else { data.deadline }
      let interval = (_range.new)(start: stamp(start), end: stamp(end))
      assert(interval.end >= interval.start, message: "task interval ends before it starts: " + repr(task.label))
      if overlaps(interval, window) {
        entries.push((_entry.new)(label: task.label, interval: interval))
      }
    }
  }
  entries.sorted(key: entry => entry.interval.start)
}

#let _calendar-weeks(m, tasks, week-start) = {
  assert(type(week-start) == int and week-start >= 1 and week-start <= 7,
    message: "calendar week-start must be an integer from 1 to 7")
  let day(t) = stamp(datetime(year: t.year(), month: t.month(), day: t.day()))
  let selected = month(m)
  let start = selected.start - duration(days: calc.rem(selected.start.weekday() - week-start + 7, 7))
  let end = selected.end + duration(days: calc.rem(week-start - selected.end.weekday() + 7, 7))
  let active = tasks.filter(task => task.kind.variant != "normal" or
    not (task.kind.payload.status.variant in ("done", "failed", "cancelled")))
  let entries = _entries(active, (_range.new)(start: start, end: end))
  let weeks = ()
  for index in range(int((end - start).days() / 7)) {
    let first = start + duration(days: index * 7)
    let last = first + duration(days: 6)
    let lanes = ()
    for entry in entries {
      let a = day(entry.interval.start)
      let b = day(entry.interval.end)
      if b < first or a > last { continue }
      let left = int((calc.max(a, first) - first).days())
      let right = int((calc.min(b, last) - first).days())
      let task = active.find(task => task.label == entry.label)
      let segment = (task: task, left: left, right: right,
        before: a < first, after: b > last, point: a == b)
      let lane = lanes.position(items => items.last().right < left)
      if lane == none { lanes.push((segment,)) } else { lanes.at(lane).push(segment) }
    }
    weeks.push((start: first, lanes: lanes))
  }
  weeks
}

// Deferred changes the deadline while retaining the preceding execution mode.
#let _timeline-history(task, today) = {
  let today = stamp(today)
  let states = task.kind.payload.history + (task.kind.payload.status,)
  let segments = ()
  let mode = "todo"
  let at = stamp(states.first().payload.opened)
  let opened = at
  let first-wip = none
  let deadline = none
  for state in states {
    let data = state.payload
    let next = stamp(if state.variant in ("todo", "restart") { data.opened }
      else if state.variant == "wip" { data.started }
      else if state.variant == "waiting" { data.suspended }
      else if state.variant == "deferred" { data.deferred }
      else { data.closed })
    assert(next >= at, message: "task history must be chronological: " + repr(task.label))
    if next > at { segments.push((start: at, end: next, mode: mode, projected: false)) }
    if state.variant != "deferred" { mode = state.variant }
    if state.variant == "wip" and first-wip == none { first-wip = next }
    if "deadline" in (data.fields)() { deadline = stamp(data.deadline) }
    at = next
  }
  let terminal = mode in ("done", "failed", "cancelled")
  assert(terminal or deadline != none,
    message: "timeline dependency not met for " + repr(task.label) + ": task history must supply a deadline")
  let start = if terminal or first-wip == none { opened } else { first-wip }
  let end = if terminal { at } else { calc.max(at, today, deadline) }
  if end > at { segments.push((start: at, end: end, mode: mode, projected: true)) }
  (segments: if first-wip == none and not terminal { () } else { segments },
    start: start, end: end, deadline: deadline,
    days: if terminal { (at - opened).days() }
      else if first-wip != none { (deadline - first-wip).days() } else { none })
}

#let _timeline-data(from, to, tasks) = {
  let window = (_range.new)(start: stamp(from), end: stamp(to))
  assert(window.end > window.start, message: "timeline to must be later than from")
  let today = stamp(datetime.today())
  let axis = scale(window)
  let rows = ()
  for task in tasks {
    if task.kind.variant == "summary" { continue }
    if task.kind.variant == "repeated" {
      let rule = task.kind.payload
      let points = occurrences(rule.start, rule.freq, rule.times, window).map(o => o.at)
      if points.len() > 0 { rows.push((task: task, points: points, history: none)) }
    } else {
      let history = _timeline-history(task, today)
      if overlaps((_range.new)(start: history.start, end: history.end), window) {
        rows.push((task: task, points: (), history: history))
      }
    }
  }
  (window: window, today: today, axis: axis, rows: rows)
}

// Current-state events; date selects the view, not a historical snapshot.
#let _agenda-data(date, tasks) = {
  let day(value) = datetime(year: value.year(), month: value.month(), day: value.day())
  let today = day(date)
  let tomorrow = today + duration(days: 1)
  let overdue = ()
  let daily = ((), ())
  let add(daily, task, state, at, deadline: false) = {
    let index = if day(at) == today { 0 } else if day(at) == tomorrow { 1 } else { return daily }
    daily.at(index).push((task: task, state: state, at: at, deadline: deadline))
    daily
  }
  for task in tasks {
    if task.kind.variant == "summary" { continue }
    if task.kind.variant == "repeated" {
      let rule = task.kind.payload
      let window = (_range.new)(start: stamp(today), end: stamp(tomorrow + duration(days: 1)))
      for occurrence in occurrences(rule.start, rule.freq, rule.times, window) {
        let at = if rule.start.hour() == none { day(occurrence.at) } else { occurrence.at }
        daily = add(daily, task, "repeated", at)
      }
      continue
    }
    let state = task.kind.payload.status.variant
    let data = task.kind.payload.status.payload
    let terminal = state in ("done", "failed", "cancelled")
    let at = if state == "todo" { data.scheduled }
      else if state == "restart" { data.opened }
      else if terminal { data.closed }
      else if state == "waiting" { data.suspended }
      else if state == "deferred" { data.deferred }
      else { data.started }
    daily = add(daily, task, state, at)
    if not terminal and state != "restart" {
      if day(data.deadline) < today {
        overdue.push((task: task, state: state, at: data.deadline,
          days: (today - day(data.deadline)).days()))
      } else { daily = add(daily, task, state, data.deadline, deadline: true) }
    }
  }
  (overdue: overdue.sorted(key: row => stamp(row.at)),
    daily: daily.map(rows => rows.sorted(key: row => (
      if row.deadline { 2 } else if row.at.hour() == none { 1 } else { 0 }, stamp(row.at),
    ))))
}

#let _weekdays(start) = range(7).map(i =>
  upper((start + duration(days: i)).display("[weekday repr:short]")))

#let _week-dates(start, month) = range(7).map(i => {
  let at = start + duration(days: i)
  (label: at.display("[day padding:zero]"), in-month: at.month() == month)
})

#let _agenda-cells(items, overdue) = {
  items.map(row => (
    if overdue { row.at.display("[month repr:short] [day padding:none]") }
    else if row.deadline { "Deadline" }
    else if row.at.hour() == none { "All day" }
    else { row.at.display("[hour repr:24 padding:zero]:[minute padding:zero]") },
    "[" + upper(row.state) + "]",
    row.task,
    if overdue { "+" + str(row.days) + "d" } else { "" },
  ))
}

#let _timeline-title(from, to) = {
  let format = "[month repr:long] [year]"
  let title = from.display(format)
  if from.year() == to.year() and from.month() == to.month() { title }
  else { title + " – " + to.display(format) }
}

#let _timeline-bars(history, window, today) = {
  let bars = ()
  for segment in history.segments {
    if segment.mode in ("done", "failed", "cancelled", "restart") { continue }
    let start = calc.max(segment.start, history.start, window.start)
    let end = calc.min(segment.end, window.end)
    if end <= start { continue }
    let cuts = if start < today and today < end { (start, today, end) } else { (start, end) }
    for i in range(cuts.len() - 1) {
      bars.push((
        start: cuts.at(i),
        end: cuts.at(i + 1),
        light: segment.mode == "todo" or (segment.projected and cuts.at(i) >= today),
        waiting: segment.mode == "waiting",
      ))
    }
  }
  bars
}
