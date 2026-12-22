// Guitar Pro 5 style marks for the tab-only preset. The top string is y = 0.
#import "@preview/cetz:0.5.2"
#import "@preview/cetz:0.5.2": draw as d
#import "notation.typ": active
#import "rhythm.typ": groups
#import "frets.typ"

#let sp = 6.8
#let string-gap(print) = if print { 7.4 } else { sp }
#let pen = 0.75pt + black
#let thin = 0.52pt + black
#let spot(x, y, r: 0.9) = d.circle((x, y), radius: r, stroke: none, fill: black)
#let quarter() = cetz.canvas(length: 1pt, {
  let ellipse = range(24).map(i => {
    let a = i*15deg
    (1.85*calc.cos(a), 1.25*calc.sin(a) + 0.75*calc.cos(a))
  })
  d.line(..ellipse, close: true, fill: black, stroke: none)
  d.line((1.7, 0.5), (1.7, 10.5), stroke: 0.35pt + black)
})
#let digit(label, small: false, print: false) = {
  if print { return frets.number(label, size: if small { 6.1 } else { 8 }) }
  scale(x: 70%, reflow: true, text(font: "DejaVu Sans Mono", size: if small { 6.6pt } else { 8.5pt },
    top-edge: "cap-height", bottom-edge: "baseline", fill: black, str(label)))
}

// The same cutout is measured during spacing and drawn on the string.
#let figure(label, small: false, print: false) = {
  let pad = if small { 0.6pt } else if print { if str(label).len() == 1 { 1.02pt } else { 0.79pt } } else { 0.7pt }
  box(fill: white, inset: (x: pad), digit(label, small: small, print: print))
}

#let boundary(x, start: false, end: false, double: false, final: false, print: false) = {
  let sp = string-gap(print)
  let bottom = -5*sp
  let heavy = start or end or final
  d.line((x, bottom), (x, 0), stroke: if heavy { 2.7pt + black } else { pen })
  if double or final { d.line((x - 3.6, bottom), (x - 3.6, 0)) }
  for dir in (-1, 1) {
    if (dir == -1 and end) or (dir == 1 and start) {
      d.line((x + dir*3.6, bottom), (x + dir*3.6, 0))
      for i in (1.5, 3.5) { spot(x + dir*6.5, -sp*i, r: 1.15) }
    }
  }
}

#let signature(m, print: false) = {
  let bottom = -5*string-gap(print)
  let x = m.x + m.repeat-inset + m.signature/2 - 0.8
  if print {
    d.rect((x - m.signature/2 + 1.15, bottom + 5), (x + m.signature/2 - 2, -5), fill: white, stroke: none)
  }
  for (i, n) in m.time.enumerate() {
    d.content((x, bottom/2 + (1 - 2*i)*5.3), text(size: 15pt, weight: "bold", stroke: 0.26pt + black, str(n)))
  }
}

// Rests belong on the staff, with no extra stem underneath.
#let rest(e, print: false) = {
  let sp = string-gap(print)
  let x = e.x
  let y = -sp*2.5
  if e.duration in ("1", "2") {
    let dy = if e.duration == "1" { -sp*2 } else { -sp*3 }
    d.rect((x - 2.6, dy), (x + 2.6, dy + if e.duration == "1" { -3.4 } else { 3.4 }),
      fill: black, stroke: none)
  } else if e.duration == "4" {
    d.line((x - 1, y + 6), (x + 2.1, y + 2.3), (x - 0.5, y - 1), (x + 1.8, y - 3.5),
      (x - 2.1, y - 0.6), (x + 0.6, y + 2.9), close: true, fill: black, stroke: thin)
    d.bezier((x + 1.8, y - 3.5), (x, y - 6), (x - 2, y - 1.3), (x - 2, y - 4), stroke: 1.35pt + black)
  } else {
    let top = y + 2.4 + (e.levels - 1)*2.2
    let end = top - e.levels*4.6 - 2.5
    d.line((x + 2, top), (x + 2 - (top - end)*0.37, end))
    for level in range(e.levels) {
      let (a, b) = (x + 2 - 1.7*level, top - 4.6*level)
      spot(a - 3.4, b - 0.3, r: 1.22)
      d.bezier((a - 3.6, b - 1.2), (a, b), (a - 1, b - 2.6), stroke: thin)
    }
  }
  for j in range(e.dots) { spot(x + 5 + 3*j, y) }
}

