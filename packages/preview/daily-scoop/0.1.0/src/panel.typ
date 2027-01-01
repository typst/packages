// daily-scoop: US-style Supplement Facts panels
// Copyright (c) 2026 BIOMIXA. MIT license, see LICENSE.

// key: (label name, unit, adults and children 4+, children 1-3, pregnant or lactating, type)
// Source: 21 CFR 101.9(c)(8)(iv) for RDIs and (c)(9) for DRVs.
// The type is "rdi", "drv", or "drv-diet" (a DRV that depends on the calorie intake).
#let nutrient-table = (
  fat: ("Total Fat", "g", 78, 39, 78, "drv-diet"),
  saturated-fat: ("Saturated Fat", "g", 20, 10, 20, "drv-diet"),
  cholesterol: ("Cholesterol", "mg", 300, 300, 300, "drv"),
  carbohydrate: ("Total Carbohydrate", "g", 275, 150, 275, "drv-diet"),
  fiber: ("Dietary Fiber", "g", 28, 14, 28, "drv-diet"),
  added-sugars: ("Added Sugars", "g", 50, 25, 50, "drv-diet"),
  protein: ("Protein", "g", 50, 13, 71, "drv-diet"),
  vitamin-a: ("Vitamin A", "mcg", 900, 300, 1300, "rdi"),
  vitamin-c: ("Vitamin C", "mg", 90, 15, 120, "rdi"),
  vitamin-d: ("Vitamin D", "mcg", 20, 15, 15, "rdi"),
  vitamin-e: ("Vitamin E", "mg", 15, 6, 19, "rdi"),
  vitamin-k: ("Vitamin K", "mcg", 120, 30, 90, "rdi"),
  thiamin: ("Thiamin", "mg", 1.2, 0.5, 1.4, "rdi"),
  riboflavin: ("Riboflavin", "mg", 1.3, 0.5, 1.6, "rdi"),
  niacin: ("Niacin", "mg", 16, 6, 18, "rdi"),
  vitamin-b6: ("Vitamin B6", "mg", 1.7, 0.5, 2.0, "rdi"),
  folate: ("Folate", "mcg DFE", 400, 150, 600, "rdi"),
  vitamin-b12: ("Vitamin B12", "mcg", 2.4, 0.9, 2.8, "rdi"),
  biotin: ("Biotin", "mcg", 30, 8, 35, "rdi"),
  pantothenic-acid: ("Pantothenic Acid", "mg", 5, 2, 7, "rdi"),
  choline: ("Choline", "mg", 550, 200, 550, "rdi"),
  calcium: ("Calcium", "mg", 1300, 700, 1300, "rdi"),
  iron: ("Iron", "mg", 18, 7, 27, "rdi"),
  phosphorus: ("Phosphorus", "mg", 1250, 460, 1250, "rdi"),
  iodine: ("Iodine", "mcg", 150, 90, 290, "rdi"),
  magnesium: ("Magnesium", "mg", 420, 80, 400, "rdi"),
  zinc: ("Zinc", "mg", 11, 3, 13, "rdi"),
  selenium: ("Selenium", "mcg", 55, 20, 70, "rdi"),
  copper: ("Copper", "mg", 0.9, 0.3, 1.3, "rdi"),
  manganese: ("Manganese", "mg", 2.3, 1.2, 2.6, "rdi"),
  chromium: ("Chromium", "mcg", 35, 11, 45, "rdi"),
  molybdenum: ("Molybdenum", "mcg", 45, 17, 50, "rdi"),
  chloride: ("Chloride", "mg", 2300, 1500, 2300, "rdi"),
  sodium: ("Sodium", "mg", 2300, 1500, 2300, "drv"),
  potassium: ("Potassium", "mg", 4700, 3000, 5100, "rdi"),
)

#let dv-groups = (
  adult: (2, "% Daily Value"),
  toddler: (3, "% Daily Value for Children 1 through 3 Years of Age"),
  pregnancy: (4, "% Daily Value for Pregnant Women and Lactating Women"),
)

