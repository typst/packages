/// Draw a dot at the median within each item's own interquartile interval.
#let appendix(rows, period: none, source: none, title: [Unit price benchmarks], currency: "USD", withheld: [Withheld]) = {
  assert(rows.len() > 0, message: "Supply at least one item.")
  assert(not (period == none or source == none), message: "Specify the reporting period and source.")
  let ink = rgb("#19374c")
  let teal = rgb("#007765")
  let money(value) = {
    let cents = int(calc.round(value * 100))
    str(calc.quo(cents, 100)) + "." + str(100 + calc.rem(cents, 100)).slice(1)
  }
  let cells = ()
  for row in rows {
    let prices = row.at("prices", default: none)
    cells.push(row.item)
    cells.push(row.unit)
    if prices == none {
      cells.push(table.cell(colspan: 3, align: center, text(style: "italic", withheld)))
    } else {
      assert(prices.len() == 3, message: "Supply P25, median and P75 together.")
      let (lo, mid, hi) = prices
      assert(0 <= lo and lo <= mid and mid <= hi, message: "Expected 0 <= P25 <= median <= P75.")
      cells.push(strong(money(mid)))
      cells.push([#money(lo) to #money(hi)])
      let offset = if hi == lo { 50% } else { (mid - lo) / (hi - lo) * 100% }
      cells.push(box(width: 44pt, height: 8pt, {
        place(left + horizon, line(length: 100%, stroke: 1.3pt + rgb("#8ba9b3")))
        place(left + horizon, dx: offset - 2.6pt, circle(radius: 2.6pt, fill: teal))
      }))
    }
  }
  set text(size: 9pt, fill: ink)
  block(width: 100%, below: 6pt, sticky: true)[
    #text(size: 14pt, weight: "bold", title)
    #linebreak()
    #period #h(0.7em) / #h(0.7em) #currency per unit
  ]
  table(
    columns: (1fr, auto, auto, auto, 62pt),
    align: (left, left, right, right, center),
    inset: (x: 6pt, y: 6pt),
    stroke: none,
    fill: (_, y) => if y == 0 { ink } else if calc.odd(y) { rgb("#eff5f6") },
    table.header(..([Pay item], [Unit], [Median], [P25 to P75], [Position]).map(
      label => text(fill: white, weight: "bold", label),
    )),
    ..cells,
  )
  block(above: 5pt, width: 100%)[
    Each dot locates the median within that row's middle 50%. Equal endpoints share a centered dot.
    #linebreak()
    *Source:* #source
  ]
}
