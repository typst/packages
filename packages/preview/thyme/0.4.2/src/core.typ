// The site bundler (`site`): every page, feed, sitemap, stylesheet and asset of a bundle.
// It brings no design; a preset (`preset.typ`) does.

#import "config.typ": (
  check-keys, collections-with, entry-defaults, normalize-collections, site-config, slot-names, use-slot,
)
#import "i18n.typ": assert-complete-translations, resolve-page-langs
#import "labels.typ": check-labels, check-symbols, ui-label
#import "listing.typ": emit-collection-indexes, emit-pages, emit-tag-archives, mounted-card
#import "pages.typ": (
  backlinks, emit-bundle-asset, extract-first-h1, extract-mounts, extract-raw-files, file, mount, normalize-image,
  page-asset, query-doc-tr-codes, query-pages, resolve-core-mount, transform-mounts, webpage,
)
#import "paths.typ": (
  canonical-page-url, emit-doc-marker, join-path, rel-href, rel-root, relative-typ-path, route-html-path,
  source-path-for, unwrap-typ-path, with-html-headings, with-smart-refs,
)
#import "preset.typ": preset as make-preset
#import "seo.typ": atom-xml, rss-xml, sitemap-xml
#import "shell.typ": render-core-shell, render-site-nav, render-top-bar, with-html-math
#import "text.typ": short-hash

// Run `f` on a file option: `path(...)`, `(path:, data:, ..)` or, where allowed, a URL.
#let _file-of(spec, fallback, site-typ-path) = {
  if type(spec) == path {
    let rel = relative-typ-path(unwrap-typ-path(spec), site-path: site-typ-path)
    (path: if rel != none { rel } else { fallback }, data: read(spec, encoding: none))
  } else if type(spec) == dictionary and "path" in spec and "data" in spec {
    (
      path: str(spec.path).trim("/"),
      data: if type(spec.data) == path { read(spec.data, encoding: none) } else { spec.data },
    )
  } else {
    panic("expected `path(...)` or `(path: ..., data: ...)`, got " + repr(spec))
  }
}