#let find-entry(key) = {
  assert(
    key in nutrient-table,
    message: "daily-scoop: unknown nutrient \"" + key + "\"; known: " + nutrient-table.keys().join(", "),
  )
  nutrient-table.at(key)
}

#let group-column(group) = {
  assert(
    group in dv-groups,
    message: "daily-scoop: group must be one of " + dv-groups.keys().join(", "),
  )
  dv-groups.at(group).first()
}

/// The Daily Value of a nutrient, as a number in the unit used on labels.
#let daily-value(key, group: "adult") = find-entry(key).at(group-column(group))

/// The percent Daily Value as a string, rounded the way 21 CFR 101.36 describes.
#let percent-dv(key, amount, group: "adult") = {
  assert(amount >= 0, message: "daily-scoop: amounts cannot be negative")
  // The small nudge keeps exact halves from falling down because of binary fractions.
  let rounded = calc.floor(100 * amount / daily-value(key, group: group) + 0.5 + 1e-9)
  if rounded == 0 and amount > 0 and find-entry(key).last() != "rdi" { "<1%" } else {
    str(rounded) + "%"
  }
}

/// A nutrient that has a Daily Value. The percent column is filled in for you.
#let nutrient(key, amount, name: auto, source: none, corrected: none) = {
  let entry = find-entry(key)
  assert(
    corrected == none or key == "protein",
    message: "daily-scoop: `corrected` only applies to protein",
  )
  (
    kind: "nutrient",
    key: key,
    name: if name == auto { entry.at(0) } else { name },
    source: source,
    amount: amount,
    unit: entry.at(1),
    // Protein gets a percent only from the amount corrected for protein quality.
    basis: if key == "protein" { corrected } else { amount },
    indent: if key in ("saturated-fat", "fiber") { 1 } else if key == "added-sugars" { 2 } else { 0 },
  )
}

/// Calories, trans fat, total sugars: lines that belong with the nutrients
/// but have no Daily Value. With `mark: false` the percent column stays empty.
#let plain(name, amount, unit: none, indent: 0, mark: true) = (
  kind: "plain",
  name: name,
  source: none,
  amount: amount,
  unit: unit,
  indent: indent,
  mark: mark,
)

/// The calorie line.
#let calories(amount) = plain("Calories", amount, mark: false)

/// Any other dietary ingredient: it goes below the second heavy bar with a dagger.
#let ingredient(name, amount, unit: "mg", source: none, contains: none) = (
  kind: "other",
  name: name,
  source: source,
  amount: amount,
  unit: unit,
  indent: 0,
  contains: contains,
)

#let format-number(value) = {
  if type(value) not in (int, float) { return value }
  let parts = str(calc.round(value, digits: 4)).split(".")
  let digits = parts.first().clusters().rev()
  let whole = digits.chunks(3).map(chunk => chunk.rev().join()).rev().join(",")
  if parts.len() > 1 { whole + "." + parts.last() } else { whole }
}

