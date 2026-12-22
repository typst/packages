#import "@preview/cetz:0.5.2": draw as d
#import "layout.typ": label, number
#import "rhythm.typ": fine, dot, ink

#let rule = 0.38pt + rgb("#61616a")
#let bar-stroke = 0.6pt + ink

#let boundary(x, bottom, top, both, sp, start: false, end: false, double: false, final: false) = {
  let heavy = start or end or final
  d.line((x, bottom), (x, top), stroke: if heavy { 1.8pt + ink } else { bar-stroke })
  if double and not heavy or (final and not start and not end) {
    d.line((x - 3, bottom), (x - 3, top), stroke: bar-stroke)
  }
  for dir in (-1, 1) {
    if (dir == -1 and end) or (dir == 1 and start) {
      let u = x + 3.2*dir
      d.line((u, bottom), (u, top), stroke: bar-stroke)
      for i in (-1, 1) {
        dot(x + 6*dir, bottom + (2.5+i)*sp, r: 1.15)
        if both { dot(x + 6*dir, top - 12 + i*3, r: 1.1) }
      }
    }
  }
}

#let signature(x, y, time, gap) = {
  for (i, v) in time.enumerate() {
    d.content((x, y + (1 - 2*i)*gap), label(str(v), size: 13, bold: true))
  }
}

// Leave actual gaps instead of covering the strings with a background colour.
#let strings(m, sp, fs) = {
  for s in range(1, 7) {
    let y = -(s - 1)*sp
    let start = m.x
    if m.change and s not in (1, 6) {
      if m.repeat-inset > 0 {
        d.line((m.x, y), (m.x + m.repeat-inset, y), stroke: rule)
      }
      start += m.repeat-inset + m.signature
    }
    let sliding = false
    for e in m.beats {
      if "grace" in e and e.grace.string == s {
        let gx = e.x - e.grace-gap
        let half = e.grace-half
        if gx - half > start { d.line((start, y), (gx - half, y), stroke: rule) }
        sliding = e.grace.at("transition", default: none) == "slide"
        d.content((gx, y), number(e.grace.fret, 7))
        start = gx + half
      }
      let n = e.notes.find(n => n.string == s)
      if n != none {
        if not sliding and e.x - n.half > start { d.line((start, y), (e.x - n.half, y), stroke: rule) }
        if "grace" in e and e.grace.string == s and e.grace.at("transition", default: none) == "slide" {
          let dy = if n.fret > e.grace.fret { 1.6 } else { -1.6 }
          d.line((start, y - dy), (e.x - n.half, y + dy), stroke: fine)
        }
        d.content((e.x, y), number(n.figure, fs))
        start = e.x + n.half
        sliding = e.outgoing.any(l => l.string == s and l.kind.starts-with("slide"))
      }
    }
    d.line((start, y), (m.end, y), stroke: rule)
  }
}

#let slur(a, b, y, dir: 1, split: 0) = {
  let h = dir*calc.min(4.2, calc.max(2.5, (b - a)*0.23))
  let left = if split == -1 { y + h } else { y }
  let right = if split == 1 { y + h } else { y }
  d.bezier((a, left), (b, right), (a + (b - a)*0.22, y + h), (b - (b - a)*0.22, y + h), stroke: fine)
}

#let bend-color = rgb("#944226")
#let accent-color = rgb("#10645e")
#let bend-label(v) = {
  if v == 1 { "1" }
  else if v == 0.5 { "½" }
  else if v == 0.25 { "¼" }
  else if v == 1.5 { "1½" }
  else { str(v) }
}

#let tip(x, y, dir) = {
  d.line((x - 1.65, y - 3.5*dir), (x, y), (x + 1.65, y - 3.5*dir),
    close: true, fill: bend-color, stroke: none)
}