/// Generic, unopinionated static site bundler (`#show: site.with(...)`).
///
/// Compile a pure-Typst project into a static site bundle: `index.html`, mounted
/// subpages, your own stylesheets, static files, `404.html`, `sitemap.xml`,
/// optional RSS/Atom feeds, and Tadi Web `.typ` source files. `robots.txt` and
/// `llms.txt` are copied from your files only when you pass `robots`/`llms`.
///
/// Ships no JavaScript, and no CSS beyond the top bar (`topbar-css`) and the language
/// switcher (`i18n-css`), so the site looks like what you pass in `stylesheets`. A design is
/// a `preset`; for the monochrome blog, use `blog.site` from the `blog` module.
/// -> content
#let site(
  /// Site title (`auto` infers from the first `= ...` heading in `body`, or pass any `str` / rich `content`).
  /// -> auto | content | str
  title: auto,
  /// Short site description for `<meta name="description">` and feed subtitles.
  /// -> content | str | none
  description: none,
  /// Canonical site origin URL (without trailing slash) for canonical links, `sitemap.xml`, and feeds.
  /// -> str
  url: "https://example.com",
  /// Default site author.
  /// -> content | str | none
  author: none,
  /// Default site language (`"en"` or `("en", "de")`).
  /// -> str | array
  lang: "en",
  /// Optional `hreflang` alternate URLs for the site root (`(de: "/de/")`).
  /// -> dictionary | array | none
  alternates: none,
  /// Stylesheets to emit and link (`path("styles.css")` or `(path: "styles.css", data: ..., href?: ..., label?: ...)`).
  /// -> array
  stylesheets: (),
  /// Optional site favicon (`path("assets/favicon.svg")` or `(path: "favicon.svg", data: ...)`).
  /// -> path | dictionary | none
  favicon: none,
  /// Additional static files `(path: "robots.txt", data: ..., label: none)` copied into the bundle root.
  /// -> array
  assets: (),
  /// Capability `path("site.typ")` (or `str`) of the root entrypoint so Tadi Web source view can emit `/site.typ`.
  /// -> path | str | none
  src: none,
  /// Co-emit sibling `.typ` plaintext source files (`/site.typ`, `/<route>.typ`) and render a top-right link (`true` uses `".typ"`, `false` disables, or pass custom label `str`).
  /// -> bool | str
  expose-source: true,
  /// Emit `404.html` (`true` emits a minimal root-relative 404 page, or pass custom `content`).
  /// -> bool | content
  not-found-page: true,
  /// Output path for the XML sitemap (`"sitemap.xml"`), or `none` to disable sitemap generation.
  /// -> str | none
  sitemap-path: "sitemap.xml",
  /// `robots.txt`. `path(...)` copies your file into the bundle root; `none` emits no file.
  /// -> path | none
  robots: none,
  /// `llms.txt`, a curated Markdown index for language models (`https://llmstxt.org`).
  /// `path(...)` copies your file into the bundle root; `none` emits no file.
  /// -> path | none
  llms: none,
  /// Output path for the RSS 2.0 feed (e.g. `"rss.xml"`), or `none` to omit RSS on non-blog sites.
  /// -> str | none
  rss-path: none,
  /// Output path for the Atom 1.0 feed (e.g. `"atom.xml"`), or `none` to omit Atom on non-blog sites.
  /// -> str | none
  atom-path: none,
  /// Feed payload mode (`"summary"` for compact descriptions or `"full"` for full semantic HTML).
  /// -> str
  feed-content: "summary",
  /// Optional RFC 4151 feed `<id>` minting date (`auto` derives from earliest post).
  /// -> auto | datetime
  feed-epoch: auto,
  /// Append `§` hover permalinks on section headings (`h2`–`h6`) across pages.
  /// -> bool
  heading-permalinks: false,
  /// Render compile-time backlinks footers across pages/posts by default.
  /// -> bool
  backlinks: false,
  /// Emit OpenGraph `<meta property="og:*">` tags across pages/posts by default.
  /// -> bool
  open-graph: false,
  /// Emit Google Scholar Highwire `<meta name="citation_*">` tags on articles by default.
  /// -> bool
  scholar-meta: false,
  /// Wrap the root `index.html` body inside `<main>` (`false` lets `body` emit `<header>`/`<main>`/`<footer>` directly, like `apex`).
  /// -> bool
  wrap-main: true,
  /// Additional `<head>` elements for every page: content, or a function that gets the page
  /// (`kind`, `title`, `path`, `url`, `lang`, `description`, `author`, `created`,
  /// `modified`, `tags`) and returns content.
  /// -> content | function | none
  head: none,
  /// The words thyme writes itself, for every language (`(author: "By")`) or for one
  /// (`(de: (author: "Von"))`). Keys: `default-labels` in `src/labels.typ`.
  /// -> dictionary
  labels: (:),
  /// Symbols: `permalink`, `note`, `tag`, `title-separator`, `attribution`, `language-separator`.
  /// -> dictionary
  symbols: (:),
  /// How dates read: `auto` (ISO), a `datetime.display` pattern, one per language
  /// (`(de: "[day].[month].[year]")`) or a function `(date, lang) => content`.
  /// -> auto | str | dictionary | function
  date-format: auto,
  /// Reading speed in words per minute.
  /// -> int
  wpm: 200,
  /// Add `?v=<hash>` to the links of `stylesheets`, so a changed file is never read from cache.
  /// -> bool
  cache-hash: true,
  /// The few rules for the top bar and the heading permalinks, the only CSS the core has.
  /// They sit in `@layer thyme`, so any rule of yours wins; `false` drops them.
  /// -> bool
  topbar-css: true,
  /// CSS of the language switcher, on pages in several languages. Without it the site has to
  /// hide the languages that are not chosen.
  /// -> bool
  i18n-css: true,
  /// A design, as `preset(...)` describes it.
  /// -> dictionary | none
  preset: none,
  /// Groups of pages. Each has a name and `title`, `dir` (or `route`), `list`, `feed`, `tags`,
  /// `nav` and `index`:
  /// `(notes: (dir: "notes", index: true, feed: (atom: "notes/atom.xml")))`. A page names its
  /// collection, or `mount(collection: ...)` does.
  ///
  /// - `list`: a mounted page shows as an entry card on the homepage.
  /// - `feed`: `true` is the main feed, `false` none, `(rss:, atom:)` its own.
  /// - `tags`: its tags are in the tag archives. `nav`: older and newer links. `index`: an
  ///   index page at `<dir>/`, labelled with the name.
  /// -> dictionary
  collections: (:),
  /// Site navigation in the top bar, in place of the back link: site-root paths shown as
  /// their own labels (`("/", "/posts/", "/tags/")`) or `(href: ..., label: ...)`
  /// dictionaries. The current section is marked `aria-current="page"`.
  /// -> array | none
  nav: none,
  /// A footer at the end of every page, in `<footer class="site-footer">`. Use absolute or
  /// `<label>` links: the pages sit at different depths.
  /// -> content | none
  footer: none,
  /// Additional HTML pages `(slug: "about", title: [About], body: [...])`.
  /// -> array
  pages: (),
  /// Emit an archive page per tag and link the tags.
  /// -> bool
  tag-pages: false,
  /// Output directory of the tag archives.
  /// -> str
  tags-dir: "tags",
  /// Older and newer links at the end of the entries of a collection.
  /// -> bool
  post-nav: false,
  /// Entry cards: `level` (heading level, `none` for no heading), `date`, `date-format`,
  /// `reading`, `summary`, `tags`, `image`.
  /// -> dictionary
  entries: (:),
  /// Replacements for parts of a page: `top-bar`, `article-header`, `entry-card`, `footer`,
  /// `not-found`. Each is `(data, default) => content`; `default(data)` renders what it replaces.
  /// -> dictionary
  slots: (:),
  /// Scripts for every page: `path("x.js")`, a URL, or `(path:, data:, type:, defer:, async:)`.
  /// -> array
  scripts: (),
  /// Class of `<body>` on every page, or a function of the page. `<body data-page>` always
  /// has the kind of the page.
  /// -> str | function | none
  class: none,
  /// Image for pages without their own (`og:image`): `path(...)`, a URL, or `(src:, alt:)`.
  /// -> path | str | dictionary | none
  image: none,
  /// Twitter card: `(card:, site:, creator:)`; `(:)` is enough.
  /// -> dictionary | none
  twitter: none,
  /// Structured data (schema.org) on every page: `true`, or `(page, default) => dictionary`.
  /// -> bool | function
  json-ld: false,
  /// `<meta name="theme-color">`: a colour, or `(light:, dark:)` (`auto`: the preset's).
  /// -> auto | color | str | dictionary | none
  theme-color: auto,
  /// Root homepage markup and `#mount(path(...))` / `#file(...)` declarations.
  /// -> content
  body,
) = {
  check-labels(labels)
  check-symbols(symbols)
  check-keys("slot", slots, slot-names)
  check-keys("entries option", entries, entry-defaults.keys())
  let design = if preset == none { make-preset(topbar-css: true) } else { preset }
  if type(design) != dictionary or "thyme-preset" not in design {
    panic("`preset` takes what `preset(...)` returns")
  }
  let shell = if design.shell == auto { render-core-shell } else { design.shell }
  let collections = {
    let merged = design.collections
    for (name, c) in collections {
      let base = merged.at(name, default: (:))
      merged.insert(name, if c == none { none } else { base + c })
    }
    normalize-collections(merged)
  }
  let default-route = (slug, rel-typ, meta) => {
    let name = meta.at("collection", default: none)
    let c = if name == none { none } else { collections.at(name, default: none) }
    if c != none and c.route != none {
      route-html-path((c.route)(slug, meta))
    } else if c != none {
      join-path(c.dir, slug, "index.html")
    } else if rel-typ != none {
      route-html-path(rel-typ)
    } else {
      join-path(slug, "index.html")
    }
  }

  let h1 = extract-first-h1(body)
  let resolved-title = if title != auto {
    title
  } else if h1 != none {
    h1
  } else {
    design.title
  }
  let emit-auto-h1 = (
    h1 == none and wrap-main and resolved-title != none and (title != auto or preset != none)
  )
  let home-langs = resolve-page-langs(lang, default-lang: lang, scan-nodes: (
    resolved-title,
    description,
    body,
  ))
  let source-label = if expose-source == false or expose-source == none {
    none
  } else if expose-source == true {
    ".typ"
  } else {
    str(expose-source)
  }
  let site-typ-path = if type(src) == path { unwrap-typ-path(src) } else {
    none
  }
  let root-raw-source = if source-label != none and src != none {
    if type(src) == path { read(src) } else { str(src) }
  } else {
    none
  }

  // Stylesheets and scripts as `(path, data, href, label)`.
  let versioned(out-p, data) = if cache-hash { out-p + "?v=" + short-hash(data) } else { out-p }
  let norm-sheets = (design.stylesheets + stylesheets).map(s => {
    let f = _file-of(s, "styles.css", site-typ-path)
    let own = if type(s) == dictionary { s } else { (:) }
    (
      ..f,
      href: if "href" in own { str(own.href).trim("/") } else { versioned(f.path, f.data) },
      label: own.at("label", default: none),
    )
  })
  let sheet-hrefs = norm-sheets.map(s => s.href)
  let norm-scripts = scripts.map(s => {
    let own = if type(s) == dictionary { s } else { (:) }
    check-keys("script option", own, ("path", "data", "src", "type", "defer", "async"))
    let external = if type(s) == str { s } else { own.at("src", default: none) }
    let f = if external == none { _file-of(s, "script.js", site-typ-path) }
    let is-async = own.at("async", default: false)
    (
      file: f,
      src: if f == none { external } else { versioned(f.path, f.data) },
      type: own.at("type", default: none),
      // A module is deferred anyway.
      defer: own.at("defer", default: not is-async and own.at("type", default: none) != "module"),
      async: is-async,
    )
  })
  let site-image = {
    let n = normalize-image(image)
    if type(image) == path {
      // Keep the path below the site root, like `favicon`.
      let f = _file-of(image, n.image.src, site-typ-path)
      n.image.src = f.path
      n.assets = (f,)
    } else if type(image) == dictionary and type(image.src) == path {
      let f = _file-of(image.src, n.image.src, site-typ-path)
      n.image.src = f.path
      n.assets = (f,)
    }
    n
  }

  // Normalize optional favicon
  let norm-fav = if favicon == none {
    none
  } else if type(favicon) == path {
    let rel = relative-typ-path(
      unwrap-typ-path(favicon),
      site-path: site-typ-path,
    )
    let out-p = if rel != none { rel } else { "favicon.svg" }
    (
      path: out-p,
      data: read(favicon, encoding: none),
      mime: if out-p.ends-with(".svg") { "image/svg+xml" } else { none },
    )
  } else if type(favicon) == dictionary {
    let out-p = str(favicon.path).trim("/")
    (
      path: out-p,
      data: if type(favicon.data) == path {
        read(favicon.data, encoding: none)
      } else { favicon.data },
      mime: favicon.at("type", default: if out-p.ends-with(".svg") {
        "image/svg+xml"
      } else { none }),
    )
  } else {
    none
  }

  let site-config = (
    title: resolved-title,
    description: description,
    url: url,
    author: author,
    lang: lang,
    stylesheet-paths: sheet-hrefs,
    favicon-href: if norm-fav != none { norm-fav.path } else { none },
    favicon-type: if norm-fav != none { norm-fav.mime } else { none },
    source-label: source-label,
    rss-path: rss-path,
    atom-path: atom-path,
    sitemap-path: sitemap-path,
    heading-permalinks: heading-permalinks,
    backlinks: backlinks,
    open-graph: open-graph,
    scholar-meta: scholar-meta,
    head: head,
    labels: labels,
    symbols: symbols,
    date-format: date-format,
    wpm: wpm,
    topbar-css: topbar-css and design.topbar-css,
    i18n-css: i18n-css,
    shell: shell,
    collections: collections,
    nav: nav,
    footer: footer,
    tag-pages: tag-pages,
    tags-dir: tags-dir,
    post-nav: post-nav,
    entries: entries,
    slots: slots,
    preset-slots: design.slots,
    scripts: norm-scripts.map(s => (src: s.src, type: s.type, defer: s.defer, async: s.async)),
    class: class,
    image: site-image.image,
    twitter: twitter,
    json-ld: json-ld,
    theme-color: if theme-color == auto { design.theme-color } else { theme-color },
    font-preloads: design.font-preloads,
    paged-style: design.paged-style,
    // A preset's own keys, for its own functions.
    ..design.config,
  )
  [#metadata(site-config)<site-config>]

  let body-mounts = extract-mounts(body)
  let body-raw-files = extract-raw-files(body)
  let clean-home-body = transform-mounts(body, rec => mounted-card(
    rec,
    collections: collections,
    site-typ-path: site-typ-path,
    default-route-fn: default-route,
  ))

  context {
    let pre-mount-els = query(selector(metadata).before(here())).filter(el => (
      type(el.value) == dictionary and el.value.at("thyme-mounted", default: false)
    ))
    let pre-raw-els = query(selector(metadata).before(here())).filter(el => (
      type(el.value) == dictionary and el.value.at("thyme-raw-file", default: false)
    ))
    let all-mounts = (
      pre-mount-els.map(el => (
        el: el,
        val: el.value,
        lbl: el.at("label", default: none),
      ))
        + body-mounts
    ).map(rec => resolve-core-mount(
      rec,
      site-typ-path: site-typ-path,
      default-route-fn: default-route,
    ))
    for m in all-mounts {
      let name = m.meta.at("collection", default: none)
      // Without this, a misspelled name drops the post from every list and feed.
      if m.meta.at("kind", default: "page") == "post" and collections.len() > 0 and name not in collections {
        panic(
          "the post `"
            + m.slug
            + "` is in the collection `"
            + str(name)
            + "`, which the site does not have; it has "
            + collections.keys().join(", "),
        )
      }
      if str(m.label) in collections and collections.at(str(m.label)).index {
        panic(
          "the label <" + str(m.label) + "> is that of the index of the collection; give the page another one",
        )
      }
    }
    let all-raw-files = (
      pre-raw-els.map(el => (val: el.value, lbl: el.at("label", default: none))) + body-raw-files
    )

    // Build `<thyme-source-map>` mapping `doc-path -> sibling .typ asset path`
    let src-map = (:)
    if source-label != none {
      if root-raw-source != none {
        src-map.insert("index.html", source-path-for("index.html"))
      }
      for m in all-mounts {
        if m.raw-source != none {
          src-map.insert(m.path, source-path-for(m.path))
        }
      }
    }
    [#metadata(src-map)<thyme-source-map>]

    // `document()` and bundle assets only exist in the `bundle` target. In `html` mode
    // (single-page preview, `typst compile --format html`) fall back to rendering the
    // home page inline so the site still previews instead of disappearing.
    //
    // The inline shell builds `html.*` elements, so it must run only when the target is
    // `html`. `paged` is not `html`: `png`, `svg` and `pdf` output falls through to the
    // paged preview below, which needs no `html` module. Some embedders (notably the
    // Typst Universe package checker) compile with the HTML feature disabled, so an
    // `html.*` call in paged mode fails with `unknown variable: html`.
    let single-page = target() == "html"
    let home-src-href = if root-raw-source != none { "site.typ" } else { none }

    // What every page passes to the shell.
    let page-args = (
      site-title: resolved-title,
      author: author,
      site-url: url,
      langs: (home-langs.first(),),
      stylesheet-paths: sheet-hrefs,
      favicon-href: if norm-fav != none { norm-fav.path } else { none },
      favicon-type: if norm-fav != none { norm-fav.mime } else { none },
    )

    let home-doc-content = {
      emit-doc-marker("index.html", <site>)
      context {
        let site-docs = query(<site>)
        let home-doc = if site-docs.len() > 0 { site-docs.first() } else {
          none
        }
        let eff-home-langs = resolve-page-langs(
          lang,
          default-lang: lang,
          scan-nodes: (resolved-title, description, body),
          queried-codes: query-doc-tr-codes(home-doc),
        )
        assert-complete-translations(
          (resolved-title, description, body),
          eff-home-langs,
        )
        let home-inner = {
          show: with-html-headings.with(
            shift: if emit-auto-h1 { 1 } else { 0 },
            permalinks: heading-permalinks,
          )
          set text(lang: eff-home-langs.first())
          if emit-auto-h1 {
            html.h1(resolved-title)
          }
          clean-home-body
        }
        shell(
          ..page-args,
          title: resolved-title,
          description: description,
          doc-path: "index.html",
          langs: eff-home-langs,
          alternates: alternates,
          source-href: home-src-href,
          source-label: source-label,
          include-feeds: true,
          rss-path: rss-path,
          atom-path: atom-path,
          open-graph: open-graph,
          kind: "home",
          wrap-main: wrap-main,
          home-inner,
        )
      }
    }

    if (
      target() == "bundle" and not-found-page != false and not-found-page != none
    ) {
      [#document(
        "404.html",
        title: [404],
        {
          emit-doc-marker("404.html", <thyme-not-found>)
          // The server sends this page for any URL, so `<base>` makes its relative links
          // start at the site root.
          context {
            let base-href = {
              let rest = str(url).replace(regex("^[a-z]+://[^/]*"), "").trim("/")
              if rest == "" { "/" } else { "/" + rest + "/" }
            }
            let lang = home-langs.first()
            let data = (
              title: ui-label("not-found-title", lang: lang),
              message: ui-label("not-found", lang: lang),
              lang: lang,
            )
            shell(
              ..page-args,
              title: data.title,
              doc-path: "404.html",
              langs: resolve-page-langs(auto, default-lang: lang, scan-nodes: (not-found-page,)),
              back-content: html.a(href: "index.html", ui-label("home", lang: lang)),
              base-href: base-href,
              noindex: true,
              kind: "not-found",
              main-class: if preset == none { "notfound" } else { none },
              if type(not-found-page) == content {
                show: with-html-headings.with(shift: 0)
                not-found-page
              } else {
                use-slot("not-found", data, data => {
                  html.h1(data.title)
                  html.p(class: "lede", data.message)
                })
              },
            )
          }
        },
      )<thyme-not-found>]
    }

    // Mounted pages become extra bundle documents. In single-page (`html`) mode they
    // are already inlined into the home body by `mounted-card` / the paged
    // fallback, and the html target can only carry one `<html>` root anyway.
    for m in (if target() == "bundle" { all-mounts } else { () }) {
      let doc-body = {
        emit-doc-marker(m.path, m.label)
        if m.is-wrapped {
          m.body
        } else {
          context {
            let src-href = if source-label != none and m.raw-source != none {
              rel-href(m.path, source-path-for(m.path))
            } else {
              none
            }
            shell(
              ..page-args,
              title: m.title,
              doc-path: m.path,
              langs: resolve-page-langs(auto, default-lang: lang, scan-nodes: (
                m.body,
              )),
              source-href: src-href,
              source-label: source-label,
              back-content: html.a(
                href: rel-root(m.path) + "index.html",
                ui-label("home"),
              ),
              open-graph: open-graph,
              {
                show: with-html-headings.with(
                  shift: 0,
                  permalinks: heading-permalinks,
                )
                m.body
              },
            )
          }
        }
      }
      [#document(m.path, title: m.title, doc-body)#m.label]
      for pa in m.assets {
        emit-bundle-asset(join-path(m.dir, pa.path), pa.data, lbl: pa.at(
          "label",
          default: none,
        ))
      }
    }

    if target() == "bundle" {
      emit-pages(pages, shell, page-args, (
        open-graph: open-graph,
        heading-permalinks: heading-permalinks,
        backlinks: backlinks,
      ))
      emit-collection-indexes(collections, shell, page-args)
      if tag-pages { emit-tag-archives(all-mounts, collections, tags-dir, shell, page-args) }
    }

    if target() == "bundle" {
      for s in norm-sheets {
        emit-bundle-asset(s.path, s.data, lbl: s.label)
      }
      if norm-fav != none {
        emit-bundle-asset(norm-fav.path, norm-fav.data)
      }

      for s in norm-scripts {
        if s.file != none { emit-bundle-asset(s.file.path, s.file.data) }
      }
      for a in site-image.assets { emit-bundle-asset(a.path, a.data) }
      for a in design.assets + assets {
        emit-bundle-asset(str(a.path).trim("/"), a.data, lbl: a.at(
          "label",
          default: none,
        ))
      }
      for r in all-raw-files {
        emit-bundle-asset(r.val.path, r.val.data, lbl: r.lbl)
      }

      if root-raw-source != none {
        emit-bundle-asset("site.typ", root-raw-source, lbl: <source>)
      }
      for m in all-mounts {
        if source-label != none and m.raw-source != none {
          emit-bundle-asset(source-path-for(m.path), m.raw-source)
        }
      }
    }

    // Emit the home page: a `<document>` in bundle mode, an inline shell otherwise.
    if target() == "bundle" {
      [#document("index.html", title: resolved-title, home-doc-content)<site>]
    } else if single-page {
      [#metadata(none)<site>]
      home-doc-content
    } else if design.paged != none {
      // `png` / `svg` / `pdf` targets: render the paged preview of the site body.
      (design.paged)((
        mounts: all-mounts,
        declared: pre-mount-els,
        lang: home-langs.first(),
        title: resolved-title,
        auto-title: emit-auto-h1,
        body: clean-home-body,
      ))
    } else {
      set text(lang: home-langs.first())
      show: with-smart-refs
      if emit-auto-h1 {
        heading(level: 1, resolved-title)
      }
      clean-home-body
    }
  }

  // Emit `sitemap.xml` (`<sitemap>`), `rss.xml` (`<rss>`), and `atom.xml` (`<atom>`)
  context {
    if target() == "bundle" {
      let public-pages = query-pages()
      let feed-entries = query-pages(collection: collections-with(collections, "feed"))
      let bundle-label-urls = {
        let m = (:)
        for d in query(document) {
          if d.has("label") and d.path != none {
            m.insert(str(d.label), canonical-page-url(url, d.path))
          }
        }
        for a in query(asset) {
          if a.has("label") and a.path != none {
            m.insert(str(a.label), canonical-page-url(url, a.path))
          }
        }
        m
      }
      if sitemap-path != none {
        let sm-xml = sitemap-xml(
          site-url: url,
          entries: public-pages
            + {
              // Pages without a record of their own: collection indexes and plain mounted
              // files. Tag archives stay out; they only list other pages.
              let tags-prefix = tags-dir.trim("/") + "/"
              query(document)
                // Typst reports the path of a document with a leading `/`.
                .filter(d => d.path != none)
                .map(d => (doc: d, path: str(d.path).trim("/")))
                .filter(((doc, path)) => (
                  path.ends-with(".html")
                    and path not in ("index.html", "404.html")
                    and not (tag-pages and path.starts-with(tags-prefix))
                    and query(selector(<thyme-page-meta>).within(doc.location())).len() == 0
                ))
                .map(((path, ..)) => (html-path: path))
            },
          root-alternates: alternates,
        )
        [#asset(sitemap-path, bytes(sm-xml))<sitemap>]
      }
      // Both files are the author's. They have formats this package would only guess at,
      // so nothing is generated: a `path` is copied, byte for byte, and `none` emits
      // nothing. `robots-txt(...)` is exported for an author who wants a starting point.
      if type(robots) == path {
        [#asset("robots.txt", read(robots, encoding: none))<robots>]
      }
      if type(llms) == path {
        [#asset("llms.txt", read(llms, encoding: none))<llms>]
      }
      let emit-feeds(rss, atom, title, entries, rss-label, atom-label, dir: none) = {
        if rss != none {
          let xml = rss-xml(
            site-title: title,
            site-subtitle: description,
            site-url: url,
            language: home-langs.first(),
            rss-path: rss,
            feed-content: feed-content,
            label-urls: bundle-label-urls,
            labels: labels,
            posts: entries,
          )
          [#asset(rss, bytes(xml))#rss-label]
        }
        if atom != none {
          let xml = atom-xml(
            site-title: title,
            site-subtitle: description,
            site-url: url,
            author: author,
            atom-path: atom,
            feed-content: feed-content,
            feed-epoch: feed-epoch,
            label-urls: bundle-label-urls,
            labels: labels,
            id: if dir == none { "feed" } else { dir },
            posts: entries,
          )
          [#asset(atom, bytes(xml))#atom-label]
        }
      }
      emit-feeds(rss-path, atom-path, resolved-title, feed-entries, <rss>, <atom>)
      for (name, c) in collections {
        if type(c.feed) == dictionary {
          emit-feeds(
            c.feed.at("rss", default: none),
            c.feed.at("atom", default: none),
            [#resolved-title: #c.title],
            query-pages(collection: name),
            label(name + "-rss"),
            label(name + "-atom"),
            dir: name,
          )
        }
      }
    }
  }
}
