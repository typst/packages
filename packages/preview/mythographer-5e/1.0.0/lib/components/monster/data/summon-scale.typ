// 30/12/2026
// Scaling of summoned creatures to a spell level or a class level, ported
// from 5etools (js/scalecreature/scalecreature-scaler-summon-spell.js,
// -summon-class.js, -summon-base.js in 5etools-src). Like there, it rewrites
// the English rules text of the data ("11 + the spell's level", "5 + five
// times your ranger level", "{@damage 1d8 + summonSpellLevel}", "PB", ...).
//
//   #dnd-monster(m, summon-spell-level: 4)   // monsters with `summonedBySpellLevel`
//   #dnd-monster(m, summon-class-level: 7)   // monsters with `summonedByClass`
//
// Differences: Typst regexes have no lookahead (rewritten), and arithmetic
// such as "(4 - 3)d6" is evaluated with `eval` on digits/operators only.

#let number-words = (
  zero: 0, one: 1, two: 2, three: 3, four: 4, five: 5, six: 6,
  seven: 7, eight: 8, nine: 9, ten: 10, eleven: 11, twelve: 12,
)
#let words-of = ("zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve")

/// A number as a word ("three"), as 5etools' Parser.numberToText (up to 12).
#let number-to-text(n) = if n >= 0 and n < words-of.len() { words-of.at(n) } else { str(n) }

/// "+3", "−1" (5etools UiUtil.intToBonus).
#let bonus(n) = if n >= 0 { "+" + str(n) } else { str(n) }

/// Evaluates "3 + 4 * 2" when it's plain arithmetic, else none.
#let arith(expr) = {
  let e = expr.trim()
  if e == "" or e.match(regex("^[\d\s+*/().-]+$")) == none or e.match(regex("\d")) == none { return none }
  let v = eval(e)
  if type(v) == float and calc.fract(v) == 0 { int(v) } else { v }
}

/// Applies `f` to every string in `value` (arrays and dictionaries,
/// recursively), except `type` fields.
#let walk-strings(value, f) = {
  if type(value) == str { return f(value) }
  if type(value) == array { return value.map(v => walk-strings(v, f)) }
  if type(value) == dictionary {
    let out = (:)
    for (k, v) in value { out.insert(k, if k == "type" { v } else { walk-strings(v, f) }) }
    return out
  }
  value
}

// --- shared (scalecreature-scaler-summon-base.js) --------------------------

/// "16 (natural armor)" -> {ac: 16, from: ("natural armor",)}
#let simplify-ac(item) = {
  let m = item.at("special", default: "").match(regex("(?i)^(\d+) \(natural armor\)$"))
  if m == none { return item }
  let out = item
  let _ = out.remove("special")
  out.insert("ac", int(m.captures.first()))
  out.insert("from", ("natural armor",))
  out
}

/// "52 (8d10 + 8)" -> {average: 52, formula: "8d10 + 8"}; "30" -> {average: 30}
#let simplify-hp(hp) = {
  let clean = lower(hp.special).replace(" ", "")
  let m = clean.match(regex("^(\d+)(\((\d+d\d+)([-+]\d+)?\))?$"))
  if m == none { return hp }
  let (avg, hd, dice, plus) = m.captures
  if hd == none { return (average: int(avg)) }
  (average: int(avg), formula: dice + if plus == none { "" } else { " " + plus.first() + " " + plus.slice(1) })
}

/// Splits an HP text into base / hit dice / "+ your X modifier" parts.
#let hp-parts(text) = {
  let base = text
  let hd = ""
  let abil = ""
  if text.contains("(") {
    let (start, ..rest) = text.split("(")
    let rest = rest.join("(")
    if lower(rest).contains("hit dice") {
      base = start.trim()
      hd = rest.trim(regex("[() ]+"))
    }
  }
  let m = base.match(regex("(?i)\+\s*your (?:Strength|Dexterity|Constitution|Intelligence|Wisdom|Charisma) modifier"))
  if m != none {
    abil = m.text
    base = base.replace(m.text, "")
  }
  (base: base.replace(regex(" +"), " ").trim(), hd: hd, abil: abil)
}