/// Draws the panel.
#let supplement-facts(
  serving-size: none,
  servings: none,
  per-day: none,
  per-day-label: auto,
  group: "adult",
  width: 3.2in,
  font: auto,
  size: 8pt,
  ..items,
) = {
  assert(serving-size != none, message: "daily-scoop: `serving-size` is required")
  assert(items.named().len() == 0, message: "daily-scoop: unknown option " + items.named().keys().join(", "))
  assert(
    per-day == none or per-day > 1,
    message: "daily-scoop: `per-day` is the number of servings a day and must be above 1",
  )
  let _ = group-column(group)

  let rows = items.pos()
  let upper = rows.filter(row => row.kind != "other")
  let lower = rows.filter(row => row.kind == "other")
  let factors = if per-day == none { (1,) } else { (1, per-day) }

  let amount-cell(row, factor) = {
    let value = row.amount
    if type(value) in (int, float) { value = value * factor }
    format-number(value)
    if row.unit != none { [~#row.unit] }
  }
  let percent-cell(row, factor) = {
    if row.kind == "nutrient" {
      if row.basis != none {
        percent-dv(row.key, row.basis * factor, group: group)
        if find-entry(row.key).last() == "drv-diet" [\*]
      }
    } else if row.kind == "other" or row.mark [†]
  }
  let name-cell(row) = pad(left: row.indent * 1em, par(hanging-indent: 1em, {
    if row.at("key", default: none) == "added-sugars" and per-day == none {
      // The regulation puts the amount inside the line: "Includes 4 g Added Sugars".
      [Includes #amount-cell(row, 1) #row.name]
    } else { row.name }
    if row.source != none [ (#row.source)]
    if row.at("contains", default: none) != none {
      linebreak()
      h(1em)
      row.contains
    }
  }))
  let body-rows(rows) = rows
    .enumerate()
    .map(((i, row)) => {
      let cells = (name-cell(row),)
      for factor in factors {
        let inline = row.at("key", default: none) == "added-sugars" and per-day == none
        cells.push(if inline [] else { amount-cell(row, factor) })
        cells.push(strong(percent-cell(row, factor)))
      }
      if i > 0 { (grid.hline(stroke: 0.25pt), ..cells) } else { cells }
    })
    .flatten()

  let bar = rect(width: 100%, height: 4pt, fill: black, stroke: none)
  let light = 1pt + black
  let columns = (1fr,) + factors.map(_ => (auto, if group == "adult" { auto } else { 9em })).flatten()
  let heavy-row = grid.cell(colspan: columns.len(), inset: 0pt, bar)
  let diet = upper.any(row => (
    row.kind == "nutrient" and row.basis != none and find-entry(row.key).last() == "drv-diet"
  ))
  let unset = lower.len() > 0 or upper.any(row => row.kind == "plain" and row.mark)
  let dv-heading = dv-groups.at(group).last()

  set text(font: font) if font != auto
  set text(size: size, fill: black, hyphenate: false)
  set par(leading: 0.45em, spacing: 0.5em, justify: false)
  set align(start)
  block(width: width, stroke: 0.5pt + black, fill: white, inset: 4pt, breakable: false, {
    layout(space => {
      let title(size) = text(size: size, weight: "black", top-edge: "cap-height", bottom-edge: "baseline")[Supplement Facts]
      // Scale the title to the full width of the panel.
      let natural = measure(title(20pt)).width
      title(20pt * (space.width / natural) * 0.995)
    })
    v(0.55em)
    [Serving Size #serving-size]
    if servings != none {
      linebreak()
      [Servings Per Container #servings]
    }
    v(0.4em, weak: true)
    bar
    v(0.2em, weak: true)
    let headings = if per-day == none {
      ([], align(end)[*Amount Per Serving*], [*#dv-heading*])
    } else {
      let label = if per-day-label == auto [Per Day (#per-day servings)] else { per-day-label }
      (
        ([],)
          + (
            ([*Per Serving*], [*#dv-heading*]),
            ([*#label*], [*#dv-heading*]),
          ).flatten()
      )
    }
    show grid.cell.where(y: 0): set text(size: calc.max(6pt, size * 0.8))
    grid(
      columns: columns,
      column-gutter: 0.8em,
      inset: (x: 0pt, y: 0.28em),
      align: (x, y) => (if x == 0 { start } else { end }) + (if y == 0 { bottom } else { top }),
      ..headings,
      grid.hline(stroke: light),
      ..body-rows(upper),
      ..if upper.len() > 0 { (heavy-row,) },
      ..body-rows(lower),
      ..if lower.len() > 0 { (heavy-row,) },
    )
    set text(size: calc.max(6pt, size * 0.8))
    v(0.5em, weak: true)
    if diet {
      let kcal = if group == "toddler" [1,000] else [2,000]
      [\* Percent Daily Values are based on a #kcal calorie diet.]
      linebreak()
    }
    if unset [† Daily Value not established.]
  })
}
