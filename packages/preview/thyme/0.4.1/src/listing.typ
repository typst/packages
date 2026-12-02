// Lists of pages: entry cards, `posts`, `tag-cloud`, `post-nav`, and the pages built from
// them (tag archives, collection indexes, `pages:`).

#import "config.typ": collections-with, config, entry-defaults, paged-style, tags-linked, use-slot
#import "i18n.typ": resolve-page-langs
#import "labels.typ": ui-date, ui-label, ui-symbol, ui-wpm
#import "pages.typ": backlinks, page-meta-record, query-pages, resolve-core-mount
#import "paths.typ": (
  emit-doc-marker, find-doc-containing, join-path, parent-dir, rel-href, resolve-bundle-label, tag-slug,
  with-html-headings,
)
#import "text.typ": estimate-reading-minutes, to-plain-text

// Where a tag's archive is, seen from `from` (a bundle path).
#let _tag-href(from, tag) = rel-href(from, join-path(
  config("tags-dir", default: "tags"),
  tag-slug(tag),
  "index.html",
))

/// The image of a page as an `src` seen from another page.
/// -> str
#let image-href(image, page-path, from: none) = {
  let src = image.src
  if src.contains("://") or src.starts-with("/") { src } else {
    rel-href(from, join-path(parent-dir(page-path), src))
  }
}

// The card of one entry in HTML. `data.date` and `data.reading` are already formatted.
#let _entry-card-html(data) = html.elem(data.tag, attrs: (class: "entry"), {
  if data.image != none {
    html.elem("div", attrs: (class: "entry-image"), html.elem("img", attrs: (
      src: data.image.src,
      alt: data.image.alt,
      loading: "lazy",
    )))
  }
  html.div(class: "entry-head", {
    // Title and reading time form one group, so the time stays next to
    // the title when the line wraps; the date stays alone on the right.
    html.div(class: "entry-title", {
      let title = if data.dest != none { link(data.dest, data.title) } else { data.title }
      if data.level == none { title } else { html.elem("h" + str(data.level), title) }
      if data.reading != none { html.span(class: "reading", data.reading) }
    })
    if data.date != none {
      html.elem("time", attrs: (class: "when", datetime: data.iso), data.date)
    }
  })
  if data.summary != none { html.p(class: "entry-summary", data.summary) }
  if data.tags.len() > 0 {
    html.p(
      class: "entry-tags",
      data
        .tags
        .map(t => if t.href != none { html.a(class: "prop-tag", href: t.href, t.label) } else {
          html.span(class: "prop-tag", t.label)
        })
        .join(" "),
    )
  }
})

#let _entry-card-paged(data) = {
  let style = paged-style()
  block(below: 0.65em, {
    strong(data.title)
    let meta = (data.reading, data.date).filter(x => x != none)
    if meta.len() > 0 {
      h(1fr)
      text(font: style.mono, size: 0.8em, meta.join(" · "))
    }
  })
}

/// One entry card, from the record of a page (`query-pages`). Needs `context`.
/// -> content
#let entry-card(
  /// The page record: `title`, `summary`, `created`, `created-str`, `tags`, `image`, ...
  /// -> dictionary
  p,
  /// Where the title links.
  /// -> location | str | none
  dest: none,
  /// Bundle path of the page, for the source of its image.
  /// -> str | none
  path: none,
  /// Estimated minutes.
  /// -> int | none
  minutes: none,
  /// Element of the card.
  /// -> str
  tag: "div",
  /// Options over `site(entries: ...)`.
  /// -> dictionary
  options: (:),
) = {
  let o = entry-defaults + config("entries", default: (:)) + options
  let from = {
    let doc = find-doc-containing(here())
    if doc == none { none } else { doc.path }
  }
  let iso = p.at("created-str", default: none)
  let summary = p.at("summary", default: none)
  let summary = if summary != none { summary } else { p.at("subtitle", default: none) }
  let image = p.at("image", default: none)
  let data = (
    title: p.title,
    dest: dest,
    level: o.level,
    created: p.at("created", default: none),
    iso: iso,
    date: if o.date and iso != none { ui-date(p.at("created", default: none), iso, fmt: o.date-format) },
    reading: if o.reading and minutes != none { str(minutes) + " " + ui-label("minutes") },
    summary: if o.summary { summary },
    tags: if o.tags {
      p
        .at("tags", default: ())
        .map(t => (
          label: ui-symbol("tag") + str(t),
          href: if from != none and tags-linked(p.at("collection", default: none)) { _tag-href(from, str(t)) },
        ))
    } else { () },
    image: if o.image and image != none and path != none {
      (src: image-href(image, path, from: from), alt: image.alt)
    },
    collection: p.at("collection", default: none),
    tag: tag,
    meta: p,
  )
  if target() == "html" { use-slot("entry-card", data, _entry-card-html) } else { _entry-card-paged(data) }
}

