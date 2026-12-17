// rangelog: shooting range log and ammo purchase log.
// https://github.com/gunsnprices/typst-rangelog

#import "calibers.typ": caliber-table, caliber-aliases

// ---------------------------------------------------------------------------
// Calibers
// ---------------------------------------------------------------------------

/// Normalize an alias: lower case, letters and digits only.
#let caliber-key(alias) = lower(str(alias)).replace(regex("[^a-z0-9]"), "")

/// Look a caliber up by alias. Returns a dictionary with `key`, `name`,
/// `type` and `url`, or `none` when the alias is unknown.
#let caliber-info(alias, extra: (:)) = {
  let k = caliber-key(alias)
  let table = caliber-table + extra
  if k in table {
    (key: k, ..table.at(k))
  } else if k in caliber-aliases and caliber-aliases.at(k) in table {
    let c = caliber-aliases.at(k)
    (key: c, ..table.at(c))
  } else {
    none
  }
}

/// True when the alias is in the table.
#let is-caliber(alias) = caliber-info(alias) != none

/// The normalized caliber name as a string. Unknown aliases are returned
/// unchanged.
#let caliber(alias) = {
  let info = caliber-info(alias)
  if info == none { str(alias) } else { info.name }
}

/// The class of the caliber: "handgun", "rifle", "rimfire" or "shotgun".
/// `none` for an unknown alias.
#let caliber-type(alias) = {
  let info = caliber-info(alias)
  if info == none { none } else { info.type }
}

/// The address of the gunsnprices.com price page for the caliber, or `none`.
#let caliber-url(alias) = {
  let info = caliber-info(alias)
  if info == none or info.url == "" { none } else { info.url }
}

/// The caliber name as a link to its price page (plain text when unknown).
#let caliber-link(alias) = {
  let info = caliber-info(alias)
  if info == none or info.url == "" { caliber(alias) } else { link(info.url, info.name) }
}

/// All shipped caliber keys, in table order.
#let caliber-keys() = caliber-table.keys()

// ---------------------------------------------------------------------------
// Money
// ---------------------------------------------------------------------------

#let _group-thousands(digits, sep) = {
  let out = ""
  let n = digits.len()
  for (i, ch) in digits.clusters().enumerate() {
    if i > 0 and calc.rem(n - i, 3) == 0 { out += sep }
    out += ch
  }
  out
}

/// Format an amount with a currency symbol and two decimals: `money(3.5)`
/// is "$3.50". `group` inserts a thousands separator ("," gives "$1,299.00").
#let money(value, currency: "$", group: none) = {
  let neg = value < 0
  let cents = int(calc.round(calc.abs(value) * 100))
  let whole = str(calc.quo(cents, 100))
  let frac = calc.rem(cents, 100)
  if group != none { whole = _group-thousands(whole, group) }
  (if neg { "-" } else { "" }) + currency + whole + "." + (if frac < 10 { "0" } else { "" }) + str(frac)
}

/// Cost per round as a number rounded to `digits` decimals, or `none` when
/// `rounds` is zero.
#let cost-per-round-value(price, rounds, digits: 2) = {
  if rounds == 0 { none } else { calc.round(price / rounds, digits: digits) }
}

/// Cost per round as text: `cost-per-round(18.99, 50)` is "$0.38/rd".
/// A word joiner keeps the suffix on the same line as the amount.
#let cost-per-round(price, rounds, currency: "$", per-round: "/rd") = {
  if rounds == 0 { "\u{2014}" } else { money(price / rounds, currency: currency) + "\u{2060}" + per-round }
}

// ---------------------------------------------------------------------------
// Rows
// ---------------------------------------------------------------------------

// Accept a row given as a dictionary or as a positional array.
#let _row(r, keys) = {
  if type(r) == dictionary { r }
  else if type(r) == array {
    let d = (:)
    for (i, k) in keys.enumerate() {
      if i < r.len() { d.insert(k, r.at(i)) }
    }
    d
  } else {
    panic("rangelog: a row must be a dictionary or an array, got " + repr(r))
  }
}

#let _get(r, k, default: "") = r.at(k, default: default)

#let _cell(v) = if v == none { "" } else if type(v) == str or type(v) == content { v } else { str(v) }

#let _rule(thickness) = table.hline(stroke: thickness)

// ---------------------------------------------------------------------------
// Session header
// ---------------------------------------------------------------------------