// A solid rise/fall represents a pitch change, a dashed segment a hold.
// Keep the complete sequence, including multiple changes in a single event.
#let bend(e, n, y, top) = {
  let points = n.points
  let a = e.x + n.half + 0.65
  let b = e.x + e.span - 3
  let guide = (paint: bend-color, thickness: 0.55pt, dash: (2pt, 1.6pt))
  let stroke = 0.82pt + bend-color
  let amount(x, v) = d.content((x, top + 21),
    text(size: 7.4pt, weight: "bold", fill: bend-color, bend-label(v)))
  if points == () {
    if n.hold > 0 {
      d.line((e.x - n.half, top + 14), (b, top + 14), stroke: guide)
      d.content((e.x, top + 20), text(size: 6.5pt, fill: bend-color, "(" + bend-label(n.hold) + ")"))
    }
    return
  }
  let peak = calc.max(..points.map(p => p.last()))
  let height(v) = top + 5 + 9*v/peak
  let pre = points.first().last()
  if pre > 0 {
    d.line((a, y + 1), (a, height(pre)), stroke: stroke)
    tip(a, height(pre), 1)
    amount(a, pre)
  }
  for i in range(1, points.len()) {
    let (p0, v0) = points.at(i - 1)
    let (p1, v1) = points.at(i)
    let u = a + (b - a)*p0/12
    let v = a + (b - a)*p1/12
    let from = if i == 1 and v0 == 0 { y + 1 } else { height(v0) }
    let to = height(v1)
    if v1 == v0 {
      if v1 > 0 { d.line((u, from), (v, to), stroke: guide) }
    } else {
      let dir = if v1 > v0 { 1 } else { -1 }
      d.bezier((u, from), (v, to - dir*1.3), (v, from), stroke: stroke)
      tip(v, to, dir)
      if dir > 0 or v1 > 0 { amount(v, v1) }
      else { d.content((v - 3.5, top + 5), text(size: 6.5pt, fill: bend-color, style: "italic", "R")) }
    }
  }
}

#let articulation(e, n, y, top) = {
  let x = e.x
  let t = n.tech
  if n.points != () or n.hold > 0 { bend(e, n, y, top) }
  if n.vibrato {
    let yy = top + if n.points == () and n.hold == 0 { 10 } else { 29 }
    let size = calc.max(11, calc.min(30, e.span - 4))
    let count = 2 * calc.max(3, calc.floor(size / 4))
    for i in range(count) {
      let u = x - 2 + i*size/count
      d.bezier((u, yy), (u + size/count, yy),
        (u + size/(2*count), yy + if calc.even(i) { 2.4 } else { -2.4 }), stroke: 0.95pt + ink)
    }
  }
  let harmonic = t.at("harmonic", default: false)
  if harmonic != false {
    d.content((x, top + 10), label(if harmonic == "natural" { "N.H." } else { "A.H." }, size: 7, italic: true))
  }
  for dir in (-1, 1) {
    let suffix = if dir > 0 { "up" } else { "down" }
    if t.at("slide-out-" + suffix, default: false) {
      d.line((x + n.half, y - dir*1.8), (x + n.half + 9, y + dir*2.4), stroke: 0.86pt + ink)
    }
    if t.at("slide-in-" + suffix, default: false) {
      d.line((x - n.half - 8, y - dir*2.4), (x - n.half, y + dir*1.8), stroke: 0.86pt + ink)
    }
  }
  for key in n.local {
    if key in ("hammer-on", "pull-off") {
      slur(x - 3, x + 4, y + 3)
      d.content((x, top + 9), label(if key == "hammer-on" { "H" } else { "P" }, size: 7, italic: true))
    } else {
      let dy = if key == "slide-up" { 1.7 } else { -1.7 }
      d.line((x + n.half, y - dy), (x + n.half + 4, y + dy), stroke: fine)
    }
  }
}

