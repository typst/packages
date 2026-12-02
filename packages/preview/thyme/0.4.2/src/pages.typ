// Pages of a bundle: `mount`, `file`, `webpage`, their metadata, the queries over them and
// the backlinks between them.

#import "config.typ": collections-with, config, paged-style, site-config
#import "i18n.typ": assert-complete-translations, resolve-page-langs
#import "labels.typ": ui-date, ui-label, ui-label-all, ui-string, ui-wpm
#import "paths.typ": (
  date-sort-key, doc-page-meta, emit-doc-marker, find-doc-containing, format-date, join-path, parent-dir,
  query-backlinks, rel-href, relative-typ-path, route-html-path, slug-from-path, slug-from-typ-path, slugify,
  unwrap-typ-path, with-html-headings, with-smart-refs,
)
#import "shell.typ": render-core-shell
#import "text.typ": count-words, estimate-reading-minutes
#import "tree.typ": collect-content, find-content, map-containers

// Normalize co-located page assets (`dictionary` or `array`, accepting `path(...)`, `bytes`, or `str`).
#let normalize-assets(assets) = {
  let coerce-data(d) = if type(d) == path { read(d, encoding: none) } else { d }
  if assets == none or assets == () or assets == (:) {
    ()
  } else if type(assets) == dictionary {
    assets
      .pairs()
      .map(((p, d)) => (
        path: str(p).trim("/"),
        data: coerce-data(d),
        label: none,
      ))
  } else if type(assets) == array {
    assets.map(a => if type(a) == array {
      (
        path: str(a.at(0)).trim("/"),
        data: coerce-data(a.at(1)),
        label: if a.len() >= 3 { a.at(2) } else { none },
      )
    } else {
      (
        path: str(a.path).trim("/"),
        data: coerce-data(a.data),
        label: a.at("label", default: none),
      )
    })
  } else {
    panic(
      "`assets` expects a dictionary or an array of `(path, data, label?)` records.",
    )
  }
}

/// Normalize the `image` of a page to `(image:, assets:)`: a `path(...)` becomes a file next
/// to the page, a `str` is a URL, a path from the site root (`/x.png`) or a file next to the
/// page.
/// -> dictionary
#let normalize-image(image) = {
  if image == none { return (image: none, assets: ()) }
  let spec = if type(image) == dictionary { image } else { (src: image) }
  for k in spec.keys() {
    if k not in ("src", "alt", "width", "height") { panic("unknown image key `" + k + "`") }
  }
  let is-path = type(spec.src) == path
  let src = if is-path { unwrap-typ-path(spec.src).split("/").last() } else { str(spec.src) }
  (
    image: (
      src: src,
      alt: spec.at("alt", default: ""),
      width: spec.at("width", default: none),
      height: spec.at("height", default: none),
    ),
    assets: if is-path { ((path: src, data: read(spec.src, encoding: none), label: none),) } else { () },
  )
}

/// The record of the page in a `document`. Needs `context`.
/// -> dictionary | none
#let page-meta(doc) = if doc == none { none } else { doc-page-meta(doc) }

/// Declare a co-located asset emitted next to the page that contains it
/// (`#page-asset("diagram.svg", path("diagram.svg")) <diagram>`).
/// -> content
#let page-asset(
  /// Relative filename inside the page's output directory.
  /// -> str
  out-path,
  /// Capability `path(...)`, raw `bytes`, or UTF-8 `str` payload.
  /// -> path | bytes | str
  data,
) = metadata((
  thyme-page-asset: true,
  path: str(out-path).trim("/"),
  data: if type(data) == path { read(data, encoding: none) } else { data },
))

