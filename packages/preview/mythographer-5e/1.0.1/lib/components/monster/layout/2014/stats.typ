// The 2014 AC, HP and Speed lines: "Armor Class 15 (leather armor)",
// "Hit Points 7 (2d6)", "Speed 30 ft.".
#import "../../data/ac.typ": process-ac
#import "../../data/hp.typ": process-hp
#import "../../data/speed.typ": process-speed
#import "../../utils.typ": tl

#let render-ac(self, body) = {
  if not body.keys().contains("ac") { return }
  let ac = process-ac(body.ac)
  return [
    === #tl("armor-class")
    #ac
  ]
}

#let render-hp(self, body) = {
  if not body.keys().contains("hp") { return }
  let label = text(fill: self.name.text.fill, weight: self.name.text.weight, tl("hit-points"))
  [#label: #process-hp(body)]
}

#let render-speed(self, body) = {
  return [#text(fill: self.name.text.fill, weight: self.name.text.weight, tl("speed")): #process-speed(body)]
}
