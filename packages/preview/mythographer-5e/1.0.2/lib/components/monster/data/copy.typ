// 30/12/2026
// `_copy`: a monster (or legendary group) defined as "base entity + edits".
// Ported from 5etools (DataUtil.generic._pMergeCopy / copyApplier /
// variableResolver in 5etools-src js/utils.js; schema in 5etools-utils
// schema-template/util-copy.json).
//
//   #dnd-monster(m, bestiary: (json("bestiary-mm.json"), json("bestiary-mpmm.json")),
//                   templates: json("template.json"))
//
// - the base is looked up by name and source (case-insensitive) in the given
//   files, recursively (a base may itself be a copy);
// - every base property the copy doesn't set is copied, except metadata that
//   needs `_preserve` (legendaryGroup, variant, dragonCastingColor, page, ...);
//   a property set to null in the copy is removed;
// - `_templates` (from template.json) add their mods and root properties;
// - `<$variable$>`s in the mods are resolved against the copy;
// - the mods are applied per property, "_" (whole entity) and "*" (all
//   entry lists) last.
// Regexes in `replaceTxt` are JavaScript regexes: flags become inline flags
// ("(?i)"), "$1"/"$&" in the replacement are expanded.

#import "shortname.typ": shortname-of
#import "enum.typ"

#let preserve-required = (
  "page", "otherSources", "referenceSources", "srd", "srd52", "basicRules", "basicRules2024", "reprintedAs",
  "hasFluff", "hasFluffImages", "hasToken", "tokenCredit", "tokenCustom", "foundryTokenScale", "altArt", "_versions",
  // monsters
  "legendaryGroup", "environment", "soundClip", "variant", "dragonCastingColor", "familiar",
)
#let copy-entry-props = (
  "action", "bonus", "reaction", "trait", "legendary", "mythic", "variant", "spellcasting",
  "actionHeader", "bonusHeader", "reactionHeader", "legendaryHeader", "mythicHeader",
)
#let size-order = ("T", "S", "M", "L", "H", "G", "V")
#let skill-ability = (
  "athletics": "str", "acrobatics": "dex", "sleight of hand": "dex", "stealth": "dex",
  "arcana": "int", "history": "int", "investigation": "int", "nature": "int", "religion": "int",
  "animal handling": "wis", "insight": "wis", "medicine": "wis", "perception": "wis", "survival": "wis",
  "deception": "cha", "intimidation": "cha", "performance": "cha", "persuasion": "cha",
)
#let spell-uses-props = ("recharge", "legendary", "charges", "rest", "restLong", "daily", "weekly", "monthly", "yearly")

// --- helpers -----------------------------------------------------------------

#let fail(ent, msg) = panic("Failed to apply _copy to \"" + ent.at("name", default: "?") + "\" (\"" + ent.at("source", default: "?") + "\"): " + msg)

#let key-of(e) = lower(str(e.at("name", default: ""))).trim() + "|" + lower(str(e.at("source", default: ""))).trim()

/// The entities of `sources`: a list of 5etools files (`{monster: (..)}`),
/// arrays, or a single one.
#let entities-of(sources, prop: "monster") = {
  if sources == none { return () }
  let list = if type(sources) == array and sources.len() > 0 and type(sources.first()) == dictionary and prop not in sources.first() and "name" in sources.first() { (sources,) } else if type(sources) == array { sources } else { (sources,) }
  list.map(s => if type(s) == dictionary and prop in s { s.at(prop) } else if type(s) == array { s } else { () }).flatten()
}

