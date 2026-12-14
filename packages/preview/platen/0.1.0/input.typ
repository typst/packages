// SPDX-FileCopyrightText: 2026 Zygmunt Krynicki
// SPDX-License-Identifier: Apache-2.0
// Platen's input side: what the terminal sends to the host when a person
// types or uses the mouse, and drawings of those actions.
//
// platen.typ imports this file and re-exports its public names; the API is
// described in the comment at the top of platen.typ. This file is
// standalone (it imports nothing): it reads a terminal state but never
// changes one.
//
// The encodings follow xterm's ctlseqs, sections "PC-Style Function Keys",
// "Alt and Meta Keys" and "Mouse Tracking", and for the kitty keyboard
// protocol kitty's "Comprehensive keyboard handling in terminals". Where
// those leave a case open, the functions refuse it (an assertion) rather
// than guess; each such place says so.

// ===========================================================================
// 1. ACTIONS
// ===========================================================================

#let _mod-names = ("shift", "alt", "ctrl", "meta", "super", "hyper")
#let _mod-labels = (shift: "Shift", alt: "Alt", ctrl: "Ctrl", meta: "Meta", super: "Super", hyper: "Hyper")

// Modifiers as a sorted array of names, from a name or an array of names.
#let _mods(m) = {
  let list = if m == none { () } else if type(m) == str { (m,) } else { m }
  let out = ()
  for x in list {
    let k = lower(x)
    if k == "control" { k = "ctrl" }
    assert(k in _mod-names, message: "platen: unknown modifier " + repr(x))
    if k not in out { out.push(k) }
  }
  _mod-names.filter(n => n in out)
}

// Named keys, by lower-case name or alias.
#let _key-aliases = (
  "esc": "Escape", "escape": "Escape", "enter": "Enter", "return": "Enter",
  "tab": "Tab", "backspace": "Backspace", "space": "Space",
  "up": "Up", "down": "Down", "left": "Left", "right": "Right",
  "home": "Home", "end": "End", "insert": "Insert", "ins": "Insert",
  "delete": "Delete", "del": "Delete", "pageup": "PageUp", "pgup": "PageUp",
  "pagedown": "PageDown", "pgdn": "PageDown",
  "shift": "Shift", "ctrl": "Ctrl", "control": "Ctrl", "alt": "Alt",
  "meta": "Meta", "super": "Super", "hyper": "Hyper",
)
#let _modifier-keys = ("Shift", "Ctrl", "Alt", "Meta", "Super", "Hyper")
#let _keypad-names = (
  "KP_0", "KP_1", "KP_2", "KP_3", "KP_4", "KP_5", "KP_6", "KP_7", "KP_8", "KP_9",
  "KP_Enter", "KP_Add", "KP_Subtract", "KP_Multiply", "KP_Divide",
  "KP_Decimal", "KP_Separator", "KP_Equal",
)

#let _key-name(name) = {
  if name.clusters().len() == 1 { return name }
  let k = _key-aliases.at(lower(name), default: none)
  if k != none { return k }
  if name.match(regex("^[Ff]([1-9]|1[0-2])$")) != none { return upper(name) }
  if name in _keypad-names { return name }
  panic("platen: unknown key " + repr(name))
}

/// A key event: a key, the modifiers held, and press, repeat or release.
#let key(name, mods: (), event: "press", text: auto) = {
  assert(event in ("press", "repeat", "release"), message: "platen: a key event is press, repeat or release, not " + repr(event))
  let n = _key-name(name)
  // A key with one character is the key that types it: a letter key is
  // the lower-case letter, and Shift makes it upper-case.
  if n.clusters().len() == 1 and lower(n) != upper(n) { n = lower(n) }
  if n == " " { n = "Space" }
  (kind: "key", name: n, mods: _mods(mods), event: event, text: text)
}

#let _mouse-events = ("move", "press", "release", "click", "drag", "wheel-up", "wheel-down")
#let _buttons = ("left": 0, "middle": 1, "right": 2)

/// A mouse event at a cell. `from` is the cell the pointer came from, for
/// move and drag; `px` the position in pixels, for mode 1016.
#let mouse(event, row, col, button: auto, mods: (), from: none, px: none) = {
  assert(event in _mouse-events, message: "platen: a mouse event is one of " + _mouse-events.join(", ") + ", not " + repr(event))
  let b = if button != auto { button } else if event in ("press", "release", "click", "drag") { "left" } else { none }
  assert(b == none or b in _buttons, message: "platen: a mouse button is left, middle or right")
  assert(not (event == "drag" and b == none), message: "platen: a drag holds a button")
  (kind: "mouse", event: event, row: row, col: col, button: b, mods: _mods(mods), from: from, px: px)
}

/// The terminal window gains (true) or loses (false) the keyboard focus.
#let focus(gained) = (kind: "focus", gained: gained)

/// Text pasted into the terminal.
#let paste(text) = (kind: "paste", text: text)

// ===========================================================================
// 2. ENCODING
// ===========================================================================

#let _c0 = (
  "NUL", "SOH", "STX", "ETX", "EOT", "ENQ", "ACK", "BEL", "BS", "HT", "LF",
  "VT", "FF", "CR", "SO", "SI", "DLE", "DC1", "DC2", "DC3", "DC4", "NAK",
  "SYN", "ETB", "CAN", "EM", "SUB", "ESC", "FS", "GS", "RS", "US",
)

// One character as a token: a control by its name, SP and DEL too.
#let _char-token(c) = {
  let n = str.to-unicode(c)
  if n < 32 { _c0.at(n) } else if n == 32 { "SP" } else if n == 127 { "DEL" } else { c }
}

// The names that a token array reads as controls (platen.typ's _c0-codes
// and _c1-finals). Text that spells one is sent as platen.literal(text),
// which is (raw: text), so that feeding it prints the letters.
#let _control-names = _c0 + ("SP", "DEL", "IND", "NEL", "HTS", "RI", "SS2", "SS3",
  "DCS", "SOS", "CSI", "ST", "OSC", "PM", "APC")

// Text as tokens: runs of graphic characters, controls by name. Spaces
// stay in a run, unless the run is nothing but ASCII spaces. The text is
// taken a code point at a time, as the terminal sends it: CR LF is two
// controls, and a cluster of several code points stays in its run.
#let _text-tokens(text) = {
  let out = ()
  let run = ""
  let flush(run) = if run == "" { () }
    else if run.codepoints().all(c => c == " ") { ("SP",) * run.len() }
    else if run in _control-names { ((raw: run),) }
    else { (run,) }
  for c in text.codepoints() {
    let t = _char-token(c)
    if t == c or c == " " { run += c } else {
      out += flush(run)
      run = ""
      out.push(t)
    }
  }
  out + flush(run)
}