/// Emit a static file at an exact bundle-root path
/// (`#file("pgp.txt", path("pgp.txt")) <pgp>`).
/// Pass a capability `path(...)` to read the payload, or `bytes` / `str` directly.
/// -> content
#let file(
  /// Bundle output path relative to the web root (e.g. `"age.txt"`, `"cv.pdf"`, `"assets/font.woff2"`).
  /// -> str
  out-path,
  /// Capability `path(...)`, raw `bytes`, or UTF-8 `str` payload.
  /// -> path | bytes | str
  data,
) = metadata((
  thyme-raw-file: true,
  path: str(out-path).trim("/"),
  data: if type(data) == path { read(data, encoding: none) } else { data },
))

// Shared AST extractors built on `src/tree.typ` (single traversal implementation).
#let _is-mount-or-raw(c) = (
  c.func() == metadata
    and type(c.value) == dictionary
    and (
      c.value.at("thyme-mounted", default: false) or c.value.at("thyme-raw-file", default: false)
    )
)

#let extract-page-meta(c) = find-content(c, n => (
  if n.func() == metadata and n.at("label", default: none) == <thyme-page-meta> {
    n.value
  } else {
    none
  }
))

#let extract-page-assets(c) = collect-content(c, n => (
  if n.func() == metadata and type(n.value) == dictionary and n.value.at("thyme-page-asset", default: false) {
    (
      (
        path: n.value.path,
        data: n.value.data,
        label: n.at("label", default: none),
      ),
    )
  } else {
    ()
  }
))

#let extract-first-h1(c) = find-content(
  c,
  n => if n.func() == heading and n.at("depth", default: 1) == 1 {
    n.body
  } else { none },
  descend: n => not _is-mount-or-raw(n) and n.func() != heading,
)

#let extract-mounts(c) = collect-content(
  c,
  n => if n.func() == metadata and type(n.value) == dictionary and n.value.at("thyme-mounted", default: false) {
    ((el: n, val: n.value, lbl: n.at("label", default: none)),)
  } else {
    ()
  },
  descend: n => not _is-mount-or-raw(n),
)

#let extract-raw-files(c) = collect-content(
  c,
  n => if n.func() == metadata and type(n.value) == dictionary and n.value.at("thyme-raw-file", default: false) {
    ((val: n.value, lbl: n.at("label", default: none)),)
  } else {
    ()
  },
  descend: n => not _is-mount-or-raw(n),
)

// Deep container-preserving replacement of `#mount(...)` and `#file(...)` markers inside `site.typ` body.
#let transform-mounts(c, render-fn) = map-containers(c, n => {
  if n.func() == metadata and type(n.value) == dictionary {
    if n.value.at("thyme-mounted", default: false) {
      return render-fn((el: n, val: n.value, lbl: n.at("label", default: none)))
    }
    if n.value.at("thyme-raw-file", default: false) {
      return []
    }
  }
  auto
})

/// The record that a page publishes as `<thyme-page-meta>`.
/// -> dictionary
#let page-meta-record(
  title: none,
  subtitle: none,
  description: none,
  summary: auto,
  created: none,
  modified: none,
  author: none,
  monograph: none,
  tags: (),
  alternates: none,
  collection: "pages",
  langs: ("en",),
  image: none,
  assets: (),
  slug: none,
  wpm: auto,
  draft: false,
  unlisted: false,
  wrapped: true,
  /// `"post"` or `"page"`.
  kind: "page",
  body: none,
) = {
  let img = normalize-image(image)
  (
    title: title,
    subtitle: subtitle,
    description: description,
    summary: if summary == auto { description } else { summary },
    created: created,
    created-str: format-date(created),
    modified: modified,
    modified-str: format-date(modified),
    sort-key: date-sort-key(created),
    author: author,
    monograph: monograph,
    tags: tags,
    alternates: alternates,
    collection: collection,
    langs: langs,
    primary-lang: langs.first(),
    image: img.image,
    assets: {
      let own = normalize-assets(assets) + if wrapped { extract-page-assets(body) } else { () }
      own + img.assets.filter(a => own.all(o => o.path != a.path))
    },
    slug: slug,
    base-words: count-words(body),
    wpm: wpm,
    raw-body: body,
    draft: draft,
    unlisted: unlisted,
    is-wrapped-page: wrapped,
    kind: kind,
  )
}

