#import "ferial.typ": check-int, nth-weekday, last-weekday

/// The days on which US federal holidays are observed in a calendar year, for
/// offices that work Monday to Friday.
///
/// The holidays are those of 5 U.S.C. 6103(a). One on a Saturday is observed on
/// the Friday before (5 U.S.C. 6103(b)), one on a Sunday on the Monday after
/// (Executive Order 11582, section 3(a)). When January 1 is a Saturday, its
/// observance on December 31 belongs to the year before.
#let us-federal-holidays(year) = {
  check-int(year, "year")
  // Before 1978, Veterans Day and others followed different rules.
  assert(
    1978 <= year and year < 9999,
    message: "ferial: `us-federal-holidays` starts in 1978, and counting workdays needs the year before as well, so use dates from 1979 on",
  )
  let observed(year, month, day) = {
    let date = datetime(year: year, month: month, day: day)
    let move = if date.weekday() == 6 { -1 } else if date.weekday() == 7 { 1 } else { 0 }
    date + duration(days: move)
  }
  (
    observed(year, 1, 1), // New Year's Day
    if year >= 1986 { nth-weekday(year, 1, "monday", 3) }, // Birthday of Martin Luther King, Jr.
    nth-weekday(year, 2, "monday", 3), // Washington's Birthday
    last-weekday(year, 5, "monday"), // Memorial Day
    if year >= 2021 { observed(year, 6, 19) }, // Juneteenth National Independence Day
    observed(year, 7, 4), // Independence Day
    nth-weekday(year, 9, "monday", 1), // Labor Day
    nth-weekday(year, 10, "monday", 2), // Columbus Day
    observed(year, 11, 11), // Veterans Day
    nth-weekday(year, 11, "thursday", 4), // Thanksgiving Day
    observed(year, 12, 25), // Christmas Day
    observed(year + 1, 1, 1), // next New Year's Day, if observed on December 31
  ).filter(date => date != none and date.year() == year)
}