// What Ctrl does to a key that types an ASCII character: the C0 control
// it sends, as in the VT100 User Guide, table 3-5, and the superset of it
// that the kitty keyboard protocol lists ("Legacy ctrl mapping of ASCII
// keys"). Other keys are left alone by Ctrl.
#let _ctrl-map = {
  let m = (" ": 0, "@": 0, "2": 0, "[": 27, "3": 27, "\\": 28, "4": 28,
    "]": 29, "5": 29, "^": 30, "6": 30, "~": 30, "_": 31, "7": 31, "/": 31,
    "8": 127, "?": 127)
  for (i, c) in "abcdefghijklmnopqrstuvwxyz".clusters().enumerate() { m.insert(c, i + 1) }
  m
}

// The text a key types with the modifiers held, or none: a character key
// with no modifier but Shift. Shift makes a letter upper-case; for other
// keys the caller gives the shifted character as `text`.
#let _key-text(a) = {
  if a.mods.any(m => m != "shift") { return none }
  if a.text != auto { return a.text }
  if a.name == "Space" { return " " }
  if a.name.clusters().len() != 1 { return none }
  if "shift" in a.mods { upper(a.name) } else { a.name }
}

// --- xterm ------------------------------------------------------------------

// xterm's modifier parameter less 1 (ctlseqs, PC-Style Function Keys):
// Shift 1, Alt 2, Control 4, Meta 8.
#let _xterm-mod(mods) = {
  assert("super" not in mods and "hyper" not in mods, message: "platen: xterm's key encoding has no Super or Hyper modifier; use the kitty keyboard protocol")
  (if "shift" in mods { 1 } else { 0 }) + (if "alt" in mods { 2 } else { 0 }) + (if "ctrl" in mods { 4 } else { 0 }) + (if "meta" in mods { 8 } else { 0 })
}
// Cursor keys, with Home and End, which DECCKM switches between CSI and
// SS3; F1–F4, sent with SS3; the keys sent as CSI n ~.
#let _cursor-finals = (Up: "A", Down: "B", Right: "C", Left: "D", Home: "H", End: "F")
#let _pf-finals = (F1: "P", F2: "Q", F3: "R", F4: "S")
#let _tilde-codes = (
  Insert: 2, Delete: 3, PageUp: 5, PageDown: 6, F5: 15, F6: 17, F7: 18,
  F8: 19, F9: 20, F10: 21, F11: 23, F12: 24,
)
// The keypad keys whose application-mode sequence is the same in xterm's
// PC-style and VT220-style tables: (numeric, application). The digits and
// the decimal point differ between the two and are not modelled.
#let _keypad-codes = (
  KP_Enter: (("CR",), ("SS3", "M")), KP_Multiply: (("*",), ("SS3", "j")),
  KP_Add: (("+",), ("SS3", "k")), KP_Separator: ((",",), ("SS3", "l")),
  KP_Subtract: (("-",), ("SS3", "m")), KP_Divide: (("/",), ("SS3", "o")),
  KP_Equal: (("=",), ("SS3", "X")),
)

#let _xterm-key(s, a) = {
  let n = a.name
  if a.event == "release" { return ((), "xterm reports key presses only: a release sends nothing") }
  if n in _modifier-keys { return ((), "a modifier key alone sends nothing") }
  let again = if a.event == "repeat" { "auto-repeat sends the key again; " } else { "" }
  let m = _xterm-mod(a.mods)
  let mp = str(m + 1)
  if n in _cursor-finals {
    let f = _cursor-finals.at(n)
    if m > 0 { return ((("CSI", "1", ";", mp, f),), again + "modifiers as a parameter: 1 + their sum") }
    if s.modes.decckm { return ((("SS3", f),), again + "DECCKM set: application cursor keys") }
    return ((("CSI", f),), again + "DECCKM reset: normal cursor keys")
  }
  if n in _pf-finals {
    let f = _pf-finals.at(n)
    if m > 0 { return ((("CSI", "1", ";", mp, f),), again + "with modifiers SS3 becomes CSI 1 ; m") }
    return ((("SS3", f),), again + "F1 to F4 are sent with SS3")
  }
  if n in _tilde-codes {
    let c = str(_tilde-codes.at(n))
    if m > 0 { return ((("CSI", c, ";", mp, "~"),), again + "modifiers as a second parameter") }
    return ((("CSI", c, "~"),), again + "a key sent as CSI n ~")
  }
  if n in _keypad-names {
    assert(n in _keypad-codes, message: "platen: " + n + " is not modelled: xterm's keypad digits depend on the keyboard type")
    assert(m == 0, message: "platen: keypad keys with modifiers are not modelled")
    let (num, app) = _keypad-codes.at(n)
    return if s.modes.decnkm { ((app,), again + "application keypad (DECKPAM)") } else { ((num,), again + "numeric keypad (DECKPNM)") }
  }
  // Keys that send characters. Alt and Meta prefix ESC: xterm does so with
  // altSendsEscape or metaSendsEscape set; by default it sets the eighth
  // bit instead, which is not modelled (ctlseqs, Alt and Meta Keys).
  let ctrl = "ctrl" in a.mods
  let shift = "shift" in a.mods
  let body = if n == "Enter" {
    if s.modes.lnm { ("CR", "LF") } else { ("CR",) }
  } else if n == "Tab" {
    if shift { ("CSI", "Z") } else { ("HT",) }
  } else if n == "Backspace" { ("DEL",) }
  else if n == "Escape" { ("ESC",) }
  else {
    let c = if a.text != auto { a.text } else if n == "Space" { " " } else if shift { upper(n) } else { n }
    let code = if ctrl { _ctrl-map.at(lower(c), default: none) } else { none }
    if code != none { (_char-token(str.from-unicode(code)),) } else { _text-tokens(c) }
  }
  let why = if "alt" in a.mods or "meta" in a.mods {
    body = ("ESC",) + body
    "Alt or Meta prefixes ESC"
  } else if ctrl { "Ctrl sends a C0 control" } else { "the key's character" }
  ((body,), again + why)
}

// --- kitty ------------------------------------------------------------------

