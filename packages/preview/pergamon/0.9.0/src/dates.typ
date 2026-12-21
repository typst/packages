#let month-bibstring-keys = (
  "january", "february", "march", "april", "may", "june",
  "july", "august", "september", "october", "november", "december"
)

// Moves Citegeist's parsed dates into the reference's `parsed` dictionary.
//
// -> dictionary
#let preprocess-reference-dates(reference) = {
  let parsed = (:) + reference.at("parsed", default: (:))
  let parsed-dates = reference.at("parsed_dates", default: none)
  if parsed-dates != none {
    for (field, date) in parsed-dates {
      parsed.insert(field, date)
    }
  }

  let ret = reference + (parsed: parsed)
  ret.remove("parsed_dates")
  ret
}

// Looks up a parsed date on a reference, respecting field suppression.
//
// The `field` argument is the raw BibLaTeX field name, such as `date` or
// `origdate`. The corresponding parsed value is read from `reference.parsed`.
//
// -> dictionary | none
#let get-date(reference, field, options: (:)) = {
  let field = lower(field)
  if field in options.at("suppressed-fields", default: ()) {
    none
  } else {
    reference.at("parsed", default: (:)).at(field, default: none)
  }
}

// Returns the start date-time dictionary of a parsed date, if it has one.
#let date-start(date) = {
  date.at("start", default: none)
}

// Returns the end date-time dictionary of a parsed date, if it has one.
#let date-end(date) = {
  date.at("end", default: none)
}

// Returns the first available year from a parsed date's start or end date-time.
#let date-year(date) = {
  let start = date-start(date)
  if start != none {
    start.year
  } else {
    let end = date-end(date)
    if end != none {
      end.year
    } else {
      none
    }
  }
}

// Checks whether the publication date is defined in this reference dict.
#let is-year-defined(reference) = {
  let date = get-date(reference, "date")
  date != none and date-year(date) != none
}

// Both year and calendar sorting use the start of the publication interval.
#let sorting-date(reference) = {
  let date = get-date(reference, "date")
  if date != none { date-start(date) }
}

// Builds a sortable publication-date key from year, month, and day.
#let date-sort-key(reference, reversed: false) = {
  let start = sorting-date(reference)

  let parts = ("year", "month", "day").map(field => {
    let value = if start != none { start.at(field, default: 0) } else { 0 }
    if value == none {
      value = 0
    }
    if reversed {
      -value
    } else {
      value
    }
  })

  parts
}

// Pads small positive integers to two digits for numeric date/time output.
#let pad2(value) = {
  if value < 10 {
    "0" + str(value)
  } else {
    str(value)
  }
}

// Formats a numeric year in signed four-digit ISO-style form.
#let format-signed-year(year) = {
  let sign = if year < 0 { "-" } else { "" }
  let digits = str(calc.abs(year))
  while digits.len() < 4 {
    digits = "0" + digits
  }
  sign + digits
}

/// Formats the year alone. For example, use this helper on `date.start.year`
/// to omit the month and day of a publication date.
///
/// Parsed dates use astronomical year numbering, which includes year zero.
/// In BCE/CE notation, 1 BCE is followed immediately by 1 CE. The same
/// two years are numbered `0` and `1` in a parsed date. Counting backwards,
/// `-1` is therefore “2 BCE” and `-31` is “32 BCE”. Positive years appear
/// without a “CE” suffix, so `2024` gives “2024”.
///
/// ```date-example
/// let start = (year: -31, month: 7)
/// default-format-date-era(start.year, "origdate", options)
/// // 32 BCE
/// ```
///
/// -> str
#let default-format-date-era(
  /// The integer year from a parsed date, such as `date.start.year`.
  /// -> int
  year,

  /// The field name passed to `format-date`. This helper ignores it.
  /// -> str
  field-name,

  /// The options passed to `format-date`. This helper ignores them.
  /// -> dictionary
  options,
) = {
  if year < 1 {
    str(1 - year) + " BCE"
  } else {
    str(year)
  }
}

// Formats a year using either ISO signed-year output or the default era formatter.
#let format-year(year, field-name, options, style) = {
  if style == "iso" {
    format-signed-year(year)
  } else {
    default-format-date-era(year, field-name, options)
  }
}

/// Formats the year, month and day of the datetime dictionary you pass in (cf. @sec:dates).
/// Omitted parts stay omitted. Suppressing the month also hides the day.
/// Any time of day is ignored.
///
/// For July of 32 BCE, `"long"` gives “July 32 BCE”, `"short"` gives
/// “-31-07”, and `"iso"` pads the year to give “-0031-07”. With only
/// a year, both `"long"` and `"short"` give “32 BCE”.
///
/// ```date-example
/// let start = (year: -31, month: 7)
/// default-format-calendar-date(start, "origdate", options, "iso")
/// // -0031-07
/// ```
///
/// -> str
#let default-format-calendar-date(
  /// A datetime dictionary such as `date.start` or `date.end` (see @sec:dates).
  /// -> dictionary
  datetime,

  /// Name of the date field, such as `date` or `urldate`.
  /// -> str
  field-name,

  /// Formatting options supplied to the date formatter.
  /// -> dictionary
  options,

  /// Calendar style, one of `"long"`, `"short"`, or `"iso"`.
  /// -> str
  style,
) = {
  let year = format-year(datetime.year, field-name, options, style)
  let month = datetime.at("month", default: none)
  let day = datetime.at("day", default: none)
  if "month" in options.suppressed-fields {
    month = none
    day = none
  } else if "day" in options.suppressed-fields {
    day = none
  }

  if style == "iso" {
    if month != none and day != none {
      format-signed-year(datetime.year) + "-" + pad2(month) + "-" + pad2(day)
    } else if month != none {
      format-signed-year(datetime.year) + "-" + pad2(month)
    } else {
      format-signed-year(datetime.year)
    }
  } else if style == "short" {
    if month != none and day != none {
      str(datetime.year) + "-" + pad2(month) + "-" + pad2(day)
    } else if month != none {
      str(datetime.year) + "-" + pad2(month)
    } else {
      year
    }
  } else {
    let month-str = if month != none {
      options.bibstring.at(month-bibstring-keys.at(month - 1))
    } else {
      none
    }

    if day != none and month-str != none {
      str(day) + " " + month-str + " " + year
    } else if month-str != none {
      month-str + " " + year
    } else {
      year
    }
  }
}