/// Render a newest-first list (`<ul class="entries">`) of the public entries of a collection.
/// -> content
#let posts(
  /// Collection or collections; `none` is every page.
  /// -> str | array | none
  collection: "posts",
  /// Include each entry's `summary` (or `subtitle`) beneath its title (`auto`: `site(entries: ...)`).
  /// -> auto | bool
  show-summary: auto,
  /// Optional tag filter.
  /// -> str | none
  tag: none,
  /// Optional primary language filter.
  /// -> str | none
  lang: none,
  /// At most this many.
  /// -> int | none
  limit: none,
) = context {
  let entries = query-pages(collection: collection, tag: tag, lang: lang)
  let entries = if limit != none { entries.slice(0, calc.min(limit, entries.len())) } else { entries }
  let options = if show-summary == auto { (:) } else { (summary: show-summary) }
  let cards = entries.map(p => entry-card(
    p,
    dest: p.doc-loc,
    path: p.html-path,
    minutes: p.minutes,
    tag: "li",
    options: options,
  ))
  if target() == "html" { html.ul(class: "entries", cards.join()) } else { cards.join() }
}

/// Render the tags with their number of entries (`<ul class="tag-cloud">`), linking to their
/// archive pages.
/// -> content
#let tag-cloud() = context {
  let counts = (:)
  for p in query-pages(collection: collections-with(config("collections", default: (:)), "tags")) {
    for tg in p.at("tags", default: ()) {
      let k = str(tg)
      counts.insert(k, counts.at(k, default: 0) + 1)
    }
  }
  let pairs = counts.pairs().sorted(key: pair => pair.at(0))
  if pairs.len() == 0 { return [] }
  let sym = ui-symbol("tag")
  if target() == "html" {
    html.ul(class: "tag-cloud", {
      for (tg, cnt) in pairs {
        let el = resolve-bundle-label(label("thyme-tag-" + tag-slug(tg)))
        html.li({
          if el != none { link(el.location(), sym + tg) } else { html.span(sym + tg) }
          html.span(class: "tag-count", "(" + str(cnt) + ")")
        })
      }
    })
  } else {
    let style = paged-style()
    block({
      set text(font: style.mono, size: 0.82em, fill: style.muted)
      pairs.map(((tg, cnt)) => sym + tg + " (" + str(cnt) + ")").join("  ·  ")
    })
  }
}

// `#post(...)` / `#mount(...)` in the homepage markup: the card of an entry in a listed
// collection, nothing for any other page.
#let mounted-card(rec, collections: (:), site-typ-path: none, default-route-fn: none) = {
  let m = resolve-core-mount(rec, site-typ-path: site-typ-path, default-route-fn: default-route-fn)
  let pm = m.meta
  let name = pm.at("collection", default: none)
  let c = if name == none { none } else { collections.at(name, default: none) }
  if c == none or not c.list or pm.at("draft", default: false) or pm.at("unlisted", default: false) {
    return []
  }
  context {
    let el = if target() == "html" { resolve-bundle-label(m.label) }
    // `base-words` skips prose inside context components (sidenotes, proofs, ...).
    // The `<thyme-word-hint>` markers inside the entry's own document add it back,
    // so the card matches the `words` / `reading` rows on its page.
    let hints = if el != none {
      query(selector(<thyme-word-hint>).within(el.location())).fold(0, (acc, h) => acc + h.value)
    } else { 0 }
    entry-card(
      pm,
      dest: if el != none { el.location() },
      path: m.path,
      minutes: estimate-reading-minutes(pm.at("base-words", default: 0) + hints, wpm: ui-wpm(pm)),
    )
  }
}