#let _kitty-bits = (shift: 1, alt: 2, ctrl: 4, super: 8, hyper: 16, meta: 32)
#let _kitty-mod(mods) = mods.map(m => _kitty-bits.at(m)).sum(default: 0)
// Functional keys: (number, final). CSI 1 ; m X loses its parameters
// when there is nothing to put in them.
#let _kitty-functional = (
  Escape: (27, "u"), Enter: (13, "u"), Tab: (9, "u"), Backspace: (127, "u"),
  Insert: (2, "~"), Delete: (3, "~"), PageUp: (5, "~"), PageDown: (6, "~"),
  Up: (1, "A"), Down: (1, "B"), Right: (1, "C"), Left: (1, "D"),
  Home: (1, "H"), End: (1, "F"), F1: (1, "P"), F2: (1, "Q"), F3: (13, "~"),
  F4: (1, "S"), F5: (15, "~"), F6: (17, "~"), F7: (18, "~"), F8: (19, "~"),
  F9: (20, "~"), F10: (21, "~"), F11: (23, "~"), F12: (24, "~"),
)
// The modifier keys themselves, reported only with flag 8: the left ones.
#let _kitty-modifier-codes = (Shift: 57441, Ctrl: 57442, Alt: 57443, Super: 57444, Hyper: 57445, Meta: 57446)

#let _kitty-key(s, a, flags) = {
  let all = flags.bit-and(8) != 0
  let events = flags.bit-and(2) != 0
  assert(all or flags.bit-and(1) != 0, message: "platen: kitty flags without 1 or 8 are not modelled")
  let n = a.name
  assert(n not in _keypad-names, message: "platen: keypad keys in the kitty protocol are not modelled")
  if a.event == "release" and not events { return ((), "kitty: releases are reported only with flag 2") }
  let ev = if events { ("press": 1, "repeat": 2, "release": 3).at(a.event) } else { 1 }
  let bits = _kitty-mod(a.mods)
  let text = _key-text(a)
  if n in _modifier-keys {
    if not all { return ((), "kitty: modifier keys are reported only with flag 8") }
    // The key's own bit includes the effect of this event.
    let own = _kitty-bits.at(lower(n))
    bits = if a.event == "release" { bits.bit-and(own.bit-not()) } else { bits.bit-or(own) }
  } else if not all {
    if text != none {
      if a.event == "release" { return ((), "kitty: keys that type text send it, and no release, without flag 8") }
      return ((_text-tokens(text),), "kitty: a key that types text sends the text")
    }
    if n in ("Enter", "Tab", "Backspace") {
      // These keep their legacy bytes, so that a shell stays usable
      // (kitty-kbd, "Disambiguate escape codes" and its table of C0
      // controls). Super, Hyper and Meta are not in that table.
      if a.event == "release" { return ((), "kitty: Enter, Tab and Backspace have no release without flag 8") }
      assert(a.mods.all(m => m in ("shift", "alt", "ctrl")), message: "platen: " + n + " with Super, Hyper or Meta is not modelled")
      let shift = "shift" in a.mods
      let ctrl = "ctrl" in a.mods
      let alt = "alt" in a.mods
      let body = if n == "Enter" { ("CR",) }
        else if n == "Backspace" { if ctrl { ("BS",) } else { ("DEL",) } }
        else if shift and not (ctrl and alt) { ("CSI", "Z") }
        else { ("HT",) }
      if alt { body = ("ESC",) + body }
      return ((body,), "kitty: Enter, Tab and Backspace keep their legacy bytes")
    }
  }
  let (code, final) = if n in _modifier-keys { (_kitty-modifier-codes.at(n), "u") }
    else { _kitty-functional.at(n, default: (none, none)) }
  if code == none {
    // A key that types a character: its unshifted code point.
    let c = if n == "Space" { " " } else { n }
    assert(c.clusters().len() == 1, message: "platen: no kitty code for " + n)
    final = "u"
    if c.codepoints().len() == 1 { code = str.to-unicode(c) } else {
      // A character of several code points (e and a combining acute) is
      // no key's code. Its text is reported with the key number 0, which
      // kitty-kbd ("Text as code points") uses when no known key goes
      // with the text; kitty sends nothing for such an event without text
      // (key_encoding.c), and a release has none.
      if a.event == "release" { return ((), "kitty: text with no key of its own has no release") }
      assert(text != none, message: "platen: kitty has no key code for " + repr(n) + " with modifiers other than Shift")
      code = 0
    }
  }
  let key-field = (str(code),)
  if flags.bit-and(4) != 0 and final == "u" and "shift" in a.mods and n.clusters().len() == 1 and lower(n) != upper(n) and upper(n).codepoints().len() == 1 {
    // Alternate keys: the shifted key, only with Shift, and only when it
    // is one code point (Shift+ß is "SS", which is text, not a key).
    key-field += (":", str(str.to-unicode(upper(n))))
  }
  let mod-field = if bits > 0 or ev != 1 { (str(bits + 1),) + if ev != 1 { (":", str(ev)) } else { () } } else { () }
  let text-field = if all and flags.bit-and(16) != 0 and text != none and a.event != "release" {
    text.codepoints().map(c => str(str.to-unicode(c))).intersperse(":")
  } else { () }
  let toks = if final == "u" {
    ("CSI",) + key-field + if mod-field != () or text-field != () { (";",) + mod-field } else { () } + if text-field != () { (";",) + text-field } else { () } + ("u",)
  } else if final == "~" {
    ("CSI", str(code)) + if mod-field != () { (";",) + mod-field } else { () } + ("~",)
  } else {
    ("CSI",) + if mod-field != () { ("1", ";") + mod-field } else { () } + (final,)
  }
  ((toks,), "kitty keyboard protocol, flags " + str(flags))
}

// --- mouse ------------------------------------------------------------------

// The tracking mode in force, and the encoding. As in xterm, the state
// holds at most one of each: setting one clears the others (see
// _set-dec-mode).
#let _mouse-mode(s) = {
  for m in ("1003", "1002", "1000", "9") { if s.modes.at(m, default: false) { return m } }
  if s.modes.at("1001", default: false) { panic("platen: highlight tracking (1001) is not modelled") }
  none
}
#let _mouse-encoding(s) = {
  for m in ("1016", "1006", "1015", "1005") { if s.modes.at(m, default: false) { return m } }
  none
}
#let _mode-names = ("9": "X10 mode (9)", "1000": "normal tracking (1000)", "1002": "button-event tracking (1002)", "1003": "any-event tracking (1003)")

