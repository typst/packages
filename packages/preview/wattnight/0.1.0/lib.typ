// Power budgets for camping, vans and boats: how many nights a battery lasts.

/// Work out the budget.
///
/// - capacity (int, float): battery capacity in Ah, or in Wh with `volts: 1`.
/// - volts (int, float): battery voltage.
/// - usable (int, float): percent of the capacity you are ready to use.
/// - efficiency (int, float): percent of the energy left after inverter losses.
/// - solar (int, float): solar panel power in W.
/// - sun (int, float): hours of full sun a day.
/// - solar-yield (int, float): percent of the panel power that reaches the battery.
/// - loads (dictionary): `(name: "Fridge", watts: 45, hours: 8, quantity: 1)`, hours of running a day.
/// -> dictionary
#let budget(
  capacity: 100, volts: 12, usable: 80, efficiency: 100, solar: 0, sun: 0, solar-yield: 70, ..loads,
) = {
  assert(capacity > 0 and volts > 0, message: "capacity and volts must be positive")
  assert(usable > 0 and usable <= 100, message: "usable must be above 0 and at most 100 percent")
  assert(efficiency > 0 and efficiency <= 100, message: "efficiency must be above 0 and at most 100 percent")
  assert(solar >= 0 and sun >= 0 and sun <= 24, message: "solar cannot be negative, sun must be 0 to 24 hours")
  assert(solar-yield >= 0 and solar-yield <= 100, message: "solar-yield must be 0 to 100 percent")
  let rows = loads.pos().map(load => {
    assert(
      load.watts >= 0 and load.hours >= 0 and load.hours <= 24,
      message: "\"" + load.name + "\": watts cannot be negative, hours must be 0 to 24",
    )
    let quantity = load.at("quantity", default: 1)
    (..load, quantity: quantity, energy: load.watts * load.hours * quantity / efficiency * 100)
  })
  let used = rows.map(r => r.energy).sum(default: 0)
  let sunshine = solar * sun * solar-yield / 100
  let battery = capacity * volts * usable / 100
  (
    loads: rows,
    used: used,
    solar: sunshine,
    battery: battery,
    // `none` when the sun covers the daily use, so that the battery never runs out.
    days: if used <= sunshine { none } else { battery / (used - sunshine) },
  )
}

/// Table of the appliances with a bar for the share of each in the daily use, and the result below.
/// Takes the arguments of `budget` and these:
///
/// - accent (color): colour of the bars.
/// - headings (array): headings of the four columns.
/// -> content
#let budget-table(
  accent: rgb("#e0a03c"), headings: ("Appliance", "W", "Hours a day", "Wh a day"), ..arguments,
) = {
  let result = budget(..arguments)
  let largest = calc.max(1, ..result.loads.map(r => r.energy))
  let whole(value) = str(calc.round(value))
  table(
    columns: (1.4fr, auto, auto, auto, 1fr),
    align: (left + horizon, right + horizon, right + horizon, right + horizon, left + horizon),
    stroke: (x, y) => (bottom: 0.5pt + luma(if y == 0 { 90 } else { 210 })),
    table.header(..headings.map(strong), []),
    ..result.loads.map(r => (
      if r.quantity == 1 [#r.name] else [#r.name × #r.quantity],
      [#r.watts],
      [#r.hours],
      whole(r.energy),
      rect(width: r.energy / largest * 100%, height: 0.7em, fill: accent, radius: 1pt),
    )).flatten(),
    table.cell(colspan: 3)[*Used a day*], strong(whole(result.used)), [],
    ..if result.solar > 0 { (table.cell(colspan: 3)[From the sun], whole(result.solar), []) },
    table.cell(colspan: 3)[Usable in the battery, Wh], whole(result.battery), [],
  )
  if result.used == 0 [Nothing uses the battery.] else if result.days == none [The sun covers the daily use.] else [
    The battery lasts about *#calc.round(result.days, digits: 1) days*.
  ]
}

/// Draw the charge of the battery at the end of each day.
/// Takes the arguments of `budget` and these:
///
/// - days (int): how many days to draw.
/// - accent (color): colour of the charge.
/// -> content
#let charge-chart(days: 5, accent: rgb("#e0a03c"), ..arguments) = {
  let result = budget(..arguments)
  let daily = result.used - result.solar
  let share(day) = calc.min(1, calc.max(0, 1 - daily * day / result.battery))
  grid(
    columns: (1fr,) * (days + 1),
    column-gutter: 0.8em,
    row-gutter: 0.5em,
    align: center,
    ..range(days + 1).map(day => box(width: 100%, height: 2.4cm, stroke: 0.6pt + luma(120), radius: 2pt, clip: true, {
      let left = share(day)
      place(bottom, rect(width: 100%, height: left * 100%, fill: accent.lighten(35%)))
      place(center + horizon, text(size: 0.85em)[#calc.round(left * 100) %])
    })),
    ..range(days + 1).map(day => text(size: 0.8em)[Day #day]),
  )
}
