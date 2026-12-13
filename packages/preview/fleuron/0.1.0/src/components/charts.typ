// Prose charts: figures that sit inside writing. Each reads the active theme
// and renders in the clean or editorial look via src/look.typ.
#import "../theme.typ": theme-state, tint
#import "../look.typ": *

#let max-of(data) = calc.max(..data)

/// Vertical columns with value labels. `data`: array of (label, value).
/// `highlight`: index (or label) of a column to emphasise; the rest fade.
#let column-chart(data, title: none, note: none, unit: "", height: 110pt, highlight: none, frame: true) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let c = ink(t)
  need(data, "column-chart")
  let m = nz(max-of(data.map(d => d.at(1))))
  let hi-i = if type(highlight) == str { data.position(d => d.at(0) == highlight) } else { highlight }
  panel(t, title: title, note: note, frame: frame, {
    let bars = data.enumerate().map(((i, (l, v))) => {
      let fill = if hi-i == none or hi-i == i { c } else { tint(t, c, amount: 28%) }
      align(bottom + center, stack(dir: ttb, spacing: 4pt,
        num-text(t, fmt(v) + unit, size: 0.72em, weight: if hi-i == i { 700 } else { 500 }),
        rect(width: 62%, height: (height - 14pt) * v / m, fill: fill, stroke: none,
          radius: if ed { 0pt } else { (top: 2.5pt) }),
      ))
    })
    grid(columns: (1fr,) * data.len(), rows: (height, auto), column-gutter: 2pt, row-gutter: 0pt,
      ..bars,
      grid.hline(y: 1, stroke: 0.6pt + if ed { t.muted-foreground } else { t.border }),
      ..data.map(d => align(center, pad(top: 5pt, label(t, d.at(0), size: 0.74em)))),
    )
  })
}

/// Line chart with direct labels at line ends instead of a legend.
/// `series`: dictionary name → values, or a single array. `labels`: x labels.
#let line-chart(series, labels: none, title: none, note: none, unit: "", height: 130pt, zero: false, frame: true) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  // A bare array is one unnamed series, keyed "" (no end label).
  let series = if type(series) == array { ("": series) } else { series }
  need(series.values(), "line-chart")
  let series = series.keys().zip(series.values().map(v => { need(v, "line-chart"); two-plus(v) })).to-dict()
  let names = series.keys()
  let colors = if names.len() == 1 { (ink(t),) } else {
    (ink(t),) + range(1, names.len()).map(i => tint(t, t.foreground, amount: (55%, 35%, 22%).at(calc.min(i - 1, 2))))
  }
  let all = series.values().flatten()
  let ax = nice-axis(calc.min(..all), calc.max(..all), zero: zero)
  let n = series.values().first().len()
  panel(t, title: title, note: note, frame: frame, layout(size => {
    let gut = 30pt
    let rpad = if names.first() == "" { 6pt } else { 58pt }
    let w = size.width - gut - rpad
    let h = height
    let x(i) = gut + w * i / (n - 1)
    let y(v) = h - h * (v - ax.lo) / (ax.hi - ax.lo)
    box(width: size.width, height: h + 16pt, {
      for tk in ax.ticks {
        place(dx: gut, dy: y(tk), line(length: w, stroke: (paint: t.border, thickness: 0.5pt, dash: if ed { (2pt, 2pt) } else { none })))
        place(dx: 0pt, dy: y(tk) - 0.4em, box(width: gut - 6pt, align(right, num-text(t, fmt(tk), size: 0.68em, weight: 400))))
      }
      if labels != none {
        let every = calc.max(1, calc.ceil(labels.len() / 8))
        for (i, l) in labels.enumerate() {
          if calc.rem(i, every) == 0 or i == labels.len() - 1 {
            place(dx: x(i) - 20pt, dy: h + 5pt, box(width: 40pt, align(center, label(t, l, size: 0.68em))))
          }
        }
      }
      // Draw the faint series first so the accent line sits on top.
      for (k, name) in names.enumerate().rev() {
        let vals = series.at(name)
        let pts = vals.enumerate().map(((i, v)) => (x(i), y(v)))
        let c = colors.at(k)
        if k == 0 and names.len() == 1 {
          place(polygon(fill: tint(t, c, amount: 10%), stroke: none, (x(0), h), ..pts, (x(n - 1), h)))
        }
        place(curve(stroke: (paint: c, thickness: if k == 0 { 1.6pt } else { 1.1pt }, join: "round", cap: "round"),
          curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p))))
        let (lx, ly) = pts.last()
        place(dx: lx - 2.5pt, dy: ly - 2.5pt, circle(radius: 2.5pt, fill: c, stroke: 1pt + t.background))
        if name != "" {
          place(dx: lx + 6pt, dy: ly - 0.45em, text(size: 0.72em, fill: if k == 0 { c } else { t.muted-foreground },
            weight: if k == 0 { 650 } else { 400 }, font: if ed { t.mono } else { t.font }, name + " " + fmt(vals.last()) + unit))
        }
      }
    })
  }))
}

