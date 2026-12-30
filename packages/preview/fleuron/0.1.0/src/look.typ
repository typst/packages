// Shared drawing helpers. Every component goes through these so the same call
// renders in the clean look (zinc, stone, midnight) or the editorial look
// (paper, ink) depending on the active theme.
#import "theme.typ": tint

/// True when the active theme uses the editorial (mdxcn-like) look.
#let is-editorial(t) = t.at("look", default: "clean") == "editorial"

/// The main data colour: `chart` if the theme sets one, else `primary`.
#let ink(t) = t.at("chart", default: t.primary)

/// `n` shades of the data colour, strongest first, for multi-series charts.
#let ramp(t, n, base: auto) = {
  let c = if base == auto { ink(t) } else { base }
  let steps = (100%, 62%, 38%, 22%, 12%, 6%)
  range(n).map(i => if i == 0 { c } else { tint(t, c, amount: steps.at(calc.min(i, steps.len() - 1))) })
}

/// A quiet label: sans and medium in the clean look, lowercase mono in the editorial look.
#let label(t, body, size: 0.8em) = if is-editorial(t) {
  text(font: t.mono, size: size, fill: t.muted-foreground, if type(body) == str { lower(body) } else { body })
} else {
  text(size: size, fill: t.muted-foreground, weight: 500, body)
}

/// Numbers in tables and chart labels.
#let num-text(t, body, size: 0.82em, weight: 600) = text(font: t.mono, size: size, weight: weight, body)

/// Format a number: thousands separators, at most `digits` decimals.
#let fmt(v, digits: 1, sep: ",") = {
  let neg = v < 0
  let a = calc.abs(v)
  let r = calc.round(a, digits: digits)
  let whole = calc.floor(r)
  let frac = r - whole
  let ws = str(int(whole))
  let parts = ()
  while ws.len() > 3 {
    parts.insert(0, ws.slice(ws.len() - 3))
    ws = ws.slice(0, ws.len() - 3)
  }
  parts.insert(0, ws)
  let s = parts.join(sep)
  if frac > 0.0000001 {
    let f = str(calc.round(frac, digits: digits))
    s += f.slice(1)
  }
  (if neg { "−" } else { "" }) + s
}

/// Round `x` up to a "nice" number for axis steps (1, 2, 2.5, 5 × 10^k).
#let nice-step(raw) = {
  if raw <= 0 { return 1 }
  let mag = calc.pow(10.0, calc.floor(calc.log(raw, base: 10)))
  let n = raw / mag
  let m = if n <= 1 { 1 } else if n <= 2 { 2 } else if n <= 2.5 { 2.5 } else if n <= 5 { 5 } else { 10 }
  m * mag
}

/// Axis bounds and ticks for values between lo and hi.
#let nice-axis(lo, hi, ticks: 4, zero: true) = {
  let lo = if zero { calc.min(lo, 0) } else { lo }
  let hi = if hi == lo { lo + 1 } else { hi }
  let step = nice-step((hi - lo) / ticks)
  let a = calc.floor(lo / step) * step
  let b = calc.ceil(hi / step) * step
  let n = int(calc.round((b - a) / step))
  (lo: a, hi: b, ticks: range(n + 1).map(i => a + i * step))
}

/// The frame every figure sits in.
/// Clean: a card with an optional bold title. Editorial: a dashed hairline
/// frame with corner ticks and the title set into the top edge, lowercase.
#let panel(t, title: none, note: none, inset: 14pt, frame: true, body) = {
  if not frame { return body }
  let ed = is-editorial(t)
  if ed {
    let top-in = inset + if title != none { 2pt } else { 0pt }
    let tick = 5pt
    let st = 0.8pt + t.muted-foreground
    // Solid L-shaped ticks on the four corners of the dashed frame.
    let corner(al, dx, dy, sx, sy) = place(al, dx: dx, dy: dy, box(width: tick, height: tick, {
      place(if sy > 0 { top } else { bottom } + left, line(length: tick, stroke: st))
      place(top + if sx > 0 { left } else { right }, line(angle: 90deg, length: tick, stroke: st))
    }))
    let cap(body) = box(fill: t.background, inset: (x: 4pt),
      text(font: t.mono, size: 0.78em, fill: t.muted-foreground, if type(body) == str { lower(body) } else { body }))
    block(width: 100%, breakable: false, above: if title != none or note != none { 1.9em } else { 1.4em }, below: 1.2em,
      stroke: (paint: t.border, thickness: 0.6pt, dash: (3pt, 2pt)),
      inset: (x: inset, top: top-in, bottom: inset), {
        corner(top + left, -inset, -top-in, 1, 1)
        corner(top + right, inset, -top-in, -1, 1)
        corner(bottom + left, -inset, inset, 1, -1)
        corner(bottom + right, inset, inset, -1, -1)
        if title != none { place(top + left, dx: -4pt, dy: -top-in - 0.55em, cap(title)) }
        if note != none { place(top + right, dx: 4pt, dy: -top-in - 0.55em, cap(note)) }
        body
      })
  } else {
    block(width: 100%, breakable: false, above: 1.2em, below: 1.2em,
      fill: t.card, stroke: 0.6pt + t.border, radius: t.radius * 1.5, inset: inset, {
        if title != none or note != none {
          grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
            text(weight: 650, size: 0.95em, title),
            if note != none { text(size: 0.8em, fill: t.muted-foreground, note) })
          v(10pt, weak: true)
        }
        body
      })
  }
}

/// Text colour that reads on top of `fill`: the lighter or darker of the
/// theme's foreground and background, by perceived lightness.
#let on-fill(t, fill) = {
  let l(c) = oklab(c).components().at(0)
  let (light, dark) = if l(t.background) > l(t.foreground) { (t.background, t.foreground) } else { (t.foreground, t.background) }
  if l(fill) < 66% { light } else { dark }
}

/// A small legend swatch.
#let swatch(t, c, size: 7pt) = box(width: size, height: size, baseline: 0.5pt, fill: c,
  radius: if is-editorial(t) { 0pt } else { 2pt })

/// An inline legend: pairs of (colour, label).
#let legend(t, items) = {
  set par(leading: 0.5em)
  items.map(((c, l)) => box(swatch(t, c) + h(4pt) + label(t, l))).join(h(12pt))
}

// Guards for chart data: a safe divisor, a clear error for empty data, and
// a single point doubled into a flat line so `n - 1` never divides by zero.
#let nz(x) = if x == 0 { 1 } else { x }
#let need(items, what) = assert(items.len() > 0, message: "fleuron: " + what + " needs at least one value")
#let two-plus(values) = if values.len() == 1 { values * 2 } else { values }
