// 30/12/2026
// `tool`: dict `<tool>`: string ("+5"); the key may be an item UID
// ("thieves' tools|phb"). Shown as "Thieves' Tools +5", like 5etools
// (Renderer.monster.getToolsString).

#import "../utils.typ"

#let process-tools(body) = {
  let tools = body.at("tool", default: none)
  if tools == none or tools.len() == 0 { return }
  let items = tools.pairs().map(((uid, bonus)) => {
    let name = uid.split("|").first()
    [#name.split(" ").map(w => utils.capitalize(w)).join(" ") #bonus]
  })
  return (proc: items.join(", "), amount: items.len())
}
