// The one `<site-config>` dictionary a bundle publishes, and everything read from it that
// more than one module needs: slots, collections and the options of entry cards.

/// The active site configuration: the keys of `site` merged with those of its preset.
/// Needs `context`.
/// -> dictionary | none
#let site-config() = {
  let found = query(<site-config>)
  if found.len() > 0 { found.first().value } else { none }
}

/// One key of the configuration. Needs `context`.
/// -> any
#let config(key, default: none) = {
  let cfg = site-config()
  if cfg == none { default } else { cfg.at(key, default: default) }
}

/// A page's own value, or the site's when it is `auto`. Needs `context`.
/// -> any
#let inherit(value, key, default: none) = if value != auto { value } else { config(key, default: default) }

/// Fail on a key that does not exist, naming the ones that do.
#let check-keys(what, given, known) = {
  for k in given.keys() {
    if k not in known {
      panic("unknown " + what + " `" + k + "`; " + what + "s are " + known.join(", "))
    }
  }
}

/// Fonts and colours of lists in paged output. Needs `context`.
/// -> dictionary
#let style() = (
  (mono: "DejaVu Sans Mono", muted: luma(40%), rule: luma(70%)) + config("style", default: (:))
)

/// Parts of a page that `site(slots: ..)` or a preset can replace.
/// -> array
#let slot-names = ("top-bar", "article-header", "entry-card", "footer", "not-found")

/// Render a slot: the site's function, else the preset's, else `default`. A function gets
/// `(data, default)` and returns content; `default(data)` renders what it replaces. Needs
/// `context`.
/// -> content
#let use-slot(name, data, default) = {
  let preset = config("preset-slots", default: (:)).at(name, default: none)
  let site = config("slots", default: (:)).at(name, default: none)
  let base = if preset == none { default } else { data => preset(data, default) }
  if site == none { base(data) } else { site(data, base) }
}

#let _collection-defaults = (
  // Shown as a name; `auto` is the key.
  title: auto,
  // `<dir>/<slug>/index.html`; `auto` is the key.
  dir: auto,
  // `(slug, meta) => path`, in place of `dir`.
  route: none,
  // A `#post(...)` / `#mount(...)` shows as an entry card where it stands.
  list: true,
  // In the main feed (`true`), in none (`false`), or in one of its own: `(rss: path, atom: path)`.
  feed: true,
  // Counted in the tag archives.
  tags: true,
  // Older and newer links between its entries.
  nav: true,
  // Emit `<dir>/index.html` with every entry.
  index: false,
)

/// Fill in the defaults of `collections`.
/// -> dictionary
#let normalize-collections(collections) = {
  let out = (:)
  for (name, c) in collections {
    if c == none { continue }
    check-keys("collection option", c, _collection-defaults.keys())
    let c = _collection-defaults + c
    if type(c.feed) == dictionary { check-keys("feed option", c.feed, ("rss", "atom")) }
    out.insert(
      name,
      c
        + (
          title: if c.title == auto { name } else { c.title },
          dir: if c.dir == auto { name } else { str(c.dir).trim("/") },
        ),
    )
  }
  out
}

/// Names of the collections for which an option holds, or `none` (any page) when a site has
/// no collections.
/// -> array | none
#let collections-with(collections, option) = {
  if collections.len() == 0 { return none }
  collections.pairs().filter(((_, c)) => c.at(option) == true).map(((name, _)) => name)
}

/// Whether the tags of a page in `collection` have archive pages to link to. Needs `context`.
/// -> bool
#let tags-linked(collection) = {
  let names = collections-with(config("collections", default: (:)), "tags")
  config("tags") != none and (names == none or collection in names)
}

/// The options of `entries`, the entry cards.
/// -> dictionary
#let entry-defaults = (
  // Heading level of the title; `none` is a plain `<div>`.
  level: 3,
  date: true,
  dates: auto,
  reading: false,
  summary: true,
  tags: false,
  image: false,
)