#let mod-of(n) = calc.floor((n - 10) / 2)
#let bonus(n) = if n >= 0 { "+" + str(n) } else { str(n) }
#let cr-of(ent) = { let c = ent.at("cr", default: none); if type(c) == dictionary { c.cr } else { c } }
#let pb-of(ent) = {
  let c = cr-of(ent)
  if c == none or c not in enum.xp-proficiency { 0 } else { int(enum.xp-proficiency.at(c).trim("+")) }
}
#let to-number(v) = if type(v) == str { float(v.replace("+", "").replace("−", "-")) } else { v }
#let clean-math(s) = s.replace(regex("[^-+/*0-9.,]+"), "")
#let math(s) = { let v = eval(clean-math(s)); if type(v) == float and calc.fract(v) == 0 { int(v) } else { v } }

#let get-path(d, path) = {
  let cur = d
  for k in path {
    if type(cur) != dictionary or k not in cur { return none }
    cur = cur.at(k)
  }
  cur
}
#let set-path(d, path, v) = {
  if path.len() == 0 { return v }
  let (k, ..rest) = path
  let inner = if type(d) == dictionary { d.at(k, default: (:)) } else { (:) }
  let d = if type(d) == dictionary { d } else { (:) }
  d.insert(k, set-path(inner, rest, v))
  d
}
#let remove-path(d, path) = {
  if path.len() == 1 { let d = d; let _ = d.remove(path.first(), default: none); return d }
  let (k, ..rest) = path
  if k not in d { return d }
  let d = d
  d.insert(k, remove-path(d.at(k), rest))
  d
}

#let walk-strings(value, f) = {
  if type(value) == str { return f(value) }
  if type(value) == array { return value.map(v => walk-strings(v, f)) }
  if type(value) == dictionary {
    let out = (:)
    for (k, v) in value { out.insert(k, walk-strings(v, f)) }
    return out
  }
  value
}

/// A JavaScript regex (with flags "i", "m", "s"; "g" is implied) for Typst.
#let js-regex(pattern, flags) = {
  let f = (if flags == none { "" } else { flags }).replace("g", "").replace("u", "").replace("y", "")
  regex(if f == "" { pattern } else { "(?" + f + ")" + pattern })
}
/// A JavaScript replacement string: "$&" = the match, "$1".."$9" = groups, "$$" = "$".
#let js-replace(with, m) = with.replace(regex("\$(\$|&|\d)"), x => {
  let c = x.captures.first()
  if c == "$" { "$" } else if c == "&" { m.text } else {
    let g = m.captures.at(int(c) - 1, default: none)
    if g == none { "" } else { g }
  }
})
/// Replaces in a string, skipping the inside of {@tags} unless `tag-insensitive`.
#let replace-text(s, re, with, tag-insensitive: false) = {
  let rep(t) = t.replace(re, m => js-replace(with, m))
  if tag-insensitive { return rep(s) }
  let out = ""
  let last = 0
  for m in s.matches(regex("\{@[^}]*\}")) {
    out += rep(s.slice(last, m.start)) + m.text
    last = m.end
  }
  out + rep(s.slice(last))
}

// --- variables (variableResolver) ----------------------------------------------

#let short-name(ent, title: false) = {
  let prefix = if ent.at("isNamedCreature", default: false) { "" } else if title { "The " } else { "the " }
  prefix + shortname-of(ent)
}
#let size-mult(ent) = ("L": 2, "H": 3, "G": 4).at(ent.at("size", default: ("M",)).first(), default: 1)

#let resolve-variables(obj, ent) = walk-strings(obj, s => s.replace(regex("<\$([^$]+)\$>"), m => {
  let (mode, ..rest) = m.captures.first().split("__")
  let detail = rest.join("__")
  let abil() = int(ent.at(detail))
  if mode == "name" { ent.name }
  else if mode == "short_name" { short-name(ent) }
  else if mode == "title_short_name" { short-name(ent, title: true) }
  else if mode in ("dc", "spell_dc") { str(8 + mod-of(abil()) + pb-of(ent)) }
  else if mode == "to_hit" { bonus(pb-of(ent) + mod-of(abil())) }
  else if mode == "damage_mod" { let t = mod-of(abil()); if t == 0 { "" } else if t > 0 { " + " + str(t) } else { " - " + str(calc.abs(t)) } }
  else if mode == "damage_avg" {
    let e = detail.replace(regex("(?i)\b(str|dex|con|int|wis|cha)\b"), x => str(mod-of(int(ent.at(lower(x.text)))))).replace(regex("\bsize_mult\b"), str(size-mult(ent)))
    str(calc.floor(math(e)))
  }
  else if mode == "size_mult" { if detail == "" { str(size-mult(ent)) } else { str(calc.floor(math(str(size-mult(ent)) + " * " + detail))) } }
  else { m.text }
}))

