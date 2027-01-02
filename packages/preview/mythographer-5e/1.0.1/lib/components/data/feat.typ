// A feat from 5etools JSON -> name, header line and text. Ported from
// 5etools' Renderer.utils.prerequisite (the common kinds; others are skipped),
// Renderer.feat.getJoinedCategoryPrerequisites and initFullEntries (the
// ability score increase merged into the text), in the 2014 and 2024 wording.
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/feats.json
#import "../../utils/lang.typ"
#import "text.typ": cap, join-and, join-or, title-case
#import "entries.typ": render-book-entries
#import "../monster/data/alignment.typ": alignment-of-codes as alignment-text
#import "../../utils/utils.typ": to-string

#let tr = lang.tr

#let ability-name(ab) = cap(tr(ab, t: "long"))

/// "FS:P" -> "FSP": Fluent variant keys can't contain ":".
#let category-line(c) = tr("feat-category", c: c.replace(":", ""))

/// The name part of "name|source", title-cased like 5etools for 2024.
#let uid-tag(tag, uid, style) = {
  let parts = uid.split("|")
  let name = if style == 2024 { title-case(parts.first()) } else { parts.first() }
  "{@" + tag + " " + ((name,) + parts.slice(1)).join("|") + "}"
}

#let prereq-ability(v, style) = {
  let values = v.map(m => m.values()).flatten().dedup()
  if values.len() == 1 {
    let options = v.map(m => join-and(m.keys().map(ability-name)))
    return tr("prereq-ability-" + str(style), abilities: join-or(options), score: values.first())
  }
  join-or(v.map(m => {
    let scores = m.values().dedup().sorted().rev()
    join-and(scores.map(score => tr("prereq-ability-" + str(style), abilities: join-and(m.keys().filter(k => m.at(k) == score).map(ability-name)), score: score)))
  }))
}

#let prereq-level(v, style) = {
  let level = if type(v) == dictionary { v.at("level", default: 1) } else { v }
  let pt-level = if style == 2014 { tr("prereq-level-2014", ordinal: tr("ordinal", n: level)) } else { tr("prereq-level-2024", level: level) }
  if type(v) != dictionary { return pt-level }
  let cls = v.at("class", default: none)
  let sub = v.at("subclass", default: none)
  let class-part = if cls != none and (cls.at("visible", default: false) or (sub != none and sub.at("visible", default: false))) {
    cls.name + if sub != none and sub.at("visible", default: false) { " (" + sub.name + ")" } else { "" }
  }
  (if level != 1 { pt-level }, class-part).filter(x => x != none).join(" ")
}

#let prereq-proficiency(v, style) = join-or(v.map(obj => join-and(obj.pairs().map(((kind, prof)) => {
  if kind == "armor" { return tr("prereq-armor-" + str(style), armor: prof) }
  if kind == "weapon" { return tr("prereq-weapon", weapon: prof) }
  if kind == "skill" and type(prof) == array { return tr("prereq-skill", skills: join-and(prof.map(sk => "{@skill " + title-case(sk) + "}")), n: prof.len()) }
  if kind == "tool" and type(prof) == array { return tr("prereq-tool", tools: join-and(prof.map(title-case))) }
  none
}).filter(x => x != none))))

#let spell-prereq(sp) = {
  if type(sp) != str { return sp.at("entry", default: "") }
  let parts = sp.split("#")
  "{@spell " + parts.first() + "}" + if parts.len() > 1 and parts.at(1) == "c" { " cantrip" } else { "" }
}

#let race-prereq(i, r, style) = {
  let name = r.at("displayEntry", default: if i == 0 or style == 2024 { title-case(r.name) } else { r.name })
  name + if "subrace" in r { " (" + r.subrace + ")" } else { "" }
}

/// One prerequisite kind as text, or none when unknown.
#let prereq-part(kind, v, style) = {
  if kind == "level" { return prereq-level(v, style) }
  if kind == "ability" { return prereq-ability(v, style) }
  if kind == "spell" { return join-or(v.map(spell-prereq)) }
  if kind == "race" { return join-or(v.enumerate().map(((i, r)) => race-prereq(i, r, style))) }
  if kind == "background" { return join-or(v.map(b => b.at("displayEntry", default: title-case(b.name)))) }
  if kind == "proficiency" { return prereq-proficiency(v, style) }
  if kind == "spellcasting" { return tr("prereq-spellcasting") }
  if kind == "spellcasting2020" { return tr("prereq-spellcasting2020") }
  if kind == "spellcastingFeature" { return tr("prereq-spellcasting-feature") }
  if kind == "spellcastingPrepared" { return tr("prereq-spellcasting-prepared") }
  if kind == "feature" { return if style == 2014 { join-or(v) } else { tr("prereq-feature-2024", features: join-or(v), n: v.len()) } }
  if kind == "feat" { return join-or(v.map(uid => uid-tag("feat", uid, style))) }
  if kind == "featCategory" { return tr("prereq-feat-category", categories: join-or(v.map(c => category-line(if type(c) == str { c } else { c.category })))) }
  if kind == "exclusiveFeatCategory" { return tr("prereq-exclusive-feat-category", categories: join-or(v.map(category-line))) }
  if kind == "campaign" { return tr("prereq-campaign", campaigns: join-or(v)) }
  if kind == "pact" { return tr("prereq-pact", pact: v) }
  if kind == "patron" { return tr("prereq-patron", patron: v) }
  if kind == "alignment" { return to-string(alignment-text(v)) }
  if kind == "expertise" { return join-or(v.map(obj => join-and(obj.pairs().map(((k, prof)) => {
    if k != "skill" { return none }
    if prof == true { tr("prereq-expertise-any") } else { tr("prereq-expertise", skills: title-case(prof)) }
  }).filter(x => x != none)))) }
  if kind == "spellcastingFocus" {
    if v == true { return tr("prereq-spellcasting-focus-any") }
    return tr("prereq-spellcasting-focus", foci: join-or(v.map(f => tr("prereq-focus", f: f))))
  }
  if kind == "psionics" { return tr("prereq-psionics") }
  if kind == "optionalfeature" { return join-or(v.map(uid => uid-tag("optfeature", uid, style))) }
  if kind == "item" { return join-or(v) }
  if kind == "itemType" { return join-and(v.map(t => title-case(tr("item-type", t: t.split("|").first().replace("$", "treasure"))))) }
  if kind == "itemProperty" {
    if v == none { return tr("prereq-no-item-property") }
    return tr("prereq-item-property", props: join-and(v.map(p => title-case(tr("item-property", p: p.split("|").first().replace("2H", "TwoH"))))))
  }
  if kind == "culture" { return tr("prereq-culture", cultures: join-or(v)) }
  if kind == "membership" { return tr("prereq-membership", groups: join-or(v)) }
  if kind == "group" { return tr("prereq-group", groups: join-or(v.map(title-case))) }
  if kind == "other" { return v }
  if kind == "otherSummary" { return v.at("entry", default: "") }
  none
}

