// 14/02/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// Possible `size` data entries are as follows:
//
// for higher compatibility I'm taking the `ifBrew` branch (which is compatible with both `site` and `ua`)
//// SIZE - sizeEnum
// array:
//    string:enum  > "F", "D", "T", "S", "M", "L", "H", "G", "C", "V"
//
// - F: Fine
// - D: Diminutive
// - T: Tiny
// - S: Small
// - M: Medium
// - L: Large
// - H: Huge
// - G: Gargantuan
// - C: Colossal
// - V: Varies


//// TYPE
// dict:
//    > `type`
//        > creatureType
//        > string
//        > dict
//            > `properties`: array - required
//                > creatureType
//            > `properties`: dict
//                > `tag`: str - required
//                > `prefix`: str - required
//                > prefixHidden: bool
//    > `swarmSize`
//      > sizeEnum
//    > `sidekickType`    -> ignored at the moment
//    > sidekickTags      -> ignored
//    -> sidekickHidden`  -> ignored

// creatureType
// string:enum > "aberration", "beast", "celestial", "construct", "dragon", "elemental", "fey", "fiend", "giant", "humanoid", "monstrosity", "ooze", "plant", "undead"


#import "../utils.typ": capitalize, join-or, tl, tls
#import "../../../utils/utils.typ": to-string

// The 14 official creature types: other (homebrew) types are shown as written.
#let creature-types = ("aberration", "beast", "celestial", "construct", "dragon", "elemental", "fey", "fiend", "giant", "humanoid", "monstrosity", "ooze", "plant", "undead")

#let tr(key, ..args) = tls(key, ..args, mode: str)

/// "(Goblinoid, Shapechanger)" from `tags` (strings or {tag, prefix, prefixHidden}).
#let render-tags(tags) = {
  let shown = tags.map(entry => {
    if type(entry) == str { return capitalize(entry) }
    let tag = capitalize(entry.tag)
    let prefix = entry.at("prefix", default: none)
    if prefix == none or entry.at("prefixHidden", default: false) == true { tag } else { [#capitalize(prefix) #tag] }
  })
  [(#shown.join(", "))]
}

/// The size and type part of the line, e.g. "Medium humanoid (Goblinoid)",
/// "Large or smaller construct", "Medium celestial, fey, or fiend",
/// "Medium swarm of Tiny beasts", "3rd-level Small humanoid".
/// Same parts as 5etools (Renderer.monster.getTypeAlignmentPart /
/// Parser.monTypeToFullObj). Requires context.
#let process-size-type(body) = {
  if not body.keys().contains("size") { return }
  if not body.keys().contains("type") { return }

  let t = if type(body.type) == dictionary { body.type } else { (type: body.type) }
  let types = if type(t.type) == dictionary and "choose" in t.type { t.type.choose } else { (t.type,) }
  let mtype = types.first()
  let known = types.all(x => x in creature-types)
  let hidden = t.at("typeHidden", default: false) == true

  let size-note = body.at("sizeNote", default: none)
  let sizes = body.size.map(size => tr("size-word", mtype: mtype, msize: size, count: "one"))
  let sizes-text = join-or(sizes)
  if size-note != none { sizes-text = sizes-text + " " + size-note }

  let phrase = if "swarmSize" in t {
    let inner = tr("creature", mtype: mtype, msize: t.swarmSize, gender: tr("gender", mtype: mtype), count: "other")
    tr("swarm", msize: body.size.last(), count: "one", gender: tr("gender", mtype: "swarm"), inner: inner)
  } else if hidden {
    sizes-text
  } else if types.len() > 1 or not known {
    let names = types.map(x => if x in creature-types { tr("type-word", mtype: x, count: "one") } else { x })
    tr("creature-types", sizes: sizes-text, types: join-or(names))
  } else if body.size.len() > 1 or size-note != none {
    tr("creature-sizes", mtype: mtype, count: "one", sizes: sizes-text)
  } else {
    tr("creature", mtype: mtype, msize: body.size.last(), count: "one")
  }

  let out = [#phrase]
  if "tags" in t and t.tags != none and t.tags.len() > 0 and not hidden { out = [#out #render-tags(t.tags)] }
  if "note" in t { out = [#out #t.note] }
  if "typeNote" in body { out = [#out #body.typeNote] }

  if "level" in body {
    out = [#tl("creature-level", level: tr("ordinal", n: body.level), creature: to-string(out))]
  }
  if "sidekickType" in t and t.at("sidekickHidden", default: false) != true {
    let sk = [#t.sidekickType]
    if "sidekickTags" in t and t.sidekickTags.len() > 0 { sk = [#sk #render-tags(t.sidekickTags)] }
    out = [#sk#"; "#out]
  }
  out
}