// --- the 28 modes (copyApplier._doMod_*) ------------------------------------------

#let as-array(v) = if type(v) == array { v } else { (v,) }

#let find-index(arr, pred) = {
  for (i, it) in arr.enumerate() { if pred(it) { return i } }
  -1
}

#let mod-replace-arr(to, path, info, must: true) = {
  let items = as-array(info.at("items", default: ()))
  let arr = get-path(to, path)
  if arr == none { if must { fail(to, "could not find \"" + path.join(".") + "\" array") } else { return (to, false) } }
  let rep = info.replace
  let ix = if type(rep) == dictionary and "regex" in rep {
    let re = js-regex(rep.regex, rep.at("flags", default: ""))
    find-index(arr, it => if type(it) == dictionary and "name" in it { it.name.contains(re) } else if type(it) == str { it.contains(re) } else { false })
  } else if type(rep) == dictionary and "index" in rep {
    rep.index
  } else {
    find-index(arr, it => if type(it) == dictionary and "name" in it { it.name == rep } else { it == rep })
  }
  if ix < 0 {
    if must { fail(to, "could not find \"" + path.join(".") + "\" item \"" + repr(rep) + "\" to replace") } else { return (to, false) }
  }
  (set-path(to, path, arr.slice(0, ix) + items + arr.slice(ix + 1)), true)
}

#let spellcasting-at(to, name: none) = {
  let sc = to.at("spellcasting", default: none)
  if sc == none { fail(to, "creature did not have a spellcasting property") }
  let ix = if name == none { 0 } else { find-index(sc, it => it.at("name", default: none) == name) }
  if ix < 0 { fail(to, "creature did not have spellcasting trait named \"" + name + "\"") }
  ix
}
#let with-spellcasting(to, ix, f) = {
  let sc = to.spellcasting
  sc.at(ix) = f(sc.at(ix))
  to.spellcasting = sc
  to
}

