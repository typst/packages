// The 2024 statblock layout (the 2024 and 2014-modern looks): the 2024 Monster Manual, wording and field
// formatting as 5etools' "one" style (_RenderCompactBestiaryImplOne in
// 5etools-src js/render.js). Shares all the data processing with the 2014
// statblock; only the layout and the labels differ.
//
//   Name
//   Small Fey (Goblinoid), Chaotic Neutral
//   AC 15  Initiative +6 (16)
//   HP 10 (3d6)
//   Speed 30 ft.
//   [Str 8 −1 −1 | Dex 15 +2 +2 | Con 10 +0 +0]   (MOD, SAVE)
//   [Int 10 +0 +0 | Wis 8 −1 −1 | Cha 8 −1 −1]
//   Skills / Vulnerabilities / Resistances / Immunities (damage; conditions) /
//   Gear / Senses / Languages
//   CR 1/4 (XP 50; PB +2)
//   Traits / Actions / Bonus Actions / Reactions / Legendary Actions / ...

#import "../../../utils/utils.typ": call-if-fn, to-string
#import "../../../utils/utils.typ"
#import "../utils.typ": tls
#import "2024/abilities.typ": render-abilities-2024
#import "shared.typ": end-dot, make-action-header-w-line, render-lair-sections, render-variant-sections
#import "../data/shortname.typ": compute-shortname
#import "../data/type-line.typ": process-type-line
#import "../data/ac.typ": process-ac
#import "../data/hp.typ": process-hp
#import "../data/initiative.typ": initiative-part
#import "../data/speed.typ": process-speed
#import "../data/saves.typ": process-save-special
#import "../data/resources.typ": process-resources
#import "../data/skills.typ": process-skills
#import "../data/tools.typ": process-tools
#import "../data/defenses.typ"
#import "../data/defenses.typ": process-immunities-2024
#import "../data/gear.typ": process-gear
#import "../data/senses.typ": process-senses
#import "../data/languages.typ": process-lang-2024
#import "../data/cr-xp.typ": process-cr-2024
#import "../data/traits-actions.typ": process-entries, process-legendary-intro, process-section
#import "../data/spellcasting.typ": process-spells
#import "../data/tags.typ": process-5etool-tags

