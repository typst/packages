// src/parsers.typ
// converts xgid, gnuid, and ogid strings into a normalized xgid string

#let b64-chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
#let upper-counts = "ABCDEFGHIJKLMNO"
#let lower-counts = "abcdefghijklmno"
#let _digits = "0123456789"

// helper: format integer with ascii hyphen instead of typst's unicode minus sign
#let _signed-str(n) = {
  if n < 0 { "-" + str(calc.abs(n)) } else { str(n) }
}

// helper: safely parse non-negative integer string with fallback default
#let _safe-int(s, default) = {
  let cleaned = s.trim()
  if cleaned.len() == 0 { return default }
  for ch in cleaned.clusters() {
    if not (ch in _digits) { return default }
  }
  int(cleaned)
}

// helper: encode checker count (0..15) into xgid char
#let _count-to-xgid-char(n, is-bottom) = {
  if n <= 0 { "-" }
  else {
    let idx = calc.min(n, 15) - 1
    if is-bottom { upper-counts.at(idx) } else { lower-counts.at(idx) }
  }
}

// helper: base-26 character to board index for ogid ('0'-'9' -> 0..9, 'a'-'p' -> 10..25)
#let _ogid-char-to-index(ch) = {
  let c = lower(ch)
  if c >= "0" and c <= "9" { c.to-unicode() - "0".to-unicode() }
  else if c >= "a" and c <= "z" { c.to-unicode() - "a".to-unicode() + 10 }
  else { -1 }
}

// helper: safely fetch array element or return fallback default if out of bounds or empty
#let _array-or-default(arr, idx, default) = {
  if idx < arr.len() and arr.at(idx) != "" { arr.at(idx) } else { default }
}

// helper: decode base64 string into little-endian bit array
#let _decode-b64-bits(s) = {
  let bytes = ()
  let i = 0
  while i < s.len() {
    let p0 = b64-chars.position(s.at(i))
    let c0 = if p0 != none { p0 } else { 0 }
    let p1 = if i + 1 < s.len() { b64-chars.position(s.at(i + 1)) } else { none }
    let c1 = if p1 != none { p1 } else { 0 }
    let c2 = if i + 2 < s.len() { b64-chars.position(s.at(i + 2)) } else { none }
    let c3 = if i + 3 < s.len() { b64-chars.position(s.at(i + 3)) } else { none }

    bytes.push(c0 * 4 + calc.quo(c1, 16))
    if c2 != none {
      bytes.push(calc.rem(c1, 16) * 16 + calc.quo(c2, 4))
    }
    if c3 != none {
      bytes.push(calc.rem(c2, 4) * 64 + c3)
    }
    i += 4
  }

  let bits = ()
  for b in bytes {
    for bit-idx in range(8) {
      bits.push(calc.rem(calc.quo(b, calc.pow(2, bit-idx)), 2))
    }
  }
  bits
}

// helper: read unsigned integer from little-endian bit slice
#let _bits-to-int(bits, start, len) = {
  let val = 0
  for i in range(len) {
    if start + i < bits.len() and bits.at(start + i) == 1 {
      val += calc.pow(2, i)
    }
  }
  val
}

// parse gnuid (position_id or position_id:match_id) into xgid
#let parse-gnuid(raw) = {
  let cleaned = raw.trim()
  if lower(cleaned).starts-with("gnuid=") { cleaned = cleaned.slice(6) }
  let parts = cleaned.split(":")
  let pos-id = parts.at(0)
  let match-id = if parts.len() > 1 { parts.at(1) } else { none }

  // sensible defaults when match id is omitted
  let cube-exp = 0
  let cube-owner = 0
  let turn = 1
  let dice = "00"
  let score-me = 0
  let score-opp = 0
  let crawford = 0
  let match-len = 0
  let max-cube = 8

  if match-id != none and match-id.len() >= 12 {
    let mbits = _decode-b64-bits(match-id.slice(0, 12))
    cube-exp = _bits-to-int(mbits, 0, 4)
    let raw-cube-owner = _bits-to-int(mbits, 4, 2)
    let crawford-flag = _bits-to-int(mbits, 7, 1)
    let turn-owner = _bits-to-int(mbits, 11, 1)
    let double-flag = _bits-to-int(mbits, 12, 1)
    let d1 = _bits-to-int(mbits, 15, 3)
    let d2 = _bits-to-int(mbits, 18, 3)
    match-len = _bits-to-int(mbits, 21, 15)
    let p0-score = _bits-to-int(mbits, 36, 15)
    let p1-score = _bits-to-int(mbits, 51, 15)

    // orient active player on roll at the bottom (turn = 1)
    turn = 1
    crawford = crawford-flag
    dice = if double-flag == 1 { "D0" } else if d1 > 0 and d2 > 0 { str(d1) + str(d2) } else { "00" }

    if turn-owner == 0 {
      score-me = p0-score
      score-opp = p1-score
      cube-owner = if raw-cube-owner == 3 { 0 } else if raw-cube-owner == 0 { 1 } else { -1 }
    } else {
      score-me = p1-score
      score-opp = p0-score
      cube-owner = if raw-cube-owner == 3 { 0 } else if raw-cube-owner == 1 { 1 } else { -1 }
    }
  }

  // decode 80-bit position bitstream (pad short position ids safely)
  let padded-pos = if pos-id.len() >= 14 { pos-id.slice(0, 14) } else { pos-id + "A" * (14 - pos-id.len()) }
  let pbits = _decode-b64-bits(padded-pos)
  let counts = (0,) * 50
  let pt = 0
  let count = 0
  for b in pbits {
    if pt >= 50 { break }
    if b == 1 {
      count += 1
    } else {
      counts.at(pt) = count
      pt += 1
      count = 0
    }
  }

  // in gnubg, entries 0..24 are opponent (not on roll), 25..49 are player on roll
  let opp-pts = counts.slice(0, 24)
  let opp-bar = counts.at(24)
  let bot-pts = counts.slice(25, 49)
  let bot-bar = counts.at(49)

  // build 26-char xgid board: [top-bar, pt1..pt24, bot-bar]
  let board-chars = (_count-to-xgid-char(opp-bar, false),)
  for i in range(24) {
    let b-cnt = bot-pts.at(i)
    let t-cnt = opp-pts.at(23 - i)
    if b-cnt > 0 {
      board-chars.push(_count-to-xgid-char(b-cnt, true))
    } else if t-cnt > 0 {
      board-chars.push(_count-to-xgid-char(t-cnt, false))
    } else {
      board-chars.push("-")
    }
  }
  board-chars.push(_count-to-xgid-char(bot-bar, true))

  "XGID=" + board-chars.join("") + ":" + str(cube-exp) + ":" + _signed-str(cube-owner) + ":" + _signed-str(turn) + ":" + dice + ":" + str(score-me) + ":" + str(score-opp) + ":" + str(crawford) + ":" + str(match-len) + ":" + str(max-cube)
}