/// Mount a standalone `.typ` page into a `site` bundle
/// (`#mount(path("contact.typ")) <contact>`).
///
/// Passing `path(...)` lets `thyme` evaluate the page (`include p`), read its verbatim
/// `.typ` source for Tadi Web inspection (`read(p)`), and infer its URL route
/// (`contact/index.html`) — all with native `typst watch` dependency tracking.
/// -> content
#let mount(
  /// Capability `path("...")` to the `.typ` file (or pre-evaluated `include "..."` content).
  /// -> path | content
  target-page,
  /// Explicit slug override (`auto` derives from `<label>` or filename).
  /// -> auto | str
  slug: auto,
  /// Explicit bundle HTML path override (e.g. `"contact/index.html"`).
  /// -> str | none
  route: none,
  /// Collection of the page. `none` keeps the one the page names itself; a function gets that
  /// one and returns another.
  /// -> str | function | none
  collection: none,
  /// Co-located files (`("card.svg": path("card.svg"))`) emitted alongside the page's `index.html`.
  /// -> dictionary | array
  assets: (),
  /// Explicit `.typ` source override when `target-page` was passed via `include` rather than `path(...)`.
  /// -> path | str | none
  src: none,
) = {
  let is-path = type(target-page) == path
  let evaluated = if is-path { include target-page } else { target-page }
  let raw-source = if src != none {
    if type(src) == path { read(src) } else { str(src) }
  } else if is-path {
    read(target-page)
  } else {
    none
  }
  let typ-path = if is-path { unwrap-typ-path(target-page) } else { none }
  let detected = extract-page-meta(evaluated)
  let fallback-title = {
    let h1 = extract-first-h1(evaluated)
    if h1 != none { h1 } else { [Untitled] }
  }
  let meta = if detected != none {
    detected
  } else {
    let record = page-meta-record(title: fallback-title, body: evaluated, wrapped: false, collection: none)
    // A bare file declares no language of its own.
    let _ = record.remove("langs")
    let _ = record.remove("primary-lang")
    record
  }
  let extra-assets = normalize-assets(assets)
  let merged-meta = (
    ..meta,
    collection: {
      let own = meta.at("collection", default: none)
      if collection == none { own } else if type(collection) == function { collection(own) } else { collection }
    },
    assets: meta.at("assets", default: ()) + extra-assets,
  )

  metadata((
    thyme-mounted: true,
    slug: if slug != auto { slug } else if merged-meta.slug != none {
      merged-meta.slug
    } else { slug-from-typ-path(typ-path) },
    path: route,
    typ-path: typ-path,
    raw-source: raw-source,
    meta: merged-meta,
    body: evaluated,
  ))
}

/// Query public (non-draft, unlisted-excluded) pages and posts across the active
/// bundle, newest first. Filter by `collection`, `tag`, or `lang`.
/// Call inside `context`.
/// -> array
#let query-pages(
  /// Optional collection or collections (e.g. `"posts"`).
  /// -> str | array | none
  collection: none,
  /// Optional tag filter.
  /// -> str | none
  tag: none,
  /// Optional primary language filter (e.g. `"en"`, `"de"`).
  /// -> str | none
  lang: none,
  /// Include unlisted pages when `true`.
  /// -> bool
  include-unlisted: false,
) = {
  let docs = query(document)
  let entries = ()
  for d in docs {
    if d.path != none and d.path.ends-with(".html") and str(d.path).trim("/") != "404.html" {
      let metas = query(selector(<thyme-page-meta>).within(d.location()))
      if metas.len() > 0 {
        let m = metas.first().value
        let allow = (
          not m.at("draft", default: false)
            and (include-unlisted or not m.at("unlisted", default: false))
            and (
              collection == none
                or m.at("collection", default: none) == collection
                or (type(collection) == array and m.at("collection", default: none) in collection)
            )
            and (tag == none or tag in m.at("tags", default: ()))
            and (lang == none or m.at("primary-lang", default: "en") == lang)
        )
        if allow {
          let derived-slug = if m.slug != none { m.slug } else {
            slug-from-path(d.path)
          }
          let hint-words = query(
            selector(<thyme-word-hint>).within(d.location()),
          ).fold(0, (acc, h) => acc + h.value)
          let total-words = m.base-words + hint-words
          entries.push((
            ..m,
            slug: derived-slug,
            words: total-words,
            minutes: estimate-reading-minutes(total-words, wpm: ui-wpm(m)),
            doc-loc: d.location(),
            doc-path: d.path,
            html-path: d.path,
          ))
        }
      }
    }
  }
  entries.sorted(key: p => p.sort-key).rev()
}

