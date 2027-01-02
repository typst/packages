// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// `hp`:
// dict:
//    > `average`: int    - required
//    > `formula`: string - required
// dict:
//    > `special` string  - required
#import "../../../utils/utils.typ"

/// The hit points: the data's average, then the formula, like 5etools (for
/// summons the average comes from their rules, not from the dice). 2014: a
/// formula alone is shown as dice with their average, none without `hp`;
/// 2024: "—" without `hp`.
#let process-hp(body, style: 2014) = {
  let hp = body.at("hp", default: none)
  if style == 2024 {
    return if hp == none { "—" } else if "average" in hp and "formula" in hp [#hp.average (#hp.formula)] else if "average" in hp [#hp.average] else [#hp.at("special", default: "—")]
  }
  if hp == none { return }
  let average = hp.at("average", default: none)
  let formula = hp.at("formula", default: none)
  if average != none and formula != none [#average (#formula)] else if formula != none { utils.dnd-dice(formula) } else if average != none [#average] else [#hp.special]
}
