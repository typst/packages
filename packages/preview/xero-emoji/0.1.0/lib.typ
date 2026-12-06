// xero-emoji 0.1.0 — Xero Emoji artwork for Typst documents.
// Artwork © 2016–2026 Max Infeld, licensed CC BY 4.0.
// Credit: "Xero Emoji by Max Infeld, CC BY 4.0" — https://xeroemoji.grok.me

#let _catalog = json("catalog.json")
#let _lookup = json("lookup.json")

/// All curated emoji as an array of dictionaries
/// (`name`, `cldr`, `emoji`, `file`, `group`, `aliases`).
#let catalog = _catalog

/// Map of accepted names (kebab-case CLDR name, CLDR phrase, emoji
/// character, hex file name, and short aliases) to the canonical kebab-case name.
#let names = _lookup

#let _by-name = {
  let m = (:)
  for item in _catalog {
    m.insert(item.name, item)
  }
  m
}

/// Look up one emoji. Accepts a kebab-case name, a CLDR name, an emoji
/// character, a hex file name, or a short alias such as "joy" or "thumbs-up".
/// Returns a dictionary or `none`.
#let lookup(name) = {
  let key = if type(name) == str { name } else { str(name) }
  let canon = _lookup.at(key, default: none)
  if canon == none {
    canon = _lookup.at(lower(key), default: none)
  }
  if canon == none { none } else { _by-name.at(canon) }
}

#let _unknown(name) = {
  panic(
    "xero-emoji: unknown emoji " + repr(name)
    + ". Use a kebab-case name (face-with-tears-of-joy), an emoji character, "
    + "or a short alias (joy, thumbs-up). See catalog or names.",
  )
}

/// Insert one Xero Emoji as an inline image.
///
/// - name (str): kebab-case CLDR name, CLDR phrase, emoji character, file name, or alias.
/// - width (auto, length, relative): image width. Default is `1em`.
/// - height (auto, length, relative): image height. Default is `auto`.
/// - baseline (length, relative): baseline adjustment for inline use. Default is `0.15em`.
#let emoji(name, width: 1em, height: auto, baseline: 0.15em) = {
  let item = lookup(name)
  if item == none { _unknown(name) }
  box(
    baseline: baseline,
    image(
      "svg/" + item.file + ".svg",
      width: width,
      height: height,
      alt: item.cldr,
    ),
  )
}

/// Same as `emoji`. Use this if you also need Typst's standard `emoji` symbol module.
#let xe = emoji
