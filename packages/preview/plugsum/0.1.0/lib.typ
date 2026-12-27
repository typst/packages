// What electric appliances cost to run, for household budgets, reports and lessons.

/// Work out the yearly use and cost of every appliance.
///
/// - price (int, float): price of one kWh, from your bill.
/// - appliances (dictionary): either `(name: "Heater", watts: 1500, hours: 3)` with the optional
///   `days` of use a year (365), `duty` in percent of the time at full power (100) and `quantity` (1),
///   or `(name: "Fridge", kwh: 180)` with the yearly kWh from the energy label.
/// -> array
#let running-costs(price: 0.25, ..appliances) = {
  assert(price >= 0, message: "the price cannot be negative")
  appliances.pos().map(item => {
    let quantity = item.at("quantity", default: 1)
    let kwh = if "kwh" in item { item.kwh * quantity } else {
      let days = item.at("days", default: 365)
      let duty = item.at("duty", default: 100)
      assert(item.hours >= 0 and item.hours <= 24, message: "\"" + item.name + "\": hours must be 0 to 24")
      assert(days >= 0 and days <= 366, message: "\"" + item.name + "\": days must be 0 to 366")
      assert(duty >= 0 and duty <= 100, message: "\"" + item.name + "\": duty must be 0 to 100 percent")
      item.watts / 1000 * item.hours * duty / 100 * days * quantity
    }
    assert(kwh >= 0, message: "\"" + item.name + "\": the use cannot be negative")
    (name: item.name, quantity: quantity, kwh: kwh, cost: kwh * price)
  })
}

/// Years after which a more economical appliance has paid back its higher price,
/// or `none` if it never does. Both uses are yearly kWh.
/// -> float, none
#let payback-years(old-kwh, new-kwh, price: 0.25, extra: 0) = {
  let saved = (old-kwh - new-kwh) * price
  if saved <= 0 { none } else { extra / saved }
}

/// Write a number with a fixed count of decimals: `decimals(2.5, 2)` gives "2.50".
/// -> str
#let decimals(value, digits) = {
  let text = str(calc.round(value, digits: digits))
  if digits == 0 { return text }
  let parts = text.split(".")
  let fraction = parts.at(1, default: "")
  parts.at(0) + "." + fraction + "0" * (digits - fraction.len())
}

/// Table of the appliances with the yearly kWh, the cost and a bar for comparison.
/// Takes the arguments of `running-costs` and these:
///
/// - currency (str, content): currency written in the heading.
/// - sorted (bool): put the most expensive appliance first.
/// - accent (color): colour of the bars.
/// - headings (array): headings of the three columns.
/// - total (str, content): label of the last row.
/// -> content
#let cost-table(
  price: 0.25, currency: "€", sorted: true, accent: rgb("#6f9bb3"),
  headings: ("Appliance", "kWh a year", "Cost a year"), total: "Total", ..appliances,
) = {
  let rows = running-costs(price: price, ..appliances)
  if sorted { rows = rows.sorted(key: r => -r.cost) }
  let largest = calc.max(0, ..rows.map(r => r.kwh))
  table(
    columns: (1.4fr, auto, auto, 1fr),
    align: (left + horizon, right + horizon, right + horizon, left + horizon),
    stroke: (x, y) => (bottom: 0.5pt + luma(if y == 0 { 90 } else { 210 })),
    table.header(strong(headings.at(0)), strong(headings.at(1)), strong[#headings.at(2), #currency], []),
    ..rows.map(r => (
      if r.quantity == 1 [#r.name] else [#r.name × #r.quantity],
      decimals(r.kwh, 0),
      decimals(r.cost, 2),
      rect(
        width: if largest == 0 { 0% } else { r.kwh / largest * 100% },
        height: 0.7em, fill: accent, radius: 1pt,
      ),
    )).flatten(),
    strong(total),
    strong(decimals(rows.map(r => r.kwh).sum(default: 0), 0)),
    strong(decimals(rows.map(r => r.cost).sum(default: 0), 2)),
    [],
  )
}
