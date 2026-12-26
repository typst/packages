#import "words.typ": number, settings

#let hair = 0.5pt + luma(190)

/// Key facts next to each other. Each entry: `("Date", "19 June 2027")`.
#let facts(columns: 3, ..entries) = context {
  let s = settings.get()
  block(above: 8mm, below: 0mm, grid(
    columns: (1fr,) * columns,
    column-gutter: 6mm,
    row-gutter: 5mm,
    ..entries
      .pos()
      .map(((name, value)) => block({
        text(font: s.mono, size: 7.5pt, fill: s.accent, name)
        linebreak()
        text(size: 12pt, weight: "bold", value)
      }))
  ))
}

/// People to call. Each entry: `(role: "", name: "", phone: "", mail: "")`.
#let contacts(columns: 2, ..people) = context {
  let s = settings.get()
  grid(
    columns: (1fr,) * columns,
    column-gutter: 6mm,
    row-gutter: 5mm,
    ..people.pos().map(p => block(breakable: false, {
      text(font: s.mono, size: 7.5pt, fill: s.accent, p.role)
      linebreak()
      text(weight: "bold", p.name)
      for key in ("phone", "mail") {
        if key in p {
          linebreak()
          text(size: 9.5pt, p.at(key))
        }
      }
    }))
  )
}

/// Running order. Each entry: `("18:00", "Doors", "optional note")`.
#let schedule(..rows) = context {
  let s = settings.get()
  let body = rows
    .pos()
    .map(r => (
      text(font: s.mono, size: 9pt, r.at(0)),
      {
        text(weight: "bold", r.at(1))
        if r.len() > 2 { h(0.8em) + r.at(2) }
      },
    ))
  grid(
    columns: (17mm, 1fr),
    stroke: (x, y) => if y > 0 { (top: hair) },
    inset: (x: 0mm, y: 2.1mm),
    ..body.flatten()
  )
}

/// Numbered channels. Each entry: `("Kick", "dynamic", "short", "notes")`.
#let input-list(header: auto, start: 1, ..rows) = context {
  let s = settings.get()
  let w = s.words
  let names = if header == auto { (w.source, w.pickup, w.stand, w.notes) } else { header }
  let n = names.len()
  let head(b) = text(font: s.mono, size: 7.5pt, fill: s.accent, b)
  table(
    columns: (12mm, 1.3fr) + (1fr,) * (n - 1),
    stroke: (x, y) => (bottom: if y == 0 { 1pt } else { hair }),
    inset: (x, y) => (left: if x == 0 { 0mm } else { 1.5mm }, right: 1.5mm, y: 1.8mm),
    table.header(head(w.channel), ..names.map(head)),
    ..rows
      .pos()
      .enumerate(start: start)
      .map(((i, r)) => {
        let r = r + ("",) * (n - r.len())
        (text(font: s.mono, size: 9pt, str(i)), strong(r.at(0)), ..r.slice(1, n))
      })
      .flatten()
  )
}

/// Adds up the load per circuit.
/// Each entry: `("Speaker", 2, 350, 1)`: device, quantity, watts each, circuit.
///
/// - voltage (int): mains voltage
/// - breaker (int, dictionary): amps per circuit, or `("3": 32)` for single ones
/// - max-load (ratio): planned maximum before a circuit counts as too full
#let power-plan(voltage: 230, breaker: 16, max-load: 80%, ..devices) = context {
  let s = settings.get()
  let w = s.words
  let num(v, digits: 0) = number(v, digits: digits, lang: s.lang)
  let exact(v) = num(v, digits: if calc.fract(float(v)) == 0 { 0 } else { 1 })
  let mono(b) = text(font: s.mono, size: 9pt, b)
  let head(b) = text(font: s.mono, size: 7.5pt, fill: s.accent, b)
  let list = devices.pos()
  let total = list.map(d => d.at(1) * d.at(2)).sum(default: 0)

  table(
    columns: (1fr, 16mm, 20mm, 22mm, 22mm),
    align: (x, y) => if x == 0 { left } else { right },
    stroke: (x, y) => (bottom: if y == 0 or y == list.len() { 1pt } else if y > list.len() { none } else { hair }),
    inset: (x, y) => (left: if x == 0 { 0mm } else { 1.5mm }, right: if x == 4 { 0mm } else { 1.5mm }, y: 1.8mm),
    table.header(..(w.device, w.quantity, w.each, w.total, w.circuit).map(head)),
    ..list
      .map(d => (strong(d.at(0)), mono(num(d.at(1))), mono(exact(d.at(2))), mono(exact(d.at(1) * d.at(2))), mono(str(d.at(3)))))
      .flatten(),
    strong(w.sum), [], [], mono(strong(exact(total))), [],
  )
  v(3mm)

  let circuits = list.map(d => str(d.at(3))).dedup().sorted(key: c => if c.match(regex("^\d+$")) != none { (0, int(c), "") } else { (1, 0, c) })
  grid(
    columns: (27mm, 1fr, 47mm),
    column-gutter: 4mm,
    row-gutter: 3mm,
    align: horizon,
    ..circuits
      .map(c => {
        let watts = list.filter(d => str(d.at(3)) == c).map(d => d.at(1) * d.at(2)).sum()
        let limit = if type(breaker) == dictionary { breaker.at(c, default: 16) } else { breaker }
        let amps = watts / voltage
        let share = amps / limit
        let (verdict, paint) = if share > 1 { (w.over, black) } else if share * 100% > max-load { (w.tight, black) } else { (w.fine, s.accent) }
        (
          strong[#w.circuit #c],
          box(width: 100%, height: 4mm, fill: luma(232), {
            place(left, rect(width: calc.min(share, 1) * 100%, height: 100%, fill: paint, stroke: none))
            place(left, dx: max-load, line(angle: 90deg, length: 100%, stroke: 0.8pt + if share * 100% > max-load { white } else { black }))
          }),
          {
            mono[#num(amps, digits: 1) A / #limit A]
            linebreak()
            text(size: 9pt, weight: if share * 100% > max-load { "bold" } else { "regular" }, verdict)
          },
        )
      })
      .flatten()
  )
}