#let apply-mod(to, from, info, path) = {
  if type(info) == str {
    if info == "remove" { return if path == none { to } else { remove-path(to, path) } }
    fail(to, "unhandled mode: " + info)
  }
  let mode = info.mode
  let value = if path == none { none } else { get-path(to, path) }

  if mode == "appendStr" {
    set-path(to, path, if value != none and value != "" { value + info.at("joiner", default: "") + info.str } else { info.str })
  } else if mode == "replaceName" or mode == "replaceTxt" {
    if value == none { return to }
    let re = js-regex(info.replace, info.at("flags", default: ""))
    let ti = info.at("tagInsensitive", default: false)
    let rep(v) = walk-strings(v, s => replace-text(s, re, info.at("with"), tag-insensitive: ti))
    if mode == "replaceName" {
      return set-path(to, path, value.map(e => if type(e) == dictionary and "name" in e { let e = e; e.name = rep(e.name); e } else { e }))
    }
    let props = info.at("props", default: (none, "entries", "headerEntries", "footerEntries"))
    if type(value) != array { return set-path(to, path, rep(value)) }
    let out = value.map(e => {
      if type(e) == str { return if none in props { rep(e) } else { e } }
      if type(e) != dictionary { return e }
      let e = e
      for p in props { if p != none and p in e and e.at(p) != none { e.insert(p, rep(e.at(p))) } }
      e
    })
    set-path(to, path, out)
  } else if mode == "prependArr" {
    set-path(to, path, as-array(info.items) + if value == none { () } else { value })
  } else if mode == "appendArr" {
    set-path(to, path, if value == none { as-array(info.items) } else { value + as-array(info.items) })
  } else if mode == "appendIfNotExistsArr" {
    if value == none { return set-path(to, path, as-array(info.items)) }
    set-path(to, path, value + as-array(info.items).filter(it => it not in value))
  } else if mode == "replaceArr" {
    mod-replace-arr(to, path, info).first()
  } else if mode == "replaceOrAppendArr" {
    let (out, done) = mod-replace-arr(to, path, info, must: false)
    if done { out } else { set-path(to, path, if value == none { as-array(info.items) } else { value + as-array(info.items) }) }
  } else if mode == "insertArr" {
    if value == none { fail(to, "could not find \"" + path.join(".") + "\" array") }
    let ix = if info.index < 0 { value.len() } else { info.index }
    set-path(to, path, value.slice(0, ix) + as-array(info.items) + value.slice(ix))
  } else if mode == "removeArr" {
    let arr = value
    if "names" in info {
      for n in as-array(info.names) {
        let ix = find-index(arr, it => type(it) == dictionary and it.at("name", default: none) == n)
        if ix >= 0 { let _ = arr.remove(ix) } else if not info.at("force", default: false) { fail(to, "could not find \"" + path.join(".") + "\" item \"" + n + "\" to remove") }
      }
    } else if "items" in info {
      for it in as-array(info.items) {
        let ix = find-index(arr, x => x == it)
        if ix >= 0 { let _ = arr.remove(ix) } else { fail(to, "could not find \"" + path.join(".") + "\" item to remove") }
      }
    } else { fail(to, "removeArr needs \"names\" or \"items\"") }
    set-path(to, path, arr)
  } else if mode == "renameArr" {
    if value == none { fail(to, "could not find \"" + path.join(".") + "\" array") }
    let arr = value
    for r in as-array(info.renames) {
      let ix = find-index(arr, e => type(e) == dictionary and e.at("name", default: none) == r.rename)
      if ix < 0 { fail(to, "could not find \"" + path.join(".") + "\" item \"" + r.rename + "\" to rename") }
      arr.at(ix).name = r.at("with")
    }
    set-path(to, path, arr)
  } else if mode == "calculateProp" {
    let f = info.formula.replace(regex("<\$([^$]+)\$>"), m => {
      let v = m.captures.first()
      if v == "prof_bonus" { str(pb-of(to)) } else if v == "dex_mod" { str(mod-of(to.dex)) } else { fail(to, "unknown variable \"" + v + "\"") }
    })
    let tgt = if value == none { (:) } else { value }
    tgt.insert(info.prop, math(f))
    set-path(to, path, tgt)
  } else if mode == "scalarAddProp" or mode == "scalarMultProp" {
    if value == none { return to }
    let tgt = value
    let keys = if info.prop == "*" { tgt.keys() } else { (info.prop,) }
    for k in keys {
      let n = to-number(tgt.at(k))
      let out = if mode == "scalarAddProp" { n + info.scalar } else { n * info.scalar }
      if mode == "scalarMultProp" and info.at("floor", default: false) { out = calc.floor(out) }
      if type(out) == float and calc.fract(out) == 0 { out = int(out) }
      tgt.insert(k, if type(tgt.at(k)) == str { (if out >= 0 { "+" } else { "" }) + str(out) } else { out })
    }
    set-path(to, path, tgt)
  } else if mode == "addSenses" {
    let senses = to.at("senses", default: none)
    if senses == none { senses = () }
    for sense in as-array(info.senses) {
      let re = regex("(?i)" + sense.type + " (\d+)")
      let ix = find-index(senses, s => s.contains(re))
      if ix >= 0 {
        if int(senses.at(ix).match(re).captures.first()) < sense.range { senses.at(ix) = sense.type + " " + str(sense.range) + " ft." }
      } else {
        senses.push(sense.type + " " + str(sense.range) + " ft.")
      }
    }
    to.senses = senses
    to
  } else if mode in ("addSaves", "addAllSaves", "addSkills", "addAllSkills") {
    let is-save = mode in ("addSaves", "addAllSaves")
    let prop = if is-save { "save" } else { "skill" }
    let wanted = if mode == "addAllSaves" { enum.ability-modifier-names.map(a => (a, info.saves)).to-dict() }
      else if mode == "addAllSkills" { skill-ability.keys().map(s => (s, info.skills)).to-dict() }
      else if is-save { info.saves } else { info.skills }
    let cur = to.at(prop, default: none)
    if cur == none { cur = (:) }
    for (k, prof) in wanted {
      let abil = if is-save { k } else { skill-ability.at(k) }
      let total = prof * pb-of(to) + mod-of(to.at(abil))
      if k not in cur or to-number(cur.at(k)) < total { cur.insert(k, bonus(total)) }
    }
    to.insert(prop, cur)
    to
  } else if mode == "addSpells" {
    let ix = spellcasting-at(to, name: info.at("name", default: none))
    with-spellcasting(to, ix, sc => {
      if "spells" in info {
        let spells = sc.at("spells", default: (:))
        for (k, cat) in info.spells {
          if k not in spells { spells.insert(k, cat); continue }
          let old = spells.at(k)
          for (kk, v) in cat {
            if kk not in old { old.insert(kk, v) }
            else if type(old.at(kk)) == array { old.insert(kk, (old.at(kk) + v).sorted(key: x => lower(str(x)))) }
            else { old.insert(kk, v) }
          }
          spells.insert(k, old)
        }
        sc.spells = spells
      }
      for p in ("constant", "will", "ritual") {
        if p in info { sc.insert(p, sc.at(p, default: ()) + info.at(p)) }
      }
      for p in spell-uses-props {
        if p in info {
          let uses = sc.at(p, default: (:))
          for (k, spells) in info.at(p) { uses.insert(k, uses.at(k, default: ()) + spells) }
          sc.insert(p, uses)
        }
      }
      sc
    })
  } else if mode == "replaceSpells" or mode == "removeSpells" {
    with-spellcasting(to, 0, sc => {
      let replace-in(list, meta) = {
        let ix = list.position(x => x == meta.replace)
        if ix == none { fail(to, "could not find spell \"" + meta.replace + "\" to replace") }
        (list.slice(0, ix) + as-array(meta.at("with")) + list.slice(ix + 1)).sorted(key: x => lower(str(x)))
      }
      if "spells" in info and "spells" in sc {
        let spells = sc.spells
        for (k, metas) in info.spells {
          if k not in spells { continue }
          let lvl = spells.at(k)
          if mode == "replaceSpells" {
            for meta in metas { lvl.spells = replace-in(lvl.spells, meta) }
          } else {
            lvl.spells = lvl.at("spells", default: ()).filter(x => x not in metas)
          }
          spells.insert(k, lvl)
        }
        sc.spells = spells
      }
      let props = if mode == "replaceSpells" { ("daily",) } else { spell-uses-props }
      for p in props {
        if p not in info { continue }
        let uses = sc.at(p, default: (:))
        for (k, metas) in info.at(p) {
          if mode == "replaceSpells" {
            let list = uses.at(k)
            for meta in metas { list = replace-in(list, meta) }
            uses.insert(k, list)
          } else {
            uses.insert(k, uses.at(k, default: ()).filter(x => x not in metas))
          }
        }
        sc.insert(p, uses)
      }
      if mode == "removeSpells" {
        // note: like 5etools, constant/will/ritual are not changed by removeSpells
      }
      sc
    })
  } else if mode == "scalarAddHit" {
    if value == none { return to }
    set-path(to, path, walk-strings(value, s => s.replace(regex("\{@hit ([-+]?\d+)\}"), m => "{@hit " + str(int(m.captures.first()) + info.scalar) + "}")))
  } else if mode == "scalarAddDc" {
    if value == none { return to }
    set-path(to, path, walk-strings(value, s => s.replace(regex("\{@dc (\d+)(?:\|[^}]+)?\}"), m => "{@dc " + str(int(m.captures.first()) + info.scalar) + "}")))
  } else if mode == "maxSize" {
    let cur = to.size.map(s => size-order.position(x => x == s))
    let max = size-order.position(x => x == info.max)
    if max == none or cur.any(x => x == none) { fail(to, "unhandled size") }
    let next = cur.filter(ix => ix <= max).sorted()
    if next.len() == 0 { next = (max,) }
    to.size = next.map(ix => size-order.at(ix))
    to
  } else if mode == "scalarMultXp" {
    let out(n) = { let v = n * info.scalar; if info.at("floor", default: false) { calc.floor(v) } else { v } }
    if type(to.cr) == dictionary and "xp" in to.cr { to.cr.xp = out(to.cr.xp) }
    else {
      let c = cr-of(to)
      let xp = enum.level-to-xp.at(c)
      to.cr = (cr: c, xp: out(xp))
    }
    to
  } else if mode == "setProp" or mode == "prefixSuffixStringProp" {
    let p = if "prop" in info and info.prop != none { info.prop.split(".") } else { () }
    if path != none and path != ("*",) { p = path + p }
    if mode == "setProp" { return set-path(to, p, info.value) }
    let s = get-path(to, p)
    if type(s) != str { return to }
    set-path(to, p, info.at("prefix", default: "") + s + info.at("suffix", default: ""))
  } else {
    fail(to, "unhandled mode: " + mode)
  }
}

