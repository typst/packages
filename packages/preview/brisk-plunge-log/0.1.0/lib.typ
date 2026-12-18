// brisk-plunge-log — printable cold plunge / ice bath logbook. MIT © DIVELUX Inc.
// Ice math: the same energy balance as the cold-plunge-calc npm package
// (water 4.18 kJ/kg·°C, ice 2.05 kJ/kg·°C, melting 333.55 kJ/kg).

#let _f-to-c(f) = (f - 32) * 5 / 9

/// Ice needed to cool `volume` of water from `start` to `target`.
/// units: "us" (gallons, °F, returns lb) or "metric" (liters, °C, returns kg).
/// loss: extra heat for the tub, the air and your body (0.2 = 20 %).
/// ice-temp: bagged ice temperature (default 25 °F / -3.9 °C).
#let ice-needed(volume, start, target, units: "us", loss: 0.2, ice-temp: none) = {
  assert(units in ("us", "metric"), message: "units must be \"us\" or \"metric\"")
  assert(volume > 0, message: "volume must be positive")
  let us = units == "us"
  let t1 = if us { _f-to-c(start) } else { start }
  let t2 = if us { _f-to-c(target) } else { target }
  assert(t2 < t1, message: "target must be colder than the starting water")
  let ti = if ice-temp == none { _f-to-c(25) } else if us { _f-to-c(ice-temp) } else { ice-temp }
  ti = calc.min(ti, 0)
  let kg-water = if us { volume * 3.785411784 } else { volume }
  let heat = kg-water * 4.18 * (t1 - t2) * (1 + calc.max(0, loss))
  let ice-kg = heat / (2.05 * (0 - ti) + 333.55 + 4.18 * calc.max(t2, 0))
  if us { ice-kg / 0.45359237 } else { ice-kg }
}

#let _safety = [
  For general education only, not medical advice. Talk to your doctor before cold or heat
  exposure, especially if you have a heart condition, high blood pressure, are pregnant, or
  have Raynaud's. Start with short sessions, keep your head above water, don't plunge alone
  the first times and never after alcohol. Get out if you feel unwell, numb or shivery.
]

/// Ice reference table for one tub: rows = start temperatures, columns = targets.
#let ice-table(volume, units: "us", starts: auto, targets: auto, loss: 0.2, bag: none) = {
  let us = units == "us"
  let starts = if starts == auto { if us { (60, 65, 70, 75) } else { (16, 18, 21, 24) } } else { starts }
  let targets = if targets == auto { if us { (59, 55, 50, 45) } else { (15, 13, 10, 7) } } else { targets }
  let deg = if us { "°F" } else { "°C" }
  let w = if us { "lb" } else { "kg" }
  let cell(s, t) = if t >= s { [—] } else {
    let x = ice-needed(volume, s, t, units: units, loss: loss)
    if bag == none { [#calc.round(x) #w] } else { { let n = calc.ceil(x / bag); [#calc.round(x) #w · #n #if n == 1 [bag] else [bags]] } }
  }
  table(
    columns: (auto,) + (1fr,) * targets.len(),
    align: center + horizon,
    stroke: 0.5pt + luma(170),
    fill: (x, y) => if y == 0 or x == 0 { luma(235) },
    table.header([Tap water → target], ..targets.map(t => [*#t#deg*])),
    ..starts.map(s => ([*#s#deg*], ..targets.map(t => cell(s, t)))).flatten(),
  )
}

/// The logbook. `pages` = how many log pages; `rows` = sessions per page.
#let plunge-log(
  owner: none,
  tub: "My tub",
  volume: 100,
  units: "us",
  bag: none,
  pages: 2,
  rows: 22,
  accent: rgb("#1f5f7a"),
) = {
  set page(paper: "us-letter", margin: (x: 0.6in, y: 0.6in),
    footer: context [#set text(7pt, fill: luma(110)); #_safety #h(1fr) #counter(page).display()])
  set text(font: ("Libertinus Serif", "New Computer Modern"), size: 10pt)
  let us = units == "us"
  let vu = if us { "gal" } else { "L" }
  let deg = if us { "°F" } else { "°C" }

  // Cover page: tub facts + ice table.
  block(width: 100%, inset: (bottom: 6pt), stroke: (bottom: 2pt + accent))[
    #text(22pt, weight: "bold", fill: accent)[Cold Plunge Log]
    #h(1fr) #text(11pt)[#if owner != none [#owner · ] #tub · #volume #vu]
  ]
  v(8pt)
  text(12pt, weight: "bold")[How much ice for #volume #vu]
  v(2pt)
  text(9pt, fill: luma(80))[Bagged ice at 25 °F, 20 % extra for the tub, the air and you. Ice alone can't get water much below about 33 °F (0.5 °C). Weigh one bag once — sizes vary.]
  v(4pt)
  ice-table(volume, units: units, bag: bag)
  v(14pt)
  grid(columns: (1fr, 1fr), gutter: 14pt,
    block(stroke: 0.5pt + luma(170), inset: 10pt, width: 100%)[
      *Before each plunge*
      #list(tight: false,
        [Someone knows you are plunging (or is with you).],
        [Water temperature checked, chiller or pump unplugged if the manual says so.],
        [No alcohol. Feeling well today.],
        [Towel, warm clothes and a timer within reach.])
    ],
    block(stroke: 0.5pt + luma(170), inset: 10pt, width: 100%)[
      *After*
      #list(tight: false,
        [Dry off and dress in warm layers.],
        [Warm up by moving; skip a hot shower right away if it makes you dizzy.],
        [Note how you felt — it tells you more than the numbers.],
        [Cover the tub; check the water and filter every few days.])
    ],
  )
  v(14pt)
  text(9pt, fill: luma(80))[Ice formula: the same as the free calculators at diveluxwellness.com/tools (DIVELUX Wellness).]

  // Log pages.
  for p in range(pages) {
    pagebreak()
    text(14pt, weight: "bold", fill: accent)[Sessions]
    h(1fr); text(9pt)[#tub · #volume #vu]
    v(4pt)
    table(
      columns: (0.9in, 0.7in, 0.7in, 0.8in, 0.55in, 1fr),
      rows: (auto,) + (0.36in,) * rows,
      stroke: 0.5pt + luma(170),
      fill: (x, y) => if y == 0 { luma(235) },
      align: center + horizon,
      table.header([*Date*], [*Water #deg*], [*Air #deg*], [*Time in*], [*Rounds*], [*How I felt / notes*]),
      ..range(rows * 6).map(_ => []),
    )
  }
}
