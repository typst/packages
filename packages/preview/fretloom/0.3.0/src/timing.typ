// 96 ticks/quarter makes even double-dotted 32nd triplets integral.
#import "types.typ"
#let ppq = 96
#import "techniques.typ" as fx

#let links(notes, next, at) = {
  let result = ()
  for (i, n) in notes.enumerate() {
    let t = n.at("techniques", default: (:))
    let kinds = fx.connectors.filter(k => t.at(k, default: false))
    if n.at("tie", default: false) { kinds.push("tie") }
    for kind in kinds {
      let target = next.find(other => other.string == n.string)
      assert(target != none and (kind != "tie" or (target.fret == n.fret and n.fret != "x")),
        message: at + ", note " + str(i + 1) + ": invalid " + kind + " target")
      let link = (kind: kind, string: n.string)
      if kind == "tie" {
        let last = if n.points == () { n.hold } else { n.points.last().last() }
        if last > 0 { link.hold = last }
        if n.vibrato { link.vibrato = true }
        if n.tech.at("harmonic", default: false) != false { link.harmonic = n.tech.harmonic }
      } else {
        let up = kind in ("hammer-on", "slide-up")
        assert(type(n.fret) == int and type(target.fret) == int and n.fret != target.fret
          and (target.fret > n.fret) == up, message: at + ", note " + str(i + 1) + ": wrong " + kind + " direction")
        if kind.starts-with("slide") and t.at("legato", default: false) { link.legato = true }
      }
      result.push(link)
    }
  }
  result
}

#let timeline(measures, time: (4, 4), strict: false) = {
  types.check-time(time)
  assert(type(measures) == array, message: "measures must be an array")
  let bars = measures.enumerate().map(((i, m)) => types.validate-measure(m, at: "measure " + str(i + 1)))
  let previous = ()
  let epoch = 0
  for (mi, m) in bars.enumerate() {
    let at = "measure " + str(mi + 1)
    let meter = m.at("time", default: time)
    let (num, den) = meter
    let unit = calc.quo(4 * ppq, den)
    let capacity = num * unit
    let pulse = if den == 8 and num >= 6 and calc.rem(num, 3) == 0 { 3 * unit } else { unit }
    let cursor = 0
    let triplet = none
    let events = ()
    for (i, b) in m.beats.enumerate() {
      let path = at + ", beat " + str(i + 1)
      let dots = b.at("dots", default: 0)
      let ticks = calc.quo(ppq * (4, 6, 7).at(dots), int(b.duration))
      if "tuplet" in b {
        assert(triplet == none and b.tuplet == (3, 2) and i + 2 < m.beats.len(),
          message: path + ": invalid tuplet group")
        triplet = i
      }
      if triplet != none {
        let first = m.beats.at(triplet)
        assert(first.duration == b.duration and dots == first.at("dots", default: 0),
          message: path + ": unequal tuplet durations")
        ticks = calc.quo(2 * ticks, 3)
      }
      let next = if i + 1 < m.beats.len() { m.beats.at(i + 1).notes }
        else if mi + 1 < bars.len() and bars.at(mi + 1).beats.len() > 0 { bars.at(mi + 1).beats.first().notes }
        else { () }
      let tech = b.at("techniques", default: (:))
      let notes = b.notes.enumerate().map(((j, n)) => fx.normalize(n,
        if j == 0 { tech } else { (:) }, previous, path + ", note " + str(j + 1)))
      let outgoing = links(notes, next, path)
      events.push(b + (
        notes: notes, index: i, bar: mi, start: cursor, absolute: epoch + cursor, ticks: ticks,
        group: calc.quo(cursor, pulse), triplet: triplet, dots: dots, levels: calc.max(0, types.durations.position(d => d == b.duration) - 2),
        incoming: previous, outgoing: outgoing, rest: notes.len() == 0,
      ))
      previous = outgoing
      cursor += ticks
      if triplet != none and i == triplet + 2 { triplet = none }
    }
    assert(not strict or cursor == capacity or (cursor < capacity and m.at("partial", default: false)),
      message: at + ": duration " + str(cursor) + " ticks, expected " + str(capacity))
    bars.at(mi) = m + (
      index: mi, time: meter, change: mi == 0 or time != meter, beats: events, ticks: cursor,
      left-repeat: m.at("repeat-start", default: false), right-repeat: m.at("repeat-end", default: false),
    )
    time = meter
    epoch += cursor
  }
  bars
}