#let rhythm(events, print: false) = {
  let bottom = -5*string-gap(print)
  let base = bottom - 5.2
  let beam = bottom - 18
  for g in groups(events) {
    for (i, e) in g.enumerate() {
      if e.rest or e.duration == "1" { continue }
      let x = e.x
      let top = if e.duration == "2" { beam + 4.5 } else { base }
      d.line((x, top), (x, beam - 0.3))
      for j in range(e.dots) { spot(x + 2.5 + j*3, beam + 2.6, r: 0.82) }
      for level in range(e.levels) {
        let a = beam + level*2.9
        let prev = i > 0 and g.at(i - 1).levels > level
        let next = i + 1 < g.len() and g.at(i + 1).levels > level
        if next or not prev {
          let to = if next { g.at(i + 1).x } else if i == 0 { x + 3.6 } else { x - 3.6 }
          d.line((calc.min(x, to) - 0.3, a), (calc.max(x, to) + 0.3, a), stroke: 1.5pt + black)
        }
      }
    }
  }
  for (i, e) in events.enumerate() {
    if "tuplet" in e {
      let (a, b) = (e.x, events.at(i + 2).x)
      let y = beam - 5
      d.line((a, y + 2.6), (a, y), ((a + b)/2 - 3, y), stroke: thin)
      d.line(((a + b)/2 + 3, y), (b, y), (b, y + 2.6), stroke: thin)
      d.content(((a + b)/2, y), text(6.8pt, style: "italic", "3"))
    }
  }
}

#let vibrato(x, y, width, print: false) = {
  let count = calc.max(2, int(calc.round(width/5.5)))
  let step = width/count
  for i in range(count) {
    let a = x + i*step
    let stroke = (thickness: if print { 1.42pt } else { 2pt }, paint: black, cap: "butt")
    d.bezier((a, y), (a + step/2, y), (a + step/4, y + 2.35), stroke: stroke)
    d.bezier((a + step/2, y), (a + step, y), (a + step*0.75, y - 2.35), stroke: stroke)
  }
}

#let tip(x, y, dir, amount: none, print: false) = {
  let half = if print { 1.85 } else { 2.3 }
  d.line((x - half, y - dir*4.5), (x, y), (x + half, y - dir*4.5), close: true,
    fill: black, stroke: none)
  if amount != none {
    let label = ("1": "full", "0.5": "1/2", "0.25": "1/4", "1.5": "1 1/2").at(str(amount), default: str(amount))
    if print {
      let caption = ("1/2": "½", "1/4": "¼", "1 1/2": "1½").at(label, default: label)
      d.content((x, y + 5.1), text(if label == caption { 7.8pt } else { 9pt }, style: "italic", caption))
    } else { d.content((x, y + 4.5), text(8pt, label)) }
  }
}

// Bend endpoints stay above the top string. Pre-bends rise vertically,
// pitch changes curve to the next level and sustained segments are dashed.
#let bend(e, n, y, print: false, until: none) = {
  let start = e.x + n.half + 0.4
  let end = e.x + e.span - 3
  let guide = (thickness: 0.55pt, paint: black, dash: (2.8pt, 2.4pt))
  let apex = if print { 14.5 } else { 13 }
  if n.points == () {
    if n.hold > 0 {
      let a = if print { e.x } else { e.x - n.half }
      let b = if print { until - if n.at("tie", default: false) { 0 } else { 2 } } else { end }
      d.line((a, apex - 1), (b, apex - 1), stroke: guide)
    }
    return
  }
  let peak = calc.max(..n.points.map(p => p.last()))
  let height(v) = if v == 0 { calc.max(y + 4.5, if print { 2 } else { -1.3 }) } else { 4 + (apex - 4)*v/peak }
  let pre = n.points.first().last()
  if pre > 0 {
    d.line((start, y + 1), (start, height(pre) - 2), stroke: thin)
    tip(start, height(pre), 1, amount: pre, print: print)
  }
  for (i, pair) in n.points.windows(2).enumerate() {
    let ((t, v), (t2, v2)) = pair
    let a = start + (end - start)*t/12
    let b = start + (end - start)*t2/12
    let u = if i == 0 and v == 0 { y + 1.6 } else { height(v) }
    let z = height(v2)
    if v == v2 {
      if v > 0 and (t2 < 12 or n.at("tie", default: false)) {
        let finish = if print and t2 == 12 { until } else { b - 1 }
        if finish - a > 2 { d.line((a + 1, u - 1), (finish, z - 1), stroke: guide) }
      }
    } else {
      let dir = if v2 > v { 1 } else { -1 }
      d.bezier((a, u - if v > 0 { 1 } else { 0 }), (b, z - dir*2), (b, u), stroke: thin)
      tip(b, z, dir, amount: if dir > 0 { v2 } else { none }, print: print)
      if print and t2 == 12 and v2 > 0 and n.at("tie", default: false) {
        d.line((b + 1, z - 1), (until, z - 1), stroke: guide)
      }
    }
  }
}