/// Render a compile-time "Referenced by" list for the enclosing page or post.
/// `target: auto` infers the current page's slug. Emits nothing when no public
/// page links here. Call inside `context`.
/// -> content
#let backlinks(
  /// Optional explicit target slug (`auto` infers from the enclosing bundle document).
  /// -> auto | str
  target: auto,
  /// Heading label rendered above the backlinks list (`auto`: the `backlinks` label).
  /// -> auto | content | str
  title: auto,
) = context {
  let enc-doc = find-doc-containing(here())
  let doc-path = if enc-doc != none { enc-doc.path } else { none }
  let doc-metas = if enc-doc != none {
    query(selector(<thyme-page-meta>).within(enc-doc.location()))
  } else {
    query(selector(<thyme-page-meta>).before(here()))
  }
  let resolved-slug = if target != auto {
    str(target)
  } else if (
    doc-metas.len() > 0 and doc-metas.first().value.at("slug", default: none) != none
  ) {
    doc-metas.first().value.slug
  } else if doc-path != none {
    slug-from-path(doc-path)
  } else {
    none
  }
  if resolved-slug == none {
    return []
  }
  let refs = query-backlinks(resolved-slug, exclude-doc-path: doc-path)
  if refs.len() == 0 {
    return []
  }
  let title = if title == auto {
    ui-label-all("backlinks", if doc-metas.len() > 0 { doc-metas.first().value.at("langs", default: ()) } else { () })
  } else { title }
  if std.target() == "html" {
    html.footer(class: "blog-backlinks", {
      html.div(class: "blog-backlinks-title", title)
      html.ul(class: "blog-backlinks-list", {
        for r in refs {
          html.li({
            link(r.doc-loc, r.title)
            if r.at("created-str", default: none) != none {
              html.span(class: "when", {
                " · "
                html.elem(
                  "time",
                  attrs: (datetime: r.created-str),
                  ui-date(r.at("created", default: none), r.created-str),
                )
              })
            }
          })
        }
      })
    })
  } else {
    v(1em)
    line(length: 100%, stroke: 0.5pt + luma(80%))
    block(above: 0.5em, {
      strong(title)
      for r in refs {
        par(link(r.doc-loc, r.title))
      }
    })
  }
}

// Lookup the co-emitted `.typ` source path for `doc-path` from `<thyme-source-map>` inside `context`.
#let lookup-source-href(doc-path) = {
  if doc-path == none {
    return none
  }
  let clean-doc = str(doc-path).trim("/")
  let maps = query(<thyme-source-map>)
  if maps.len() == 0 {
    return none
  }
  let src-map = maps.first().value
  if clean-doc in src-map {
    rel-href(clean-doc, src-map.at(clean-doc))
  } else {
    none
  }
}

// Query `<thyme-tr-meta>` language codes inside a specific bundle `document` element
// (or across the document in standalone single-file mode).
#let query-doc-tr-codes(doc-el) = {
  let metas = if doc-el != none {
    query(selector(<thyme-tr-meta>).within(doc-el.location()))
  } else if query(document).len() == 0 {
    query(<thyme-tr-meta>)
  } else {
    ()
  }
  metas.fold((), (acc, m) => acc + m.value.entries.keys())
}

