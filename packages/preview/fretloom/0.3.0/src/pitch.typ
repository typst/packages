#import "techniques.typ" as fx
// Open-string sounding pitches, ordered from the sixth string to the first.
#let octaves = (
  standard: (2, 2, 3, 3, 3, 4), drop-d: (2, 2, 3, 3, 3, 4),
  eb: (2, 2, 3, 3, 3, 4), open-g: (2, 2, 3, 3, 3, 4),
  open-d: (2, 2, 3, 3, 3, 4), dadgad: (2, 2, 3, 3, 3, 4),
)
#let naturals = (0, 2, 4, 5, 7, 9, 11)
#let names = ("C", "D", "E", "F", "G", "A", "B")

#let tuning-info(tuning, labels, both) = {
  let strings = ()
  for (i, label) in labels.enumerate() {
    let value = if type(tuning) == str { label + str(octaves.at(tuning).at(i)) } else { label }
    let parts = value.match(regex("^([A-G])([b#]?)([0-9])$"))
    if parts == none {
      assert(not both, message: "tuning string " + str(6 - i) + " needs an octave, e.g. E2")
      strings.push((label: label,))
    } else {
      let (letter, sign, octave) = parts.captures
      let degree = names.position(item => item == letter)
      let alt = if sign == "#" { 1 } else if sign == "b" { -1 } else { 0 }
      strings.push((label: letter + sign, degree: degree, alt: alt, octave: int(octave),
        midi: (int(octave) + 1)*12 + naturals.at(degree) + alt))
    }
  }
  strings
}

// step 0 is the bottom line of the treble staff (written E4).
#let written(n, strings, capo) = {
  if n.fret == "x" { return (step: 4, alt: none, midi: none) }
  let open = strings.at(6 - n.string)
  let midi = open.midi + capo + fx.displacement(n)
  let pc = calc.rem(midi, 12)
  let oct = calc.quo(midi, 12) - 1
  let degree = naturals.filter(v => v <= pc).len() - 1
  let alt = pc - naturals.at(degree)
  if fx.displacement(n) + capo == 0 {
    degree = open.degree
    oct = open.octave
    alt = open.alt
  }
  (step: (oct + 1 - 4)*7 + degree - 2, alt: alt, midi: midi)
}

// Accidental state is per written letter and octave, and resets at each bar.
#let spell(m, strings, capo) = {
  let state = (:)
  for (i, e) in m.beats.enumerate() {
    let heads = ()
    if "grace" in e {
      let g = written(e.grace, strings, capo)
      let key = str(g.step)
      let show-sign = g.alt != none and state.at(key, default: 0) != g.alt
      if g.alt != none { state.insert(key, g.alt) }
      m.beats.at(i).grace-head = g + (sign: show-sign)
    }
    for n in e.notes {
      let h = written(n, strings, capo)
      let unison = heads.position(other => other.midi == h.midi)
      if unison != none {
        heads.at(unison).strings.push(n.string)
        continue
      }
      let key = str(h.step)
      let tied = e.incoming.any(link => link.kind == "tie" and link.string == n.string)
      let sign = h.alt != none and state.at(key, default: 0) != h.alt and not tied
      if h.alt != none and not tied { state.insert(key, h.alt) }
      heads.push(h + (sign: sign, strings: (n.string,), harmonic: n.tech.at("harmonic", default: false) != false))
    }
    heads = heads.sorted(key: h => h.step)
    let last = -100
    let column-tops = ()
    for (j, head) in heads.enumerate() {
      let offset = if head.step - last <= 1 { 6 } else { 0 }
      if offset == 0 { last = head.step }
      let col = none
      if head.sign {
        col = column-tops.position(top => head.step - top >= 6)
        if col == none {
          col = column-tops.len()
          column-tops.push(head.step)
        } else { column-tops.at(col) = head.step }
      }
      heads.at(j) += (shift: offset, column: col)
    }
    m.beats.at(i).heads = heads
    m.beats.at(i).acc-width = column-tops.len() * 7
  }
  m
}
