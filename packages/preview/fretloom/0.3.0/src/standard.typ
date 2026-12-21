#import "@preview/cetz:0.5.2": draw as d
#import "rhythm.typ": oval, fine, ink, dot
#import "layout.typ": label

// Original cubic paths. The bottom line is y, the G line is y + 6.
#let clef(x, y) = {
  let v = y + 6
  let curve(a, b, c, f, w) = d.bezier((x+a.at(0), v+a.at(1)), (x+f.at(0), v+f.at(1)),
    (x+b.at(0), v+b.at(1)), (x+c.at(0), v+c.at(1)), stroke: w*1pt + ink)
  curve((-1, -3), (-8, 1), (-1, 8), (4, 5), 1.6)
  curve((4, 5), (12, 0), (6, -10), (-1, -9), 2.0)
  curve((-1, -9), (-9, -8), (-12, 1), (-5, 8), 1.45)
  curve((-5, 8), (0, 13), (8, 18), (4, 26), 2.25)
  curve((4, 26), (-4, 21), (-1, 16), (0, 9), 1.0)
  curve((0, 9), (2, 1), (4, -10), (3, -14), 0.85)
  curve((3, -14), (3, -20), (-5, -20), (-5, -15), 0.95)
  dot(x - 4.1, v - 15, r: 1.8)
  d.content((x, v - 23), label("8", size: 6.5, italic: true))
}

#let accidental(x, y, alt, scale: 1) = {
  let line(a, b, c, f, w) = d.line((x+a*scale, y+b*scale), (x+c*scale, y+f*scale), stroke: w*scale*1pt + ink)
  if alt == 1 {
    for i in (-1, 1) {
      line(i*1.3, -6+i*0.5, i*1.3, 6+i*0.5, 0.65)
      line(-2.5, i*2 - 0.8, 2.5, i*2 + 0.8, 1.45)
    }
  } else if alt == -1 {
    line(-1.3, 8, -1.3, -3, 0.7)
    d.bezier((x - 1.3*scale, y + scale), (x - 1.3*scale, y - 3*scale),
      (x + 3*scale, y + 5*scale), (x + 4*scale, y - scale), stroke: 1.1pt + ink)
  } else {
    line(-1.5, 6, -1.5, -2.5, 0.7)
    line(1.5, -6, 1.5, 2.5, 0.7)
    for i in (-2, 2) { line(-1.5, i - 0.5, 1.5, i + 0.5, 1.2) }
  }
}

#let head(h, x, base, open, grace: false) = {
  let y = base + h.step*3
  let r = if grace { 3.3 } else { 5 }
  let u = x + h.at("shift", default: 0)
  let ledger = if h.step < 0 { range(-2, h.step - 1, step: -2) } else { range(10, h.step + 1, step: 2) }
  for i in ledger {
    d.line((u - r, base + i*3), (u + r, base + i*3), stroke: fine)
  }
  if h.sign {
    let dx = if grace { 5 } else { 8 + h.column*7 }
    accidental(x - dx, y, h.alt, scale: if grace { 0.7 } else { 1 })
  }
  if h.midi == none {
    for i in (-1, 1) { d.line((u - 2.6, y - i*2.6), (u + 2.6, y + i*2.6), stroke: 1pt + ink) }
  } else if h.at("harmonic", default: false) {
    d.line((u - 3.6, y), (u, y + 3.3), (u + 3.6, y), (u, y - 3.3), close: true,
      stroke: 0.95pt + ink, fill: if open { none } else { ink })
  } else { oval(u, y, open: open, small: grace) }
  if grace {
    d.line((u + 2, y), (u + 2, y + 11), (u + 5, y + 8), stroke: fine)
    d.line((u - 1, y + 4), (u + 5, y + 9), stroke: fine)
  }
}

#let notes(e, base) = {
  if "grace-head" in e { head(e.grace-head, e.x - e.grace-gap, base, false, grace: true) }
  for h in e.heads {
    head(h, e.x, base, e.duration in ("1", "2"))
  }
}
