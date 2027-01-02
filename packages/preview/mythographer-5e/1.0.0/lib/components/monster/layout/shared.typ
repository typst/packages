// Layout shared by the 2014 and 2024 statblocks: the section header, the
// entry-name dot, and the sections after the statblock body (lair actions /
// regional effects / mythic encounter from the legendary group; variants /
// dragon spellcasting / footer / "Summoned By").
#import "../../../utils/utils.typ": to-string
#import "../data/legendary-group.typ": find-group
#import "../data/entries.typ": lead-words, render-entry, title-case-tag
#import "../data/dragon-casting.typ": dragon-casting-variants
#import "../utils.typ": tl

// "Name." unless the name already ends with punctuation ("Type 1:").
#let end-dot(body) = {
  let t = to-string(body)
  if t != none and t.trim().ends-with(regex("[.:!?]")) { [] } else { "." }
}

// The header of a section ("Actions", "Bonus Actions", ...), a `==` heading
// that each statblock styles. `<key>Header`: entries shown under it;
// `<key>Note`: a short note next to it, e.g. "(in goblin form)".
#let make-action-header-w-line(key, body) = {
  let header = body.at(key + "Header", default: none)
  let note = body.at(key + "Note", default: none)

  let out = [== #tl(key) #if note != none [#note]]
  if header != none {
    out = [#out #(if type(header) == array { header.join(" ") } else { header })]
  }

  block(above: 0em, below: 0.5em)[#out]
}

/// The entries of a lair, regional or variant section. With the look's
/// `list-lead-words` (2024), each list item is on its own line, right after
/// the text before it, with its first words in `list-lead` (items with a name
/// keep it), and a spell list shows its names in title case; without (2014,
/// 2014-modern), the entries as they come.
#let section-body(entries, cfg: (:)) = {
  let n = cfg.at("list-lead-words", default: none)
  if n == none { return entries.map(render-entry).join(linebreak()) }
  let item(it) = {
    let it = title-case-tag(it)
    let split = lead-words(it, n)
    if split == none { render-entry(it) } else [#text(..cfg.list-lead.text, split.first())#split.last()]
  }
  entries.map(e => if type(e) == dictionary and e.at("type", default: none) == "list" {
    e.at("items", default: ()).map(item).join(linebreak())
  } else { render-entry(e) }).join(linebreak())
}

#let render-lair-sections(body, legendary-groups: none, templates: none, cfg: (:)) = {
  let group = find-group(body, legendary-groups, templates: templates)
  if group == none { return }
  for (key, title) in (
    ("lairActions", tl("lair-actions")),
    ("regionalEffects", tl("regional-effects")),
    ("mythicEncounter", tl("mythic-encounter", name: body.name)),
  ) {
    let entries = group.at(key, default: none)
    if entries != none {
      block(above: 0.5em, below: 0.5em)[
        == #title
        #section-body(entries, cfg: cfg)
      ]
    }
  }
}

#let render-variant-sections(body, non-srd: none, cfg: (:), hide: ()) = {
  let variants = body.at("variant", default: none)
  if variants == none { variants = () }
  variants += dragon-casting-variants(body, non-srd: non-srd)
  // the ones left out by name (`hide-variants`)
  let hidden = hide.map(n => lower(n))
  variants = variants.filter(v => lower(v.at("name", default: "")) not in hidden)
  for v in variants {
    let name = v.at("name", default: none)
    let title = if v.at("type", default: none) == "variant" and name != none [#tl("variant"): #name] else { name }
    block(above: 0.5em, below: 0.5em)[
      #if title != none [== #title]
      #section-body(v.at("entries", default: ()), cfg: cfg)
    ]
  }
  let footer = body.at("footer", default: none)
  if footer != none { block(above: 0.5em)[#footer.map(render-entry).join(linebreak())] }
  let summoned = body.at("summonedBySpell", default: none)
  if summoned != none { block(above: 0.5em)[*#tl("summoned-by"):* #("{@spell " + summoned + "}")] }
}
