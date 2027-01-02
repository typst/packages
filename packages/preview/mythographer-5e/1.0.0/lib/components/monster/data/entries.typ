// 30/12/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/entry.json
// Entries of traits and actions (`trait`, `action`, `bonus`, `reaction`,
// `legendary`, `mythic`):
//
// array: dict
//    > `name`: str
//    > `entries`: array of entry
//
// entry:
//    > str
//    > dict `list`: `items`: array of
//        > str
//        > dict `item` / `itemSub`: `name`, `entry` (str) or `entries` (array of entry)
//    > dict `entries` / `inset` / `variantSub`: `name` (optional), `entries` (array of entry)
//    > dict `table`: `caption`?, `colLabels`?, `rows` (array of arrays of
//      cells: str, entry, or {type: "cell", roll: {exact | min, max}});
//      homebrew: `intro` / `outro` (arrays of entry) before / after it
//    > anything else with `entries` / `entry` / `items`: rendered best-effort
//      (unknown types never crash, see TODO.md)
//
// As in the 2014 Monster Manual: "Name. Text.", list items on their own lines.

/// A table cell: text, an entry, or a roll range ("1", "2–3", "11+").
#let render-cell(cell, render-entry) = {
  if type(cell) == dictionary and cell.at("type", default: none) == "cell" {
    let roll = cell.at("roll", default: none)
    if roll != none {
      if "exact" in roll { return [#roll.exact] }
      let min = roll.at("min", default: none)
      let max = roll.at("max", default: none)
      if max == none { return [#min+] }
      return [#min–#max]
    }
    return render-entry(cell.at("entry", default: ""))
  }
  render-entry(cell)
}

/// Renders one entry (see above) as content.
#let render-entry(entry) = {
  if type(entry) == str {
    return [#entry]
  }
  if type(entry) != dictionary {
    return [#entry]
  }

  let kind = entry.at("type", default: none)
  let name = entry.at("name", default: none)
  let children = if "entries" in entry {
    entry.entries
  } else if "entry" in entry {
    (entry.entry,)
  } else if "items" in entry {
    entry.items
  } else {
    ()
  }

  if kind == "table" {
    let labels = entry.at("colLabels", default: ())
    let rows = entry.at("rows", default: ())
    let cols = calc.max(labels.len(), ..rows.map(r => r.len()), 1)
    // homebrew tables can have entries before and after them
    let intro = entry.at("intro", default: ())
    let outro = entry.at("outro", default: ())
    return block(above: 0.5em, below: 0.5em, width: 100%)[
      #if intro.len() > 0 { block(below: 0.4em, intro.map(render-entry).join(linebreak())) }
      #if "caption" in entry [*#entry.caption*]
      #table(
        columns: cols,
        ..if labels.len() > 0 { (table.header(..labels.map(l => [#l])),) },
        ..rows.flatten().map(c => render-cell(c, render-entry)),
      )
      #if outro.len() > 0 { block(above: 0.4em, outro.map(render-entry).join(linebreak())) }
    ]
  }

  if kind == "list" {
    // each item on its own line
    return children.map(item => [#linebreak()#render-entry(item)]).join()
  }

  let body = children.map(render-entry).join(" ")
  if name != none {
    // named item / nested block: "Name. text"
    [
      ===== #name
      #body]
  } else {
    body
  }
}

/// Renders a named trait/action: "Name. Text".
#let render-named-entry(sup-entry) = {
  let entries = sup-entry.at("entries", default: ())
  let body = entries.map(render-entry).join(linebreak())
  [
    ==== #sup-entry.name
    #body]
}

/// Renders a list of traits/actions, one per paragraph-like line.
#let render-named-entries(list, sep: linebreak()) = {
  assert(type(list) == array, message: "traits and actions must be an array, got " + str(type(list)))
  list.map(render-named-entry).join(sep)
}

/// The first `n` words of a string entry and the rest, without cutting a
/// `{@tag ...}` in two (a tag counts as its words): ("Magma erupts", " from
/// a point ..."). `none` when the entry isn't a string.
#let lead-words(entry, n) = {
  if type(entry) != str { return none }
  // words, with tags kept whole
  let pieces = entry.matches(regex("\{@[^}]*\}|\S+|\s+")).map(m => m.text)
  let words = 0
  let i = 0
  while i < pieces.len() and words < n {
    let p = pieces.at(i)
    if p.trim() != "" {
      words += if p.starts-with("{@") { calc.max(1, p.split(" ").len() - 1) } else { 1 }
    }
    i += 1
  }
  // keep a trailing punctuation mark with the lead: "Fireball," stays whole
  (pieces.slice(0, i).join(), pieces.slice(i).join(default: ""))
}

/// A `{@tag name}` entry with its name in title case ("{@spell scorching
/// ray}" -> "{@spell scorching ray||Scorching Ray}"); other entries as they are.
#let title-case-tag(entry) = {
  if type(entry) != str { return entry }
  let m = entry.trim().match(regex("^\{@(\w+) ([^|}]+)((?:\|[^|}]*)?)\}$"))
  if m == none { return entry }
  let (tag, name, source) = m.captures
  let titled = name.split(" ").map(w => if w == "" { w } else { upper(w.first()) + w.slice(w.first().len()) }).join(" ")
  "{@" + tag + " " + name + (if source == "" { "|" } else { source }) + "|" + titled + "}"
}
