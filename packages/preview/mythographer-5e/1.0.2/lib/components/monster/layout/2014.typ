// The 2014 statblock (2014 Monster Manual layout): name, type line, red
// bars, AC/HP/Speed, the ability row, the stat lines, traits and actions.
#import "../../../utils/utils.typ": call-if-fn, to-string
#import "../../../utils/utils.typ"

#import "2014/bars.typ": ribbon, triangle-bar
#import "2014/name.typ": render-name
#import "2014/stats.typ": render-ac, render-hp, render-speed
#import "2014/abilities.typ": render-abilities
#import "2014/specs.typ": render-specs
#import "2014/sections.typ": render-act-bon-react, render-legendary-action, render-traits
#import "shared.typ": end-dot, render-lair-sections, render-variant-sections
#import "../data/shortname.typ": compute-shortname
#import "../data/type-line.typ": process-type-line
#import "../data/tags.typ": process-5etool-tags

#let statblock(self, body, legendary-groups: none, templates: none, show-lair: true, show-variants: true, hide-variants: (), non-srd: none) = {
  set text(..self.text)
  // Monster Name
  set heading(outlined: false, numbering: none)

  show heading.where(level: 1): it => {
    set text(..self.name.text)
    call-if-fn(self.name.text-style, it.body)
  }

  // Heading w/RedBar (Actions/BonusActions/Reactions/Legendary/Mythic)
  show heading.where(level: 2): it => {
    set text(..self.section.text)

    block(breakable: false)[#call-if-fn(self.section.text-style, it.body)
      #v(-12pt)
      #self.section.line]
  }

  // Specs
  show heading.where(level: 3): it => {
    set text(..self.label.text)
    call-if-fn(self.label.text-style, it.body) + ":"
  }

  // Spells/Traits/Actions
  show heading.where(level: 4): it => {
    set text(..self.entry-name.text)
    call-if-fn(self.entry-name.text-style, it.body) + end-dot(it.body)
  }

  // Named list items and nested blocks inside traits/actions: "Name."
  show heading.where(level: 5): it => {
    set text(..self.item-name.text)
    h(1em) + call-if-fn(self.item-name.text-style, it.body) + end-dot(it.body)
  }

  // Add short name as it's needed e.g. in `legendary action headers`
  let body = compute-shortname(body)
  [
    #render-name(self, body)
    #linebreak()
    #process-type-line(body) #linebreak()
    #triangle-bar(self)
    // AC HP SPEED
    #render-ac(self, body) #linebreak()
    #render-hp(self, body) #linebreak()
    #render-speed(self, body) #linebreak()
    #triangle-bar(self)
    // // ABILITY SCORES
    #render-abilities(self, body)
    #triangle-bar(self)
    // // SPECS
    #render-specs(self, body)
    #triangle-bar(self)
    // // TRAITS + SPELLCASTING
    #render-traits(self, body)
    // // ACTIONS - BONUS - REACTIONS (they have the same structure)
    #render-act-bon-react(self, "action", body)
    #render-act-bon-react(self, "bonus", body)
    #render-act-bon-react(self, "reaction", body)
    // // // LEGENDARY - very similar to actions. Wrapper to add custom heading.
    #render-legendary-action(self, body)
    #render-act-bon-react(self, "mythic", body)
    // LAIR ACTIONS - REGIONAL EFFECTS - MYTHIC ENCOUNTER (from the legendary group)
    #if show-lair { render-lair-sections(body, legendary-groups: legendary-groups, templates: templates) }
    // VARIANTS - FOOTER - SUMMONED BY (5etools: after the statblock body)
    #if show-variants { render-variant-sections(body, non-srd: non-srd, hide: hide-variants) }
  ]
}

/// The statblock in its frame, balanced over `n-cols` columns.
#let render(self, correction-factor: 1, n-cols: 2, legendary-groups: none, templates: none, show-lair: true, show-variants: true, hide-variants: (), non-srd: none, monster) = {
  let monster = statblock(self.theme.monster, monster, legendary-groups: legendary-groups, templates: templates, show-lair: show-lair, show-variants: show-variants, hide-variants: hide-variants, non-srd: non-srd)
  monster = process-5etool-tags(monster)

  utils.columns-balance(
    ..self.theme.monster.background,
    correction-factor: correction-factor,
    n-cols: n-cols,
  )[
    #ribbon(self, top + center, dx-mod: 0, dy-mod: -1)
    #columns(n-cols)[
      #monster
    ]
    #ribbon(self, bottom + center, dx-mod: 0, dy-mod: 1)
  ]
}