// Only neighbors within the current system are connected. Continuations end
// at the margins of the music, clear of clefs, signatures and repeat dots.
#let draw-links(events, left, right, sp, standard-base) = {
  for (i, e) in events.enumerate() {
    let next = events.at(i + 1, default: none)
    let pending = e.outgoing.map(l => l + (split: if next == none { 1 } else { 0 }))
    if i == 0 { pending += e.incoming.map(l => l + (split: -1)) }
    for link in pending {
      let s = link.string
      let n = e.notes.find(n => n.string == s)
      let y = -(s - 1)*sp
      let a = if link.split == -1 { left } else { e.x + n.half }
      let b = if link.split == 1 { right } else if link.split == -1 { e.x - n.half }
        else { next.x - next.notes.find(n => n.string == s).half }
      if link.kind.starts-with("slide") {
        let dy = if link.kind == "slide-up" { 2 } else { -2 }
        d.line((a, y - dy), (b, y + dy), stroke: 0.92pt + ink)
        if link.at("legato", default: false) {
          slur(a, b, y + 2.6, split: link.split)
        }
      } else {
        let tie = link.kind == "tie"
        if tie and standard-base != none {
          let head = e.heads.find(h => s in h.strings)
          if head != none {
            let dir = if head.step < 4 { -1 } else { 1 }
            let from = if link.split == -1 { a } else { e.x + head.shift + 3 }
            let to = if link.split == 1 { b } else if link.split == -1 { e.x + head.shift - 3 }
              else { next.x + next.heads.find(h => s in h.strings).shift - 3 }
            slur(from, to, standard-base + 3*head.step + 2*dir, dir: dir, split: link.split)
          }
        } else {
          let level = if tie { y - 2.4 } else { y + 2.4 }
          slur(a, b, level, dir: if tie { -1 } else { 1 }, split: link.split)
          if not tie and link.split != -1 {
            d.content(((a+b)/2, 9), label(if link.kind == "hammer-on" { "H" } else { "P" }, size: 7, italic: true))
          }
        }
      }
    }
  }
}

#let links(bars, sp, standard-base) = {
  // A meter change or repeat between two notes needs the same clearance as
  // a system break. Keep ordinary bar lines inside the connecting curve.
  let section = ()
  let left = 0
  for (i, m) in bars.enumerate() {
    if section == () { left = m.x + m.repeat-inset + m.signature + 1 }
    section += m.beats
    let next = bars.at(i + 1, default: none)
    if next == none or m.right-repeat or next.left-repeat or next.change {
      let right = m.end - if m.right-repeat { 8 } else { 3 }
      draw-links(section, left, right, sp, standard-base)
      section = ()
    }
  }
}

#let active(e, key) = e.notes.any(n => n.tech.at(key, default: false))

#let ranges(events, y, key, name) = {
  let start = none
  for (i, e) in events.enumerate() {
    if active(e, key) {
      if start == none { start = e.x - 3 }
      if i + 1 == events.len() or not active(events.at(i+1), key) {
        let end = e.x + e.span - 2
        d.content((start, y), label(name, size: 7, italic: true), anchor: "west")
        let after = start + if key == "palm-mute" { 15 } else { 22 }
        if end > after {
          d.line((after, y), (end, y), stroke: (paint: ink, thickness: 0.5pt, dash: "dashed"))
          d.line((end, y), (end, y - 3), stroke: fine)
        }
        start = none
      }
    }
  }
}

#let endings(bars, y) = {
  for (i, m) in bars.enumerate() {
    if "ending" not in m { continue }
    let name = str(m.ending)
    let first = i == 0 or bars.at(i - 1).at("ending", default: none) != m.ending
    let last = i + 1 == bars.len() or bars.at(i + 1).at("ending", default: none) != m.ending
    if first {
      d.line((m.x, y - 10), (m.x, y), stroke: fine)
      d.content((m.x + 3, y - 5), label(name + ".", size: 8, bold: true), anchor: "west")
    }
    d.line((m.x, y), (m.end, y), stroke: fine)
    if last and m.right-repeat { d.line((m.end, y), (m.end, y - 10), stroke: fine) }
  }
}
