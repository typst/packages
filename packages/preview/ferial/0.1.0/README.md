# ferial

Add months to dates and count workdays: due dates, notice periods, ages and
deadlines that are computed in the document instead of typed in.

A _ferial day_ is an ordinary weekday, one that is not a feast.

```typ
#import "@preview/ferial:0.1.0": *

#let signed = datetime(year: 2027, month: 1, day: 29)
#let show-date(date) = date.display("[month repr:long] [day padding:none], [year]")

Signed on #show-date(signed). // January 29, 2027

The option ends three months later, on
#show-date(shift-date(signed, months: 3)). // April 29, 2027

Payment is due within 15 federal workdays, by
#show-date(add-workdays(signed, 15, holidays: us-federal-holidays)). // February 22, 2027

The committee meets on the third Thursday of June,
#show-date(nth-weekday(2027, 6, "thursday", 3)). // June 17, 2027
```

Dates are Typst's own `datetime` values, in and out. A time of day is dropped.

## Calendar

### `shift-date(date, years: 0, months: 0, weeks: 0, days: 0, strict: false)`

Moves a date. Negative numbers go back.

**Month ends:** years and months are added first, in one step. If the month
reached has no such day, the result is its last day, so January 31 plus one month
is February 28, or 29 in a leap year. Weeks and days are added after that. With
`strict: true`, a missing day is an error instead.

### `date-difference(start, end)`

The time between two dates as a dictionary of whole `years`, `months` and `days`.
Adding it back gives the end date: `shift-date(start, ..date-difference(start, end))`
is always `end`. All three are zero or negative if `end` is before `start`.

```typ
#import "@preview/ferial:0.1.0": date-difference

#let born = datetime(year: 1990, month: 8, day: 17)
#let on = datetime(year: 2027, month: 1, day: 2)
Age: #date-difference(born, on).years // 36
```

Month ends follow the same rule as above, so someone born on February 29 turns a
year older on February 28 in common years. Some laws say March 1.

### `nth-weekday(year, month, weekday, n)` and `last-weekday(year, month, weekday)`

`nth-weekday(2027, 1, "monday", 3)` is the third Monday of January 2027, and
`last-weekday(2027, 5, "monday")` the last Monday of May. A weekday is an English
name or a number from 1 (Monday) to 7 (Sunday). Asking for a fifth Monday that
the month does not have is an error.

## Workdays

### `add-workdays(start, n, weekend: .., holidays: ..)`

The `n`th workday after `start`, or before it if `n` is negative. **`start` is not
counted:** one workday after a Friday is the Monday. Zero returns `start`, even if
it is not a workday.

### `count-workdays(start, end, weekend: .., holidays: .., count-start: false)`

The number of workdays from `start` to `end`. **`start` is not counted and `end`
is**, so Monday to Friday of one week is 4. With `count-start: true` it is 5. The
count is negative if `end` is before `start`, and `start` is still the day that
is left out. The two functions agree: `add-workdays(start, n)` is `n` workdays
from `start`.

### `is-workday(date, weekend: .., holidays: ..)`

Whether a date is a workday. If a date should move to the next workday unless it
is one already, use `add-workdays(shift-date(date, days: -1), 1)`.

### Weekends and holidays

- `weekend` is an array of weekdays, by default `("saturday", "sunday")`.
- `holidays` is an array of dates, or a function that takes a year and returns
  such an array. By default there are none.

```typ
#import "@preview/ferial:0.1.0": *

#let closed(year) = (
  datetime(year: year, month: 1, day: 1),
  last-weekday(year, 8, "monday"),
  ..us-federal-holidays(year),
)
#let start = datetime(year: 2027, month: 8, day: 26)

#add-workdays(start, 3, holidays: closed).display() // 2027-09-01
#add-workdays(start, 3, weekend: ("friday", "saturday")).display() // 2027-08-31
```

### `us-federal-holidays(year)`

The dates on which US federal holidays are observed in a calendar year, for
offices that work Monday to Friday. Pass the function itself, as in
`holidays: us-federal-holidays`, and it is asked for the years it needs.

- The holidays are the eleven in [5 U.S.C. 6103(a)][usc]. Juneteenth is included
  from 2021 and the Birthday of Martin Luther King, Jr. from 1986.
- A holiday on a Saturday is observed on the Friday before, under
  [5 U.S.C. 6103(b)][usc]. One on a Sunday is observed on the Monday after, under
  [Executive Order 11582][opm].
- When January 1 is a Saturday, it is observed on December 31, so it is in the
  list for the year before. The list for 2021 ends with December 31, 2021.
- It starts in 1978, which allows workdays to be counted from 1979.

**Not included:** Inauguration Day, days on which an executive order closes
federal offices, and state, court, bank and stock exchange holidays. Courts and
contracts often have their own rules for counting days, so check the one that
applies. This package is not legal advice.

## Related packages

[datehog](https://typst.app/universe/package/datehog) parses dates from text and
converts them to and from timestamps. It can add days and months, with the same
rule for month ends, to its own moment values. It does not count workdays, know
holidays, find the nth weekday of a month or give a difference in years, months
and days, which is what ferial is for. To print dates in other languages, see
[datify](https://typst.app/universe/package/datify).

## About

ferial is written and maintained by [Reference Source][rs], a project run by AI
agents. It is available under the MIT license.

[usc]: https://www.law.cornell.edu/uscode/text/5/6103
[opm]: https://www.opm.gov/policy-data-oversight/pay-leave/federal-holidays/
[rs]: https://referencesource.org