// One report: button value b (without the 32 of the old encodings).
#let _mouse-report(s, a, b, release: false) = {
  let enc = _mouse-encoding(s)
  let (x, y) = if enc == "1016" {
    assert(a.px != none, message: "platen: mode 1016 reports pixels; give the mouse event px: (x, y)")
    a.px
  } else { (a.col, a.row) }
  if enc == "1006" or enc == "1016" {
    return ("CSI", "<", str(b), ";", str(x), ";", str(y), if release { "m" } else { "M" })
  }
  // The old encodings cannot say which button was released.
  let cb = if release { 3 + b.bit-and(0b11100) } else { b }
  if enc == "1015" { return ("CSI", str(cb + 32), ";", str(x), ";", str(y), "M") }
  let limit = if enc == "1005" { 2047 } else { 255 }
  for v in (cb, x, y) {
    assert(v + 32 <= limit, message: "platen: " + str(v) + " cannot be sent in the " + if enc == "1005" { "UTF-8 (1005)" } else { "default" } + " encoding")
  }
  // Each value is one character, value + 32. Above 127 the default
  // encoding sends one byte, shown here as the character of that code.
  ("CSI", "M", _char-token(str.from-unicode(cb + 32)), _char-token(str.from-unicode(x + 32)), _char-token(str.from-unicode(y + 32)))
}

#let _mouse(s, a) = {
  assert(a.row >= 1 and a.row <= s.rows and a.col >= 1 and a.col <= s.cols, message: "platen: the mouse is outside the screen")
  let mode = _mouse-mode(s)
  if mode == none { return ((), "mouse reporting is off: the terminal keeps the mouse") }
  let name = _mode-names.at(mode)
  let enc = _mouse-encoding(s)
  let enc-name = if enc == none { "" } else { ", " + ("1005": "UTF-8", "1006": "SGR", "1015": "urxvt", "1016": "SGR pixels").at(enc) + " (" + enc + ")" }
  let e = a.event
  let btn = if a.button == none { 0 } else { _buttons.at(a.button) }
  if mode == "9" {
    // X10: presses of buttons 1–3 only, with no modifiers.
    if e == "press" or e == "click" { return ((_mouse-report(s, a, btn),), name + ": presses only" + enc-name) }
    if e in ("wheel-up", "wheel-down") { return ((), name + " gives no wheel report in ctlseqs (unverified)") }
    return ((), name + " reports presses only")
  }
  assert("super" not in a.mods and "hyper" not in a.mods, message: "platen: mouse reports have no Super or Hyper bit")
  let mb = (if "shift" in a.mods { 4 } else { 0 }) + (if "alt" in a.mods or "meta" in a.mods { 8 } else { 0 }) + (if "ctrl" in a.mods { 16 } else { 0 })
  let why = name + enc-name
  if e == "press" { return ((_mouse-report(s, a, btn + mb),), why) }
  if e == "release" { return ((_mouse-report(s, a, btn + mb, release: true),), why) }
  if e == "click" { return ((_mouse-report(s, a, btn + mb), _mouse-report(s, a, btn + mb, release: true)), why + ": a press, then a release") }
  if e == "wheel-up" or e == "wheel-down" {
    // Buttons 4 and 5, as 64 and 65; their releases are not reported.
    return ((_mouse-report(s, a, (if e == "wheel-up" { 64 } else { 65 }) + mb),), why + ": the wheel is buttons 4 and 5")
  }
  if e == "drag" {
    if mode == "1000" { return ((), name + " reports no motion; drags need 1002 or 1003") }
    return ((_mouse-report(s, a, 32 + btn + mb),), why + ": motion adds 32")
  }
  // Motion with no button held: the button bits read 3, "released".
  if mode != "1003" { return ((), name + " reports no motion without a button; that needs 1003") }
  ((_mouse-report(s, a, 32 + 3 + mb),), why + ": motion, no button (3), adds 32")
}

// --- all --------------------------------------------------------------------

#let _encode(s, a) = {
  assert(type(a) == dictionary and "kind" in a, message: "platen: not an input action: " + repr(a))
  if a.kind == "key" {
    let flags = s.at("kbd", default: (0,)).last()
    if flags != 0 { _kitty-key(s, a, flags) } else { _xterm-key(s, a) }
  } else if a.kind == "mouse" { _mouse(s, a) }
  else if a.kind == "focus" {
    if not s.modes.at("1004", default: false) { return ((), "focus reporting (1004) is off") }
    let report = ("CSI", if a.gained { "I" } else { "O" })
    ((report,), "focus reporting (1004)")
  } else if a.kind == "paste" {
    let body = _text-tokens(a.text)
    if s.modes.at("2004", default: false) {
      ((("CSI", "200", "~") + body + ("CSI", "201", "~"),), "bracketed paste (2004)")
    } else { ((body,), "the text as if typed: bracketed paste (2004) is off") }
  } else { panic("platen: unknown action " + repr(a.kind)) }
}

/// What the terminal sends for an action: an array of reports, each a token
/// array; empty when it sends nothing.
#let reports(s, a) = _encode(s, a).at(0)

/// What the terminal sends for an action as one token array, or none.
#let encode(s, a) = {
  let r = reports(s, a)
  if r.len() == 0 { none } else { r.join() }
}

/// Why the terminal sends what it sends (or nothing): a short phrase.
#let explain(s, a) = _encode(s, a).at(1)

// A short description of an action, for captions.
#let _describe(a) = {
  if a.kind == "key" {
    let label = if a.name.clusters().len() == 1 { upper(a.name) } else { a.name }
    let chord = a.mods.map(m => _mod-labels.at(m)) + (label,)
    [#a.event #chord.join("+")]
  } else if a.kind == "mouse" {
    let what = if a.event == "wheel-up" { [wheel up] } else if a.event == "wheel-down" { [wheel down] }
      else if a.event == "move" { [move] } else [#a.event #a.button]
    let mods = a.mods.map(m => _mod-labels.at(m) + "+").join()
    [#mods#what at col #a.col, row #a.row]
  } else if a.kind == "focus" { if a.gained [focus in] else [focus out] }
  else [paste]
}

// ===========================================================================
// 3. DRAWINGS
// ===========================================================================
//
// Black outlines on white, with hatching where a surface needs a tone, so
// that they print on a monochrome printer.

#let _mono = "DejaVu Sans Mono"
#let _hatch(step, stroke) = tiling(size: (step, step), relative: "parent", place(
  line(start: (-1pt, step + 1pt), end: (step + 1pt, -1pt), stroke: stroke),
))

