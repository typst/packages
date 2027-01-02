// 30/12/2026
// Lair actions, regional effects and mythic encounters live in 5etools'
// `data/bestiary/legendarygroups.json`, not in the bestiary: a monster points
// to its group with `legendaryGroup: {name, source}`. The user passes the
// file (WotC content, not shipped here):
//   #dnd-monster(m, legendary-groups: json("legendarygroups.json"))
//
// group: {name, source, lairActions?, regionalEffects?, mythicEncounter?}
// (entries). Rendered like 5etools: "Lair Actions", "Regional Effects",
// "<name> as a Mythic Encounter".

/// The groups as an array, from the whole file or from its array.
#let group-list(groups) = {
  if groups == none { return () }
  if type(groups) == dictionary { groups.at("legendaryGroup", default: ()) } else { groups }
}

#import "copy.typ": resolve-copy

/// The group of `body`, or none. Groups defined with `_copy` are resolved
/// against the other groups (and `templates`' legendaryGroupTemplate).
#let find-group(body, groups, templates: none) = {
  let ref = body.at("legendaryGroup", default: none)
  if ref == none { return none }
  let same(a, b) = lower(str(a)).trim() == lower(str(b)).trim()
  let list = group-list(groups)
  let group = list.find(g => same(g.name, ref.name) and same(g.at("source", default: ""), ref.at("source", default: "")))
  if group == none or "_copy" not in group { return group }
  let tmpl = if type(templates) == dictionary { templates.at("legendaryGroupTemplate", default: ()) } else { () }
  resolve-copy(group, list, templates: tmpl)
}
