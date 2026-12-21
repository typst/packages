// One context collects metrics and one unbreakable canvas renders each system.
#import "@preview/cetz:0.5.2"
#import "constants.typ"
#import "types.typ"
#import "timing.typ"
#import "layout.typ" as engrave
#import "layout.typ": label
#import "pitch.typ"
#import "notation.typ" as marks
#import "standard.typ"
#import "rhythm.typ"

#let render(row, strings, fs, both, last, info) = {
  import cetz.draw as d
  let bars = row.bars
  let events = bars.map(m => m.beats).flatten()
  let sp = calc.max(8, fs*0.92)
  let bottom = -5*sp
  let (lower, upper) = if both { rhythm.bounds(bars) } else { (0, 0) }
  let techniques = 0
  for e in events {
    for n in e.notes {
      if n.points != () or n.hold > 0 {
        techniques = calc.max(techniques, if n.vibrato { 33 } else { 25 })
      }
      if (n.local != () or e.outgoing != () or n.tech.at("harmonic", default: false) != false
        or n.vibrato or ("accent", "staccato").any(k => n.tech.at(k, default: false))) {
        techniques = calc.max(techniques, 13)
      }
    }
  }
  let base = if both { calc.max(26, 12 - lower + techniques) } else { none }
  let top = if both { base + 24 } else { 0 }
  let header = if both { base + upper + 9 } else { techniques + 10 }
  let left = bars.first()
  let y = header
  let has-tuplets = events.any(e => "tuplet" in e)
  let chords = events.any(e => "chord" in e)
  let endings = bars.any(m => "ending" in m)
  cetz.canvas(length: 1pt, {
    d.hide(d.line((0, 0), (row.width, 0)), bounds: true)
    d.set-style(stroke: (cap: "round", join: "round"))
    for (i, s) in strings.rev().enumerate() {
      d.content((row.prefix - 3, -sp*i), label(s.label, size: 7), anchor: "east")
    }
    if both {
      standard.clef(row.prefix - 11, base)
      for i in range(5) {
        d.line((row.prefix - 22, base + 6*i), (row.width, base + 6*i), stroke: marks.rule)
      }
    }
    marks.boundary(left.x, bottom, top, both, sp, start: left.left-repeat)
    for (i, m) in bars.enumerate() {
      if m.change {
        let x = m.x + m.repeat-inset + m.signature/2
        marks.signature(x, bottom/2, m.time, 6)
        if both { marks.signature(x, base + 12, m.time, 6) }
      }
      marks.strings(m, sp, fs)
      if both { for e in m.beats { standard.notes(e, base) } }
      rhythm.draw(m.beats, if both { base } else { bottom }, both)
      let start = i + 1 < bars.len() and bars.at(i+1).left-repeat
      marks.boundary(m.end, bottom, top, both, sp, start: start, end: m.right-repeat,
        double: m.at("double-bar", default: false), final: last and i + 1 == bars.len())
    }
    for e in events {
      for n in e.notes { marks.articulation(e, n, -(n.string - 1)*sp, 0) }
      if marks.active(e, "accent") { d.line((e.x - 3, 12), (e.x + 3, 10), (e.x - 3, 8), stroke: rhythm.fine) }
      if marks.active(e, "staccato") { rhythm.dot(e.x, 7, r: 0.92) }
    }
    marks.links(bars, sp, base)
    if has-tuplets {
      for m in bars { rhythm.tuplets(m.beats, y) }
      y += 11
    }
    if chords {
      for e in events {
        if "chord" in e { d.content((e.x, y), label(e.chord, bold: true, size: 10)) }
      }
      y += 13
    }
    if bars.any(m => "number" in m) {
      for m in bars {
        if "number" in m {
          let number = text(size: 7.7pt, fill: rgb("#586777"), str(m.number))
          let id = m.at("target", default: none)
          d.content((m.x + 1, y), if id == none { number } else { [#number#std.label(id)] }, anchor: "west")
          if "harmony" in m {
            d.content((m.x + 17, y), text(size: 9.6pt, weight: "bold", fill: marks.accent-color, m.harmony), anchor: "west")
          }
        }
      }
      y += 12
    }
    if bars.any(m => "text" in m) {
      for m in bars {
        if "text" in m {
          d.content((m.x, y), label(m.text, size: 8, italic: true), anchor: "west")
        }
      }
      y += 11
    }
    if endings { marks.endings(bars, y + 6); y += 15 }
    for m in bars {
      if "marker" in m {
        d.content((m.x, y), box(inset: (x: 4pt, y: 2pt), stroke: 0.6pt + rhythm.ink,
          label(m.marker, size: 9, bold: true)), anchor: "west")
      }
    }
    if info != "" {
      if bars.any(m => "marker" in m) { y += 16 }
      d.content((left.x, y), label(info, size: 9, italic: true), anchor: "west")
    }
    let below = bottom - if both { 12 } else { 34 }
    if events.any(e => "dynamic" in e) {
      for e in events {
        if "dynamic" in e { d.content((e.x, below), label(e.dynamic, size: 10, bold: true, italic: true)) }
      }
      below -= 11
    }
    for (key, name) in (palm-mute: "P.M.", let-ring: "let ring") {
      if events.any(e => marks.active(e, key)) {
        marks.ranges(events, below, key, name)
        below -= 10
      }
    }
  })
}

#let score(measures, tuning, capo, tempo, time, per-line, font-size, mode, strict, compact, system-gap: 22pt) = {
  assert(mode in ("tab", "both"), message: "mode must be tab or both")
  assert(type(capo) == int and capo >= 0, message: "capo must be a non-negative integer")
  assert(type(per-line) == int and per-line >= 1, message: "measures-per-line must be positive")
  assert(type(strict) == bool, message: "strict must be boolean")
  let both = mode == "both"
  let strings = pitch.tuning-info(tuning, types.normalize-tuning(tuning), both)
  let timeline = timing.timeline(measures, time: time, strict: strict)
  if timeline == () { return [] }
  let meta = ()
  if tempo != none { meta.push(str(tempo) + " BPM") }
  if capo != 0 { meta.push("Capo " + str(capo)) }
  layout(size => {
    let fs = font-size.to-absolute() / 1pt
    assert(fs > 0, message: "font-size must be positive")
    let bars = engrave.prepare(timeline, strings, capo, both, fs)
    let prefix = calc.max(engrave.tuning-width(strings), if both { 23 } else { 0 })
    let info = meta.join("   ·   ")
    let info-width = if info == "" { 0 } else { engrave.width(label(info, size: 9, italic: true)) }
    let rows = engrave.systems(bars, prefix, size.width / 1pt, per-line, compact: compact, info-width: info-width)
    for (i, row) in rows.enumerate() {
      block(breakable: false, above: if i == 0 { 8pt } else { system-gap }, below: 8pt,
        render(row, strings, fs, both, i + 1 == rows.len(), if i == 0 { info } else { "" }))
    }
  })
}

#let tab-score(measures: (), tuning: "standard", capo: 0, tempo: none, time: (4, 4),
  measures-per-line: 4, font-size: constants.defaults.fret-font-size, mode: "tab", strict: false, system-gap: 22pt) = {
  score(measures, tuning, capo, tempo, time, measures-per-line, font-size, mode, strict, false, system-gap: system-gap)
}

#let tab-line(notes: (), tuning: "standard", capo: 0, tempo: none, time: (4, 4),
  font-size: constants.defaults.fret-font-size, mode: "tab", strict: false, partial: false) = {
  score(((beats: notes, partial: partial),), tuning, capo, tempo, time, 1, font-size, mode, strict, true)
}
