// src/board-state.typ
// decodes an xgid string into a base board state dictionary and supports user overrides

#import "parsers.typ": normalize-xgid, upper-counts, lower-counts

#let _die-faces = "123456"
#let _digits = "0123456789"

// helper: safely parse signed integer string with fallback default
#let _safe-signed-int(s, default) = {
  let cleaned = s.trim()
  if cleaned.len() == 0 { return default }
  let neg = cleaned.starts-with("-")
  let body = if neg or cleaned.starts-with("+") { cleaned.slice(1) } else { cleaned }
  if body.len() == 0 { return default }
  for ch in body.clusters() {
    if not (ch in _digits) { return default }
  }
  let val = int(body)
  if neg { -val } else { val }
}

// helper: decode single xgid board character into signed checker count
// positive = bottom player (a..o -> 1..15), negative = top player (a..o -> -1..-15), 0 = empty
#let _xgid-char-to-count(ch) = {
  if ch == "-" {
    0
  } else {
    let u-idx = upper-counts.position(ch)
    if u-idx != none {
      u-idx + 1
    } else {
      let l-idx = lower-counts.position(ch)
      if l-idx != none { -(l-idx + 1) } else { 0 }
    }
  }
}

// helper: parse xgid dice field into dice array and double-offered flag
// in xgid, "d" or "d0" means a double has been offered and `turn` is the player deciding
#let _parse-dice-and-offer(raw-dice, turn) = {
  let d = upper(raw-dice.trim())
  if d == "D" or d == "D0" or d == "0D" {
    (
      dice: (),
      cube-offered: true,
      offered-by: -turn,
    )
  } else if d.len() == 2 and (d.at(0) in _die-faces) and (d.at(1) in _die-faces) {
    (
      dice: (int(d.at(0)), int(d.at(1))),
      cube-offered: false,
      offered-by: 0,
    )
  } else {
    (dice: (), cube-offered: false, offered-by: 0)
  }
}

// helper: compute borne-off checkers from checkers array and bar counts
#let compute-borne-off(checkers, bar-bottom, bar-top, total-checkers: 15) = {
  let on-board-bottom = bar-bottom
  let on-board-top = bar-top
  for count in checkers {
    if count > 0 {
      on-board-bottom += count
    } else if count < 0 {
      on-board-top += calc.abs(count)
    }
  }
  (
    bottom: calc.max(0, total-checkers - on-board-bottom),
    top: calc.max(0, total-checkers - on-board-top),
  )
}

// helper: compute remaining pip counts for bottom and top players
#let compute-pips(checkers, bar-bottom, bar-top) = {
  let pips-bottom = bar-bottom * 25
  let pips-top = bar-top * 25
  for i in range(24) {
    let count = checkers.at(i)
    if count > 0 {
      pips-bottom += count * (i + 1)
    } else if count < 0 {
      pips-top += calc.abs(count) * (24 - i)
    }
  }
  (
    bottom: pips-bottom,
    top: pips-top,
  )
}