// --- the copy (copyApplier.getCopy) ------------------------------------------------

/// Applies `ent._copy` (mods, templates, preserve) onto an already resolved `base`.
#let copy-onto(ent, base, templates: ()) = {
  let meta = ent._copy

  // mods, normalized to arrays, plus the templates' mods
  let mods = (:)
  for (k, v) in meta.at("_mod", default: (:)) { mods.insert(k, as-array(v)) }
  let applied-templates = ()
  for ref in meta.at("_templates", default: ()) {
    let t = templates.find(t => key-of(t) == key-of(ref))
    if t == none { fail(ent, "could not find template \"" + ref.name + "\" (\"" + ref.source + "\"): pass template.json with `templates:`") }
    applied-templates.push(t)
    for (k, v) in t.at("apply", default: (:)).at("_mod", default: (:)) { mods.insert(k, mods.at(k, default: ()) + as-array(v)) }
  }

  // copy the base's properties
  let to = ent
  let own-keys = ent.keys()
  let preserve = meta.at("_preserve", default: (:))
  for (k, v) in base {
    if k in to and to.at(k) == none { let _ = to.remove(k); continue }
    if k not in to {
      if k in preserve-required {
        if preserve.at("*", default: false) or preserve.at(k, default: false) { to.insert(k, v) }
      } else {
        to.insert(k, v)
      }
    }
  }
  for t in applied-templates {
    for (k, v) in t.at("apply", default: (:)).at("_root", default: (:)) {
      if k not in own-keys { to.insert(k, v) }
    }
  }

  // apply the mods: named properties first, then "_" and "*"
  let order = mods.keys().filter(k => k not in ("_", "*")) + mods.keys().filter(k => k == "_") + mods.keys().filter(k => k == "*")
  for prop in order {
    let infos = resolve-variables(mods.at(prop), to)
    for info in infos {
      if prop == "*" {
        for p in copy-entry-props { to = apply-mod(to, base, info, (p,)) }
      } else if prop == "_" {
        to = apply-mod(to, base, info, none)
      } else {
        to = apply-mod(to, base, info, prop.split("."))
      }
    }
  }

  let _ = to.remove("_copy")
  to.insert("_isCopy", true)
  if type(to.at("size", default: none)) == str { to.size = (to.size,) }
  to
}

