// Compact monochrome tablature. All coordinates are in printer's points.
#import "@preview/cetz:0.5.2"
#import "timing.typ"
#import "types.typ"
#import "layout.typ" as engrave
#import "techniques.typ" as fx
#import "gp-marks.typ" as gp
#import "notation.typ": active

#let section(m) = box({
  if "rehearsal" in m {
    box(fill: black, width: 13pt, height: 13pt, align(center + horizon, text(size: 9pt, weight: "bold", fill: white, m.rehearsal)))
    h(5pt)
  }
  text(10.4pt, weight: "bold", m.marker)
})

// The GP-style layout uses optical spacing. A half note needs less space
// than four eighths. Figure widths, slides and bend turns are hard minima.
#let prepare(m, print: false) = {
  if m.beats != () and "text" in m.beats.first() and "text" not in m { m.text = m.beats.first().text }
  let events = ()
  // Use the shortest subdivision to choose the bar's density. This keeps
  // the proportions within a beat intact even in a run of triplets.
  let shortest = calc.min(48, ..m.beats.map(e => e.ticks))
  let unit = if shortest < 16 { 17.3 } else { calc.max(12.95, 10.65*calc.sqrt(48 / shortest)) }
  for e in m.beats {
    let (left, right) = (2.6, 2.6)
    let contour = 0
    for (i, n) in e.notes.enumerate() {
      let plain-tie = n.tied and n.points == () and n.tech == (:)
      let figure = if plain-tie { "" } else { fx.fret-label(n) }
      let half = if plain-tie { 0 } else { engrave.width(gp.figure(figure, print: print))/2 }
      e.notes.at(i) += (figure: figure, half: half)
      left = calc.max(left, half)
      right = calc.max(right, half)
      if n.points != () {
        let turns = n.points.windows(2).filter(pair => pair.first().last() != pair.last().last()).len()
        // The top of a bend can share horizontal space with the next
        // note's approach slide. Only the low end needs string clearance.
        let extent = if print { calc.max(13, turns*14) } else { calc.max(11, turns*10) }
        contour = calc.max(contour, half + extent)
      }
      if n.vibrato { right = calc.max(right, 10) }
      if n.tech.at("harmonic", default: false) != false { right = calc.max(right, 15) }
      if ("up", "down").any(k => n.tech.at("slide-in-" + k, default: false)) { left += 8 }
      if ("up", "down").any(k => n.tech.at("slide-out-" + k, default: false)) { right += 8 }
    }
    if e.outgoing.any(l => l.kind.starts-with("slide")) { right += 5 }
    if e.rest { left = 4.2; right = 4.2 + e.dots*3 }
    if e.incoming.any(l => l.kind == "tie") { left += 1.4 }
    if "grace" in e {
      e.grace-half = if print { engrave.width(gp.figure(e.grace.fret, small: true, print: true))/2 } else { 1.9 }
      e.grace-gap = left + if print { e.grace-half + 4.6 } else { 6 }
      left = e.grace-gap + if print { e.grace-half } else { 3 }
    }
    if "chord" in e {
      let half = engrave.width(text(size: 9pt, e.chord))/2 + 1
      left = calc.max(left, half)
      right = calc.max(right, half)
    }
    for (key, w) in (palm-mute: 15, let-ring: 23) {
      if (active(e, key) and (e.index == 0 or not active(m.beats.at(e.index - 1), key))
        and (e.index + 1 == m.beats.len() or not active(m.beats.at(e.index + 1), key))) {
        right = calc.max(right, w)
      }
    }
    // Keep equal durations on the same grid even when one bar contains a
    // faster subdivision than its neighbor. Crowded figures get local minima.
    let weight = if print { 13.6*calc.pow(e.ticks / 48, 0.56) } else { unit*calc.sqrt(e.ticks / 48) }
    events.push(e + (left: left, right: right, weight: weight, contour: contour))
  }
  let inset = if m.left-repeat { 8 } else { 0 }
  let signature = if m.change { calc.max(15.6, engrave.signature-width(m.time)) } else { 0 }
  let offset = inset + signature + if events == () { 0 } else {
    let id = str(m.at("number", default: m.index + 1))
    if print {
      let first = events.first()
      let harmonic = first.notes.any(n => n.tech.at("harmonic", default: false) != false)
      let room = if harmonic { 10 } else if active(first, "accent") or active(first, "staccato") { 6 } else { 0 }
      let number = engrave.width(text(7.4pt, style: "italic", id))
      calc.max(10.5, first.left + 5, number + room)
    } else { calc.max(14.17, events.first().left + 4, id.len()*3.6 + events.first().left + 1) }
  }
  let fixed = offset + (if m.change { 5 } else { 0 }) + if m.right-repeat { 8 } else { 0 }
  let minimum = fixed
  let desired = fixed
  for (i, e) in events.enumerate() {
    let next = events.at(i + 1, default: none)
    let space = if not print { 1.1 } else if e.outgoing.any(gp.legato) { 4.2 } else { 2.7 }
    let gap = calc.max(e.contour, e.right + if next == none { 5 } else { next.left + space })
    events.at(i).gap = gap
    minimum += gap
    desired += e.weight
  }
  desired = calc.max(desired, minimum)
  let limit = if "marker" in m {
    if print { engrave.width(section(m)) + 9 } else { engrave.width(text(size: 9pt, weight: "bold", m.marker)) + 11 }
  } else { 0 }
  if "text" in m and not print { limit += engrave.width(text(8pt, style: "italic", m.text)) + 6 }
  if events == () { fixed = calc.max(36, limit, fixed + 18); minimum = fixed; desired = fixed }
  if minimum < limit {
    let k = engrave.spacing(events, limit - fixed)
    for (i, e) in events.enumerate() { events.at(i).gap = calc.max(e.gap, k*e.weight) }
    desired = calc.max(desired, limit)
    minimum = limit
  }
  m + (beats: events, offset: offset, fixed: fixed, minimum: minimum, desired: desired,
    repeat-inset: inset, signature: signature)
}

