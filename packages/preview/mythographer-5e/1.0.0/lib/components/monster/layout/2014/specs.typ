#import "../../../../external.typ": transl

#import "../../data/saves.typ"
#import "../../data/skills.typ"
#import "../../data/senses.typ"
#import "../../data/languages.typ"
#import "../../data/cr-xp.typ"
#import "../../data/defenses.typ"
#import "../../data/pb.typ"
#import "../../data/tools.typ"
#import "../../data/resources.typ": process-resources
#import "../../utils.typ": tl, tls


#let render-trait-if-not-none(self, name, lb: true, body) = {
  if body == none { return }

  let sing-or-plur = "sing"
  if body.amount > 1 {
    sing-or-plur = "plur"
  }

  return [#text(fill: self.name.text.fill, weight: self.name.text.weight, tl(name, t: sing-or-plur)): #body.proc #if lb { linebreak() }]
}

// Same order as the 2014 Monster Manual (and 5etools' classic statblock).
#let render-specs(self, body) = context block(above: 0.5em, below: 0.5em)[
  // homebrew resources first, as 5etools
  #for (name, value) in { let r = process-resources(body); if r == none { () } else { r } } {
    [#text(fill: self.name.text.fill, weight: self.name.text.weight, name): #value #linebreak()]
  }
  #render-trait-if-not-none(self, "saving-throw", saves.process-save(body))
  #render-trait-if-not-none(self, "skill", skills.process-skills(body))
  #render-trait-if-not-none(self, "tool", tools.process-tools(body))
  // gear -> 2024
  #render-trait-if-not-none(self, "vulnerable", defenses.process("vul", body))
  #render-trait-if-not-none(self, "resist", defenses.process("res", body))
  #render-trait-if-not-none(self, "immune", defenses.process("imm", body))
  #render-trait-if-not-none(self, "condition-immune", defenses.process("con", body))
  #render-trait-if-not-none(self, "senses", senses.process-senses(body))
  #render-trait-if-not-none(self, "languages", languages.process-lang(body))
  #render-trait-if-not-none(self, "cr", lb: false, cr-xp.process-cr(body)) #h(1fr) #render-trait-if-not-none(
    self,
    "proficiency-bonus",
    pb.process-proficiency(body),
  )
]
