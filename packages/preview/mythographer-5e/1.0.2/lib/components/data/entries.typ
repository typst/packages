// Entries of spells, feats and items from 5etools JSON, as book text (not as
// statblock lines): strings are paragraphs, named blocks start with an inline
// "Name." (like "At Higher Levels."), lists are bullet lists.
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/entry.json
//
// {@tags} are left in the text: `process-5etool-tags` renders them.

#let children-of(entry) = {
  if "entries" in entry { entry.entries } else if "entry" in entry { (entry.entry,) } else if "items" in entry { entry.items } else { () }
}

/// One entry as content.
#let render-book-entry(entry) = {
  if type(entry) != dictionary { return [#entry] }

  let kind = entry.at("type", default: "entries")
  let name = entry.at("name", default: none)

  if kind == "list" {
    return list(..entry.at("items", default: ()).map(render-book-entry))
  }
  if kind == "table" {
    let labels = entry.at("colLabels", default: ())
    let rows = entry.at("rows", default: ())
    let cols = calc.max(labels.len(), ..rows.map(r => r.len()), 1)
    let cell(c) = if type(c) == dictionary and c.at("type", default: none) == "cell" {
      let roll = c.at("roll", default: (:))
      if "exact" in roll { [#roll.exact] } else if "min" in roll {
        if roll.at("max", default: none) == none { [#roll.min+] } else { [#roll.min–#roll.max] }
      } else { render-book-entry(c.at("entry", default: "")) }
    } else { render-book-entry(c) }
    return figure(
      table(
        columns: cols,
        ..if labels.len() > 0 { (table.header(..labels.map(l => [#l])),) },
        ..rows.flatten().map(cell),
      ),
      caption: if "caption" in entry [#entry.caption],
      kind: table,
    )
  }

  let children = children-of(entry).map(render-book-entry)
  // "item" (list items with a name) and named blocks: "Name. text", the
  // following paragraphs as they are
  let lead = if name != none { [#emph(strong[#name#if not name.ends-with(regex("[.!?:]")) [.]]) ] }
  let body = if children.len() == 0 { lead } else {
    ([#lead#children.first()],) + children.slice(1)
  }
  let joined = if type(body) == array { body.join(parbreak()) } else { body }
  if kind in ("inset", "insetReadaloud") {
    return block(inset: 0.6em, width: 100%, stroke: (left: 1pt), joined)
  }
  if kind == "quote" { return emph(joined) }
  joined
}

/// A list of entries, one paragraph each.
#let render-book-entries(entries) = {
  if entries == none { return [] }
  entries.map(render-book-entry).join(parbreak())
}