/// Resolves `ent._copy` against `entities` (and `templates`), recursively.
/// `missing`: the hint when the base isn't found (default: monsters' `bestiary:`).
#let resolve-copy(ent, entities, templates: (), depth: 0, missing: none) = {
  let meta = ent.at("_copy", default: none)
  if meta == none { return ent }
  if depth > 20 { fail(ent, "_copy chain too deep (cycle?)") }
  if key-of(meta) == key-of(ent) { fail(ent, "_copy references itself") }

  let base = entities.find(e => key-of(e) == key-of(meta))
  if base == none {
    let hint = if missing != none { missing } else {
      "the files passed with `bestiary:`. Pass the 5etools bestiary file that contains it, e.g. `dnd-monster(m, bestiary: (json(\"bestiary-mm.json\"), ..))`."
    }
    panic(
      "\"" + ent.name + "\" (" + ent.at("source", default: "?") + ") is a copy of \"" + meta.name + "\" (" + meta.at("source", default: "?")
        + "), which is not in " + hint,
    )
  }
  copy-onto(ent, resolve-copy(base, entities, templates: templates, depth: depth + 1, missing: missing), templates: templates)
}

// --- versions (DataUtil.generic.getVersions) -------------------------------------
// `_versions`: named alternatives of a monster (mostly summon forms, e.g.
// "Battle Familiar (Brute)"). Each is the parent plus the version's own fields
// and `_mod` edits, with every parent property preserved. A version with
// `_abstract` + `_implementations` is expanded once per implementation,
// replacing "{{name}}" with its `_variables`.

