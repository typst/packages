// An item from 5etools JSON -> name, type line and text. Ported from
// 5etools' Renderer.item.getRenderableTypeEntriesMeta,
// getTransformedTypeEntriesMeta, getAttunementHtmlMeta and
// _createSpecificVariants (js/render.js), in the 2014 ("Wondrous item, rare
// (requires attunement)") and 2024 wording ("Wondrous Item, Rare (Requires
// Attunement)"). In Italian and Portuguese the rarity agrees with the type
// ("Arma, rara").
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/items.json
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/magicvariants.json
#import "../../utils/lang.typ"
#import "text.typ": cap, join-or, title-case
#import "entries.typ": render-book-entries

#let tr = lang.tr

// rarities 5etools doesn't show
#let hidden-rarity = ("none", "unknown", "unknown (magic)", "varies")

/// "M|XPHB" -> the key of `item-type` ("M"; "$A" -> "treasureA").
#let type-key(t) = t.split("|").first().replace("$", "treasure")

/// The type parts, each `(text, gender key)`: "wondrous item", "weapon ({@item
/// longsword|phb})", "armor ({@item shield|phb})", ...
#let type-parts(item) = {
  let parts = ()
  let has-weapon = false
  let has-armor = false
  let showing-base = false
  if item.at("wondrous", default: false) { parts.push((tr("item-wondrous"), "wondrous")) }
  if item.at("staff", default: false) { parts.push((tr("item-type", t: "ST"), "ST")) }
  if item.at("ammo", default: false) { parts.push((tr("item-type", t: "A"), "A")) }
  if "weaponCategory" in item {
    let base = item.at("baseItem", default: none)
    parts.push((tr("item-weapon") + if base != none { " ({@item " + base + "})" } else { "" }, "weapon"))
    has-weapon = true
    showing-base = true
  }
  for t in (item.at("type", default: none), item.at("typeAlt", default: none)).filter(t => t != none) {
    let key = type-key(t)
    let is-weapon = key in ("M", "R")
    let is-armor = key in ("LA", "MA", "HA")
    // the weapon or armor kind is a subtype once "weapon" is shown
    if (is-weapon and has-weapon) or (is-armor and has-armor) { continue }
    let full = tr("item-type", t: key)
    let base = item.at("baseItem", default: none)
    if not showing-base and base != none {
      parts.push((full + " ({@item " + base + "})", key))
    } else if key == "S" {
      parts.push((tr("item-armor") + " ({@item shield|phb})", "armor"))
    } else {
      parts.push((full, key))
    }
    has-weapon = has-weapon or is-weapon
    has-armor = has-armor or is-armor
  }
  parts
}

// --- generic magic variants ("+1 Weapon") ------------------------------------

#let armor-names = ("armor", "mail", "shirt", "plate", "breastplate", "shield")

/// What a variant requires, as `(kind, descriptor)`: ("weapon", "any sword").
#let requirement(req) = {
  let t = req.at("type", default: none)
  let key = if t != none { type-key(t) }
  if req.at("weapon", default: false) { return ("weapon", tr("item-variant", d: "any")) }
  for k in ("sword", "axe", "bow") { if req.at(k, default: false) { return ("weapon", tr("item-variant", d: k)) } }
  if "weaponCategory" in req { return ("weapon", tr("item-variant", d: req.weaponCategory)) }
  if req.at("armor", default: false) { return ("armor", tr("item-variant", d: "any")) }
  if key in ("M", "R") { return ("weapon", tr("item-variant", d: if key == "M" { "melee" } else { "ranged" })) }
  if key in ("LA", "MA", "HA") { return ("armor", tr("item-variant", d: ("LA": "light", "MA": "medium", "HA": "heavy").at(key))) }
  if key == "S" { return ("armor", tr("item-variant", d: "shield")) }
  if key in ("A", "AF") { return ("A", tr("item-variant", d: "any")) }
  if key == "SCF" { return ("SCF", tr("item-variant", d: req.at("scfType", default: "any"))) }
  if "name" in req {
    let name = lower(req.name)
    return (if armor-names.any(a => name.contains(a)) { "armor" } else { "weapon" }, name)
  }
  none
}

/// The type parts of a generic variant: "weapon (any)", "armor (medium or heavy)".
#let variant-parts(variant) = {
  let kinds = ()
  let descriptors = (:)
  for req in variant.at("requires", default: ()) {
    let r = requirement(req)
    if r == none { continue }
    let (kind, d) = r
    if kind not in kinds { kinds.push(kind) }
    let ds = descriptors.at(kind, default: ())
    if d not in ds { ds.push(d) }
    descriptors.insert(kind, ds)
  }
  let parts = kinds.map(kind => {
    let word = if kind == "weapon" { tr("item-weapon") } else if kind == "armor" { tr("item-armor") } else { tr("item-type", t: kind) }
    (word + " (" + join-or(descriptors.at(kind)) + ")", kind)
  })
  if variant.inherits.at("wondrous", default: false) { parts = ((tr("item-wondrous"), "wondrous"),) + parts }
  parts
}

// damage types for `{=dmgType}`
#let dmg-types = (A: "acid", B: "bludgeoning", C: "cold", F: "fire", O: "force", L: "lightning", N: "necrotic", P: "piercing", I: "poison", Y: "psychic", R: "radiant", S: "slashing", T: "thunder")