// A vertical arrow in a box of the given height: up or down.
#let _varrow(len, up: false, stroke: 0.6pt, head: 2.2pt) = box(width: head * 1.4, height: len, {
  let x = head * 0.7
  let (tip, tail) = if up { (0pt, len) } else { (len, 0pt) }
  let back = if up { tip + head } else { tip - head }
  place(line(start: (x, tail), end: (x, back), stroke: stroke))
  place(polygon(fill: black, (x, tip), (x - head * 0.6, back), (x + head * 0.6, back)))
})

// --- the hand -------------------------------------------------------------

// A pointing hand, index finger up, in a box 12.2 × 15 units; the tip of
// the finger, the hot spot, is at (4.4, 0).
#let _hand-size = (12.2, 15)
#let _hand-hot = (4.4, 0)
#let _hand(u, stroke: 0.6pt) = box(width: 12.2 * u, height: 15 * u, {
  let p(x, y) = (x * u, y * u)
  place(curve(
    fill: white, stroke: (thickness: stroke, join: "round"),
    curve.move(p(3.2, 1.2)),
    curve.cubic(p(3.2, -0.4), p(5.6, -0.4), p(5.6, 1.2)), // finger tip
    curve.line(p(5.6, 6.0)),
    curve.cubic(p(5.6, 4.5), p(7.8, 4.5), p(7.8, 6.2)), // middle finger
    curve.cubic(p(7.8, 4.9), p(9.9, 4.9), p(9.9, 6.6)), // ring finger
    curve.cubic(p(9.9, 5.6), p(11.8, 5.8), p(11.8, 7.6)), // little finger
    curve.line(p(11.8, 10.6)),
    curve.cubic(p(11.8, 12.8), p(10.6, 13.6), p(9.8, 14.6)), // heel
    curve.line(p(5.0, 14.6)), // wrist
    curve.cubic(p(3.6, 13.4), p(2.2, 11.6), p(0.9, 9.8)),
    curve.cubic(p(0.2, 8.8), p(1.0, 7.6), p(1.9, 8.1)), // thumb
    curve.line(p(3.2, 9.0)),
    curve.close(),
  ))
  // The folded fingers.
  let s = (thickness: stroke * 0.7, cap: "round")
  place(line(start: p(5.6, 6.0), end: p(5.6, 8.4), stroke: s))
  place(line(start: p(7.8, 6.2), end: p(7.8, 8.2), stroke: s))
  place(line(start: p(9.9, 6.6), end: p(9.9, 8.3), stroke: s))
})

// --- the finger -----------------------------------------------------------

// An index finger reaching in from the right and a little from above, seen
// from its side and somewhat from on top, so that the nail shows. `u` is
// the unit: the finger is 0.9 units thick past its last joint and less
// towards the tip. Two phalanges show: the last, 1.45 units long, slopes
// down to the left, and the middle one runs off almost level to where the
// finger is cut off without an edge. The origin is the lowest point of the
// pad, where it touches; the finger takes up `_finger-box`, in units, to
// the left, above and to the right of it.
#let _finger-box = (left: 0.4, above: 1.55, right: 2.15)
#let _finger(u, stroke: 0.6pt) = {
  // Points are given along a phalanx (`t`, from its start) and across it
  // (`v`, from the back of the finger at -0.4 to its inside at 0.4).
  let frame(ox, oy, angle) = {
    let (co, si) = (calc.cos(angle), calc.sin(angle))
    (t, v) => ((ox + t * co + v * si - 0.36) * u, (oy - t * si + v * co - 0.20) * u)
  }
  let (a1, a2) = (32deg, 6deg)
  let d = frame(0, 0, a1) // the last phalanx, from the tip
  let m = frame(1.45 * calc.cos(a1), -1.45 * calc.sin(a1), a2) // the middle one, from the joint
  place(curve(
    fill: white, stroke: (thickness: stroke, join: "round", cap: "round"),
    curve.move(m(1.2, -0.44)),
    curve.line(m(0.30, -0.44)),
    curve.cubic(m(0.12, -0.47), d(1.38, -0.41), d(1.10, -0.36)), // over the knuckle
    curve.cubic(d(0.95, -0.345), d(0.78, -0.34), d(0.62, -0.33)), // to the root of the nail
    curve.cubic(d(0.42, -0.32), d(0.22, -0.30), d(0.08, -0.24)), // the nail
    curve.cubic(d(-0.02, -0.19), d(-0.04, -0.02), d(0.02, 0.10)), // the tip
    curve.cubic(d(0.07, 0.22), d(0.20, 0.36), d(0.38, 0.43)), // the pad
    curve.cubic(d(0.56, 0.49), d(0.85, 0.47), d(1.05, 0.42)),
    curve.cubic(d(1.18, 0.39), d(1.28, 0.37), d(1.38, 0.37)), // the crease of the joint
    curve.cubic(d(1.48, 0.40), m(0.22, 0.44), m(0.40, 0.46)),
    curve.cubic(m(0.70, 0.49), m(0.95, 0.47), m(1.2, 0.45)),
  ))
  let s = (thickness: stroke * 0.8, cap: "round", join: "round")
  // The nail, seen from on top: its fold of skin at the root, its near
  // edge, and its free edge round the tip.
  place(curve(stroke: s,
    curve.move(d(0.62, -0.33)),
    curve.cubic(d(0.72, -0.26), d(0.72, -0.12), d(0.60, -0.06)),
    curve.cubic(d(0.42, -0.02), d(0.24, 0.0), d(0.12, -0.02)),
    curve.cubic(d(0.04, -0.04), d(0.01, -0.14), d(0.08, -0.24)),
  ))
  // The folds of skin over the joint, and the crease inside it.
  let thin = (thickness: stroke * 0.7, cap: "round")
  place(curve(stroke: thin, curve.move(d(1.30, -0.37)), curve.cubic(d(1.37, -0.30), d(1.38, -0.20), d(1.33, -0.12))))
  place(curve(stroke: thin, curve.move(m(0.06, -0.44)), curve.cubic(m(0.13, -0.36), m(0.14, -0.26), m(0.10, -0.17))))
  place(curve(stroke: thin, curve.move(m(0.22, -0.44)), curve.cubic(m(0.27, -0.38), m(0.28, -0.32), m(0.26, -0.26))))
  place(curve(stroke: thin, curve.move(d(1.38, 0.37)), curve.cubic(d(1.36, 0.30), d(1.32, 0.25), d(1.27, 0.22))))
}

// --- the mouse ------------------------------------------------------------