/// Links to the older and the newer entry of the same collection. Emits nothing outside a
/// bundle or when there is neither.
/// -> content
#let post-nav(
  /// Label above the older entry (`auto`: the `older` label).
  /// -> auto | content | str
  older-label: auto,
  /// Label above the newer entry (`auto`: the `newer` label).
  /// -> auto | content | str
  newer-label: auto,
) = context {
  let doc = find-doc-containing(here())
  if doc == none or doc.path == none { return [] }
  let own = page-meta(doc)
  if own == none { return [] }
  let names = collections-with(config("collections", default: (:)), "nav")
  if names != none and own.at("collection", default: none) not in names { return [] }
  let all = query-pages(collection: own.at("collection", default: none))
  let idx = all.position(p => p.html-path == doc.path)
  if idx == none { return [] }
  // `all` is sorted newest-first: `idx - 1` is newer, `idx + 1` is older
  let newer = if idx > 0 { all.at(idx - 1) }
  let older = all.at(idx + 1, default: none)
  if older == none and newer == none { return [] }
  let langs = own.at("langs", default: ())
  let older-label = if older-label == auto { ui-label-all("older", langs) } else { older-label }
  let newer-label = if newer-label == auto { ui-label-all("newer", langs) } else { newer-label }

  if target() == "html" {
    let item(cls, lbl, p) = html.div(class: ("post-nav-item", cls), {
      html.span(class: "post-nav-label", lbl)
      link(p.doc-loc, p.title)
    })
    html.elem("nav", attrs: (class: "blog-post-nav", "aria-label": ui-string("aria-post-nav")), {
      if older != none { item("post-nav-prev", older-label, older) }
      if newer != none { item("post-nav-next", newer-label, newer) }
    })
  } else {
    v(1em)
    line(length: 100%, stroke: 0.5pt + paged-style().rule)
    grid(
      columns: (1fr, 1fr),
      align: (left, right),
      if older != none { link(older.doc-loc, older-label + [ ] + older.title) },
      if newer != none { link(newer.doc-loc, newer.title + [ ] + newer-label) },
    )
  }
}

