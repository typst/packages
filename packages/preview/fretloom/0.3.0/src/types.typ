// Validators return copies at the same nesting level, including extension fields.
#import "constants.typ": tunings
#import "techniques.typ" as fx

#let durations = ("1", "2", "4", "8", "16", "32")

#let duration-to-beats(dur) = {
  assert(dur in durations, message: "invalid duration: " + repr(dur))
  4 / int(dur)
}

#let check-time(time, at: "score") = {
  assert(type(time) == array and time.len() == 2 and type(time.first()) == int
    and time.first() > 0 and type(time.last()) == int and time.last() in (1, 2, 4, 8, 16, 32),
    message: at + ": time must be (positive numerator, power of two up to 32)")
}

#let check-techniques(value, at) = {
  assert(type(value) == dictionary, message: at + ": techniques must be a dictionary")
  for (key, val) in value {
    if key == "bend" {
      let _ = fx.curve(val, at: at)
    } else if key == "harmonic" {
      assert(val in ("natural", "artificial", false), message: at + ": invalid harmonic")
    } else if key in fx.boolean-marks {
      assert(type(val) == bool, message: at + ": " + key + " must be boolean")
    }
  }
}

#let validate-note(note, at: "note") = {
  assert(type(note) == dictionary, message: at + ": expected note dictionary, got " + repr(type(note)))
  let s = note.at("string", default: none)
  let f = note.at("fret", default: none)
  assert(type(s) == int and s >= 1 and s <= 6, message: at + ": string must be 1-6")
  assert(f == "x" or (type(f) == int and f >= 0), message: at + ": invalid fret")
  assert(type(note.at("tie", default: false)) == bool, message: at + ": tie must be boolean")
  if "techniques" in note { check-techniques(note.techniques, at) }
  note
}

#let validate-beat(beat, at: "beat") = {
  assert(type(beat) == dictionary and type(beat.at("notes", default: none)) == array,
    message: at + ": notes must be an array")
  let seen = ()
  for (i, note) in beat.notes.enumerate() {
    let path = at + ", note " + str(i + 1)
    let checked = validate-note(note, at: path)
    assert(checked.string not in seen, message: path + ": duplicate string")
    seen.push(checked.string)
    beat.notes.at(i) = checked
  }
  beat.duration = beat.at("duration", default: "4")
  assert(beat.duration in durations, message: at + ": invalid duration " + repr(beat.duration))
  assert(type(beat.at("dots", default: 0)) == int and beat.at("dots", default: 0) in (0, 1, 2), message: at + ": dots must be 0, 1 or 2")
  if "techniques" in beat { check-techniques(beat.techniques, at) }
  if "grace" in beat {
    assert(beat.notes != (), message: at + ": grace needs a main note")
    beat.grace = validate-note(beat.grace, at: at + ", grace")
    if beat.grace.at("transition", default: none) == "slide" {
      assert(beat.notes.any(n => n.string == beat.grace.string and type(n.fret) == int)
        and type(beat.grace.fret) == int, message: at + ": grace slide needs a pitched target on the same string")
    }
  }
  beat
}

#let validate-measure(m, at: "measure") = {
  assert(type(m) == dictionary and type(m.at("beats", default: none)) == array,
    message: at + ": beats must be an array")
  if "time" in m { check-time(m.time, at: at) }
  for key in ("partial", "repeat-start", "repeat-end", "double-bar") {
    assert(type(m.at(key, default: false)) == bool, message: at + ": " + key + " must be boolean")
  }
  m.beats = m.beats.enumerate().map(((i, beat)) => validate-beat(beat, at: at + ", beat " + str(i + 1)))
  m
}

#let normalize-tuning(input) = {
  if type(input) == str {
    assert(input in tunings, message: "unknown tuning " + input)
    return tunings.at(input)
  }
  assert(type(input) == array and input.len() == 6 and input.all(n => type(n) == str),
    message: "tuning needs six strings, low to high")
  input
}