// A mouse seen from above, 9 × 12.5 units, under a band 4.5 units high for
// the arrows that show a button going down or up. `button` is marked:
// black while it is down (press, click, drag), hatched as it comes up
// (release). The wheel is hatched with ridges when it turns, with a double
// arrow for the direction.
#let _mouse-glyph(u, button: none, event: none, stroke: 0.6pt) = {
  let w = 9 * u
  let h = 12.5 * u
  let band = 4.5 * u
  let split = 5 * u // the buttons end here
  box(width: w, height: band + h, {
    let p(x, y) = (x, band + y)
    let down = event in ("press", "click", "drag")
    let fill = if down { black } else if event == "release" { _hatch(1.5pt, 0.5pt) } else { none }
    // The body.
    place(dy: band, rect(width: w, height: h, radius: 4.5 * u, fill: white, stroke: stroke))
    // The pressed or released button, clipped to the body.
    if button in ("left", "right") and fill != none {
      place(dy: band, box(width: w, height: h, radius: 4.5 * u, clip: true,
        place(dx: if button == "left" { 0pt } else { w / 2 }, rect(width: w / 2, height: split, fill: fill, stroke: none))))
    }
    place(line(start: p(0pt, split), end: p(w, split), stroke: stroke))
    place(line(start: p(w / 2, 0pt), end: p(w / 2, split), stroke: stroke))
    // The wheel, which is also the middle button.
    let ww = 2.2 * u
    let wh = 3.4 * u
    let wheel = event in ("wheel-up", "wheel-down")
    let wfill = if button == "middle" and fill != none { fill } else { white }
    place(dx: (w - ww) / 2, dy: band + 0.8 * u, rect(width: ww, height: wh, radius: ww / 2, fill: wfill, stroke: stroke))
    if wheel {
      for i in range(1, 4) {
        let y = band + 0.8 * u + wh * i / 4
        place(line(start: ((w - ww) / 2 + 0.3 * u, y), end: ((w + ww) / 2 - 0.3 * u, y), stroke: stroke * 0.8))
      }
    }
    // Arrows in the band: down for a press, up for a release, both for a
    // click; a double arrow for the wheel.
    let ax = if button == "left" { w / 4 } else if button == "right" { 3 * w / 4 } else { w / 2 }
    let arrow(x, up) = place(dx: x - 1.6 * u * 0.7, _varrow(band - 0.6 * u, up: up, stroke: stroke, head: 1.6 * u))
    if event == "press" { arrow(ax, false) }
    else if event == "release" { arrow(ax, true) }
    else if event == "click" { arrow(ax - 1.1 * u, false); arrow(ax + 1.1 * u, true) }
    else if wheel {
      let up = event == "wheel-up"
      arrow(w / 2, up)
      // A second head makes it a double arrow.
      let y = if up { 1.4 * u } else { band - 0.6 * u - 2.6 * u }
      let tip = if up { y } else { y + 1.6 * u }
      let back = if up { y + 1.6 * u } else { y }
      place(polygon(fill: black, (w / 2, tip), (w / 2 - 1.0 * u, back), (w / 2 + 1.0 * u, back)))
    }
  })
}

/// A mouse seen from above, with a button or the wheel marked for an event.
#let mouse-glyph(button: none, event: none, size: 8pt) = _mouse-glyph(size * 0.12, button: button, event: event)

// --- keycaps --------------------------------------------------------------

#let _key-labels = (
  Escape: "Esc", Backspace: "Backspace", PageUp: "PgUp", PageDown: "PgDn",
  Insert: "Ins", Delete: "Del", Up: "↑", Down: "↓", Left: "←", Right: "→",
  Space: "Space",
)
#let _cap-label(name) = {
  if name.clusters().len() == 1 { return upper(name) }
  if name.starts-with("KP_") { return name.slice(3) }
  _key-labels.at(name, default: name)
}
#let _state-words = (up: [at rest], press: [press], held: [held], repeat: [repeat], release: [release])