#let assemble-hp(p) = {
  let hd = if p.hd != "" { " (" + p.hd + ")" } else { "" }
  if p.abil != "" { (p.base + " " + p.abil + hd).trim() } else { (p.base + hd).trim() }
}

// --- spell level (scalecreature-scaler-summon-spell.js) --------------------

#let scale-spell-dice(text, level, base-level) = {
  // "{@damage 1d8 + 3 + summonSpellLevel}", "{@damage (summonSpellLevel - 3)d6 + 3|2d6 + 3}"
  let simplify(s, l) = {
    s = s.replace("summonSpellLevel", str(l))
    s.replace(regex("\(([\d\s+*/.-]+)\)d(\d)"), m => {
      let v = arith(m.captures.first())
      if v == none { m.text } else { str(v) + "d" + m.captures.at(1) }
    })
  }
  text.replace(regex("\{@(dice|damage|hit|d20) ([^}]+)\}"), m => {
    let (tag, inner) = m.captures
    let parts = inner.split("|")
    if not parts.first().contains("summonSpellLevel") {
      return m.text.replace("summonSpellLevel", str(level))
    }
    let next = parts
    next.at(0) = simplify(parts.first(), level)
    if parts.len() >= 2 and parts.at(1) != "" and simplify(parts.first(), base-level) == parts.at(1) {
      next.at(1) = ""
    }
    ("{@" + tag + " " + next.join("|") + "}").replace("summonSpellLevel", str(level))
  })
}

#let scale-to-spell-level(mon, level, ordinal) = {
  let base-level = mon.summonedBySpellLevel
  mon.insert("_displayName", mon.name + " (" + ordinal + ")")

  if "ac" in mon {
    mon.ac = mon.ac.map(it => {
      if type(it) != dictionary or "special" not in it { return it }
      let it = it
      it.special = it.special.replace(
        regex("(\d+)\s*\+\s*(?:the level of the spell|the spell's level|1 per spell level)"),
        m => str(int(m.captures.first()) + level),
      )
      simplify-ac(it)
    })
  }

  if "hp" in mon and "special" in mon.hp {
    let p = hp-parts(mon.hp.special)
    let base = p.base
      // "40 + 10 for each spell level above 4th"
      .replace(regex("(\d+)\s*\+\s*(\d+) for each spell level above (\d+)(?:st|nd|rd|th)?"), m => {
        let (b, plus, thr) = m.captures.map(int)
        str(if level < thr { b } else { b + plus * (level - thr) })
      })
      // "5 + 10 per spell level"
      .replace(regex("(\d+)\s*\+\s*(\d+) per spell level"), m => {
        let (b, plus) = m.captures.map(int)
        str(b + plus * level)
      })
      // "... + ten times the spell's level"
      .replace(regex("(ten) times the spell's level"), m => str(number-words.at(m.captures.first()) * level))
    // "20 (Air only) or 30 (Land and Water only) + 5 for each spell level above 2"
    base = base
      .replace(regex("\+\s*(\d+) for each spell level above (\d+)(?:st|nd|rd|th)?"), m => {
        let (plus, min) = m.captures.map(int)
        let b = plus * (level - min)
        if b == 0 { "" } else { "+ " + str(b) }
      })
      .trim()
    let modes = base.match(regex("^((?:\d+ \([^)]+\)(?:,? or )?)+) \+\s*(\d+)$"))
    if modes != none {
      let b = int(modes.captures.at(1))
      base = modes.captures.first().replace(regex("(\d+)( \([^)]+\))"), m => str(int(m.captures.first()) + b) + m.captures.at(1))
    }
    let hd = p.hd
    if hd != "" {
      let m = hd.match(regex("(?i)(.*) a number of hit dice \[d(\d+)s?\] equal to the spell's level"))
      if m != none {
        let formula = str(level) + "d" + m.captures.at(1)
        hd = if p.abil == "" { formula } else { m.captures.first() + " {@dice " + formula + "} Hit Dice" }
      }
    }
    mon.hp.special = assemble-hp((base: base, hd: hd, abil: p.abil))
    mon.hp = simplify-hp(mon.hp)
  }

  let scale-text(s) = {
    s = s.replace(
      regex("a number of(?: ([^.!?]+))? attacks equal to half (?:this|the) spell's level \(round(?:ed)? down\)"),
      m => {
        let count = calc.floor(level / 2)
        (number-to-text(count), m.captures.first(), if count == 1 { "attack" } else { "attacks" }).filter(x => x != none).join(" ")
      },
    )
    scale-spell-dice(s, level, base-level)
  }
  for prop in ("trait", "action", "bonus", "reaction") {
    if prop in mon and mon.at(prop) != none { mon.insert(prop, walk-strings(mon.at(prop), scale-text)) }
  }
  mon
}

