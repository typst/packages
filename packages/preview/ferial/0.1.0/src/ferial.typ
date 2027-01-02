#let weekday-names = ("monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday")

#let check-int(value, name) = {
  assert(type(value) == int, message: "ferial: `" + name + "` must be a whole number, not " + repr(value))
}

// The calendar date, without a time of day.
#let to-date(value, name) = {
  assert(
    type(value) == datetime and value.year() != none,
    message: "ferial: `" + name + "` must be a datetime with a year, month and day, not " + repr(value),
  )
  datetime(year: value.year(), month: value.month(), day: value.day())
}

// A weekday as Typst counts them, Monday = 1 to Sunday = 7.
#let to-weekday(value) = {
  if type(value) == str {
    let at = weekday-names.position(n => n == lower(value))
    assert(at != none, message: "ferial: no weekday \"" + value + "\"; write it in English, such as \"monday\"")
    at + 1
  } else {
    assert(type(value) == int and 1 <= value and value <= 7, message: "ferial: a weekday is a name or a number from 1 (Monday) to 7 (Sunday), not " + repr(value))
    value
  }
}

// Whole days from one date to another.
#let days-from(a, b) = int(calc.round((b - a).days()))

#let first-date = datetime(year: -9999, month: 1, day: 1)
#let last-date = datetime(year: 9999, month: 12, day: 31)

#let plus-days(date, n) = {
  // Typst itself crashes past these dates, so stop first with a message.
  assert(
    days-from(date, first-date) <= n and n <= days-from(date, last-date),
    message: "ferial: the result is outside the years -9999 to 9999",
  )
  date + duration(days: n)
}

#let days-in-month(year, month) = {
  if month == 2 {
    if calc.rem(year, 4) == 0 and (calc.rem(year, 100) != 0 or calc.rem(year, 400) == 0) { 29 } else { 28 }
  } else if month in (4, 6, 9, 11) { 30 } else { 31 }
}

#let plus-months(date, n, strict: false) = {
  let total = date.year() * 12 + date.month() - 1 + n
  let year = calc.div-euclid(total, 12)
  let month = calc.rem-euclid(total, 12) + 1
  assert(-9999 <= year and year <= 9999, message: "ferial: the result is outside the years -9999 to 9999")
  let last = days-in-month(year, month)
  assert(
    not strict or date.day() <= last,
    message: "ferial: month " + str(month) + " of " + str(year) + " has no day " + str(date.day()),
  )
  datetime(year: year, month: month, day: calc.min(date.day(), last))
}

/// Moves a date by years, months, weeks and days; negative numbers go back.
///
/// Years and months are added first. If the month reached has no such day, the
/// result is its last day: January 31 plus one month is February 28 or 29.
/// Weeks and days are added after that.
///
/// - strict (bool): Stop with an error instead of using the last day.
#let shift-date(date, years: 0, months: 0, weeks: 0, days: 0, strict: false) = {
  let date = to-date(date, "date")
  check-int(years, "years")
  check-int(months, "months")
  check-int(weeks, "weeks")
  check-int(days, "days")
  plus-days(plus-months(date, years * 12 + months, strict: strict), weeks * 7 + days)
}

/// The time from one date to another in whole years, months and days.
///
/// Returns a dictionary with `years`, `months` and `days` such that
/// `shift-date(start, ..difference)` is `end`. All three are zero or negative
/// if `end` is before `start`.
#let date-difference(start, end) = {
  let start = to-date(start, "start")
  let end = to-date(end, "end")
  let sign = if end < start { -1 } else { 1 }
  let months = sign * ((end.year() - start.year()) * 12 + end.month() - start.month())
  let reached = plus-months(start, sign * months)
  if (sign == 1 and reached > end) or (sign == -1 and reached < end) {
    months -= 1
    reached = plus-months(start, sign * months)
  }
  (
    years: sign * calc.quo(months, 12),
    months: sign * calc.rem(months, 12),
    days: days-from(reached, end),
  )
}

/// The nth given weekday of a month, such as the third Monday.
///
/// - weekday (str, int): Such as `"monday"`, or 1 (Monday) to 7 (Sunday).
/// - n (int): From 1 to 5. It is an error if the month has no fifth one.
#let nth-weekday(year, month, weekday, n) = {
  check-int(n, "n")
  assert(1 <= n and n <= 5, message: "ferial: `n` must be from 1 to 5, not " + str(n))
  let first = datetime(year: year, month: month, day: 1)
  let day = 1 + calc.rem-euclid(to-weekday(weekday) - first.weekday(), 7) + (n - 1) * 7
  assert(
    day <= days-in-month(year, month),
    message: "ferial: month " + str(month) + " of " + str(year) + " has only four of that weekday",
  )
  datetime(year: year, month: month, day: day)
}

