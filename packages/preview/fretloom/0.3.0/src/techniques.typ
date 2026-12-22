// Articulation semantics shared by validation, pitch and engraving.
#let natural-nodes = (5, 7, 12, 19, 24)
#let natural-pitch = (24, 19, 12, 19, 24)
#let connectors = ("hammer-on", "pull-off", "slide-up", "slide-down")
#let slide-ends = ("slide-in-up", "slide-in-down", "slide-out-up", "slide-out-down")
#let boolean-marks = connectors + slide-ends + (
  "legato", "vibrato", "palm-mute", "let-ring", "staccato", "accent",
)

// Points are (position in twelfths of this event, displacement in whole tones).
#let curve(value, at: "note") = {
  if value == false { return () }
  if type(value) == str {
    let amounts = ("1/4": 0.25, "1/2": 0.5, "full": 1, "1 1/2": 1.5)
    assert(value in amounts, message: at + ": invalid bend")
    let amount = amounts.at(value)
    return ((0, 0), (7, amount), (12, amount))
  }
  assert(type(value) == array and value.len() >= 2, message: at + ": invalid bend curve")
  let last = -1
  for p in value {
    assert(type(p) == array and p.len() == 2 and type(p.first()) == int and p.first() > last
      and type(p.last()) in (int, float) and p.last() >= 0 and p.last() <= 3,
      message: at + ": invalid bend point")
    last = p.first()
  }
  assert(value.first().first() == 0 and last == 12 and value.any(p => p.last() != 0),
    message: at + ": bend needs a nonzero displacement and positions 0 to 12")
  value
}

#let displacement(n) = {
  let kind = n.at("tech", default: n.at("techniques", default: (:))).at("harmonic", default: false)
  if kind == "natural" {
    natural-pitch.at(natural-nodes.position(f => f == n.fret))
  } else if kind == "artificial" { n.fret + 12 }
  else { n.fret }
}

#let fret-label(n) = {
  let f = str(n.fret)
  let kind = n.tech.at("harmonic", default: false)
  if kind == "natural" { f = "<" + f + ">" }
  if kind == "artificial" { f += "<" + str(n.fret + 12) + ">" }
  if n.tied { "(" + f + ")" } else { f }
}

#let normalize(n, inherited, incoming, at) = {
  let own = n.at("techniques", default: (:))
  let t = inherited + own
  let tie = incoming.find(l => l.kind == "tie" and l.string == n.string)
  if tie != none {
    let prior = tie.at("harmonic", default: false)
    assert(t.at("harmonic", default: prior) == prior, message: at + ": harmonic changes across a tie")
    if prior != false { t.harmonic = prior }
  }
  let harmonic = t.at("harmonic", default: false)
  if harmonic == "natural" {
    assert(n.fret in natural-nodes, message: at + ": unsupported natural harmonic node")
  }
  if n.fret == "x" {
    assert(harmonic == false and t.at("bend", default: false) == false,
      message: at + ": dead note has no harmonic or bend pitch")
  }
  let hold = if tie == none { 0 } else { tie.at("hold", default: 0) }
  let points = curve(t.at("bend", default: false), at: at)
  let vibrato = t.at("vibrato", default: tie != none and tie.at("vibrato", default: false))
  n + (tech: t, tied: tie != none, hold: hold, points: points, vibrato: vibrato,
    local: connectors.filter(k => inherited.at(k, default: false) and k not in own))
}

// Keep annotations clear of the figure and of adjacent bends in fast passages.
#let bend-width(points) = {
  if points == () { return 0 }
  let changes = 0
  for (i,p) in points.enumerate() {
    if i != 0 and points.at(i - 1).last() != p.last() { changes += 1 }
  }
  calc.max(20, changes*12 + 9)
}
