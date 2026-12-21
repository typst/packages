// Vector rhythm marks for both staves. One stem per event, even for chords.
#import "@preview/cetz:0.5.2": draw as d
#import "layout.typ": label
#import "constants.typ": palette
#let ink = palette.ink
#let fine = 0.65pt + ink

#let dot(x, y, r: 1) = d.circle((x, y), radius: r, fill: ink, stroke: none)

#let oval(x, y, open: false, small: false) = {
  let r = if small { 2.3 } else { 3.4 }
  let pts = range(24).map(i => {
    let a = i * 15deg
    let u = r * calc.cos(a)
    (x + u, y + u * 0.23 + 0.69 * r * calc.sin(a))
  })
  d.line(..pts, close: true, fill: if open { none } else { ink },
    stroke: if open { 1.15pt + ink } else { 0.4pt + ink })
}

#let rest(e, y) = {
  let x = e.x
  if e.duration in ("1", "2") {
    let base = if e.duration == "1" { y + 6 } else { y }
    d.line((x - 4.5, base), (x + 4.5, base), stroke: fine)
    d.rect((x - 3.6, base), (x + 3.6, base + if e.duration == "1" { -3 } else { 3 }), fill: ink, stroke: none)
  } else if e.duration == "4" {
    d.line((x - 2, y + 8), (x + 2, y + 3), (x - 0.8, y - 1), (x + 2, y - 4),
      (x - 2.6, y - 1), (x + 0.4, y + 3), close: true, fill: ink, stroke: fine)
    d.bezier((x + 2, y - 4), (x - 0.3, y - 8), (x - 3, y - 2), (x - 3, y - 5), stroke: 1.55pt + ink)
  } else {
    let top = y + 5 + 2 * (e.levels - 1)
    d.line((x + 3, top), (x - 1, top - 7 - 5*e.levels), stroke: 0.9pt + ink)
    for i in range(e.levels) {
      let v = top - 5*i
      let u = x + 3 - 20*i/(7 + 5*e.levels)
      dot(u - 4.6, v, r: 1.55)
      d.bezier((u - 5, v - 0.6), (u, v), (u - 3, v - 2.2), stroke: fine)
    }
  }
}

#let dots(e, y, both) = {
  let pos = if both and not e.rest {
    let top = e.heads.last().step
    y + (if calc.rem(top, 2) == 0 { top + 1 } else { top }) * 3
  } else { y + 2 }
  let offset = if both and not e.rest and e.heads.any(h => h.shift > 0) { 13 } else { 6 }
  for i in range(e.dots) { dot(e.x + offset + 3*i, pos, r: 0.85) }
}

// A triplet forms its own beam group. Rests and long notes interrupt beams.
#let groups(events) = {
  let out = ()
  for (i, e) in events.enumerate() {
    let prev = events.at(i - 1, default: none)
    if i > 0 and not e.rest and not prev.rest and e.levels > 0 and prev.levels > 0 and (
      (prev.triplet == none and e.triplet == none and prev.group == e.group)
      or (e.triplet != none and e.triplet == prev.triplet)
    ) {
      out.last().push(e)
    } else { out.push((e,)) }
  }
  out
}

#let flag(x, y, dir, level) = {
  let a = y - dir*level*4
  d.bezier((x, a), (x + 4, a - dir*10), (x + 1, a - dir*4), (x + 8, a - dir*4),
    stroke: 1.45pt + ink)
}

#let stem-geometry(g, baseline, both) = {
  if not both { return (-1, baseline - 23) }
  if g.first().rest { return (1, baseline + 12) }
  let lo = calc.min(..g.map(e => e.heads.first().step))
  let hi = calc.max(..g.map(e => e.heads.last().step))
  let dir = if lo + hi < 8 { 1 } else { -1 }
  let reach = if g.len() == 1 and hi - lo > 5 and g.first().levels == 0 { 13 } else { 20 }
  let beam-y = if dir > 0 { baseline + calc.max(12, hi*3 + reach) }
    else { baseline + calc.min(12, lo*3 - reach) }
  (dir, beam-y)
}

#let bounds(bars) = {
  let (low, high) = (0, 24)
  for m in bars {
    for g in groups(m.beats) {
      if g.first().rest { continue }
      let (_, y) = stem-geometry(g, 0, true)
      if g.first().duration != "1" {
        low = calc.min(low, y - 1.2)
        high = calc.max(high, y + 1.2)
      }
      for e in g {
        for h in e.heads {
          let pad = if h.sign { 7 } else { 4 }
          low = calc.min(low, h.step*3 - pad)
          high = calc.max(high, h.step*3 + pad)
        }
        if "grace-head" in e {
          low = calc.min(low, e.grace-head.step*3 - 5)
          high = calc.max(high, e.grace-head.step*3 + 12)
        }
      }
    }
  }
  (low, high)
}

// baseline is the bottom line of the corresponding staff.
#let draw(events, baseline, both) = {
  for g in groups(events) {
    let (dir, beam-y) = stem-geometry(g, baseline, both)
    let stem-x(e) = e.x + if not both { 0 } else if dir > 0 { 3 } else {
      if e.heads.any(h => h.shift > 0) { 3 } else { -3 }
    }
    for (j, e) in g.enumerate() {
      let mid = baseline + if both { 12 } else { -12 }
      dots(e, if both and not e.rest { baseline } else { mid }, both)
      if e.rest {
        rest(e, mid)
        continue
      }
      let x = stem-x(e)
      let base = if not both { baseline - 6 }
        else if dir > 0 { baseline + e.heads.first().step*3 }
        else { baseline + e.heads.last().step*3 }
      if not both and e.duration in ("1", "2") {
        oval(e.x, base - 2.5, open: true)
      }
      if e.duration == "1" { continue }
      if not both and e.duration == "2" { base -= 5 }
      d.line((x, base), (x, beam-y), stroke: fine)
      for level in range(e.levels) {
        let yy = beam-y - dir*level*4
        if g.len() == 1 {
          flag(x, beam-y, dir, level)
          continue
        }
        let has-prev = j > 0 and g.at(j - 1).levels > level
        let has-next = j + 1 < g.len() and g.at(j + 1).levels > level
        if has-next or not has-prev {
          let end = if has-next { stem-x(g.at(j + 1)) }
            else if j == 0 { x + calc.min(5, (stem-x(g.at(1)) - x)*0.45) }
            else { x - calc.min(5, (x - stem-x(g.at(j - 1)))*0.45) }
          d.line((x, yy), (end, yy), stroke: 2.25pt + ink)
        }
      }
    }
  }
}

#let tuplets(events, y) = {
  for (i, e) in events.enumerate() {
    if "tuplet" in e {
      let (a, b) = (e.x - 2, events.at(i+2).x + 2)
      let mid = (a+b)/2
      d.line((a, y - 2.8), (a, y), (mid - 4, y), stroke: fine)
      d.line((mid + 4, y), (b, y), (b, y - 2.8), stroke: fine)
      d.content((mid, y), label("3", size: 9, italic: true, bold: true))
    }
  }
}
