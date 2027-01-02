// 14/02/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// Possible `dex`, `con`, `int,` `wis`, `cha` data entries are as follows:
//
// dex/... : abilityScore

// Possible `abilityScore` data entries are as follows:
// int | none
// dict:
//    > special: string - required

#import "../../../../external.typ": transl

#import "../../data/enum.typ": ability-modifier-names
#import "../../data/abilities.typ": process-modifiers
#import "../../utils.typ": tl, tls

#let render-abilities(self, body) = {
  set text(self.name.text.fill)
  if (
    not body.keys().contains("str")
      or not body.keys().contains("dex")
      or not body.keys().contains("con")
      or not body.keys().contains("int")
      or not body.keys().contains("wis")
      or not body.keys().contains("cha")
  ) { return }

  block(
    above: 0em,
    below: 0em,
    table(
      fill: none,
      align: center,
      columns: (1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
      row-gutter: -0.7em,
      ..ability-modifier-names.map(name => text(fill: self.name.text.fill, weight: "bold", upper(tl(
        name,
        t: "short",
      )))),
      ..process-modifiers(body).map(value => text(value)),
    ),
  )
}
