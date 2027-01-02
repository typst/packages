// The 2014 traits and action sections (actions, bonus actions, reactions,
// legendary and mythic actions).
#import "../../data/traits-actions.typ": process-entries, process-legendary-intro, process-section
#import "../../data/spellcasting.typ": process-spells
#import "../shared.typ": make-action-header-w-line

#let render-traits(self, body) = block(above: 0.5em, below: 0.5em)[
  #process-entries("trait", body)
  #process-spells(body)
]

#let render-act-bon-react(self, key, body) = [
  #let processed = process-section(key, body)

  #if processed != none {
    block(above: 0.5em, below: 0.5em)[
      #make-action-header-w-line(key, body)
      #processed
    ]
  }
]

#let render-legendary-action(self, body) = [
  #let key = "legendary"
  #let processed = process-section(key, body)

  #if processed != none {
    make-action-header-w-line(key, body)
    process-legendary-intro(body)
    processed
  }
]