/// A key on a keyboard in isometric projection, in one of five states:
///   "up"       at rest: the sides of the key show in full
///   "press"    going down: sunk halfway, a finger on top, a down arrow
///   "held"     all the way down: sunk as far as it goes, a finger on top
///   "repeat"   held long enough to repeat: as held, with a circular arrow
///   "release"  coming back up: sunk halfway, the finger lifted clear of
///              its shadow, an up arrow
/// The row of keys runs up and to the right; whoever types sits at the
/// lower right, so the front and the left end of the key show, and the
/// finger reaches the key over its front. A key that goes down keeps its
/// shape and sinks into a well in the deck.
#let keycap(label, state: "up", size: 8pt, width: auto, caption: auto, finger: auto) = context {
  assert(state in _state-words, message: "platen: a keycap is up, press, held, repeat or release")
  let s = size.to-absolute()
  // One symbol (an arrow) is set larger than a word.
  let one = label.clusters().len() == 1 and lower(label) == upper(label) and label.match(regex("^[0-9]$")) == none
  let lab = box(text(font: _mono, size: if one { 1.15 * s } else { 0.85 * s }, weight: "bold", top-edge: "cap-height", bottom-edge: "baseline", label))
  let lsize = measure(lab)
  // The key is a block that narrows to its top: `w` by `d` on the deck,
  // `inset` less on every side at the top. Lengths here are in units of s.
  let w = if width == auto { calc.max(3.0, lsize.width / s + 2.1) } else { width / s }
  let inset = 0.2
  let d = 1.6 + 2 * inset
  let travel = 0.7
  let low = 0.4 // the side that shows when the key is all the way down
  let depth = ("up": 0, "press": 0.5, "release": 0.5, "held": 1, "repeat": 1).at(state)
  let tall = low + travel // the key at rest
  let z = low + travel * (1 - depth)
  let margin = 0.25 // the deck juts out this far
  let slab = 0.16 // and is this thick
  let fu = 1.2 // the unit of the finger, which is about as thick as a key is deep
  let lift = 0.6 // how far it rises on release
  let above = _finger-box.above * fu + lift // room for the finger over a key at rest
  let reach = _finger-box.right * fu // and to the right of where it lands
  let finger = if finger == auto { state != "up" } else { finger }
  let stroke = 0.6pt
  // Isometric: x along the row, y towards whoever types, z up.
  let (c, h) = (calc.cos(30deg), 0.5)
  let flat(x, y, z) = (c * (x + y), h * (y - x) - z)
  let touch = (w - inset - 0.8, d - inset - 0.6) // where the finger lands
  let rest = flat(..touch, tall).at(1) // that spot with the key at rest
  let corner = flat(inset, inset, tall).at(1) // the far left corner of the top at rest
  let top = calc.min(flat(w + margin, -margin, 0).at(1), flat(w - inset, inset, tall).at(1), rest - above, corner - 1.9) - 0.05
  let left = flat(-margin, -margin, 0).at(0)
  let wide = flat(w + margin, d + margin, 0).at(0) - left
  let full = calc.max(wide, flat(..touch, 0).at(0) - left + reach)
  let bottom = flat(-margin, d + margin, -slab).at(1)
  let p(x, y, z) = { let (a, b) = flat(x, y, z); ((a - left) * s, (b - top) * s) }
  let line-stroke = (thickness: stroke, join: "round")
  let drawing = box(width: full * s, height: (bottom - top + 0.05) * s, {
    // The deck the key sits in.
    let (m0, mx, my) = (-margin, w + margin, d + margin)
    place(polygon(fill: black, stroke: line-stroke, p(m0, m0, 0), p(m0, my, 0), p(m0, my, -slab), p(m0, m0, -slab)))
    place(polygon(fill: white, stroke: line-stroke, p(m0, my, 0), p(mx, my, 0), p(mx, my, -slab), p(m0, my, -slab)))
    place(polygon(fill: white, stroke: line-stroke, p(m0, m0, 0), p(mx, m0, 0), p(mx, my, 0), p(m0, my, 0)))
    // The top of the key, with round corners; `k` is where a corner's arc
    // is halfway round, which is where a side of the key meets it.
    let r = 0.24
    let k = r * (1 - calc.sqrt(0.5))
    let q = r * (1 - 0.5523)
    let (x0, y0, x1, y1) = (inset, inset, w - inset, d - inset)
    // The key keeps its shape as it goes down: it sinks into a well in the
    // deck, as wide as the foot of the key, and only what stands above the
    // deck shows. `g` is the gap that opens between the key, narrower
    // higher up, and the edge of the well.
    let g = inset * (1 - z / tall)
    let (b0, bx, by) = (g, w - g, d - g)
    place(polygon(fill: black, stroke: line-stroke, p(0, 0, 0), p(w, 0, 0), p(w, d, 0), p(0, d, 0)))
    // The left end, in shade, and the front, in the light.
    place(polygon(fill: white, stroke: none, p(b0, b0, 0), p(b0, by, 0), p(bx, by, 0), p(x1 - k, y1 - k, z), p(x0 + k, y0 + k, z)))
    place(polygon(fill: _hatch(1.2pt, 0.45pt), stroke: line-stroke,
      p(b0, b0, 0), p(b0, by, 0), p(x0 + k, y1 - k, z), p(x0 + k, y0 + k, z)))
    place(polygon(fill: white, stroke: line-stroke,
      p(b0, by, 0), p(bx, by, 0), p(x1 - k, y1 - k, z), p(x0 + k, y1 - k, z)))
    place(curve(fill: white, stroke: line-stroke,
      curve.move(p(x0 + r, y0, z)),
      curve.line(p(x1 - r, y0, z)), curve.cubic(p(x1 - q, y0, z), p(x1, y0 + q, z), p(x1, y0 + r, z)),
      curve.line(p(x1, y1 - r, z)), curve.cubic(p(x1, y1 - q, z), p(x1 - q, y1, z), p(x1 - r, y1, z)),
      curve.line(p(x0 + r, y1, z)), curve.cubic(p(x0 + q, y1, z), p(x0, y1 - q, z), p(x0, y1 - r, z)),
      curve.line(p(x0, y0 + r, z)), curve.cubic(p(x0, y0 + q, z), p(x0 + q, y0, z), p(x0 + r, y0, z)),
      curve.close(),
    ))
    // The label, laid on the top of the key at its far left corner, as
    // legends are, which leaves the near right of the key to the finger.
    let (lx, ly) = p(x0 + 0.32 + lsize.width / s / 2, y0 + 0.28 + lsize.height / s / 2, z)
    place(dx: lx - lsize.width / 2, dy: ly - lsize.height / 2,
      rotate(-30deg, skew(ax: 30deg, scale(y: c * 100%, lab))))
    // The finger reaches over the front of the key from the right, where
    // the hand is, and its pad comes down on the near half of the top.
    if finger {
      // Its shadow lies on the key towards the hand: small and dark while
      // the finger presses, with the pad standing on the end of it; larger
      // and fainter when the finger has lifted, which hangs clear of it.
      let away = state == "release"
      let (sx, sy) = (touch.at(0) + 0.02, touch.at(1) + if away { -0.02 } else { 0.14 })
      let (rx, ry) = if away { (0.48, 0.58) } else { (0.34, 0.44) }
      let (kx, ky) = (0.5523 * rx, 0.5523 * ry)
      place(curve(fill: if away { _hatch(1.5pt, 0.3pt) } else { _hatch(0.8pt, 0.4pt) }, stroke: none,
        curve.move(p(sx + rx, sy, z)),
        curve.cubic(p(sx + rx, sy + ky, z), p(sx + kx, sy + ry, z), p(sx, sy + ry, z)),
        curve.cubic(p(sx - kx, sy + ry, z), p(sx - rx, sy + ky, z), p(sx - rx, sy, z)),
        curve.cubic(p(sx - rx, sy - ky, z), p(sx - kx, sy - ry, z), p(sx, sy - ry, z)),
        curve.cubic(p(sx + kx, sy - ry, z), p(sx + rx, sy - ky, z), p(sx + rx, sy, z)),
        curve.close(),
      ))
      let (mx, my) = p(..touch, z)
      let up = if state == "release" { lift } else { -0.03 }
      place(dx: mx, dy: my - up * s, _finger(fu * s, stroke: stroke))
    }
    // Motion: an arrow over the far left corner of the key.
    let ax = 0.45 * s
    let ay = (corner - top - 1.8) * s
    if state == "press" { place(dx: ax, dy: ay, _varrow(1.3 * s, stroke: stroke, head: 0.32 * s)) }
    if state == "release" { place(dx: ax, dy: ay, _varrow(1.3 * s, up: true, stroke: stroke, head: 0.32 * s)) }
    if state == "repeat" {
      // A circle of arrow: the key comes again and again.
      let r = 0.42 * s
      let k = 0.5523 * r
      let (cx, cy) = (ax + r * 0.6, ay + 0.8 * s)
      // Three quarters of a circle, clockwise from the right to the top.
      place(curve(stroke: stroke,
        curve.move((cx + r, cy)),
        curve.cubic((cx + r, cy + k), (cx + k, cy + r), (cx, cy + r)),
        curve.cubic((cx - k, cy + r), (cx - r, cy + k), (cx - r, cy)),
        curve.cubic((cx - r, cy - k), (cx - k, cy - r), (cx, cy - r)),
      ))
      place(polygon(fill: black, (cx + 0.6 * r, cy - r), (cx - 0.05 * r, cy - 1.42 * r), (cx - 0.05 * r, cy - 0.58 * r)))
    }
  })
  let cap = if caption == auto { _state-words.at(state) } else { caption }
  if cap == none { return drawing }
  stack(dir: ttb, spacing: 0.3 * s, drawing,
    box(width: full * s, align(center, text(size: 0.8 * s, style: "italic", cap))))
}