#let clearance(events) = {
  let y = 7
  for e in events {
    for n in e.notes {
      let wiggle = n.vibrato
      if n.points != () or n.hold > 0 { y = calc.max(y, if wiggle { 30 } else { 21 }) }
      else if wiggle or n.tech.at("harmonic", default: false) != false { y = calc.max(y, 15.2) }
      else if active(e, "accent") or active(e, "staccato") { y = calc.max(y, 12) }
    }
  }
  y
}

#let event(e, print: false, until: none) = {
  if e.rest { rest(e, print: print); return }
  let sp = string-gap(print)
  let x = e.x
  if active(e, "accent") { d.line((x - 3, 11), (x + 3, 9), (x - 3, 7)) }
  if active(e, "staccato") { spot(x, 6.5, r: 0.95) }
  for n in e.notes {
    let y = -(n.string - 1)*sp
    let t = n.tech
    if "grace" in e and e.grace.string == n.string {
      let gx = x - e.grace-gap
      d.content((gx, y), figure(e.grace.fret, small: true, print: print))
      if e.grace.at("transition", default: none) == "slide" {
        let dy = if n.fret > e.grace.fret { 1.6 } else { -1.6 }
        if print { d.line((gx + e.grace-half, y - dy), (x - n.half, y + dy), stroke: 1.5pt + white) }
        d.line((gx + e.grace-half, y - dy), (x - n.half, y + dy), stroke: thin)
      }
    }
    if n.figure != "" {
      d.content((x, y), figure(n.figure, print: print))
    }
    bend(e, n, y, print: print, until: until)
    if n.vibrato {
      let raised = n.points != () or n.hold > 0
      let level = if raised and print { 27 } else if raised { 25 } else { 12 }
      vibrato(x - 2, level, if print and n.at("tie", default: false) { until - x } else { e.span - 2 }, print: print)
    }
    if t.at("harmonic", default: false) != false {
      d.content((x, 11), text(8pt, style: "italic", if t.harmonic == "natural" { "N.H." } else { "A.H." }))
    }
    for dir in (-1, 1) {
      let suffix = if dir > 0 { "up" } else { "down" }
      if t.at("slide-in-" + suffix, default: false) {
        d.line((x - n.half - 8, y - dir*2.5), (x - n.half, y + dir*1.5), stroke: thin)
      }
      if t.at("slide-out-" + suffix, default: false) {
        d.line((x + n.half, y - dir*1.5), (x + n.half + 8, y + dir*2.5), stroke: thin)
      }
    }
  }
}

