// What the settings do to each cited work. Pure: data in, data out.

#let item-settings = ("hide", "add", "names")
#let citation-settings = ("brackets", "between")

#let pick(options, names) = {
  let out = (:)
  for name in names {
    if name in options { out.insert(name, options.at(name)) }
  }
  out
}

/// Turns "locator only" and hidden parts into what the renderer can do.
/// `style-kind()` returns `(by-author: bool, note: bool)` for the style; it is
/// only asked when a work shows its locator alone.
#let settle(item, style-kind) = {
  let item = item
  if item.locator-only {
    assert(
      item.locator != none,
      message: "citeforge: =@" + item.key + " shows only the locator, so it needs one",
    )
    let info = style-kind()
    // Numeric and note styles identify a work by number or note, so a bare
    // page would name nothing: numeric stays whole, a note acts like `-@`.
    if info.by-author {
      item.options.insert("hide", item.options.at("hide", default: ()) + ("author", "year", "title"))
    } else if info.note {
      item.suppress-author = true
    }
    item.locator-only = false
  }
  let hidden = item.options.at("hide", default: ())
  if "author" in hidden { item.suppress-author = true }
  if "locator" in hidden {
    item.locator = none
    item.raw = none
  }
  let rest = hidden.filter(h => h not in ("author", "locator"))
  if rest.len() > 0 { item.options.insert("hide", rest) } else {
    let _ = if "hide" in item.options { item.options.remove("hide") }
  }
  item
}
