#import "../theme.typ": theme-state, tint, fill-height
#import "../look.typ": is-editorial, ink, label as quiet-label, nz, need, two-plus

#let fmt-unit(v, unit) = {
  let s = if type(v) == float and calc.fract(v) != 0 { str(calc.round(v, digits: 1)) } else { str(v) }
  s + unit
}

/// A tiny line chart, sized to sit inline or in a stat tile.
#let sparkline(values, width: 60pt, height: 16pt, color: auto, fill: true) = context {
  let t = theme-state.get()
  let c = if color == auto { ink(t) } else { color }
  need(values, "sparkline")
  let values = two-plus(values)
  let lo = calc.min(..values)
  let hi = calc.max(..values)
  let span = if hi == lo { 1 } else { hi - lo }
  let n = values.len()
  let pts = values.enumerate().map(((i, v)) => (
    width * i / (n - 1),
    height - height * (v - lo) / span,
  ))
  box(width: width, height: height, {
    if fill {
      place(polygon(fill: tint(t, c, amount: 14%), stroke: none, (0pt, height), ..pts, (width, height)))
    }
    place(curve(stroke: (paint: c, thickness: 1.1pt, join: "round", cap: "round"), curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p))))
  })
}

/// A KPI tile: label, big value, optional change and sparkline.
/// `delta` is a number; positive is good unless `invert: true`.
#let stat(label, value, delta: none, unit: "%", invert: false, trend: none, caption: none) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  block(width: 100%, height: fill-height(), breakable: false, fill: t.card, stroke: (paint: t.border, thickness: 0.6pt, dash: if ed { (3pt, 2pt) } else { none }), radius: t.radius * 1.5, inset: 14pt, {
    quiet-label(t, label, size: 0.82em)
    v(0.45em, weak: true)
    // The sparkline takes whatever width the value leaves (max 60pt), so
    // narrow tiles never overlap; below 24pt it is dropped.
    grid(columns: (auto, 1fr), column-gutter: 8pt, align: (left + bottom, right + bottom),
      text(size: 1.75em, weight: 700, tracking: -0.02em, value),
      if trend != none { layout(size => if size.width >= 24pt {
        sparkline(trend, width: calc.min(60pt, size.width), color: if ed { auto } else if delta != none and (delta >= 0) != invert { t.success } else if delta != none { t.danger } else { auto })
      }) },
    )
    if delta != none or caption != none {
      v(0.4em, weak: true)
      if delta != none {
        let good = (delta >= 0) != invert
        let c = if good { t.success } else { t.danger }
        text(size: 0.82em, weight: 600, fill: c, (if delta >= 0 { "+" } else { "−" }) + fmt-unit(calc.abs(delta), unit))
        h(4pt)
      }
      if caption != none { text(size: 0.82em, fill: t.muted-foreground, caption) }
    }
  })
}

/// Horizontal bars. `data` is an array of (label, value) pairs.
#let bar-chart(data, max: auto, unit: "", color: auto, height: 7pt) = context {
  let t = theme-state.get()
  let c = if color == auto { ink(t) } else { color }
  let r = if is-editorial(t) { 0pt } else { height / 2 }
  need(data, "bar-chart")
  let m = nz(if max == auto { calc.max(..data.map(d => d.at(1))) } else { max })
  grid(
    columns: (auto, 1fr, auto), column-gutter: 10pt, row-gutter: 8pt, align: (left + horizon, left + horizon, right + horizon),
    ..data.map(((label, v)) => (
      text(size: 0.88em, label),
      box(width: 100%, height: height, radius: r, fill: t.muted,
        box(width: 100% * (v / m), height: height, radius: r, fill: c)),
      text(size: 0.88em, weight: 600, font: t.mono, fmt-unit(v, unit)),
    )).flatten(),
  )
}

/// Progress toward a target, 0–1 or `value` of `max`.
#let meter(value, max: 1, label: none, color: auto, height: 6pt) = context {
  let t = theme-state.get()
  let c = if color == auto { ink(t) } else { color }
  let rad = if is-editorial(t) { 0pt } else { height / 2 }
  let r = if max == 0 { 0 } else { calc.clamp(value / max, 0, 1) }
  block(width: 100%, {
    if label != none {
      grid(columns: (1fr, auto), text(size: 0.88em, label), text(size: 0.88em, weight: 600, font: t.mono, str(calc.round(r * 100)) + "%"))
      v(0.4em, weak: true)
    }
    box(width: 100%, height: height, radius: rad, fill: t.muted,
      box(width: 100% * r, height: height, radius: rad, fill: c))
  })
}

/// A feature comparison table. `rows` are (feature, ..cells); cells may be
/// `true` (check), `false` (dash) or any content.
#let compare(columns, ..rows) = context {
  let t = theme-state.get()
  let cell(v) = if v == true { text(fill: t.success, weight: 700)[✓] } else if v == false { text(fill: t.muted-foreground)[—] } else { v }
  table(
    columns: (1fr,) + (auto,) * columns.len(),
    align: (x, y) => if x == 0 { left } else { center },
    [], ..columns,
    ..rows.pos().map(r => (r.at(0), ..r.slice(1).map(cell))).flatten(),
  )
}