// Filled, tapered slurs avoid a heavy stroke where the arc meets a digit.
#let arc(a, b, y, dir, split: 0, tie: false, print: false, inner: false) = {
  if b <= a { return }
  let height = calc.min(if tie { 4 } else { 7 }, 2.4 + (b - a)*0.1)
  let point(i, delta) = {
    let u = i / 16
    let v = if split == 1 { u/2 } else if split == -1 { (1 + u)/2 } else { u }
    if print {
      // Sample the ends more closely so the tips stay thin even on long ties.
      let t = (1 - calc.cos(180deg*u))/2
      let w = if split == 1 { t/2 } else if split == -1 { (1 + t)/2 } else { t }
      let rise = if tie { calc.min(height, 3.1) } else if inner { calc.min(height, string-gap(print) - 3.7) } else { height }
      return (a + (b - a)*t, y + dir*(rise + 0.89*delta)*calc.pow(4*w*(1 - w), 0.72))
    }
    (a + (b - a)*u, y + dir*(height + delta)*2*calc.sqrt(v*(1 - v)))
  }
  let pts = range(17).map(i => point(i, 0)) + range(17).rev().map(i => point(i, -1.1))
  d.line(..pts, fill: black, stroke: none, close: true)
}
#let legato(link) = link.kind in ("hammer-on", "pull-off") or link.at("legato", default: false)
#let connect(events, left, right, print: false) = {
  let sp = string-gap(print)
  let open = (:)
  for (i, e) in events.enumerate() {
    let next = events.at(i + 1, default: none)
    let pending = e.outgoing.map(l => l + (split: if next == none { 1 } else { 0 }))
    if i == 0 { pending = e.incoming.map(l => l + (split: -1)) + pending }
    for l in pending {
      let s = l.string
      let n = e.notes.find(n => n.string == s)
      let y = -(s - 1)*sp
      let a = if l.split < 0 { left } else { e.x + n.half }
      let b = if l.split > 0 { right } else if l.split < 0 { e.x - n.half }
        else { next.x - next.notes.find(n => n.string == s).half }
      if l.kind.starts-with("slide") {
        let dy = if l.kind == "slide-up" { 1.8 } else { -1.8 }
        if print { d.line((a, y - dy), (b, y + dy), stroke: 1.6pt + white) }
        d.line((a, y - dy), (b, y + dy), stroke: if print { 0.71pt + black } else { thin })
      }
      // Start outside both figures, especially for two-digit frets.
      let inset = if print { calc.max(1.5, n.half - 0.9) } else { 1.3 }
      let dest = if l.split < 0 { e } else { next }
      let dest-inset = if print and dest != none {
        calc.max(1, dest.notes.find(n => n.string == s).half - 0.9)
      } else { 1 }
      if l.kind == "tie" {
        let start = if l.split < 0 { left } else { e.x + calc.max(1.8, inset) }
        let finish = if dest == none { right - 1 } else { dest.x - dest-inset }
        arc(start, finish, y - 2.6, -1, split: l.split, tie: true, print: print)
      } else if legato(l) {
        let key = str(s)
        // A double stop takes one exterior slur. Each string still has its own slide.
        let siblings = if l.split < 0 { e.incoming } else { e.outgoing }
        if key not in open and siblings.any(other => legato(other) and other.string < s) { continue }
        let start-x = if l.split < 0 { left } else { e.x + inset }
        if key not in open { open.insert(key, (x: start-x, split: l.split)) }
        if dest == none or not dest.outgoing.any(f => f.string == s and legato(f)) {
          let start = open.remove(key)
          let dir = if s >= 4 { -1 } else { 1 }
          let end-x = if dest == none { right } else { dest.x - calc.max(1.3, dest-inset) }
          arc(start.x, end-x, y + dir*2.6, dir, split: if start.split < 0 { -1 } else { l.split },
            print: print, inner: s != 1 and s != 6)
        }
      }
    }
  }
}

#let links(bars, print: false) = {
  let events = ()
  let left = 0
  for (i, m) in bars.enumerate() {
    if events == () { left = m.x + m.repeat-inset + m.signature + 1 }
    events += m.beats
    let next = bars.at(i + 1, default: none)
    if next == none or next.change or m.right-repeat or next.left-repeat {
      connect(events, left, m.end - if m.right-repeat { 8 } else { 1 }, print: print)
      events = ()
    }
  }
}

#let ranges(events, y, key, name) = {
  let start = none
  for (i, e) in events.enumerate() {
    if active(e, key) {
      if start == none { start = e.x - 4 }
      if i + 1 == events.len() or not active(events.at(i + 1), key) {
        let end = e.x + e.span - 1
        let label = text(8pt, style: "italic", name)
        d.content((start, y), label, anchor: "west")
        let after = start + measure(label).width/1pt + 3
        if end > after {
          d.line((after, y), (end, y), stroke: (paint: black, thickness: 0.6pt, dash: (3pt, 3pt)))
          d.line((end, y), (end, y - 3), stroke: thin)
        }
        start = none
      }
    }
  }
}