/// Render one standalone HTML page (`#show: webpage.with(title: ..., ...)`).
///
/// Records the page metadata (`title`, `description`, `created`, `modified`, `lang`,
/// `tags`, `collection`) that `query-pages()` and the feeds read, without imposing a
/// stylesheet. Inside a `site` bundle it inherits the site's stylesheets and top bar.
/// -> content
#let webpage(
  /// Page title (`auto` infers from the first `= ...` heading in `body`).
  /// -> auto | content | str
  title: auto,
  /// Short page description for `<meta name="description">`, feeds, and listings.
  /// -> content | str | none
  description: none,
  /// Creation date (`YYYY-MM-DD`).
  /// -> datetime | str | none
  created: none,
  /// Last-modified date (`YYYY-MM-DD`); drives `<lastmod>` in `sitemap.xml` and `<updated>` in Atom.
  /// -> datetime | str | none
  modified: none,
  /// Page language (`auto` inherits from `site` and auto-detects `#tr(...)` blocks; `"de"`, or `("en", "de")`).
  /// -> auto | str | array
  lang: auto,
  /// Optional `hreflang` alternate URLs (`(de: "de/contact/index.html")`).
  /// -> dictionary | array | none
  alternates: none,
  /// Author override (inherits from `site` when `none`).
  /// -> content | str | none
  author: none,
  /// Tag strings for filtering and syndication categories.
  /// -> array
  tags: (),
  /// Optional collection group (e.g. `"pages"`, `"posts"`, `"projects"`).
  /// -> str | none
  collection: "pages",
  /// Image of the page, for `og:image` and entry cards: `path(...)`, a URL, or
  /// `(src:, alt:, width:, height:)`.
  /// -> path | str | dictionary | none
  image: none,
  /// Co-located files (`("diagram.svg": path("diagram.svg"))`) emitted alongside the page.
  /// -> dictionary | array
  assets: (),
  /// Explicit URL slug override.
  /// -> auto | str
  slug: auto,
  /// Backlink label at the top of the page (`auto`: the `home` label, `none` omits it).
  /// -> auto | content | str | none
  home-text: auto,
  /// Wrap `body` inside `<main>` (`false` lets `body` emit top-level `<header>`/`<main>`/`<footer>` directly).
  /// -> bool
  wrap-main: true,
  /// Class of `<body>` on this page.
  /// -> str | none
  class: none,
  /// Append `§` hover permalinks on section headings (`h2`–`h6`).
  /// -> auto | bool
  heading-permalinks: auto,
  /// Render compile-time backlinks footer at the bottom of the page (`auto` inherits from `site`).
  /// -> auto | bool
  show-backlinks: auto,
  /// Links to the older and the newer entry of the page's collection (`auto` inherits from `site`).
  /// -> auto | bool
  show-post-nav: auto,
  /// Structured data: `auto` inherits from `site`, `true`, `false` or a function
  /// `(page, default) => dictionary`.
  /// -> auto | bool | function
  json-ld: auto,
  /// Emit OpenGraph `<meta property="og:*">` tags (`auto` inherits from `site`).
  /// -> auto | bool
  open-graph: auto,
  /// Additional `<head>` elements (e.g. custom `<meta>` or `<link>` tags).
  /// -> content | none
  head: none,
  /// Exclude page from `query-pages()`, `sitemap.xml`, and feeds when `true`.
  /// -> bool
  draft: false,
  /// Emit the HTML page at its URL, but omit it from `query-pages()`, `sitemap.xml`, and feeds.
  /// -> bool
  unlisted: false,
  /// Page body markup.
  /// -> content
  body,
) = {
  let h1 = extract-first-h1(body)
  let resolved-title = if title != auto {
    title
  } else if h1 != none {
    h1
  } else {
    [Untitled]
  }
  let page-langs = resolve-page-langs(lang, scan-nodes: (
    resolved-title,
    description,
    body,
  ))
  // A page that declares several languages must translate every block, or the switcher
  // offers a language that renders as a gap.
  assert-complete-translations((resolved-title, description, body), page-langs)
  let primary-lang = page-langs.first()

  let meta-payload = page-meta-record(
    title: resolved-title,
    description: description,
    created: created,
    modified: modified,
    author: author,
    tags: tags,
    alternates: alternates,
    collection: collection,
    langs: page-langs,
    image: image,
    assets: assets,
    slug: if slug == auto { none } else { slug },
    draft: draft,
    unlisted: unlisted,
    body: body,
  )

  [#metadata(meta-payload)<thyme-page-meta>]

  context {
    let found = query(<site-config>)
    let site-config = if found.len() > 0 { found.first().value } else { none }
    let enc-doc = find-doc-containing(here())
    let doc-path = if enc-doc != none { enc-doc.path } else { none }
    let eff-langs = resolve-page-langs(
      lang,
      default-lang: if site-config != none { site-config.lang } else { "en" },
      scan-nodes: (resolved-title, description, body),
      queried-codes: query-doc-tr-codes(enc-doc),
    )
    let eff-permalinks = if heading-permalinks != auto {
      heading-permalinks == true
    } else if site-config != none {
      site-config.at("heading-permalinks", default: false)
    } else {
      false
    }
    let eff-backlinks = if show-backlinks != auto {
      show-backlinks == true
    } else if site-config != none {
      site-config.at("backlinks", default: false)
    } else {
      false
    }
    let eff-nav = if show-post-nav != auto { show-post-nav } else { config("post-nav", default: false) }
    let eff-og = if open-graph != auto {
      open-graph == true
    } else if site-config != none {
      site-config.at("open-graph", default: false)
    } else {
      false
    }

    if target() == "html" {
      let home-docs = query(<site>)
      let home-text = if home-text == auto { ui-label("home", lang: eff-langs.first()) } else { home-text }
      let back-node = if home-text != none {
        if home-docs.len() > 0 {
          link(home-docs.first().location(), home-text)
        } else {
          html.a(href: "/", home-text)
        }
      } else {
        none
      }
      let src-label = if site-config != none { site-config.source-label } else {
        none
      }
      let src-href = if src-label != none {
        lookup-source-href(doc-path)
      } else { none }
      let sheet-paths = if site-config != none {
        site-config.at("stylesheet-paths", default: ())
      } else { () }
      let shell = if site-config == none { auto } else { site-config.at("shell", default: auto) }
      let shell = if shell == auto { render-core-shell } else { shell }

      shell(
        title: resolved-title,
        site-title: if site-config != none { site-config.title } else { none },
        description: description,
        author: if author != none { author } else if site-config != none {
          site-config.author
        } else { none },
        site-url: if site-config != none { site-config.url } else { none },
        doc-path: doc-path,
        langs: eff-langs,
        alternates: alternates,
        stylesheet-paths: sheet-paths,
        favicon-href: if site-config != none {
          site-config.at("favicon-href", default: none)
        } else { none },
        favicon-type: if site-config != none {
          site-config.at("favicon-type", default: none)
        } else { none },
        source-href: src-href,
        source-label: src-label,
        back-content: back-node,
        created: created,
        modified: modified,
        tags: tags,
        open-graph: eff-og,
        wrap-main: wrap-main,
        extra-head: head,
        image: meta-payload.image,
        json-ld: json-ld,
        page-class: class,
        {
          show: with-html-headings.with(shift: 0, permalinks: eff-permalinks)
          set text(lang: eff-langs.first())
          [#metadata(none)<thyme-body-start>]
          body
          [#metadata(none)<thyme-body-end>]
          if eff-backlinks {
            backlinks()
          }
          if eff-nav { post-nav() }
        },
      )
    } else {
      set text(lang: eff-langs.first())
      show: with-smart-refs
      [#metadata(none)<thyme-body-start>]
      body
      [#metadata(none)<thyme-body-end>]
      if eff-backlinks {
        backlinks()
      }
    }
  }
}

// Normalize a `#mount(...)` record into its concrete bundle path, slug, label, and source mapping.
#let resolve-core-mount(rec, site-typ-path: none, default-route-fn: none) = {
  let v = rec.val
  let lbl = rec.lbl
  let rel-typ = relative-typ-path(v.typ-path, site-path: site-typ-path)
  let slug = if v.slug != none {
    v.slug
  } else if lbl != none {
    str(lbl)
  } else if rel-typ != none {
    slug-from-typ-path(rel-typ)
  } else {
    slugify(v.meta.title)
  }
  let doc-lbl = if lbl != none { lbl } else { label(slug) }
  let html-path = if v.path != none {
    route-html-path(v.path)
  } else if default-route-fn != none {
    default-route-fn(slug, rel-typ, v.meta)
  } else if rel-typ != none {
    route-html-path(rel-typ)
  } else {
    join-path(slug, "index.html")
  }
  (
    slug: slug,
    label: doc-lbl,
    path: html-path,
    dir: parent-dir(html-path),
    raw-source: v.raw-source,
    assets: v.meta.at("assets", default: ()),
    title: v.meta.title,
    is-wrapped: v.meta.at("is-wrapped-page", default: true),
    meta: v.meta,
    body: v.body,
    orig: v,
  )
}

// Emit a single bundle asset (with optional `<label>`).
#let emit-bundle-asset(out-path, data, lbl: none) = {
  let payload = if type(data) == bytes { data } else { bytes(str(data)) }
  if lbl != none {
    [#asset(out-path, payload)#lbl]
  } else {
    asset(out-path, payload)
  }
}

