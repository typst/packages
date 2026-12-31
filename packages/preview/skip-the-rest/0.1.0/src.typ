// The data is one dated file. Prices were read in December 2026 and stay as they were that day.
#let rows = csv("team-costs-2026-12.csv", row-type: dictionary)
#let sizes = (1, 5, 10, 25, 50)
#let signs = (USD: "$", EUR: "€")
#let answers = (
  "free": "free",
  "by use": "price by use",
  "on request": "price on request",
  "not known": "no price found",
  "not sold": "no plan for this size",
)

/// The names in the data, as the other functions take them.
#let tool-names() = rows.map(row => row.tool).dedup()

#let number(value) = {
  let cents = calc.round(calc.abs(value) * 100)
  let whole = str(calc.quo(cents, 100))
  let parts = ()
  while whole.len() > 3 {
    parts.insert(0, whole.slice(whole.len() - 3))
    whole = whole.slice(0, whole.len() - 3)
  }
  parts.insert(0, whole)
  let rest = calc.rem(cents, 100)
  parts.join(",") + if rest != 0 { "." + if rest < 10 { "0" } + str(rest) }
}

#let money(amount, currency) = signs.at(currency, default: currency + " ") + number(amount)

#let head-count(people) = if people == 1 { "1 person" } else { str(people) + " people" }

/// What one tool costs a team for a month.
///
/// The data holds teams of 1, 5, 10, 25 and 50. For a size in between, the answer is that of the
/// next size up, and `people` in the answer says which one that is.
///
/// Returns a dictionary: `tool`, `people`, `answer`, `amount` (`none` where there is no sum),
/// `currency`, `plan`, `source`, `seen` and `says`, the answer in words.
#let cost(tool, people: 1) = {
  assert(type(people) == int and people >= 1, message: "people has to be a whole number from 1")
  assert(people <= sizes.last(), message: "the data holds teams of up to " + str(sizes.last()) + " people")
  let size = sizes.find(size => size >= people)
  let row = rows.find(row => lower(row.tool) == lower(tool) and int(row.people) == size)
  if row == none {
    let close = tool-names().filter(name => lower(name).contains(lower(tool)))
    panic(
      "there is no tool \"" + tool + "\" in the data",
      if close.len() > 0 { "did you mean " + close.join(" or ") + "?" } else { "tool-names() gives all names" },
    )
  }
  let amount = if row.answer in ("sum", "at most") { float(row.cost_a_month) } else if row.answer == "free" { 0.0 }
  let or-none(value) = if value != "" { value }
  (
    tool: row.tool,
    people: size,
    answer: row.answer,
    amount: amount,
    currency: or-none(row.currency),
    plan: or-none(row.plan),
    source: or-none(row.source_page),
    seen: or-none(row.source_seen_on),
    says: if row.answer in answers { answers.at(row.answer) } else {
      if row.answer == "at most" { "at most " } + money(amount, row.currency) + " a month"
    },
  )
}

#let source-link(source, seen) = {
  if source != none {
    let host = source.replace(regex("^https?://(www\\.)?"), "").split("/").first()
    link(source, host)
    if seen != none [, #seen]
  }
}

/// The answer in a sentence, with its source in a footnote.
#let cost-text(tool, people: 1) = {
  let found = cost(tool, people: people)
  [#found.says for #head-count(found.people)]
  if found.source != none {
    footnote[#found.tool#if found.plan != none [, plan #found.plan]: #link(found.source), seen on #found.seen.]
  }
}

/// A row of the user's own, brought to the shape of `cost`.
#let own-row(entry, people) = {
  assert("tool" in entry, message: "a row of your own needs a tool: the name")
  let amount = entry.at("amount", default: none)
  let currency = entry.at("currency", default: "USD")
  (
    tool: entry.tool,
    people: entry.at("people", default: people),
    answer: if amount == none { "not known" } else if amount == 0 { "free" } else { "sum" },
    amount: if amount != none { float(amount) },
    currency: currency,
    plan: entry.at("plan", default: none),
    source: entry.at("source", default: none),
    seen: entry.at("seen", default: none),
    says: if amount == none { "no price given" } else if amount == 0 { "free" } else { money(amount, currency) + " a month" },
  )
}

/// A table of what several tools cost, each with its source, and the sum of them.
///
/// - people: the size of the team, for each tool without a size of its own.
/// - total: whether the last row adds the sums up, one sum for each currency.
/// - credit: whether a line under the table names the data and its date.
/// - tools: names from the data, or dictionaries: `(tool: "Figma", people: 2)` for a name with a
///   size of its own, `(tool: "Our wiki", amount: 12)` for a row of your own, where `amount` is for
///   a month and `currency`, `plan`, `source` and `seen` are optional.
#let cost-table(people: 1, total: true, credit: true, ..tools) = {
  let entries = tools.pos()
  let found = entries.map(entry => {
    if type(entry) == str {
      cost(entry, people: people)
    } else if "amount" in entry {
      own-row(entry, people)
    } else {
      cost(entry.tool, people: entry.at("people", default: people))
    }
  })
  let sums = (:)
  for row in found.filter(row => row.amount != none and row.amount > 0) {
    sums.insert(row.currency, sums.at(row.currency, default: 0.0) + row.amount)
  }
  let open = found.filter(row => row.amount == none).len()
  let most = found.any(row => row.answer == "at most")

  table(
    columns: (auto, auto, auto, auto, 1fr),
    align: (left, right, right, left, left),
    stroke: none,
    inset: (x: 0.6em, y: 0.5em),
    table.hline(),
    table.header([*Tool*], [*People*], [*A month*], [*Plan*], [*Price seen at*]),
    table.hline(stroke: 0.5pt),
    ..found
      .map(row => (
        row.tool,
        str(row.people),
        row.says.replace(" a month", ""),
        if row.plan != none { row.plan },
        source-link(row.source, row.seen),
      ))
      .flatten(),
    ..if total {
      (
        table.hline(stroke: 0.5pt),
        [*Together*],
        [],
        strong(if sums.len() == 0 { if open == found.len() { "unknown" } else { "free" } } else {
          if most { "at most " } + sums.pairs().map(((currency, sum)) => money(sum, currency)).join(" + ")
        }),
        table.cell(colspan: 2, if open > 0 [without #open that #if open == 1 [has] else [have] no sum]),
      )
    },
    table.hline(),
  )
  if credit and entries.any(entry => type(entry) == str or "amount" not in entry) {
    block(text(0.8em)[
      Prices read in December 2026: the cheapest plan that covers that many people, paid by the month where the maker shows that, without taxes and extras.
      Data: #link("https://skiptherest.com/guides/free-plans")[Skip The Rest], CC BY 4.0.
    ])
  }
}