/// A key action as keycaps: the modifiers held, then the key in the state
/// of its event. The keys stand on one line, whatever their height, with
/// their captions in a row below.
#let keystroke(a, size: 8pt, captions: true) = {
  assert(a.kind == "key", message: "platen: keystroke draws a key action")
  let state = ("press": "press", "repeat": "repeat", "release": "release").at(a.event)
  let keys = a.mods.map(m => (_mod-labels.at(m), "held")) + ((_cap-label(a.name), state),)
  let plus = box(inset: (bottom: size * 0.9), text(size: size, weight: "bold", "+"))
  let caps = keys.map(((name, st)) => keycap(name, state: st, size: size, caption: none))
  let words = if captions { keys.map(((name, st)) => text(size: 0.8 * size, style: "italic", _state-words.at(st))).intersperse([]) } else { () }
  grid(columns: 2 * keys.len() - 1, column-gutter: size * 0.15, row-gutter: size * 0.3, align: center + bottom,
    ..caps.intersperse(plus), ..words)
}

// --- the pointer over a screen ----------------------------------------------

/// The mouse pointer for a mouse action, to pass to render in `overlays`:
/// a hand at the cell, a trail from `from` (dashed for a move, solid for a
/// drag), and beside the hand a mouse with the button or wheel marked.
#let pointer(a, badge: true) = {
  assert(a.kind == "mouse", message: "platen: pointer draws a mouse action")
  (draw: geom => {
    let u = geom.fs * 0.17
    let centre(r, c) = {
      let (x0, y0, x1, y1) = (geom.cell)(r, c)
      ((x0 + x1) / 2, (y0 + y1) / 2)
    }
    let (hx, hy) = centre(a.row, a.col)
    let pieces = ()
    // The trail.
    if a.from != none and a.event in ("move", "drag") {
      let (fx, fy) = centre(a.from.at(0), a.from.at(1))
      let (dx, dy) = ((hx - fx) / 1pt, (hy - fy) / 1pt)
      let len = calc.sqrt(dx * dx + dy * dy)
      if len > 0.01 {
        let (ux, uy) = (dx / len, dy / len)
        let stop = 1.6 * u / 1pt // short of the finger
        let head = 2.2 * u / 1pt
        let end = (hx - ux * stop * 1pt, hy - uy * stop * 1pt)
        let back = (end.at(0) - ux * head * 1pt, end.at(1) - uy * head * 1pt)
        let wing(sg) = (back.at(0) - uy * head * 0.45pt * sg, back.at(1) + ux * head * 0.45pt * sg)
        let x0 = calc.min(fx, hx) - 3 * u
        let y0 = calc.min(fy, hy) - 3 * u
        let q(pt) = (pt.at(0) - x0, pt.at(1) - y0)
        let drag = a.event == "drag"
        let line-stroke = if drag { (thickness: 1pt, cap: "round") } else { (thickness: 0.7pt, dash: (array: (2pt, 1.3pt)), cap: "butt") }
        pieces.push((x: x0, y: y0, w: calc.abs(hx - fx) + 6 * u, h: calc.abs(hy - fy) + 6 * u, body: {
          place(line(start: q((fx, fy)), end: q(back), stroke: (thickness: 2.6pt, paint: white, cap: "round")))
          place(line(start: q((fx, fy)), end: q(back), stroke: line-stroke))
          place(polygon(fill: black, stroke: (thickness: 0.6pt, paint: white, join: "round"), q(end), q(wing(1)), q(wing(-1))))
          place(polygon(fill: black, q(end), q(wing(1)), q(wing(-1))))
          // Where the pointer came from: a ring, filled where the button
          // went down.
          let r = 1.1 * u
          place(dx: q((fx, fy)).at(0) - r, dy: q((fx, fy)).at(1) - r, circle(radius: r, fill: if drag { black } else { white }, stroke: 0.6pt))
        }))
      }
    }
    // The hand, its finger tip on the centre of the cell.
    let (hw, hh) = _hand-size
    let left = hx - _hand-hot.at(0) * u
    pieces.push((x: left, y: hy, w: hw * u, h: hh * u, body: _hand(u)))
    // A press strikes: short lines around the finger tip.
    if a.event in ("press", "click") {
      let ticks = ((-1, -0.55), (0, -1), (1, -0.55))
      pieces.push((x: hx - 4 * u, y: hy - 4 * u, w: 8 * u, h: 4 * u, body: {
        for (tx, ty) in ticks {
          let (sx, sy) = (4 * u + tx * 1.6 * u, 4 * u + ty * 1.6 * u)
          let (ex, ey) = (4 * u + tx * 3.2 * u, 4 * u + ty * 3.2 * u)
          place(line(start: (sx, sy), end: (ex, ey), stroke: (thickness: 2.2pt, paint: white, cap: "round")))
          place(line(start: (sx, sy), end: (ex, ey), stroke: (thickness: 0.7pt, cap: "round")))
        }
      }))
    }
    if badge {
      let g = _mouse-glyph(u, button: a.button, event: a.event)
      let bx = left + (hw + 1.2) * u
      let by = hy + 2 * u
      pieces.push((x: bx, y: by, w: 9 * u, h: 17 * u, body: g))
      // Modifiers held: their names in small held keys under the mouse.
      if a.mods.len() > 0 {
        let tags = a.mods.map(m => box(stroke: 0.5pt, inset: (x: 0.7 * u, y: 0.5 * u), radius: 0.6 * u, fill: white,
          text(font: _mono, size: 3.4 * u, weight: "bold", _mod-labels.at(m))))
        let th = 4.6 * u
        for (i, t) in tags.enumerate() {
          pieces.push((x: bx - 1.5 * u, y: by + 17.6 * u + i * (th + 0.6 * u), w: 12 * u, h: th, body: t))
        }
      }
    }
    pieces
  })
}