// Points along an arc, for donut segments.
#let arc-points(cx, cy, r, a0, a1) = {
  let steps = calc.max(2, int(calc.abs(a1 - a0) / 3deg))
  range(steps + 1).map(i => {
    let a = a0 + (a1 - a0) * i / steps
    (cx + r * calc.cos(a), cy + r * calc.sin(a))
  })
}

/// A donut with a legend. `data`: array of (label, value). `hole`: content in the hole.
#let donut(data, title: none, note: none, hole: auto, size: 92pt, thickness: 16pt, unit: "", frame: true) = context {
  let t = theme-state.get()
  need(data, "donut")
  let sum = data.map(d => d.at(1)).sum()
  let total = nz(sum)
  let colors = ramp(t, data.len())
  let r = size / 2
  let ri = r - thickness
  panel(t, title: title, note: note, frame: frame, grid(columns: (size, 1fr), column-gutter: 22pt, align: horizon,
    box(width: size, height: size, {
      let a = -90deg
      for (i, (l, v)) in data.enumerate() {
        let sweep = 360deg * v / total
        let outer = arc-points(r, r, r, a, a + sweep)
        let inner = arc-points(r, r, ri, a + sweep, a)
        place(polygon(fill: colors.at(i), stroke: 1.2pt + t.background, ..outer, ..inner))
        a += sweep
      }
      place(center + horizon, {
        let c = if hole == auto { fmt(sum) + unit } else { hole }
        align(center, text(weight: 700, size: 1.15em, font: if is-editorial(t) { t.mono } else { t.font }, c))
      })
    }),
    grid(columns: (auto, 1fr, auto, auto), column-gutter: 8pt, row-gutter: 7pt, align: (left + horizon, left + horizon, right + horizon, right + horizon),
      ..data.enumerate().map(((i, (l, v))) => (
        swatch(t, colors.at(i)),
        text(size: 0.86em, l),
        num-text(t, fmt(v) + unit, weight: 600),
        num-text(t, str(calc.round(100 * v / total)) + "%", weight: 400, size: 0.78em),
      )).flatten()
    ),
  ))
}

/// A 10×10 waffle. `data`: array of (label, count) out of `total` (default 100).
#let waffle(data, total: 100, title: none, note: none, cols: 10, cell: 9pt, gap: 2pt, frame: true) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let total = nz(total)
  let colors = ramp(t, data.len())
  let owner = ()
  for (i, (l, v)) in data.enumerate() { owner += (i,) * int(calc.round(v * 100 / total)) }
  panel(t, title: title, note: note, frame: frame, grid(columns: (auto, 1fr), column-gutter: 22pt, align: horizon,
    grid(columns: (cell,) * cols, gutter: gap,
      ..range(100).map(k => {
        let o = owner.at(k, default: none)
        box(width: cell, height: cell, radius: if ed { 0pt } else { 1.5pt },
          fill: if o == none { t.muted } else { colors.at(o) },
          stroke: if o == none and ed { 0.4pt + t.border } else { none })
      })),
    stack(dir: ttb, spacing: 10pt, ..data.enumerate().map(((i, (l, v))) => grid(columns: (auto, 1fr), column-gutter: 8pt, align: horizon,
      swatch(t, colors.at(i), size: 9pt),
      stack(dir: ttb, spacing: 3pt,
        text(size: 1.15em, weight: 700, font: if ed { t.mono } else { t.font }, str(calc.round(v * 100 / total)) + "%"),
        label(t, l, size: 0.78em)),
    ))),
  ))
}