// decode an xgid string into a base board state dictionary
#let decode-xgid(xgid) = {
  let normalized = normalize-xgid(xgid)
  let body = normalized.slice(5)
  let parts = body.split(":")

  let raw-board = parts.at(0)
  let board-str = if raw-board.len() >= 26 {
    raw-board.slice(0, 26)
  } else {
    raw-board + "-" * (26 - raw-board.len())
  }

  let cube-exp = calc.max(0, _safe-signed-int(parts.at(1), 0))
  let raw-owner = _safe-signed-int(parts.at(2), 0)
  let cube-owner = if raw-owner > 0 { 1 } else if raw-owner < 0 { -1 } else { 0 }
  let raw-turn = _safe-signed-int(parts.at(3), 1)
  let turn = if raw-turn < 0 { -1 } else { 1 }
  let dice-raw = parts.at(4)
  let score-bottom = calc.max(0, _safe-signed-int(parts.at(5), 0))
  let score-top = calc.max(0, _safe-signed-int(parts.at(6), 0))
  let crawford = _safe-signed-int(parts.at(7), 0) == 1
  let match-len = calc.max(0, _safe-signed-int(parts.at(8), 0))
  let max-cube-exp = calc.max(0, _safe-signed-int(parts.at(9), 8))

  let bar-top = calc.abs(_xgid-char-to-count(board-str.at(0)))
  let bar-bottom = calc.abs(_xgid-char-to-count(board-str.at(25)))

  let checkers = ()
  for i in range(1, 25) {
    checkers.push(_xgid-char-to-count(board-str.at(i)))
  }

  let borne-off = compute-borne-off(checkers, bar-bottom, bar-top)
  let pips = compute-pips(checkers, bar-bottom, bar-top)
  let dice-info = _parse-dice-and-offer(dice-raw, turn)

  (
    xgid: normalized,
    checkers: checkers,
    bar: (
      bottom: bar-bottom,
      top: bar-top,
    ),
    borne-off: borne-off,
    pips: pips,
    turn: turn,
    dice: dice-info.dice,
    cube: (
      value: calc.pow(2, cube-exp),
      exp: cube-exp,
      owner: cube-owner,
      offered: dice-info.cube-offered,
      offered-by: dice-info.offered-by,
      max-value: calc.pow(2, max-cube-exp),
    ),
    match: (
      score-bottom: score-bottom,
      score-top: score-top,
      length: match-len,
      crawford: crawford,
    ),
  )
}

// apply optional user overrides onto a decoded base state
// any parameter left as `none` keeps the value decoded from the xgid
#let apply-overrides(
  state,
  checkers: none,
  bar: none,
  borne-off: none,
  pips: none,
  turn: none,
  dice: none,
  cube: none,
  match: none,
) = {
  let final-checkers = if checkers != none {
    assert.eq(checkers.len(), 24, message: "checkers array must contain exactly 24 elements")
    checkers
  } else {
    state.checkers
  }

  let final-bar = if bar != none {
    state.bar + bar
  } else {
    state.bar
  }

  // recalculate borne-off if checkers or bar changed, unless borne-off was explicitly overridden
  let final-borne-off = if borne-off != none {
    state.borne-off + borne-off
  } else if checkers != none or bar != none {
    compute-borne-off(final-checkers, final-bar.bottom, final-bar.top)
  } else {
    state.borne-off
  }

  // recalculate pips if checkers or bar changed, unless pips was explicitly overridden
  let final-pips = if pips != none {
    state.pips + pips
  } else if checkers != none or bar != none {
    compute-pips(final-checkers, final-bar.bottom, final-bar.top)
  } else {
    state.pips
  }

  let final-turn = if turn != none { turn } else { state.turn }
  let final-dice = if dice != none { dice } else { state.dice }

  let final-cube = if cube != none {
    let merged = state.cube + cube
    // keep cube value and exp synchronized if user overrides one of them
    if "value" in cube and not ("exp" in cube) {
      merged.exp = if cube.value >= 1 { int(calc.round(calc.log(cube.value, base: 2))) } else { 0 }
    } else if "exp" in cube and not ("value" in cube) {
      merged.value = calc.pow(2, cube.exp)
    }
    // reset active double offer unless explicitly requested in the override
    if not ("offered" in cube) {
      merged.offered = false
      if not ("offered-by" in cube) {
        merged.offered-by = 0
      }
    } else if merged.offered and merged.offered-by == 0 {
      merged.offered-by = -final-turn
    }
    merged
  } else {
    state.cube
  }

  let final-match = if match != none {
    state.match + match
  } else {
    state.match
  }

  (
    xgid: state.xgid,
    checkers: final-checkers,
    bar: final-bar,
    borne-off: final-borne-off,
    pips: final-pips,
    turn: final-turn,
    dice: final-dice,
    cube: final-cube,
    match: final-match,
  )
}
