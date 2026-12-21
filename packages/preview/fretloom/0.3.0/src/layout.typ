// Coordinates are in points. Only the measurement pass needs a Typst context.
#import "pitch.typ"
#import "techniques.typ" as fx
#import "frets.typ"
#import "timing.typ": ppq
#import "constants.typ": palette

#let label(body, size: 9, bold: false, italic: false) = text(
  size: size * 1pt, weight: if bold { "bold" } else { "regular" },
  style: if italic { "italic" } else { "normal" }, fill: palette.ink, body,
)
#let width(body) = measure(body).width / 1pt
#let number(fret, fs) = frets.number(fret, size: fs)
#let signature-width(time) = calc.max(..time.map(n => width(label(str(n), size: 13, bold: true)))) + 6
#let tuning-width(strings) = calc.max(..strings.map(s => width(label(s.label, size: 7)))) + 5

#let prepare(bars, strings, capo, both, fs) = {
  for (mi, bar) in bars.enumerate() {
    let m = if both { pitch.spell(bar, strings, capo) } else { bar }
    let repeat-left = if m.left-repeat { 8 } else { 0 }
    let repeat-right = if m.right-repeat { 8 } else if m.at("double-bar", default: false) { 4 } else { 0 }
    let signature = if m.change { signature-width(m.time) } else { 0 }
    let events = ()
    for e in m.beats {
      let left = 4.0
      let right = 4.0
      if both {
        left = calc.max(left, e.acc-width + 5)
        if e.heads.any(h => h.shift != 0) { right += 6 }
      }
      for (j, n) in e.notes.enumerate() {
        let figure = fx.fret-label(n)
        let half = width(number(figure, fs))/2 + 1.1
        e.notes.at(j).figure = figure
        e.notes.at(j).half = half
        left = calc.max(left, half)
        right = calc.max(right, half)
        if n.points != () { right = calc.max(right, half + fx.bend-width(n.points)) }
        if n.tech.at("harmonic", default: false) != false { left = calc.max(left, 9); right = calc.max(right, 9) }
        if fx.slide-ends.any(k => k.starts-with("slide-in") and n.tech.at(k, default: false)) {
          left = calc.max(left, half + 8)
        }
        if fx.slide-ends.any(k => k.starts-with("slide-out") and n.tech.at(k, default: false)) {
          right = calc.max(right, half + 10)
        }
        if n.vibrato { right = calc.max(right, 12) }
        if n.local.len() > 0 { right = calc.max(right, half + 5) }
        if n.tech.at("palm-mute", default: false) { right = calc.max(right, 16) }
        if n.tech.at("let-ring", default: false) { right = calc.max(right, 24) }
      }
      if "grace" in e {
        e.grace-half = width(number(e.grace.fret, 7))/2 + 1
        e.grace-gap = left + calc.max(8, width(number(e.grace.fret, 7))/2 + 3)
        left = e.grace-gap + calc.max(5, width(number(e.grace.fret, 7))/2)
        if both and e.grace-head.sign { left += 5 }
      }
      if e.incoming != () { left += 2 }
      if e.outgoing != () { right += 4 }
      if e.dots > 0 { right += 3 * e.dots }
      if e.levels > 0 {
        // A short value within a beam group has no flag to clear.
        let shared = (e.index - 1, e.index + 1).any(j => {
          if j < 0 or j >= m.beats.len() { return false }
          let b = m.beats.at(j)
          not b.rest and b.levels > 0 and b.group == e.group and b.triplet == e.triplet
        })
        if not shared { right = calc.max(right, if both { 9 } else { 7 }) }
      }
      for field in ("chord", "dynamic") {
        if field in e {
          let half = width(label(e.at(field), bold: true, italic: field == "dynamic", size: 10))/2
          left = calc.max(left, half)
          right = calc.max(right, half)
        }
      }
      events.push(e + (left: left, right: right))
    }
    let first = if events == () { 0 } else { events.first().left }
    let fixed = repeat-left + signature + 4 + first + repeat-right
    let minimum = fixed
    for (i, e) in events.enumerate() {
      let next = events.at(i + 1, default: none)
      let gap = e.right + if next == none { 5 } else { next.left + 2 }
      events.at(i).gap = gap
      minimum += gap
    }
    let min-bar = if "marker" in m { width(label(m.marker, size: 9, bold: true)) + 10 } else { 0 }
    if "number" in m {
      let harmony-width = width(label(m.at("harmony", default: ""), size: 9.6, bold: true))
      min-bar = calc.max(min-bar, 21 + harmony-width)
    }
    if "text" in m { min-bar = calc.max(min-bar, width(label(m.text, size: 8, italic: true)) + 4) }
    if "ending" in m { min-bar = calc.max(min-bar, 18) }
    if events == () { min-bar = calc.max(min-bar, fixed + 18) }
    if min-bar > minimum {
      if events == () { fixed = min-bar }
      else { events.last().gap += min-bar - minimum }
      minimum = min-bar
    }
    bars.at(mi) = m + (beats: events, fixed: fixed, minimum: minimum, signature: signature,
      offset: repeat-left + signature + 4 + first, repeat-inset: repeat-left)
  }
  bars
}

// By default space events linearly in time. Compact tablature can supply
// optical weights without mutating the timeline.
#let weight(e) = e.at("weight", default: e.ticks)
// Solve sum(max(gap_i, k * weight_i)) = available by freezing constrained gaps.
// Each iteration fixes at least one more event, or returns the common scale.
#let spacing(events, available) = {
  let free = events
  while free.len() > 0 {
    let k = available / free.map(weight).sum()
    let tight = free.filter(e => e.gap > k * weight(e))
    if tight == () { return k }
    available -= tight.map(e => e.gap).sum()
    free = free.filter(e => e.gap <= k * weight(e))
  }
  0
}

#let fit(bars, prefix, limit, compact, info-width) = {
  let events = bars.map(m => m.beats).flatten()
  let fixed = prefix + bars.map(m => m.fixed).sum()
  let natural = fixed + events.map(e => calc.max(e.gap, 26 * e.ticks / ppq)).sum(default: 0)
  let target = if compact or limit == float.inf {
    calc.min(limit, calc.max(prefix + info-width, natural))
  } else { limit }
  let k = spacing(events, target - fixed)
  let extra = if events.len() == 0 { (target - fixed) / bars.len() } else { 0 }
  let x = prefix
  for (i, m) in bars.enumerate() {
    let start = x
    x += m.offset
    for (j, e) in m.beats.enumerate() {
      let span = calc.max(e.gap, weight(e) * k)
      m.beats.at(j) += (x: x, span: span)
      x += span
    }
    x += m.fixed - m.offset + extra
    bars.at(i) = m + (x: start, end: x)
  }
  (bars: bars, width: x, prefix: prefix)
}

#let systems(bars, prefix, limit, per-line, compact: false, info-width: 0) = {
  let lines = ()
  let row = ()
  let used = prefix
  for m in bars {
    let needed = prefix + calc.max(m.minimum, if m.index == 0 { info-width } else { 0 })
    assert(needed <= limit + 0.001, message: "measure " + str(m.index + 1)
      + ": minimum width " + str(calc.round(needed, digits: 2)) + "pt exceeds available " + str(limit) + "pt")
    if row.len() >= per-line or used + m.minimum > limit + 0.001 {
      lines.push(fit(row, prefix, limit, compact, if lines == () { info-width } else { 0 }))
      row = ()
      used = prefix
    }
    row.push(m)
    used += m.minimum
  }
  if row != () { lines.push(fit(row, prefix, limit, compact, if lines == () { info-width } else { 0 })) }
  lines
}