/// A table-shaped heatmap. `rows`: row labels, `cols`: column labels,
/// `values`: one array per row.
#let heatmap(rows, cols, values, title: none, note: none, show-values: true, unit: "", frame: true) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let c = ink(t)
  let flat = values.flatten()
  need(flat, "heatmap")
  let lo = calc.min(..flat)
  let hi = calc.max(..flat)
  panel(t, title: title, note: note, frame: frame, grid(columns: (auto,) + (1fr,) * cols.len(), gutter: 2pt, align: center + horizon,
    [], ..cols.map(cl => pad(bottom: 3pt, label(t, cl, size: 0.72em))),
    ..rows.enumerate().map(((r, rl)) => (
      pad(right: 6pt, align(right, label(t, rl, size: 0.74em))),
      ..values.at(r).map(v => {
        let k = (v - lo) / calc.max(hi - lo, 0.0001)
        let f = tint(t, c, amount: 6% + 94% * k)
        box(width: 100%, height: 18pt, radius: if ed { 0pt } else { 2pt }, fill: f,
          align(center + horizon, if show-values {
            text(size: 0.66em, font: t.mono, fill: on-fill(t, f), fmt(v) + unit)
          }))
      }),
    )).flatten(),
  ))
}

/// GitHub-style contribution grid. `values`: daily counts, oldest first,
/// filled column by column (7 rows = Mon..Sun). `months`: (week index, label).
#let activity(values, title: none, note: none, gap: 2pt, levels: 4, months: none, max-cell: 11pt, frame: true) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let c = ink(t)
  need(values, "activity")
  let hi = calc.max(..values, 1)
  let level-fill(lv) = if lv == 0 { t.muted } else { tint(t, c, amount: 100% * lv / levels) }
  let shade(v) = level-fill(if v == 0 { 0 } else { calc.min(levels, calc.ceil(levels * v / hi)) })
  let weeks = calc.ceil(values.len() / 7)
  panel(t, title: title, note: note, frame: frame, layout(size => {
    let cell = calc.min(max-cell, (size.width - gap * (weeks - 1)) / weeks)
    let sq(f) = box(width: cell, height: cell, radius: if ed { 0pt } else { cell / 5 }, fill: f,
      stroke: if f == t.muted and ed { 0.3pt + t.border } else { none })
    let cols = (cell,) * weeks
    if months != none {
      grid(columns: cols, column-gutter: gap,
        ..months.map(((w, m)) => grid.cell(x: w, y: 0, colspan: calc.min(3, weeks - w), label(t, m, size: 0.66em))))
      v(4pt, weak: true)
    }
    grid(columns: cols, gutter: gap,
      ..range(7).map(r => range(weeks).map(w => {
        let k = w * 7 + r
        if k < values.len() { sq(shade(values.at(k))) } else { [] }
      })).flatten())
    v(8pt, weak: true)
    box(width: cell * weeks + gap * (weeks - 1), align(right,
      label(t, "less", size: 0.66em) + h(4pt) + range(levels + 1).map(l => box(sq(level-fill(l)))).join(h(gap)) + h(4pt) + label(t, "more", size: 0.66em)))
  }))
}

/// Conversion funnel. `data`: array of (stage, count). Bars are centred and
/// the right column shows conversion from the previous stage.
#let funnel(data, title: none, note: none, height: 18pt, frame: true) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let c = ink(t)
  need(data, "funnel")
  let first = nz(data.first().at(1))
  panel(t, title: title, note: note, frame: frame, grid(columns: (auto, 1fr, auto, auto), column-gutter: 12pt, row-gutter: 3pt, align: (left + horizon, center + horizon, right + horizon, right + horizon),
    ..data.enumerate().map(((i, (l, v))) => (
      text(size: 0.86em, l),
      box(width: 100% * v / first, height: height, radius: if ed { 0pt } else { 3pt },
        fill: tint(t, c, amount: 100% - 16% * i)),
      num-text(t, fmt(v), size: 0.8em),
      if i == 0 { label(t, "100%", size: 0.76em) } else {
        let prev = data.at(i - 1).at(1)
        if prev == 0 { label(t, "—", size: 0.76em) } else {
          num-text(t, str(calc.round(100 * v / prev, digits: 1)) + "%", size: 0.76em, weight: 500)
        }
      },
    )).flatten(),
  ))
}