/// The last given weekday of a month, such as the last Monday.
#let last-weekday(year, month, weekday) = {
  let last = datetime(year: year, month: month, day: days-in-month(year, month))
  last - duration(days: calc.rem-euclid(last.weekday() - to-weekday(weekday), 7))
}

// The weekend as an array of weekday numbers.
#let to-weekend(weekend) = {
  assert(type(weekend) == array, message: "ferial: `weekend` must be an array of weekdays, such as (\"friday\", \"saturday\")")
  let days = weekend.map(to-weekday).dedup()
  assert(days.len() < 7, message: "ferial: `weekend` leaves no workday")
  days
}

// The holidays that matter between two dates, which may be in any order. A
// function is also asked for the years on either side, because a holiday can be
// observed in the year before or after its own.
#let holidays-within(holidays, a, b) = {
  let (from, to) = if a <= b { (a, b) } else { (b, a) }
  let dates = if type(holidays) == function {
    range(from.year() - 1, to.year() + 2).map(y => {
      let dates = holidays(y)
      assert(type(dates) == array, message: "ferial: the `holidays` function must return an array of dates")
      dates
    }).flatten()
  } else {
    assert(type(holidays) == array, message: "ferial: `holidays` must be an array of dates or a function of the year")
    holidays
  }
  dates.map(d => to-date(d, "holidays")).filter(d => from <= d and d <= to).dedup()
}

/// Whether a date is neither on the weekend nor a holiday.
///
/// - weekend (array): The days off in every week.
/// - holidays (array, function): Dates, or a function from a year to dates.
#let is-workday(date, weekend: ("saturday", "sunday"), holidays: ()) = {
  let date = to-date(date, "date")
  date.weekday() not in to-weekend(weekend) and holidays-within(holidays, date, date).len() == 0
}

// Workdays after `a`, up to and including `b`, for a <= b.
#let workdays-after(a, b, weekend, holidays) = {
  let total = days-from(a, b)
  let count = calc.quo(total, 7) * (7 - weekend.len())
  for i in range(calc.rem(total, 7)) {
    if calc.rem(a.weekday() + i, 7) + 1 not in weekend { count += 1 }
  }
  count - holidays.filter(d => a < d and d <= b and d.weekday() not in weekend).len()
}

/// Counts the workdays from one date to another.
///
/// `start` is not counted and `end` is, so the day after a Monday is 1 workday
/// away. The count is negative if `end` is before `start`.
///
/// - count-start (bool): Also count `start`, if it is a workday.
#let count-workdays(start, end, weekend: ("saturday", "sunday"), holidays: (), count-start: false) = {
  let start = to-date(start, "start")
  let end = to-date(end, "end")
  let weekend = to-weekend(weekend)
  let holidays = holidays-within(holidays, start, end)
  let open(d) = if d.weekday() not in weekend and d not in holidays { 1 } else { 0 }
  if start <= end {
    workdays-after(start, end, weekend, holidays) + if count-start { open(start) } else { 0 }
  } else {
    // Going back, the days run from `end` to the day before `start`.
    -(workdays-after(end, start, weekend, holidays) - open(start) + open(end)) - if count-start { open(start) } else { 0 }
  }
}

/// The date a number of workdays after another, or before it if negative.
///
/// `start` is not counted: one workday after a Friday is the Monday. Zero
/// returns `start`, even if it is not a workday.
#let add-workdays(start, n, weekend: ("saturday", "sunday"), holidays: ()) = {
  let date = to-date(start, "start")
  check-int(n, "n")
  let weekend = to-weekend(weekend)
  let sign = if n < 0 { -1 } else { 1 }
  let left = calc.abs(n)
  while left > 0 {
    // Jump as many whole weeks as leave at least one workday to go, then walk
    // day by day, so that the last step always lands on a workday.
    let weeks = calc.quo(left - 1, 7 - weekend.len())
    let next = plus-days(date, sign * calc.max(weeks * 7, 1))
    left -= calc.abs(count-workdays(date, next, weekend: weekend, holidays: holidays))
    date = next
  }
  date
}
