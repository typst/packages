// 30/12/2026
// Gear (2024 statblocks), like 5etools Renderer.monster.getGearPart:
// `gear`: array of item UIDs ("leather armor|xphb") or {item, quantity,
// displayName}. Shown as "Leather Armor, six Javelins".

#import "../utils.typ": capitalize

#let numbers = ("zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve")

#let title-case(s) = s.split(" ").map(w => if w in ("of", "and", "or", "the") { w } else { capitalize(w) }).join(" ")

#let process-gear(body) = {
  let gear = body.at("gear", default: none)
  if gear == none { gear = body.at("attachedItems", default: none) }
  if gear == none or gear.len() == 0 { return }
  let items = gear.map(ref => {
    let uid = if type(ref) == dictionary { ref.item } else { ref }
    let quantity = if type(ref) == dictionary { ref.at("quantity", default: 1) } else { 1 }
    let display = if type(ref) == dictionary { ref.at("displayName", default: none) } else { none }
    let name = title-case(uid.split("|").first())
    if quantity == 1 { if display != none { [#display] } else { name } }
    else {
      let n = if quantity < numbers.len() { numbers.at(quantity) } else { str(quantity) }
      [#n #if display != none { display } else [#name;s]]
    }
  })
  (proc: items.join(", "), amount: items.len())
}