// --- class level (scalecreature-scaler-summon-class.js) --------------------

/// "PB + 2", "two times PB" ... with PB known -> "5"; dice kept ("1d8 + 5").
#let convert-pb(text, pb, is-bonus: false) = {
  let out = text
    .replace(regex("(?i)\b(?:one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve)\b"), m => str(number-words.at(lower(m.text))))
    .replace(regex("(?i)\bplus\b"), "+")
    .replace(regex("\btimes\b"), "*", count: 1)
    .replace("×", "*", count: 1)
    .replace(regex("\bPB(d\d+)"), m => str(pb) + m.captures.first())
    .replace(regex("\bPB\b"), str(pb))
    .replace(regex("\b\d+\s*[/*]\s*\d+\b"), m => str(arith(m.text)))
    .replace(regex("[-+]\s*\d+\s*[-+]\s*\d+\b"), m => { let v = arith(m.text); if v == none { m.text } else { bonus(v) } })

  // simplify the arithmetic between dice: "1d8 + 3 + 2" -> "1d8 + 5"
  let dice = regex("\b\d*d\d+\b")
  let pieces = ()
  let last = 0
  for m in out.matches(dice) {
    pieces.push(out.slice(last, m.start))
    pieces.push(m.text)
    last = m.end
  }
  pieces.push(out.slice(last))
  let ix = 0
  let out-pieces = ()
  for pt in pieces {
    if pt.trim() == "" { out-pieces.push(pt); continue }
    if pt.match(dice) != none and pt.match(dice).text == pt {
      ix += 1
      out-pieces.push(pt)
      continue
    }
    let v = arith(pt)
    out-pieces.push(if v == none { pt } else if ix > 0 { bonus(v) } else { str(v) })
    ix += 1
  }
  let simplified = out-pieces.join("").replace(regex("\s*([-+])\s*"), m => " " + m.captures.first() + " ").trim()

  if is-bonus and arith(simplified) != none { bonus(arith(simplified)) } else { simplified }
}