#let _back(target-label, text) = {
  let docs = if target-label == none { () } else { query(target-label) }
  if docs.len() > 0 { link(docs.first().location(), text) } else { html.a(href: "/", text) }
}

// A page thyme builds itself. `shell` and `args` are the site's.
#let _built-page(path, lbl, title, kind, shell, args, body, head-title: auto, back: none) = [#document(
    path,
    title: title,
    {
      emit-doc-marker(path, lbl)
      context shell(
        ..args,
        title: if head-title == auto { title } else { head-title },
        doc-path: path,
        kind: kind,
        back-content: if back == none { _back(<site>, ui-label("home", lang: args.langs.first())) } else { back() },
        body,
      )
    },
  )#lbl]

/// `pages:`: pages written in the site file. Needs `context`.
#let emit-pages(pages, shell, args, opts) = {
  for pg in pages {
    let slug = pg.slug
    let lbl = label(slug)
    let title = pg.at("title", default: args.site-title)
    let path = pg.at("path", default: join-path(slug, "index.html"))
    let langs = resolve-page-langs(auto, default-lang: args.langs, scan-nodes: (title, pg.body))
    let meta = page-meta-record(
      title: title,
      body: pg.body,
      langs: langs,
      slug: slug,
      author: args.author,
      ..for k in ("description", "created", "modified", "tags", "alternates", "draft", "unlisted") {
        if k in pg { ((k): pg.at(k)) }
      },
    )
    [#document(path, title: title, {
        emit-doc-marker(path, lbl)
        [#metadata(meta)<thyme-page-meta>]
        context shell(
          ..args,
          title: title,
          description: pg.at("description", default: none),
          doc-path: path,
          langs: langs,
          alternates: pg.at("alternates", default: none),
          created: pg.at("created", default: none),
          modified: pg.at("modified", default: none),
          tags: pg.at("tags", default: ()),
          page-class: pg.at("class", default: none),
          back-content: _back(<site>, ui-label("home", lang: langs.first())),
          open-graph: opts.open-graph,
          {
            show: with-html-headings.with(shift: 0, permalinks: opts.heading-permalinks)
            set text(lang: langs.first())
            [#metadata(none)<thyme-body-start>]
            pg.body
            [#metadata(none)<thyme-body-end>]
            if opts.backlinks { backlinks() }
          },
        )
      })#lbl]
  }
}

/// The index page of every collection that wants one. Needs `context`.
#let emit-collection-indexes(collections, shell, args) = {
  for (name, c) in collections {
    if c.index {
      let feeds = if type(c.feed) == dictionary { c.feed } else { (:) }
      _built-page(
        join-path(c.dir, "index.html"),
        label(name),
        c.title,
        "collection",
        shell,
        args
          + if feeds.len() > 0 {
            (
              include-feeds: true,
              rss-path: feeds.at("rss", default: none),
              atom-path: feeds.at("atom", default: none),
              feed-title: c.title,
            )
          } else { (:) },
        {
          html.h1(c.title)
          posts(collection: name)
        },
      )
    }
  }
}

/// `<tags-dir>/index.html` and one archive per tag. Needs `context`.
#let emit-tag-archives(mounts, collections, tags-dir, shell, args) = {
  let names = collections-with(collections, "tags")
  let tags = ()
  for m in mounts {
    let pm = m.meta
    if (
      (names == none or pm.at("collection", default: none) in names)
        and not pm.at("draft", default: false)
        and not pm.at("unlisted", default: false)
    ) {
      tags += pm.at("tags", default: ()).map(str)
    }
  }
  let tags = tags.dedup().sorted()
  if tags.len() == 0 { return }
  let lang = args.langs.first()
  let title = ui-label("tags-title", lang: lang)
  _built-page(join-path(tags-dir, "index.html"), <tags>, [#title], "tags", shell, args, {
    html.h1(title)
    tag-cloud()
  })
  let sym = to-plain-text(ui-symbol("tag"))
  for tg in tags {
    let slug = tag-slug(tg)
    _built-page(
      join-path(tags-dir, slug, "index.html"),
      label("thyme-tag-" + slug),
      sym + tg,
      "tag",
      shell,
      args,
      {
        html.h1(html.code(sym + tg))
        posts(collection: names, tag: tg)
      },
      head-title: raw(sym + tg),
      back: () => _back(<tags>, "/" + tags-dir.trim("/")),
    )
  }
}