#let systems(bars, width, maximum) = {
  let rows = ()
  let line = ()
  let (used, minimum) = (0, 0)
  for m in bars {
    assert(m.minimum <= width, message: "measure " + str(m.index + 1) + ": minimum width exceeds available space")
    if line != () and (line.len() >= maximum or used + m.desired > width or minimum + m.minimum > width) {
      rows.push(engrave.fit(line, 0, width, false, 0))
      line = ()
      used = 0
      minimum = 0
    }
    line.push(m)
    used += m.desired
    minimum += m.minimum
  }
  // A final tied continuation reads more clearly alongside its attack.
  if (line.len() == 1 and rows != () and rows.last().bars.len() > 1 and line.first().beats != ()
    and line.first().beats.first().incoming.any(l => l.kind == "tie")) {
    let prior = rows.last().bars
    if prior.last().desired + used <= width {
      let attack = prior.pop()
      rows.last() = engrave.fit(prior, 0, width, false, 0)
      line.insert(0, attack)
      used += attack.desired
    }
  }
  if line != () {
    // Leave a short final fragment at its natural width.
    rows.push(engrave.fit(line, 0, if used < width*0.6 { used } else { width }, false, 0))
  }
  rows
}

#let render(row, last, print: false) = {
  import cetz.draw as d
  let bars = row.bars
  let events = bars.map(m => m.beats).flatten()
  let first = bars.first()
  let sp = gp.string-gap(print)
  let below = 5*sp + if print or events.any(e => "tuplet" in e) { 26 } else { 19 }
  let y = gp.clearance(events)
  cetz.canvas(length: 1pt, {
    d.set-style(stroke: (cap: "butt", join: "round", paint: black, thickness: 0.75pt))
    d.hide(d.line((0, -below), (row.width, 0)), bounds: true)
    let rule = if print { 0.46pt + rgb("#424242") } else { gp.pen }
    for i in range(6) { d.line((0, -sp*i), (row.width, -sp*i), stroke: rule) }
    gp.boundary(0, start: first.left-repeat, print: print)
    let number = str(first.at("number", default: first.index + 1))
    if print {
      d.content((0, 6.2), text(7.4pt, fill: rgb("#494949"), style: "italic", number), anchor: "west")
    } else {
      d.content((2, 4), text(font: "DejaVu Sans Mono", size: 6pt, number), anchor: "west")
    }
    for (i, m) in bars.enumerate() {
      if m.change { gp.signature(m, print: print) }
      for (j, e) in m.beats.enumerate() {
        let next = if j + 1 < m.beats.len() { m.beats.at(j + 1).x }
          else if i + 1 < bars.len() and bars.at(i + 1).beats != () { bars.at(i + 1).beats.first().x }
          else { m.end - 1 }
        gp.event(e, print: print, until: next)
      }
      gp.rhythm(m.beats, print: print)
      let start = i + 1 < bars.len() and bars.at(i+1).left-repeat
      gp.boundary(m.end, start: start, end: m.right-repeat, print: print,
        double: m.at("double-bar", default: false), final: last and i + 1 == bars.len())
    }
    gp.links(bars, print: print)
    for (key, name) in (palm-mute: "P.M.", let-ring: "let ring") {
      if events.any(e => active(e, key)) {
        gp.ranges(events, y + 4, key, name)
        y += 11
      }
    }
    if events.any(e => "chord" in e) {
      for e in events {
        if "chord" in e { d.content((e.x, y + 4), text(size: 9pt, e.chord)) }
      }
      y += 12
    }
    if bars.any(m => "ending" in m) {
      for m in bars {
        if "ending" in m {
          d.line((m.x, y), (m.x, y + 10), (m.end, y + 10))
          d.content((m.x + 3, y + 5), text(8pt, str(m.ending) + "."), anchor: "west")
        }
      }
      y += 14
    }
    for m in bars {
      let x = m.x
      if "marker" in m {
        let marker = if print { section(m) } else {
          box(inset: (x: 3pt, y: 2pt), stroke: 0.6pt, text(size: 9pt, weight: "bold", m.marker))
        }
        d.content((x, y + if print { 11 } else { 6 }), marker, anchor: "west")
        x += engrave.width(marker) + 6
      }
      if "text" in m {
        d.content((x, y + if print { 11 } else { 6 }),
          text(if print { 9pt } else { 8pt }, style: "italic", m.text), anchor: "west")
      }
    }
    if events.any(e => "dynamic" in e) {
      for e in events {
        if "dynamic" in e { d.content((e.x, -below - 5), text(9pt, style: "italic", e.dynamic)) }
      }
    }
    d.hide(d.line((0, 0), (0, y)), bounds: true)
  })
}