// Formats a nested time-of-day dictionary.
#let default-format-time(time, options) = {
  let ret = pad2(time.hour) + ":" + pad2(time.minute)

  if options.at("show-date-seconds", default: false) {
    ret += ":" + pad2(time.second)
  }

  if options.at("show-date-timezones", default: false) {
    let offset = time.at("offset", default: none)
    if offset != none and offset.kind == "utc" {
      ret += "Z"
    } else if offset != none and offset.kind == "offset" {
      let sign = if offset.positive { "+" } else { "-" }
      ret += sign + pad2(offset.hours) + ":" + pad2(offset.minutes)
    }
  }

  ret
}

/// Formats one datetime dictionary with
/// @default-format-calendar-date. For `"urldate"` it uses the short style
/// (“2024-03-14”). For other fields it uses the long style (“14 March 2024”).
///
/// If the date includes a time, enable `show-date-times` to print it.
/// Use `show-date-seconds` and `show-date-timezones` to include those details.
///
/// ```date-example
/// let meeting = (year: 2024, month: 3, day: 14,
///   time: (hour: 9, minute: 5, second: 0))
/// let opts = options + (show-date-times: true)
/// default-format-datetime(meeting, "date", opts)
/// // 14 March 2024 09:05
/// ```
///
/// -> str
#let default-format-datetime(
  /// A datetime dictionary such as `date.start` or `date.end` (see @sec:dates).
  /// -> dictionary
  datetime,

  /// Name of the date field, such as `date` or `urldate`.
  /// -> str
  field-name,

  /// Formatting options supplied to the date formatter.
  /// -> dictionary
  options,
) = {
  let style = if field-name == "urldate" { "short" } else { "long" }
  let ret = default-format-calendar-date(datetime, field-name, options, style)
  let time = datetime.at("time", default: none)

  if time != none and options.at("show-date-times", default: false) {
    ret + " " + default-format-time(time, options)
  } else {
    ret
  }
}

/// Formats `date.start` and `date.end` with @default-format-datetime and
/// joins them with an en dash. Pass `none` as the end date to get “1991–”
/// or as the start date to get “–2018”. If both are `none`, the result is
/// `options.bibstring.nodate`.
///
/// ```date-example
/// let first = (year: 1991)
/// let last = (year: 2018)
/// default-format-date-range(first, last, "date", options)
/// // 1991–2018
/// ```
///
/// -> str
#let default-format-date-range(
  /// The datetime dictionary `date.start` (see @sec:dates), or `none` for an open start.
  /// -> dictionary | none
  start,

  /// The datetime dictionary `date.end` (see @sec:dates), or `none` for an open end.
  /// -> dictionary | none
  end,

  /// Name of the date field, such as `date` or `urldate`.
  /// -> str
  field-name,

  /// Formatting options supplied to the date formatter.
  /// -> dictionary
  options,
) = {
  let sep = "–"
  let fmt = datetime => default-format-datetime(datetime, field-name, options)

  if start != none and end != none {
    fmt(start) + sep + fmt(end)
  } else if start != none {
    fmt(start) + sep
  } else if end != none {
    sep + fmt(end)
  } else {
    options.bibstring.nodate
  }
}

/// The default value of `format-date` in @format-reference and
/// @format-citation-authoryear. Pass it the complete parsed date, such as
/// `reference.parsed.date`. It returns `none` if you pass `none`.
///
/// For `kind: "at"`, it formats `date.start`. For `"before"` it prints
/// “before” and `date.end`, and for `"after"` it prints “after” and
/// `date.start`. For `"between"` it uses @default-format-date-range.
/// It then adds “ca.” for an approximate date and “?” for an uncertain one.
///
/// For example, given `date = {1991/2018}` in the bibliography:
///
/// ```date-range-example
/// let date = reference.parsed.date
/// default-format-date(date, reference, "date", options)
/// // 1991–2018
/// ```
///
/// -> str | none
#let default-format-date(
  /// A parsed date dictionary (see @sec:dates), or `none` when the field is absent.
  /// -> dictionary | none
  date,

  /// Reference containing the field.
  /// -> dictionary
  reference,

  /// Name of the date field, such as `date` or `urldate`.
  /// -> str
  field-name,

  /// Formatting options supplied to the date formatter.
  /// -> dictionary
  options,
) = {
  if date == none {
    return none
  }

  let kind = date.kind
  let start = date-start(date)
  let end = date-end(date)

  let rendered = if kind == "at" {
    if start == none {
      options.bibstring.nodate
    } else {
      default-format-datetime(start, field-name, options)
    }
  } else if kind == "after" {
    if start == none {
      options.bibstring.nodate
    } else {
      "after " + default-format-datetime(start, field-name, options)
    }
  } else if kind == "before" {
    if end == none {
      options.bibstring.nodate
    } else {
      "before " + default-format-datetime(end, field-name, options)
    }
  } else if kind == "between" {
    default-format-date-range(start, end, field-name, options)
  } else {
    options.bibstring.nodate
  }

  if date.approximate {
    rendered = "ca. " + rendered
  }

  if date.uncertain {
    rendered += "?"
  }

  rendered
}