#let statblock(
  cfg,
  body,
  legendary-groups: none,
  templates: none,
  show-lair: true,
  show-variants: true,
  hide-variants: (),
  non-srd: none,
) = context {
  set text(..cfg.text)
  set heading(outlined: false, numbering: none)
  set par(spacing: cfg.at("paragraph-spacing", default: 0.45em))

  let label(key) = text(..cfg.label.text, call-if-fn(cfg.label.text-style, tls(key)))

  // Name
  show heading.where(level: 1): it => {
    set text(..cfg.name.text)
    if cfg.name-rule == none {
      block(below: 0.3em, call-if-fn(cfg.name.text-style, it.body))
    } else {
      block(below: 0.2em, sticky: true, call-if-fn(cfg.name.text-style, it.body))
      block(above: 0pt, below: 0.35em, sticky: true, cfg.name-rule)
    }
  }
  // Traits / Actions / ...
  show heading.where(level: 2): it => {
    set text(..cfg.section.text)
    // long titles ("Variant: Dragons as Innate Spellcasters") on two lines
    let leading = cfg.at("section-leading", default: none)
    set par(leading: leading) if leading != none
    set text(hyphenate: false) if leading != none
    block(breakable: false, above: 0.8em, below: 0.4em, sticky: true)[
      #call-if-fn(cfg.section.text-style, it.body)
      #v(cfg.at("section-line-offset", default: -1em))
      #cfg.section.line
    ]
  }
  // entry names: "Scimitar."
  show heading.where(level: 4): it => {
    set text(..cfg.entry-name.text)
    call-if-fn(cfg.entry-name.text-style, it.body) + end-dot(it.body)
  }
  show heading.where(level: 5): it => {
    set text(..cfg.item-name.text)
    h(cfg.at("item-indent", default: 1em)) + call-if-fn(cfg.item-name.text-style, it.body) + end-dot(it.body)
  }

  let body = compute-shortname(body)

  // a stat line: "**Label** value"
  // later lines indented by `stat-indent`
  // `stat-indent: none`: the lines of a block in one paragraph (2014-modern)
  let lines-as-blocks = cfg.stat-indent != none
  let line(key, value) = if value != none and value != [] and value != "" {
    if lines-as-blocks {
      block(spacing: cfg.stat-spacing, par(hanging-indent: cfg.stat-indent, justify: false)[#label(key) #value])
    } else [#label(key) #value#linebreak()]
  }
  // between the blocks: the rule, or `gap` of space
  let sep() = if cfg.rule != none { cfg.rule } else { v(cfg.gap) }
  let proc(x) = if x == none { none } else { x.proc }

  [= #body.at("_displayName", default: body.name)]
  {
    let it = text(..cfg.type-line.text, process-type-line(body, style: 2024))
    if lines-as-blocks { block(spacing: cfg.stat-spacing, it) } else {
      it
      linebreak()
    }
  }
  sep()

  // AC, Initiative / HP / Speed
  let ac = body.at("ac", default: none)
  let ac = if ac == none { "—" } else { process-ac(ac) }
  {
    let ac-part = [#label("ac-2024") #ac]
    let init-part = [#label("initiative-2024") #initiative-part(body)]
    if cfg.ac-split != none {
      block(spacing: cfg.stat-spacing, grid(
        columns: (cfg.ac-split, 1fr),
        ac-part, init-part,
      ))
    } else if lines-as-blocks {
      block(spacing: cfg.stat-spacing)[#ac-part #h(1.5em) #init-part]
    } else [#ac-part #h(1.5em) #init-part#linebreak()]
  }
  line("hp-2024", process-hp(body, style: 2024))
  line("speed", process-speed(body, title: true))

  render-abilities-2024(cfg, body)

  // homebrew resources, before the stat lines (as 5etools)
  for (name, value) in { let r = process-resources(body); if r == none { () } else { r } } {
    if lines-as-blocks {
      block(spacing: cfg.stat-spacing, par(hanging-indent: cfg.stat-indent, justify: false)[#text(..cfg.label.text, name) #value])
    } else [#text(..cfg.label.text, name) #value#linebreak()]
  }
  // Saving Throws only for a special one (the others are in the table)
  line("saving-throws-2024", process-save-special(body))
  line("skills-2024", proc(process-skills(body)))
  line("tools-2024", proc(process-tools(body)))
  line("vulnerabilities-2024", proc(defenses.process("vul", body, title: true)))
  line("resistances-2024", proc(defenses.process("res", body, title: true)))
  line("immunities-2024", process-immunities-2024(body))
  line("gear-2024", proc(process-gear(body)))
  line("senses-2024", proc(process-senses(body, style: 2024)))
  line("languages-2024", process-lang-2024(body))
  {
    // CR 21 (XP 33,000, or 41,000 in lair; PB +7)
    let cr-text = process-cr-2024(body)
    if lines-as-blocks { line("cr-2024", cr-text) } else [#label("cr-2024") #cr-text]
  }
  sep()

  // Traits (with spellcasting shown as a trait)
  {
    let traits = process-entries("trait", body, sep: cfg.entry-sep)
    let spells = process-spells(body, section: "trait", style: 2024)
    if traits != none or spells != none {
      block(above: if cfg.section-spacing == auto { 0.4em } else { cfg.section-spacing })[
        == #tls("traits-2024")
        #traits
        #if traits != none and spells != none { cfg.entry-sep }
        #spells
      ]
    }
  }
  for key in ("action", "bonus", "reaction") {
    let entries = process-section(key, body, style: 2024, sep: cfg.entry-sep)
    if entries != none { block(above: cfg.section-spacing)[#make-action-header-w-line(key, body) #entries] }
  }
  {
    let entries = process-section("legendary", body, style: 2024, sep: cfg.entry-sep)
    if entries != none {
      block(above: cfg.section-spacing)[#make-action-header-w-line("legendary", body) #text(
          ..cfg.legendary-intro.text,
          process-legendary-intro(body, style: 2024),
        )#entries]
    }
  }
  {
    let entries = process-section("mythic", body, style: 2024, sep: cfg.entry-sep)
    if entries != none { block(above: cfg.section-spacing)[#make-action-header-w-line("mythic", body) #entries] }
  }
  // 2024: the sections after the body spaced as the others; 2014-modern
  // (`section-spacing: auto`): as they come
  let after(it) = if cfg.section-spacing == auto { it } else { block(above: cfg.section-spacing, it) }
  if show-lair { after(render-lair-sections(body, legendary-groups: legendary-groups, templates: templates, cfg: cfg)) }
  if show-variants { after(render-variant-sections(body, non-srd: non-srd, cfg: cfg, hide: hide-variants)) }
}

/// The statblock in its panel, balanced over `n-cols` columns.
#let render(
  self,
  correction-factor: 1,
  n-cols: 2,
  legendary-groups: none,
  templates: none,
  show-lair: true,
  show-variants: true,
  hide-variants: (),
  non-srd: none,
  monster,
) = {
  let cfg = self.theme.monster
  let monster = statblock(
    cfg,
    monster,
    legendary-groups: legendary-groups,
    templates: templates,
    show-lair: show-lair,
    show-variants: show-variants,
    hide-variants: hide-variants,
    non-srd: non-srd,
  )
  monster = process-5etool-tags(monster)
  block(width: 100%, breakable: true, ..(inset: (x: 0.8em, y: 0.6em)), ..cfg.background)[
    // the look's own factor: its spacing makes the estimate miss by more
    #utils.columns-balance(
      correction-factor: correction-factor * if n-cols > 1 { cfg.at("correction-factor", default: 1) } else { 1 },
      n-cols: n-cols,
    )[
      #columns(n-cols, gutter: 1.2em)[#monster]
    ]
  ]
}
