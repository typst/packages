// This monster visualizer is compatible with 5etools schema (official). It support some "homebrew"
// setups provided by 5etools, but these haven't been tested (15/02/2026 - Sa1g).
//
//
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema-template/bestiary/bestiary.json
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema-template/util.json
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema-template/entry.json
// Layout: monster/layout/ (2014.typ, 2024.typ and their parts; shared.typ).
// Data (JSON to values and text, no layout): monster/data/. Looks:
// monster/styles.typ.
#import "../utils/core.typ": fn-wrapper
#import "../utils/utils.typ": merge-dicts
#import "../utils/style.typ" as edition

#import "monster/layout/2014.typ" as layout-2014
#import "monster/layout/2024.typ" as layout-2024
#import "monster/data/tags.typ": flatten-tags-in
#import "monster/data/summon-scale.typ": scale-to-class-level, scale-to-spell-level
#import "monster/data/copy.typ": entities-of, find-version, resolve-copy
#import "monster/utils.typ": tl, tls

/// - config: overrides of `theme.monster` for this statblock, merged over the
///   look of its style (see monster/styles.typ), e.g. `(ribbon: (fill: blue))`.
/// - legendary-groups: 5etools' `legendarygroups.json` (or its `legendaryGroup`
///   array), for lair actions, regional effects and mythic encounters.
/// - summon-spell-level / summon-class-level: scale a summoned creature
///   (`summonedBySpellLevel` / `summonedByClass`) to that level, like 5etools.
/// - bestiary: 5etools bestiary file(s) where the base monsters of `_copy`
///   monsters are looked up, e.g. `(json("bestiary-mm.json"), json("bestiary-mpmm.json"))`.
/// - templates: 5etools' `template.json`, for copies that use `_templates`.
/// - lair / variants: show the lair sections and the variants footer (`auto`:
///   as `theme.monster.show-lair` / `show-variants` in the config, true by default).
/// - hide-variants: names of variants to leave out ("Customizing Dragons"),
///   case ignored; `auto`: `theme.monster.hide-variants` (none hidden).
/// - version: one of the monster's `_versions` ("Brute", "Battle Familiar
///   (Brute)", or an index); see also `monster-versions`.
/// - non-srd: the user's file with non-SRD content (e.g. the Monster Manual /
///   Fizban's dragon spellcasting texts), see docs/non-srd.example.json;
///   `auto`: `theme.monster.non-srd` in the config (none by default).
/// - style: 2014 or 2024 statblock, or "2014-modern" (the 2024 layout in 2014
///   colors); `auto`: `theme.monster.style` in the config.
/// - outline: list the statblock in the outline at this heading level (an
///   int), or not (`none`); `auto`: `theme.monster.outline` (none by default).
/// - gender: grammatical gender of the creature's name ("m", "f"), for the
///   article in generated texts (it: "il/la", pt: "o/a"); `auto`: the
///   language's guess from the creature type.
#let dnd-monster(config: (:), correction-factor: 1, columns: 2, legendary-groups: none, summon-spell-level: none, summon-class-level: none, bestiary: none, templates: none, lair: auto, variants: auto, version: none, gender: auto, style: auto, non-srd: auto, outline: auto, hide-variants: auto, body) = fn-wrapper(self => {
  let tr(key, ..args) = tls(key, ..args, mode: str)
  let body = body
  if "_copy" in body {
    if bestiary == none {
      panic("\"" + body.name + "\" is a copy of \"" + body._copy.name + "\" (" + body._copy.at("source", default: "?") + "): pass the 5etools bestiary file(s) that contain it with `dnd-monster(m, bestiary: (json(\"bestiary-xx.json\"), ..))`.")
    }
    let tmpl = if type(templates) == dictionary { templates.at("monsterTemplate", default: ()) } else if templates == none { () } else { templates }
    body = resolve-copy(body, entities-of(bestiary), templates: tmpl)
  }
  if version != none {
    let tmpl = if type(templates) == dictionary { templates.at("monsterTemplate", default: ()) } else if templates == none { () } else { templates }
    body = find-version(body, version, templates: tmpl)
  }
  // a single size is sometimes written as a string ("T"), not an array
  if type(body.at("size", default: none)) == str { body.size = (body.size,) }
  // tags inside tags ("{@note The {@creature Priest} ...}")
  body = flatten-tags-in(body)
  if gender != auto { body.insert("_gender", gender) }
  if summon-spell-level != none and body.at("summonedBySpellLevel", default: none) != none {
    body = scale-to-spell-level(body, summon-spell-level, tr("summon-spell-name", ordinal: tr("ordinal", n: summon-spell-level)))
  }
  if summon-class-level != none and (body.at("summonedByClass", default: none) != none or body.at("summonedScaleByPlayerLevel", default: false)) {
    let class-name = body.at("summonedByClass", default: "").split("|").first()
    class-name = if class-name == "" { "" } else { upper(class-name.first()) + class-name.slice(class-name.first().len()) }
    body = scale-to-class-level(body, summon-class-level, tr("summon-class-name", level: summon-class-level, class: class-name).trim())
  }

  // The look: the chosen style's preset, then the user's `theme.monster`,
  // then this call's `config:`, so overrides apply to either style.
  self.theme.monster = edition.group(self, "monster", style: style, config: config)
  let style = self.theme.monster.style
  // Older 2014 keys: `heading.level-1` .. `level-5` are now `name`, `section`
  // (its `decorative-line` is `line`), `label`, `entry-name`, `item-name`.
  if type(self.theme.monster.at("heading", default: none)) == dictionary {
    let old = self.theme.monster.remove("heading")
    for (level, key) in (("level-1", "name"), ("level-2", "section"), ("level-3", "label"), ("level-4", "entry-name"), ("level-5", "item-name")) {
      let v = old.at(level, default: (:))
      if "decorative-line" in v { v.insert("line", v.remove("decorative-line")) }
      self.theme.monster.insert(key, merge-dicts(self.theme.monster.at(key), v))
    }
  }

  let show-lair = if lair == auto { self.theme.monster.at("show-lair", default: true) } else { lair }
  let show-variants = if variants == auto { self.theme.monster.at("show-variants", default: true) } else { variants }
  let non-srd = if non-srd == auto { self.theme.monster.at("non-srd", default: none) } else { non-srd }
  let outline = if outline == auto { self.theme.monster.at("outline", default: none) } else { outline }
  assert(
    outline == none or type(outline) == int and outline >= 1,
    message: "dnd-monster: `outline` must be none or a heading level (1, 2, ...), got " + repr(outline),
  )
  // the outline entry: a heading that shows nothing (the statblock has the
  // name), labelled so that the footer doesn't take it for a part or chapter
  let entry = if outline != none {
    show heading: none
    [#heading(level: outline, outlined: true, numbering: none, body.at("_displayName", default: body.name)) <dnd-monster-entry>]
  }
  let hide-variants = if hide-variants == auto { self.theme.monster.at("hide-variants", default: ()) } else { hide-variants }
  if type(hide-variants) == str { hide-variants = (hide-variants,) }
  let args = (correction-factor: correction-factor, n-cols: columns, legendary-groups: legendary-groups, templates: templates, show-lair: show-lair, show-variants: show-variants, hide-variants: hide-variants, non-srd: non-srd)
  if style == 2014 { return entry + layout-2014.render(self, ..args, body) }
  // "2014-modern": the 2024 layout in the 2014-modern look
  if style in (2024, "2014-modern") { return entry + layout-2024.render(self, ..args, body) }
  panic("unknown statblock style " + repr(style) + ": use 2014, 2024 or \"2014-modern\"")
})