/// Renderer.applyProperties: "{=bonusWeapon}" -> "+1"; modifiers "/a" (a/an),
/// "/l", "/t", "/u" (case).
#let apply-props(value, props) = {
  if type(value) == str {
    if not value.contains("{=") { return value }
    return value.replace(regex("\{=([^}/]+)(?:/([a-z]+))?\}"), m => {
      let (path, mods) = m.captures
      let v = props.at(path, default: none)
      if v == none { return m.text }
      v = str(v)
      for mod in (if mods == none { "" } else { mods }).clusters() {
        if mod == "l" { v = lower(v) } else if mod == "u" { v = upper(v) } else if mod == "t" { v = title-case(v) } else if mod == "a" { v = if lower(v.first()) in ("a", "e", "i", "o", "u") { "an" } else { "a" } }
      }
      v
    })
  }
  if type(value) == array { return value.map(v => apply-props(v, props)) }
  if type(value) == dictionary {
    let out = (:)
    for (k, v) in value { out.insert(k, apply-props(v, props)) }
    return out
  }
  value
}

#let props-of(base, inherits) = (
  baseName: if base != none { base.name },
  dmgType: if base != none and "dmgType" in base { dmg-types.at(base.dmgType, default: base.dmgType) },
  ..inherits.pairs().filter(((k, _)) => k.starts-with("bonus")).to-dict(),
)

/// 5etools' requires/excludes matching: every key of one requirement matches.
#let matches(candidate-val, req-val) = {
  if type(req-val) == array {
    return if type(candidate-val) == array { candidate-val.any(c => c in req-val) } else { candidate-val in req-val }
  }
  if type(candidate-val) == array { candidate-val.any(c => c == req-val) } else { candidate-val == req-val }
}
#let fits(base, variant) = {
  let required = variant.at("requires", default: ()).any(req => req.pairs().all(((k, v)) => matches(base.at(k, default: none), v)))
  let excluded = variant.at("excludes", default: (:)).pairs().any(((k, v)) => matches(base.at(k, default: none), v))
  required and not excluded
}

/// A specific variant: the base item with the variant applied ("+1 Longsword").
#let specific-variant(variant, base) = {
  assert(fits(base, variant), message: "dnd-item: \"" + base.name + "\" isn't a base item for \"" + variant.name + "\" (see its `requires` / `excludes`)")
  let inherits = variant.inherits
  let item = base
  for k in ("value", "srd", "srd52", "basicRules", "basicRules2024", "page", "reprintedAs", "referenceSources", "hasFluff", "hasFluffImages") {
    let _ = item.remove(k, default: none)
  }
  // a uid in lower case, like 5etools: "weapon (longsword)"
  item.baseItem = lower(base.name + "|" + base.at("source", default: ""))
  // removals first, like 5etools
  for (k, v) in inherits.pairs().sorted(key: ((k, _)) => if k.contains("Remove") { 0 } else { 1 }) {
    if k == "namePrefix" { item.name = v + item.name; continue }
    if k == "nameSuffix" { item.name = item.name + v; continue }
    if k == "nameRemove" { item.name = item.name.replace(v, ""); continue }
    if k == "entries" { item.entries = apply-props(v, props-of(base, inherits)) + item.at("entries", default: ()); continue }
    if k == "propertyAdd" { item.property = item.at("property", default: ()) + v.filter(p => p not in item.at("property", default: ())); continue }
    if k == "propertyRemove" { item.property = item.at("property", default: ()).filter(p => p not in v); continue }
    if k not in ("vulnerable", "resist", "immune", "weightExpression", "valueExpression", "barding") { item.insert(k, v) }
  }
  item
}

/// A generic variant shown on its own: its name, a type line from what it
/// requires, and its text.
#let generic-variant(variant) = {
  let inherits = variant.inherits
  let item = (name: variant.name, source: inherits.at("source", default: ""))
  for k in ("rarity", "reqAttune", "tier") { if k in inherits { item.insert(k, inherits.at(k)) } }
  let kind-word = variant-parts(variant).map(p => p.first()).at(0, default: "")
  item.entries = apply-props(variant.at("entries", default: inherits.at("entries", default: ())), (baseName: kind-word, ..props-of(none, inherits)))
  item._parts = variant-parts(variant)
  item
}

/// "(requires attunement)", "(requires attunement by a wizard)", "(attunement optional)", or none.
#let attunement(item) = {
  let req = item.at("reqAttune", default: none)
  if req == none or req == false { return none }
  if req == true { return tr("item-attunement") }
  if req == "optional" { return tr("item-attunement-optional") }
  tr("item-attunement-by", by: req)
}

/// "Wondrous item, rare (requires attunement)" / "Wondrous Item, Rare (Requires Attunement)".
#let item-line(item, style) = {
  let parts = item.at("_parts", default: type-parts(item))
  let rarity = item.at("rarity", default: none)
  // the rarity agrees with the first type (it/pt: "Arma, rara")
  let gender = if parts.len() > 0 { tr("item-gender", t: parts.first().last()) } else { "m" }
  let type-rarity = (
    parts.map(p => p.first()).join(", "),
    if rarity != none and rarity not in hidden-rarity { tr("item-rarity", r: rarity.replace(" ", "-"), gender: gender) },
  ).filter(x => x != none and x != "").join(", ")
  let line = (type-rarity, attunement(item)).filter(x => x != none and x != "").join(" ")
  if line == none or line == "" { return none }
  // title case is an English convention: other languages only capitalize the line
  if style == 2024 and text.lang == "en" { title-case(line) } else { cap(line) }
}

/// The item to render: a generic variant ("+1 Weapon"), on its own or applied
/// to `base`; otherwise the item itself.
#let prepare(item, base) = {
  if "inherits" in item {
    return if base != none { specific-variant(item, base) } else { generic-variant(item) }
  }
  item
}

/// Name, type line and text of a 5etools item (already resolved).
#let item-fields(item, style) = (
  name: item.name,
  line: item-line(item, style),
  body: render-book-entries(item.at("entries", default: ())),
)