// parse ogid (opengammon id) into xgid
#let parse-ogid(raw) = {
  let cleaned = raw.trim()
  if lower(cleaned).starts-with("ogid=") { cleaned = cleaned.slice(5) }
  let parts = cleaned.split(":")

  let white-str = _array-or-default(parts, 0, "")
  let black-str = _array-or-default(parts, 1, "")
  let cube-str = _array-or-default(parts, 2, "N0N")
  let dice-raw = _array-or-default(parts, 3, "00")
  let last-actor = upper(_array-or-default(parts, 4, "B"))
  let score-w = _safe-int(_array-or-default(parts, 6, "0"), 0)
  let score-b = _safe-int(_array-or-default(parts, 7, "0"), 0)
  let match-raw = _array-or-default(parts, 8, "0")

  // turn: 1 = white (bottom), -1 = black (top)
  let turn = if last-actor == "W" { -1 } else { 1 }
  let board = (0,) * 24
  let bot-bar = 0
  let top-bar = 0

  // white checkers sit at bottom (points 1..24 mapped from ogid 24..1, bar at 0)
  for ch in white-str.clusters() {
    let p = _ogid-char-to-index(ch)
    if p == 0 {
      bot-bar += 1
    } else if p >= 1 and p <= 24 {
      board.at(24 - p) += 1
    }
  }

  // black checkers sit at top (points 1..24 mapped from ogid 24..1, bar at 25)
  for ch in black-str.clusters() {
    let p = _ogid-char-to-index(ch)
    if p == 25 {
      top-bar += 1
    } else if p >= 1 and p <= 24 {
      board.at(24 - p) -= 1
    }
  }

  let board-chars = (_count-to-xgid-char(top-bar, false),)
  for count in board {
    if count > 0 {
      board-chars.push(_count-to-xgid-char(count, true))
    } else if count < 0 {
      board-chars.push(_count-to-xgid-char(calc.abs(count), false))
    } else {
      board-chars.push("-")
    }
  }
  board-chars.push(_count-to-xgid-char(bot-bar, true))

  // parse cube (e.g. w1o -> owner w, exp 1, state offered)
  let cube-owner-char = if cube-str.len() >= 1 { upper(cube-str.at(0)) } else { "N" }
  let cube-exp = if cube-str.len() >= 2 { _safe-int(cube-str.at(1), 0) } else { 0 }
  let cube-state = if cube-str.len() >= 3 { upper(cube-str.at(2)) } else { "N" }

  let cube-owner = if cube-owner-char == "W" {
    1
  } else if cube-owner-char == "B" {
    -1
  } else {
    0
  }

  // map offered cube state ("o") to xgid double-offered dice code ("d0")
  let dice = if cube-state == "O" { "D0" } else if dice-raw.len() == 2 { dice-raw } else { "00" }

  let crawford = if lower(match-raw).ends-with("c") { 1 } else { 0 }
  let match-len-str = if crawford == 1 { match-raw.slice(0, match-raw.len() - 1) } else { match-raw }
  let match-len = _safe-int(match-len-str, 0)

  "XGID=" + board-chars.join("") + ":" + str(cube-exp) + ":" + _signed-str(cube-owner) + ":" + _signed-str(turn) + ":" + dice + ":" + str(score-w) + ":" + str(score-b) + ":" + str(crawford) + ":" + str(match-len) + ":8"
}

// normalize an existing xgid string and fill missing trailing fields with defaults
#let normalize-xgid(raw) = {
  let body = raw.trim()
  if lower(body).starts-with("xgid=") { body = body.slice(5) }
  let parts = body.split(":")
  let defaults = ("-b----E-C---eE---c-e----B-", "0", "0", "1", "00", "0", "0", "0", "0", "8")
  let out = ()
  for i in range(10) {
    out.push(_array-or-default(parts, i, defaults.at(i)))
  }
  "XGID=" + out.join(":")
}

// auto-detect input format and return a complete xgid string
#let to-xgid(id) = {
  let s = id.trim()
  if s == "" { return normalize-xgid("") }
  let low = lower(s)
  if low.starts-with("xgid=") or (s.split(":").at(0).len() == 26 and not low.starts-with("ogid=")) {
    normalize-xgid(s)
  } else if low.starts-with("ogid=") or s.split(":").len() >= 5 {
    parse-ogid(s)
  } else {
    parse-gnuid(s)
  }
}
