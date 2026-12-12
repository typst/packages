// Lithuanian name days (vardadieniai). Data: https://dovanasuvardu.lt/vardadieniai/ (CC BY-SA 4.0), code: MIT.
#let calendar = json("vardadieniai.json")

#let _key(month, day) = {
  let p(n) = if n < 10 { "0" + str(n) } else { str(n) }
  p(month) + "-" + p(day)
}

/// Names celebrated on the given month (1-12) and day.
/// -> array
#let names-on(month, day) = calendar.at(_key(month, day), default: ())

/// Names celebrated on a `datetime` (today by default).
/// -> array
#let names-on-date(date: datetime.today()) = names-on(date.month(), date.day())

/// Days ("MM-DD") on which the name is celebrated.
/// -> array
#let days-for(name) = calendar.keys().filter(k => name in calendar.at(k))

/// The names of a day joined with commas, e.g. for a letter or a calendar.
/// -> str
#let names-text(month, day, sep: ", ") = names-on(month, day).join(sep)
