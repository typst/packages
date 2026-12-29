///! Date formatting.
///!
///! A date is opaque content: there is no decimal point to line up on, so a date
///! column follows the column alignment like any other text.
///!
///! ISO-8601 strings are accepted because that is how dates arrive from a file,
///! and they are parsed by pre-check rather than attempted: Typst has no `try`,
///! so `datetime` is only ever constructed from parts already known to be whole
///! numbers in range.

#import "../utils/errors.typ": check-type, fail, fail-type
#import "number.typ": format-directive

// Date, optional time, optional seconds, optional UTC marker or offset. The date
// and the time may be joined by a T or by a space, which is what SQL and
// spreadsheet exports write. The offset is captured to check its range only.
#let _ISO = regex("^(\d{4})-(\d{2})-(\d{2})(?:[T ](\d{2}):(\d{2})(?::(\d{2}))?(?:\.\d+)?(?:Z|[+-](\d{2})(?::?(\d{2}))?)?)?$")

// Days in each month, so a date that does not exist is refused rather than
// handed to `datetime`, which panics on one and cannot be caught.
#let _days(year, month) = {
  let lengths = (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)
  if month != 2 { return lengths.at(month - 1) }
  if calc.rem(year, 400) == 0 or (calc.rem(year, 4) == 0 and calc.rem(year, 100) != 0) { 29 } else { 28 }
}

#let _parse(value) = {
  let found = value.match(_ISO)
  if found == none { return none }

  let part(index) = {
    let text = found.captures.at(index)
    if text == none { 0 } else { int(text) }
  }
  let (year, month, day) = (part(0), part(1), part(2))
  let (hour, minute, second) = (part(3), part(4), part(5))

  if month < 1 or month > 12 { return none }
  if day < 1 or day > _days(year, month) { return none }
  if hour > 23 or minute > 59 or second > 59 { return none }
  if part(6) > 23 or part(7) > 59 { return none }

  datetime(year: year, month: month, day: day, hour: hour, minute: minute, second: second)
}

#let to-datetime(value) = {
  if type(value) == datetime { return value }
  if type(value) == str { return _parse(value) }
  none
}

#let _ISO-DATE = "[year]-[month]-[day]"
#let _ISO-TIME = "[hour]:[minute]:[second]"

// The ISO 8601 pattern for the parts that a datetime holds. A datetime with a
// date only, or a time only, cannot display the other part.
#let iso-pattern(moment) = {
  let patterns = ()
  if moment.year() != none { patterns.push(_ISO-DATE) }
  if moment.hour() != none { patterns.push(_ISO-TIME) }
  patterns.join(" ")
}

// The pattern that `auto` stands for: the date of a value that has one, and the
// time of a value that holds a time only.
#let _default-pattern(moment) = if moment.year() == none { _ISO-TIME } else { _ISO-DATE }

// `pattern` is Typst's own, so anything `datetime.display` accepts works here.
// An invalid pattern is reported by Typst rather than pre-checked: its grammar
// is Typst's to define, and duplicating it here would drift.
#let format-date(columns, rows: auto, pattern: auto) = {
  check-type(
    "format-date",
    "pattern",
    pattern,
    (str, symbol, auto),
    "a string, a symbol or auto",
    hint: "Write \"[day]/[month]/[year]\".",
  )
  format-directive(
    columns,
    rows: rows,
    scope: "format-date",
    value => {
      if type(value) != datetime and type(value) != str {
        fail-type(
          "format-date",
          "value",
          value,
          "a datetime or an ISO-8601 string",
          hint: "Write \"2026-08-26\" in the data, or datetime(year: 2026, month: 8, day: 26).",
        )
      }
      let moment = to-datetime(value)
      if moment == none {
        fail(
          "format-date",
          "value is not a date",
          value: value,
          hint: "Give a datetime, or a string such as 2026-08-14 or 2026-08-14T09:30:00.",
        )
      }
      [#moment.display(if pattern == auto { _default-pattern(moment) } else { pattern })]
    },
  )
}