/// Before/after slope chart. `data`: array of (label, before, after).
/// `highlight`: label to emphasise; others turn grey.
#let slope(data, from: "Before", to: "After", title: none, note: none, highlight: none, unit: "", height: 120pt, frame: true) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  need(data, "slope")
  let all = data.map(d => (d.at(1), d.at(2))).flatten()
  let lo = calc.min(..all)
  let hi = calc.max(..all)
  panel(t, title: title, note: note, frame: frame, layout(size => {
    let lw = 92pt
    let x0 = lw
    let x1 = size.width - lw
    let y(v) = 14pt + (height - 14pt) * (1 - (v - lo) / calc.max(hi - lo, 0.0001))
    box(width: size.width, height: height + 6pt, {
      place(dx: x0 - 30pt, dy: 0pt, box(width: 60pt, align(center, label(t, from, size: 0.72em))))
      place(dx: x1 - 30pt, dy: 0pt, box(width: 60pt, align(center, label(t, to, size: 0.72em))))
      for x in (x0, x1) { place(dx: x, dy: 12pt, line(angle: 90deg, length: height - 6pt, stroke: 0.5pt + t.border)) }
      // Push labels apart (min 11pt) so close values don't collide.
      let spread(ys) = {
        let order = range(ys.len()).sorted(key: i => ys.at(i))
        let out = ys
        let prev = none
        for i in order {
          let yy = if prev == none { ys.at(i) } else { calc.max(ys.at(i), prev + 11pt) }
          out.at(i) = yy
          prev = yy
        }
        out
      }
      let ly = spread(data.map(d => y(d.at(1))))
      let ry = spread(data.map(d => y(d.at(2))))
      for (k, (l, a, b)) in data.enumerate() {
        let on = highlight == none or highlight == l
        let c = if not on { tint(t, t.foreground, amount: 25%) } else if highlight != none { ink(t) } else if b >= a { ink(t) } else { t.muted-foreground }
        place(line(start: (x0, y(a)), end: (x1, y(b)), stroke: (paint: c, thickness: if on { 1.5pt } else { 0.9pt })))
        for (x, v) in ((x0, a), (x1, b)) { place(dx: x - 2.5pt, dy: y(v) - 2.5pt, circle(radius: 2.5pt, fill: c)) }
        let tx(body) = text(size: 0.74em, fill: if on { t.foreground } else { t.muted-foreground }, weight: if on and highlight != none { 650 } else { 400 }, body)
        place(dx: 0pt, dy: ly.at(k) - 0.45em, box(width: x0 - 7pt, align(end, tx(l + " " + text(font: t.mono, fmt(a) + unit)))))
        place(dx: x1 + 7pt, dy: ry.at(k) - 0.45em, tx(text(font: t.mono, fmt(b) + unit) + " " + l))
      }
    })
  }))
}

/// 100% stacked horizontal bars. `keys`: segment names; rows: (label, (values..)).
#let stack-bar(keys, ..rows, title: none, note: none, height: 14pt, frame: true) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let colors = ramp(t, keys.len())
  panel(t, title: title, note: note, frame: frame, {
    grid(columns: (auto, 1fr), column-gutter: 12pt, row-gutter: 8pt, align: (left + horizon, left + horizon),
      ..rows.pos().map(((l, vals)) => {
        let sum = nz(vals.sum())
        (text(size: 0.86em, l),
         box(width: 100%, height: height, clip: true, radius: if ed { 0pt } else { 3pt },
          stack(dir: ltr, ..vals.enumerate().map(((i, v)) => box(width: 100% * v / sum, height: height, fill: colors.at(i),
            stroke: if i > 0 { (left: 1pt + t.background) } else { none },
            align(center + horizon, if v / sum >= 0.1 {
              text(size: 0.66em, font: t.mono, weight: 600, fill: on-fill(t, colors.at(i)), str(calc.round(100 * v / sum)) + "%")
            }))))))
      }).flatten())
    v(10pt)
    legend(t, keys.enumerate().map(((i, k)) => (colors.at(i), k)))
  })
}