/// A session header: date in bold, then a small block with the range, the
/// firearm and any further named fields (`notes: "...", weather: "..."`).
#let range-session(date: none, range: none, firearm: none, ..fields) = {
  let rows = ()
  if range != none { rows += ([*Range*], [#range]) }
  if firearm != none { rows += ([*Firearm*], [#firearm]) }
  for (k, v) in fields.named() {
    if v != none { rows += ([*#upper(k.slice(0, 1))#k.slice(1)*], [#v]) }
  }
  block(breakable: false, above: 1.2em, below: 0.6em, {
    text(size: 1.2em, weight: "bold")[Range session \u{2014} #date]
    if rows.len() > 0 {
      v(0.4em)
      grid(columns: (auto, 1fr), column-gutter: 1em, row-gutter: 0.4em, ..rows)
    }
  })
}

// ---------------------------------------------------------------------------
// Shots table
// ---------------------------------------------------------------------------

/// Sum of the rounds in a list of shots rows.
#let total-rounds(..rows) = {
  rows.pos().map(r => _get(_row(r, ("caliber", "rounds", "group", "notes")), "rounds", default: 0)).sum(default: 0)
}

/// A shots table. Each row is `(caliber: "9mm", rounds: 50, group: "2.5 in",
/// notes: "...")` or the same four values as an array. Prints a total row.
#let shots(..rows, total: true, links: false, headers: ("Caliber", "Rounds", "Group", "Notes")) = {
  let keys = ("caliber", "rounds", "group", "notes")
  let rs = rows.pos().map(r => _row(r, keys))
  let sum = rs.map(r => _get(r, "rounds", default: 0)).sum(default: 0)
  let name = if links { caliber-link } else { caliber }
  let body = rs.map(r => (
    _cell(name(_get(r, "caliber"))),
    _cell(_get(r, "rounds")),
    _cell(_get(r, "group")),
    _cell(_get(r, "notes")),
  )).flatten()
  table(
    columns: (auto, auto, auto, 1fr),
    align: (left, right, left, left),
    stroke: none,
    inset: (x: 0.6em, y: 0.4em),
    _rule(0.8pt),
    table.header(..headers.map(h => [*#h*])),
    _rule(0.4pt),
    ..body,
    ..if total { (_rule(0.4pt), [*Total*], [*#sum*], [], []) } else { () },
    _rule(0.8pt),
  )
}

// ---------------------------------------------------------------------------
// Ammo purchase log
// ---------------------------------------------------------------------------

/// Totals of a list of purchase rows: `(rounds:, cost:, cost-per-round:)`.
#let ammo-totals(..rows) = {
  let keys = ("date", "caliber", "store", "rounds", "price")
  let rs = rows.pos().map(r => _row(r, keys))
  let rounds = rs.map(r => _get(r, "rounds", default: 0)).sum(default: 0)
  let cost = rs.map(r => _get(r, "price", default: 0)).sum(default: 0)
  (rounds: rounds, cost: cost, cost-per-round: cost-per-round-value(cost, rounds))
}

/// An ammo purchase table. Each row is `(date: "2026-11-02", caliber: "9mm",
/// store: "...", rounds: 500, price: 129.99)` or the same five values as an
/// array. Prints the price, the cost per round, and a total row.
#let ammo-log(..rows, currency: "$", per-round: "/rd", group: none, total: true, links: false,
  headers: ("Date", "Caliber", "Store", "Rounds", "Price")) = {
  let keys = ("date", "caliber", "store", "rounds", "price")
  let rs = rows.pos().map(r => _row(r, keys))
  let t = ammo-totals(..rs)
  let name = if links { caliber-link } else { caliber }
  let body = rs.map(r => (
    _cell(_get(r, "date")),
    _cell(name(_get(r, "caliber"))),
    _cell(_get(r, "store")),
    _cell(_get(r, "rounds")),
    money(_get(r, "price", default: 0), currency: currency, group: group),
    cost-per-round(_get(r, "price", default: 0), _get(r, "rounds", default: 0), currency: currency, per-round: per-round),
  )).flatten()
  table(
    columns: (auto, auto, 1fr, auto, auto, auto),
    align: (left, left, left, right, right, right),
    stroke: none,
    inset: (x: 0.6em, y: 0.4em),
    _rule(0.8pt),
    table.header(..headers.map(h => [*#h*]), [*#currency#per-round*]),
    _rule(0.4pt),
    ..body,
    ..if total {
      (
        _rule(0.4pt),
        [*Total*], [], [], [*#t.rounds*],
        [*#money(t.cost, currency: currency, group: group)*],
        [*#cost-per-round(t.cost, t.rounds, currency: currency, per-round: per-round)*],
      )
    } else { () },
    _rule(0.8pt),
  )
}

// ---------------------------------------------------------------------------
// Footer and document wrapper
// ---------------------------------------------------------------------------

/// A thin rule and a small "Ammo prices: gunsnprices.com" line.
#let rangelog-footer() = {
  v(1em)
  line(length: 100%, stroke: 0.4pt)
  v(-0.4em)
  text(size: 0.8em)[Ammo prices: #link("https://gunsnprices.com")[gunsnprices.com]]
}

/// Document wrapper: `#show: range-log.with(title: "...", shooter: "...")`.
/// Sets up the page and text, prints a title block, and (by default) adds
/// the footer after the body.
#let range-log(
  title: "Range log",
  shooter: none,
  subtitle: none,
  paper: "us-letter",
  footer: true,
  body,
) = {
  set document(title: title, author: if shooter == none { () } else { (shooter,) })
  set page(paper: paper, margin: (x: 1in, y: 1in), numbering: "1")
  set text(size: 10.5pt)
  set table(stroke: none)
  show heading.where(level: 1): set block(above: 1.4em, below: 0.8em)

  block(below: 1.2em, {
    text(size: 2em, weight: "bold", title)
    let line2 = (shooter, subtitle).filter(x => x != none)
    if line2.len() > 0 {
      v(0.4em)
      text(size: 1.1em, line2.join(" \u{00b7} "))
    }
  })
  body
  if footer { rangelog-footer() }
}
