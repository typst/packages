// A spell from 5etools JSON -> the fields of `dnd-spell`. Ported from 5etools'
// Parser.spLevelSchoolMetaToFull, spTimeListToFull, spRangeToFull,
// spComponentsToFull and Renderer.generic.getRenderableDurationEntriesMeta
// (js/parser.js, js/render.js), in the 2014 ("classic") and 2024 wording.
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/spells/spells.json
#import "../../utils/lang.typ"
#import "text.typ": cap, join-or
#import "entries.typ": render-book-entries

#let tr = lang.tr

/// The classes of a spell, for the 2024 level line: the spell's own
/// `classes.fromClassList` (homebrew), else 5etools' `spells/sources.json`
/// (`classes:`). Only the classes of the spell's own book, when it has any
/// (a 2024 spell: "Sorcerer, Wizard", as printed); otherwise all of them.
#let class-names(spell, classes) = {
  let list = spell.at("classes", default: (:)).at("fromClassList", default: none)
  if list == none and classes != none {
    list = classes.at(spell.at("source", default: ""), default: (:)).at(spell.name, default: (:)).at("class", default: ())
  }
  if list == none or list.len() == 0 { return () }
  let own = list.filter(c => lower(c.at("source", default: "")) == lower(spell.at("source", default: "")))
  (if own.len() > 0 { own } else { list }).map(c => c.name).dedup().sorted()
}

/// "3rd-level evocation (ritual)" / "Level 3 Evocation (Sorcerer, Wizard)"; cantrips "Evocation cantrip".
#let level-line(spell, style, classes: none) = {
  let school = tr("spell-school", s: spell.at("school", default: ""))
  let level = spell.at("level", default: 0)
  let base = if level == 0 {
    tr("spell-cantrip-" + str(style), school: school, school-cap: cap(school))
  } else {
    tr("spell-level-" + str(style), school: school, school-cap: cap(school), level: level, ordinal: tr("ordinal", n: level))
  }
  // 2014 lists the ritual tag here; 2024 shows it in the casting time
  let ritual = spell.at("meta", default: (:)).at("ritual", default: false)
  if ritual and style == 2014 { return base + " (" + tr("spell-ritual") + ")" }
  // 2024: the classes that have the spell, as in the 2024 Player's Handbook
  let names = if style == 2024 { class-names(spell, classes) } else { () }
  if names.len() > 0 { base + " (" + names.join(", ") + ")" } else { base }
}

/// "1 action" / "Action"; "1 reaction, which you take when ..."; 2024 rituals "Action or Ritual".
#let time-line(spell, style) = {
  let times = spell.at("time", default: ())
  let ritual = spell.at("meta", default: (:)).at("ritual", default: false)
  if style == 2024 and ritual { times += ((number: 1, unit: "ritual"),) }
  join-or(times.map(t => {
    let n = t.at("number", default: 1)
    let unit = tr("spell-time-unit", unit: t.at("unit", default: ""), n: n)
    let shorthand = style == 2024 and n == 1 and t.at("unit", default: "") in ("action", "bonus", "reaction", "ritual")
    let pt = if shorthand { cap(unit) } else { str(n) + " " + unit }
    if "condition" in t { pt += ", " + t.condition }
    if "note" in t { pt += " (" + t.note + ")" }
    pt
  }))
}

/// "120 feet", "Self (15-foot cone)" (2024: "Self"), "Touch", "Special".
#let range-line(spell, style) = {
  let range = spell.at("range", default: (type: "special"))
  let dist = range.at("distance", default: (:))
  let kind = range.at("type", default: "special")
  if kind == "special" { return tr("spell-range", t: "special") }
  if kind == "point" {
    let dtype = dist.at("type", default: "special")
    if dtype in ("self", "sight", "unlimited", "plane", "special", "touch") { return tr("spell-range", t: dtype) }
    let n = dist.at("amount", default: 0)
    return str(n) + " " + tr("spell-unit", unit: dtype, n: n)
  }
  // an area around the caster
  if style == 2024 { return tr("spell-range", t: "self") }
  let n = dist.at("amount", default: 0)
  let dtype = dist.at("type", default: "feet")
  tr("spell-area", shape: kind, size: n, unit: tr("spell-unit", unit: dtype, n: 1), units: tr("spell-unit", unit: dtype, n: n))
}

/// "V, S, M (a feather)", "None".
#let components-line(spell) = {
  let comp = spell.at("components", default: none)
  if comp == none { return tr("spell-none") }
  let out = ()
  if comp.at("v", default: false) { out.push("V") }
  if comp.at("s", default: false) { out.push("S") }
  let m = comp.at("m", default: none)
  if m != none {
    out.push(if m == true { "M" } else if type(m) == dictionary { "M (" + m.at("text", default: "") + ")" } else { "M (" + m + ")" })
  }
  if comp.at("r", default: false) { out.push("R (" + str(spell.at("level", default: 0)) + " gp)") }
  if out.len() == 0 { tr("spell-none") } else { out.join(", ") }
}

/// "Instantaneous", "Concentration, up to 1 minute", "Until dispelled or triggered".
#let duration-line(spell) = {
  let durations = spell.at("duration", default: ())
  let has-sub-or = false
  let parts = ()
  for d in durations {
    let cond = if "condition" in d { " (" + d.condition + ")" } else { "" }
    let kind = d.at("type", default: "special")
    if kind == "timed" {
      let dur = d.at("duration", default: (:))
      let n = dur.at("amount", default: 1)
      let time = str(n) + " " + tr("spell-duration-unit", unit: dur.at("type", default: ""), n: n)
      let pt = if d.at("concentration", default: false) {
        tr("spell-concentration-up-to", time: time)
      } else if dur.at("upTo", default: false) { tr("spell-up-to", time: time) } else { time }
      parts.push(pt + cond)
    } else if kind == "permanent" and "ends" in d {
      has-sub-or = has-sub-or or d.ends.len() > 1
      parts.push(tr("spell-until", ends: join-or(d.ends.map(e => tr("spell-end", e: e)))) + cond)
    } else if kind == "special" and d.at("concentration", default: false) {
      parts.push(tr("spell-concentration"))
    } else {
      parts.push(tr("spell-duration", t: kind) + cond)
    }
  }
  let joined = if has-sub-or { parts.join("; ") } else { join-or(parts) }
  if durations.len() > 1 { joined + " " + tr("spell-see-below") } else { joined }
}

/// The arguments of `dnd-spell` for a 5etools spell.
#let spell-fields(spell, style, classes: none) = (
  title: spell.name,
  level: level-line(spell, style, classes: classes),
  time: time-line(spell, style),
  range: range-line(spell, style),
  components: components-line(spell),
  duration: duration-line(spell),
  body: render-book-entries(spell.at("entries", default: ()) + spell.at("entriesHigherLevel", default: ())),
)
