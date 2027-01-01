#import "util.typ": _match
#import "record.typ": record

// Half-open selection interval [start, end).
#let _range = record(
  start: datetime,
  end: datetime,
)

// Normalize date-only values and full datetimes to a shared time basis.
#let stamp(value) = {
  assert(_match(datetime, value) and value.year() != none, message: "stamp only padding time")
  datetime(
    year: value.year(),
    month: value.month(),
    day: value.day(),
    hour: if value.hour() == none { 0 } else { value.hour() },
    minute: if value.minute() == none { 0 } else { value.minute() },
    second: if value.second() == none { 0 } else { value.second() },
  )
}

#let overlaps(interval, window) = {
  if interval.start == interval.end {
    interval.start >= window.start and interval.start < window.end
  } else {
    interval.start < window.end and interval.end >= window.start
  }
}

#let month(month) = {
  let month = stamp(month)
  let start = datetime(year: month.year(), month: month.month(), day: 1, hour: 0, minute: 0, second: 0)
  let end = if month.month() == 12 {
    datetime(year: month.year() + 1, month: 1, day: 1, hour: 0, minute: 0, second: 0)
  } else {
    datetime(year: month.year(), month: month.month() + 1, day: 1, hour: 0, minute: 0, second: 0)
  }
  (_range.new)(start: start, end: end)
}

#let _occurrence = record(index: int, at: datetime)

#let occurrences(start, freq, times, window) = {
  assert(freq > 0 and times >= 0, message: "repeat freq must be positive and times nonnegative")
  let start = stamp(start)
  let step = duration(days: freq)
  let first = calc.max(0, calc.ceil((window.start - start) / step))
  let stop = calc.max(first, calc.ceil((window.end - start) / step))
  if times != 0 { stop = calc.min(stop, times) }
  range(first, calc.max(first, stop)).map(index => (_occurrence.new)(index: index, at: start + index * step))
}

#let _tick = record(pos: float, label: str)
#let _axis = record(ticks: array, labels: array, format: str, short-format: str, block-format: str)

// Build a time axis for a half-open window [start, end). Ticks sit on natural
// boundaries (midnight, whole hours, or quarter hours) so their positions map
// linearly to real elapsed time, never to an even fraction of the window.
#let scale(window) = {
  let start = window.start
  let end = window.end
  let length = end - start
  let hours = length.hours()
  let same-day = start.day() == end.day() and start.month() == end.month() and start.year() == end.year()
  let same-month = start.month() == end.month() and start.year() == end.year()
  let same-year = start.year() == end.year()

  // Step size, label formats, and boundary alignment selected by span.
  let step
  let short-format
  let block-format
  let format
  let align
  if hours >= 48 {
    step = duration(days: 1)
    short-format = "[day padding:zero]"
    block-format = if same-month { "[day padding:zero]" } else { "[month padding:zero]-[day padding:zero]" }
    format = if same-year { "[month padding:zero]-[day padding:zero]" } else { "[year]-[month padding:zero]-[day padding:zero]" }
    align = t => {
      let base = datetime(year: t.year(), month: t.month(), day: t.day(), hour: 0, minute: 0, second: 0)
      if t == base { base } else { base + duration(days: 1) }
    }
  } else if hours >= 2 {
    step = duration(hours: 1)
    short-format = "[hour repr:24]"
    block-format = "[hour repr:24]:[minute padding:zero]"
    format = if same-day {
      "[hour repr:24]:[minute padding:zero]"
    } else { "[month padding:zero]-[day padding:zero] [hour repr:24]:[minute padding:zero]" }
    align = t => {
      let base = datetime(year: t.year(), month: t.month(), day: t.day(), hour: t.hour(), minute: 0, second: 0)
      if t == base { base } else { base + duration(hours: 1) }
    }
  } else {
    step = duration(minutes: 15)
    short-format = "[hour repr:24]:[minute padding:zero]"
    block-format = "[hour repr:24]:[minute padding:zero]"
    format = "[hour repr:24]:[minute padding:zero]"
    align = t => {
      let minute = t.minute() - calc.rem(t.minute(), 15)
      let base = datetime(year: t.year(), month: t.month(), day: t.day(), hour: t.hour(), minute: minute, second: 0)
      if t == base { base } else { base + duration(minutes: 15) }
    }
  }

  let ticks = ()
  let labels = ()
  let at = align(start)
  while at <= end {
    let pos = (at - start) / length
    ticks.push(pos)
    if at > start and at < end {
      labels.push((_tick.new)(pos: pos, label: at.display(short-format)))
    }
    at += step
  }
  (_axis.new)(ticks: ticks, labels: labels, format: format, short-format: short-format, block-format: block-format)
}