// 5etools' order of the kinds inside one prerequisite
#let weights = ("level", "pact", "patron", "spell", "race", "alignment", "ability", "proficiency", "expertise", "spellcasting", "spellcasting2020", "spellcastingFeature", "spellcastingPrepared", "spellcastingFocus", "psionics", "feature", "feat", "featCategory", "optionalfeature", "background", "item", "itemType", "itemProperty", "campaign", "culture", "group", "other", "otherSummary", "exclusiveFeatCategory")

/// "Prerequisite: 4th level", "Prerequisites: Strength 13 or higher, ..."; none without prerequisites.
#let prerequisite-text(feat, style, prefix: true) = {
  let prereqs = feat.at("prerequisite", default: ())
  if prereqs.len() == 0 { return none }
  let count = 0
  let choices = ()
  for pr in prereqs {
    let kinds = pr.keys().filter(k => k != "note").sorted(key: k => weights.position(w => w == k) + if k in weights { 0 } else { 100 })
    let parts = kinds.map(k => prereq-part(k, pr.at(k), style)).filter(x => x != none and x != "")
    count += parts.len()
    let joined = parts.join(if parts.any(p => p.contains(" or ")) { "; " } else { ", " })
    if "note" in pr { joined = (joined, pr.note).filter(x => x != none and x != "").join(". ") }
    if joined != none and joined != "" { choices.push(joined) }
  }
  if choices.len() == 0 { return none }
  let text = join-or(choices)
  if prefix { tr("prerequisites", n: count) + ": " + text } else { text }
}

/// The header line: 2014 "Prerequisite: ..."; 2024 "Origin Feat" / "General Feat (Prerequisite: Level 4+)".
#let feat-line(feat, style) = {
  let prereq = prerequisite-text(feat, style)
  if style == 2014 { return prereq }
  let category = feat.at("category", default: none)
  if category == none { return prereq }
  category-line(category) + if prereq != none { " (" + prereq + ")" } else { "" }
}

/// "Increase your Charisma score by 1, to a maximum of 20."
#let asi-text(abil) = {
  let max = abil.at("max", default: 20)
  let choose = abil.at("choose", default: none)
  if choose == none {
    return abil.keys().filter(k => k not in ("max", "hidden")).map(ab => tr("feat-asi", ability: ability-name(ab), n: abil.at(ab), max: max)).join(" ")
  }
  if "weighted" in choose {
    let w = choose.weighted
    let choices = join-and(w.at("weights", default: ()).enumerate().map(((i, adj)) => tr("feat-asi-weight", first: if i == 0 { "yes" } else { "no" }, dir: if adj > 0 { "inc" } else { "dec" }, n: calc.abs(adj))))
    let from = w.at("from", default: ())
    if from.len() == 6 { return tr("feat-asi-weighted", choices: choices) }
    return tr("feat-asi-weighted-from", choices: choices, abilities: join-and(from.map(ability-name)))
  }
  let from = choose.at("from", default: ())
  let n = choose.at("amount", default: 1)
  if from.len() == 6 { return choose.at("entry", default: tr("feat-asi-any", n: n, max: max)) }
  tr("feat-asi-choose", abilities: join-or(from.map(ability-name)), n: n, max: max)
}

/// The entries with the ability score increase merged in, like 5etools.
#let full-entries(feat) = {
  let entries = feat.at("entries", default: ())
  let abils = feat.at("ability", default: ()).filter(a => not a.at("hidden", default: false))
  let texts = abils.map(asi-text).filter(t => t != none)
  if texts.len() == 0 { return entries }
  let i = entries.position(e => type(e) == dictionary and e.at("type", default: none) == "list")
  if i != none {
    let target = entries.at(i)
    let items = target.at("items", default: ())
    let new = if items.len() > 0 and items.all(it => type(it) == dictionary and it.at("type", default: none) == "item") {
      texts.rev().map(t => (type: "item", name: tr("feat-asi-name") + ".", entry: t))
    } else { texts.rev() }
    target.items = new.rev() + items
    entries.at(i) = target
    return entries
  }
  let j = entries.position(e => type(e) == dictionary and e.at("type", default: none) == "entries")
  if j != none {
    return entries.slice(0, j) + ((type: "entries", name: tr("feat-asi-name"), entries: texts),) + entries.slice(j)
  }
  texts + entries
}

/// Name, header line and text of a 5etools feat.
#let feat-fields(feat, style) = (
  name: feat.name,
  line: feat-line(feat, style),
  body: render-book-entries(full-entries(feat)),
)