#let gp-score(measures: (), title: none, subtitle: none, artist: none, album: none,
  words: none, music: none, tempo: none, tempo-name: "",
  time: (4, 4), tuning: "standard", capo: 0, strict: false, measures-per-line: 8) = {
  assert(type(capo) == int and capo >= 0, message: "capo must be a non-negative integer")
  assert(type(measures-per-line) == int and measures-per-line > 0, message: "measures-per-line must be positive")
  let strings = types.normalize-tuning(tuning)
  let bars = timing.timeline(measures, time: time, strict: strict)
  set text(fill: black)
  let present(s) = s != none and s != ""
  let credits = present(music) or present(words)
  if present(title) or present(subtitle) or present(artist) or present(album) or credits {
    block(sticky: true, width: 100%, above: 0pt, below: if credits { 12.9pt } else { 8.55pt }, {
      if present(title) { align(center, text(27pt, title)) }
      for (i, field) in (subtitle, artist, album).enumerate() {
        if present(field) {
          block(above: if i == 2 { 8.6pt } else { 11pt }, below: 0pt,
            width: 100%, align(center, text(13pt, field)))
        }
      }
      if credits {
        block(above: 10.5pt, below: 0pt, width: 100%, {
          if present(words) { text(10pt)[Words by #words] }
          h(1fr)
          if present(music) { text(10pt)[Music by #music] }
        })
      }
    })
  }
  let custom = strings not in (("E", "A", "D", "G", "B", "E"), ("E2", "A2", "D3", "G3", "B3", "E4"))
  if tempo != none or capo > 0 or custom {
    block(sticky: true, below: 4.6pt, {
      h(8pt)
      if tempo != none {
        if present(tempo-name) { text(size: 9pt, weight: "bold", tempo-name) }
        h(4pt)
        box(gp.quarter())
        h(6pt)
        text(size: 9pt, weight: "bold", "= " + str(tempo))
        h(14pt)
      }
      if custom {
        text(8pt, strings.join("  "))
        h(10pt)
      }
      if capo > 0 { text(8pt)[Capo #capo] }
    })
  }
  layout(size => {
    let rows = systems(bars.map(prepare), size.width/1pt, measures-per-line)
    for (i, row) in rows.enumerate() {
      let triplets = i > 0 and rows.at(i - 1).bars.any(m => m.beats.any(e => "tuplet" in e))
      let gap = if i == 0 { 4.6pt } else if triplets { 19.5pt } else { 26.5pt }
      block(breakable: false, above: gap, below: 0pt,
        render(row, i + 1 == rows.len()))
    }
  })
}