#let scale-to-class-level(mon, level, class-name) = {
  let pb = calc.ceil(level / 4) + 1
  mon.insert("_displayName", mon.name + " (" + class-name + ")")

  if "ac" in mon {
    mon.ac = mon.ac.map(it => {
      if type(it) != dictionary or "special" not in it { return it }
      let it = it
      it.special = it.special.replace(regex("(\d+)\s*(\+|plus)\s*PB\b"), m => str(int(m.captures.first()) + pb))
      simplify-ac(it)
    })
  }

  if "hp" in mon and "special" in mon.hp {
    let p = hp-parts(mon.hp.special)
    let times(n) = if n.match(regex("^\d+$")) != none { int(n) } else { number-words.at(lower(n), default: 0) }
    let base = p.base
      // "5 + five times your ranger level"
      .replace(regex("(\d+)\s*(?:\+|plus)\s*(\d+|[a-z]+) times your (?:[^(]* )?level"), m => str(int(m.captures.first()) + times(m.captures.at(1)) * level))
      // "1 + your artificer level"
      .replace(regex("(\d+)\s*\+\s*your (?:[^(]* )?level"), m => str(int(m.captures.first()) + level))
      // "equal the beast's Constitution modifier + five times your ranger level"
      .replace(regex("equal .*? Constitution modifier\s*\+\s*(\d+|[a-z]+) times your (?:[^(]* )?level"), m => {
        let con = mon.at("con", default: 10)
        str(calc.floor((con - 10) / 2) + times(m.captures.first()) * level)
      })
      .replace(regex("(?i)\btheir level\b"), str(level))
      .replace(regex("(?i)\bcaregiver's level\b"), str(level))
    base = convert-pb(base, pb)
    let hd = p.hd
    if hd != "" {
      let m = hd.match(regex("(?i)(.*) a number of hit dice \[d(\d+)s?\] equal to (?:your (?:[^(]* )?|their caregiver's |their )level"))
      if m != none {
        let formula = str(level) + "d" + m.captures.at(1)
        hd = if p.abil == "" { formula } else { m.captures.first() + " {@dice " + formula + "} Hit Dice" }
      } else {
        let m = hd.match(regex("(?i)number of d(\d+)s? hit dice equal to (?:your (?:[^(]* )?|their caregiver's |their )level"))
        if m != none {
          let formula = str(level) + "d" + m.captures.first()
          hd = if p.abil == "" { formula } else { "{@dice " + formula + "} Hit Dice" }
        }
      }
    }
    mon.hp.special = assemble-hp((base: base, hd: hd, abil: p.abil))
    mon.hp = simplify-hp(mon.hp)
  }

  for prop in ("save", "skill") {
    if prop in mon and mon.at(prop) != none {
      let d = (:)
      for (k, v) in mon.at(prop) { d.insert(k, if type(v) == str { convert-pb(v, pb, is-bonus: true) } else { v }) }
      mon.insert(prop, d)
    }
  }
  if mon.at("passive", default: none) != none { mon.passive = convert-pb(str(mon.passive), pb) }
  if mon.at("pbNote", default: none) != none {
    mon.pbNote = mon.pbNote.replace(
      regex("(?i)equals (?:your|the mentor's|the caregiver's) (?:Proficiency )?bonus\b"),
      m => m.text + " [" + bonus(pb) + "]",
    )
  }

  let scale-text(s) = {
    s
      .replace(regex("(?i)add your proficiency bonus"), m => m.text + " (" + bonus(pb) + ")")
      // " plus PB" right after a simple tag goes inside it
      .replace(regex("\{@(dice|damage|hit|d20|dc) ([^}|]+)\}( plus PB\b)"), m => "{@" + m.captures.first() + " " + m.captures.at(1) + m.captures.at(2) + "}")
      .replace(regex("\{@(dice|damage|hit|d20|dc) ([^}]+)\}"), m => {
        let (tag, inner) = m.captures
        let (num, ..rest) = inner.split("|")
        "{@" + tag + " " + (convert-pb(num, pb), ..rest).join("|") + "}"
      })
      .replace(regex("(\d+)\s*[×*]\s*PB\b"), m => str(int(m.captures.first()) * pb))
      .replace(regex("\bPB\s*[×*]\s*(\d+)"), m => str(int(m.captures.first()) * pb))
      .replace(regex("\b(\+\s*)?PB\b"), m => (if m.captures.first() == none { "" } else { m.captures.first().trim() }) + str(pb))
  }
  for prop in ("trait", "action", "bonus", "reaction") {
    if prop in mon and mon.at(prop) != none { mon.insert(prop, walk-strings(mon.at(prop), scale-text)) }
  }
  mon
}