/// All versions of `parent`, resolved (an empty array when it has none).
#let monster-versions(parent, templates: ()) = {
  let versions = parent.at("_versions", default: none)
  if versions == none or versions.len() == 0 { return () }

  let base = parent
  for k in ("_versions", "hasToken", "hasFluff", "hasFluffImages") { let _ = base.remove(k, default: none) }

  let expanded = ()
  for ver in versions {
    if "_abstract" in ver and ver.at("_implementations", default: ()).len() > 0 {
      for impl in ver._implementations {
        let vars = impl.at("_variables", default: (:))
        let abstract = walk-strings(ver._abstract, s => s.replace(regex("\{\{([^}]+)\}\}"), m => str(vars.at(m.captures.first(), default: m.text))))
        let impl = impl
        let _ = impl.remove("_variables", default: none)
        expanded.push(abstract + impl)
      }
    } else {
      expanded.push(ver)
    }
  }

  expanded.map(ver => {
    let ent = ver
    ent.insert("_copy", (
      _mod: ver.at("_mod", default: (:)),
      _templates: ver.at("_templates", default: ()),
      _preserve: ver.at("_preserve", default: ("*": true)),
    ))
    for k in ("_mod", "_preserve", "_templates") { let _ = ent.remove(k, default: none) }
    let out = copy-onto(ent, base, templates: templates)
    out.insert("_versionBase_name", parent.name)
    out
  })
}

/// The version of `parent` named `wanted`: the full name ("Battle Familiar
/// (Brute)"), the part in parentheses ("Brute"), or an index (0, 1, ...).
#let find-version(parent, wanted, templates: ()) = {
  let versions = monster-versions(parent, templates: templates)
  if versions.len() == 0 { panic("\"" + parent.name + "\" has no `_versions`") }
  if type(wanted) == int { return versions.at(wanted) }
  let w = lower(wanted).trim()
  let found = versions.find(v => {
    let n = lower(v.name)
    n == w or n.ends-with("(" + w + ")") or n.contains("(" + w + ")")
  })
  if found == none {
    panic("\"" + parent.name + "\" has no version \"" + wanted + "\". Versions: " + versions.map(v => v.name).join(", "))
  }
  found
}