/// Uptime strip, one bar per day. `days` is a string ("o" up, "w" degraded,
/// "x" down, "." no data), e.g. "ooooowoooxooo".
#let uptime(days, label-text: none, title: none, note: none, height: 22pt, frame: true) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let chars = days.clusters()
  let up = chars.filter(ch => ch == "o").len()
  let w = chars.filter(ch => ch == "w").len()
  let counted = chars.filter(ch => ch != ".").len()
  let pct = 100 * (up + 0.5 * w) / calc.max(counted, 1)
  // Editorial: healthy days recede to grey and incidents take the accent.
  let col(ch) = if ed {
    if ch == "o" { tint(t, t.foreground, amount: 22%) } else if ch == "w" { tint(t, ink(t), amount: 50%) } else if ch == "x" { ink(t) } else { t.muted }
  } else {
    if ch == "o" { t.success } else if ch == "w" { t.warning } else if ch == "x" { t.danger } else { t.muted }
  }
  panel(t, title: title, note: note, frame: frame, {
    grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
      if label-text != none { text(weight: 600, size: 0.9em, label-text) },
      num-text(t, str(calc.round(pct, digits: 2)) + "% uptime", size: 0.8em, weight: 600))
    v(6pt)
    grid(columns: (1fr,) * chars.len(), column-gutter: if chars.len() > 60 { 1pt } else { 2pt },
      ..chars.map(ch => box(width: 100%, height: height, radius: if ed { 0pt } else { 1pt }, fill: col(ch))))
    v(4pt)
    grid(columns: (1fr, 1fr), label(t, str(chars.len()) + " days ago", size: 0.7em), align(right, label(t, "today", size: 0.7em)))
  })
}

/// A compact Gantt chart. `tasks`: (label, start, length) in `unit`s from 0.
/// A length of 0 draws a milestone. `today` draws a marker line.
#let gantt(..tasks, span: auto, unit: "W", today: none, title: none, note: none, frame: true) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let c = ink(t)
  let tasks = tasks.pos()
  need(tasks, "gantt")
  let span = nz(if span == auto { calc.max(..tasks.map(k => k.at(1) + k.at(2))) } else { span })
  let rh = 16pt
  panel(t, title: title, note: note, frame: frame, layout(size => {
    let lw = 86pt
    let w = size.width - lw
    let x(u) = lw + w * u / span
    box(width: size.width, height: (tasks.len() + 1) * rh + 4pt, {
      for u in range(span) {
        place(dx: x(u), dy: 0pt, box(width: w / span, align(center, label(t, unit + str(u + 1), size: 0.66em))))
        place(dx: x(u), dy: rh - 2pt, line(angle: 90deg, length: tasks.len() * rh + 4pt, stroke: (paint: t.border, thickness: 0.4pt, dash: if ed { (1.5pt, 1.5pt) } else { none })))
      }
      for (i, (l, s, d)) in tasks.enumerate() {
        let yy = rh * (i + 1) + 2pt
        place(dx: 0pt, dy: yy, box(height: rh, align(horizon, text(size: 0.78em, l))))
        if d == 0 {
          place(dx: x(s) - 3.5pt, dy: yy + rh / 2 - 3.5pt, rotate(45deg, square(size: 7pt, fill: t.foreground)))
        } else {
          place(dx: x(s) + 1pt, dy: yy + 3pt, rect(width: w * d / span - 2pt, height: rh - 6pt, fill: if today != none and s + d <= today { tint(t, c, amount: 40%) } else { c }, radius: if ed { 0pt } else { 3pt }))
        }
      }
      if today != none {
        place(dx: x(today), dy: rh - 4pt, line(angle: 90deg, length: tasks.len() * rh + 6pt, stroke: 1pt + t.danger))
        place(dx: x(today) + 2pt, dy: rh * (tasks.len() + 1) - 4pt, text(size: 0.62em, fill: t.danger, font: t.mono, "today"))
      }
    })
  }))
}
