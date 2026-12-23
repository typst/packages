// Dice helpers for random tables: faces of a dice expression and range labels.

// Returns the possible results of `dice`, in table order.
// Supported: "dX" or "NdX" (e.g. "1d6", "2d6", "d100") and "d66" (11 to 66,
// tens die then units die).
#let dice-faces(dice) = {
  if dice == "d66" {
    let faces = ()
    for tens in range(1, 7) {
      for units in range(1, 7) { faces.push(tens * 10 + units) }
    }
    return faces
  }
  let m = dice.match(regex("^(\d*)d(\d+)$"))
  assert(m != none, message: "Invalid dice \"" + dice + "\". Expected \"d66\", \"dX\" or \"NdX\", e.g. \"1d6\", \"2d6\", \"d100\"")
  let count = if m.captures.at(0) == "" { 1 } else { int(m.captures.at(0)) }
  let sides = int(m.captures.at(1))
  assert(count >= 1 and sides >= 2, message: "Invalid dice \"" + dice + "\"")
  range(count, count * sides + 1)
}

// d100 results are written on two digits, with 100 as "00".
#let _is-d100(dice) = dice in ("d100", "1d100")

#let format-face(dice, value) = {
  if _is-d100(dice) {
    if value == 100 { "00" } else if value < 10 { "0" + str(value) } else { str(value) }
  } else { str(value) }
}

// Returns the weight of each entry of a random table.
// An entry is either a result (same weight for all) or `(weight, result)`.
// Plain entries share the faces equally when their number divides the number
// of faces (6 entries on a d12 -> 2 faces each), otherwise each takes 1 face.
#let entry-weights(dice, entries) = {
  let faces = dice-faces(dice).len()
  let is-weighted(e) = type(e) == array and e.len() == 2 and type(e.at(0)) == int
  let plain = entries.filter(e => not is-weighted(e)).len()
  let share = if plain == entries.len() and calc.rem(faces, plain) == 0 { calc.quo(faces, plain) } else { 1 }
  let weights = entries.map(e => if is-weighted(e) { e.at(0) } else { share })
  let total = weights.sum(default: 0)
  assert(total == faces,
    message: "The entries of the " + dice + " table cover " + str(total) + " results, but "
      + dice + " has " + str(faces) + ". Give weights with (weight, result).")
  weights
}

// Returns the label of each entry ("1", "2–3", "01–05"…) for the given weights.
#let dice-ranges(dice, weights) = {
  let faces = dice-faces(dice)
  let labels = ()
  let start = 0
  for w in weights {
    assert(w >= 1, message: "Weights of a random table must be at least 1")
    let first = format-face(dice, faces.at(start))
    let last = format-face(dice, faces.at(start + w - 1))
    labels.push(if w == 1 { first } else { first + "–" + last })
    start += w
  }
  labels
}

// The result of an entry: `(weight, result)` -> result.
#let entry-result(entry) = {
  if type(entry) == array and entry.len() == 2 and type(entry.at(0)) == int { entry.at(1) } else { entry }
}
