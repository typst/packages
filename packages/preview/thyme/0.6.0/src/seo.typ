// XML sitemap (`sitemap.xml`), `robots.txt`, Atom 1.0 (`atom.xml`), RSS 2.0 (`rss.xml`)
// builders (summary or full semantic HTML), plus opt-in OpenGraph & Google Scholar
// Highwire `<meta>` helpers, backed by `@preview/syndicate`.

#import "@preview/syndicate:0.1.0": atom, rss, sitemap
#import "i18n.typ": normalize-alternates
#import "labels.typ": resolve-labels
#import "paths.typ": canonical-page-url, date-sort-key, format-date, url-authority
#import "text.typ": people, to-plain-text

#let _default-epoch = datetime(
  year: 2026,
  month: 1,
  day: 1,
  hour: 0,
  minute: 0,
  second: 0,
)

#let _plain-or-none(v, lang: none) = if v == none { none } else {
  to-plain-text(v, lang: lang)
}

#let _escape-html(s) = {
  str(s).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;")
}

#let _entry-summary(p, lang: none) = {
  let s = p.at("summary", default: none)
  let sub = p.at("subtitle", default: none)
  let desc = p.at("description", default: none)
  let raw-val = if s != none { s } else if desc != none { desc } else if (
    sub != none
  ) { sub } else { none }
  _plain-or-none(raw-val, lang: lang)
}

#let _entry-lastmod(p) = {
  let mod = p.at("modified", default: none)
  let cre = p.at("created", default: none)
  if mod != none { mod } else { cre }
}

#let _latest-lastmod(entries) = {
  let dated = entries.filter(e => _entry-lastmod(e) != none)
  if dated.len() > 0 {
    _entry-lastmod(
      dated.sorted(key: e => date-sort-key(_entry-lastmod(e))).last(),
    )
  } else {
    none
  }
}

// `normalize-alternates` returns `(hreflang: .., href: ..)` records. `syndicate`
// wants a `(hreflang: url)` dictionary, so collapse them here.
#let _alternates-dict(records) = records.fold(
  (:),
  (acc, r) => acc + ((r.hreflang, r.href),).to-dict(),
)

#let _resolve-feed-url(dest-str, site-url, doc-path) = {
  let s = str(dest-str).trim()
  if (
    s.starts-with("http://") or s.starts-with("https://") or s.starts-with("mailto:") or s.starts-with("#")
  ) {
    s
  } else if site-url == none {
    s
  } else if s.starts-with("/") {
    str(site-url).trim("/", at: end) + s
  } else {
    canonical-page-url(site-url, doc-path) + s
  }
}

#let _resolve-label-feed-url(lbl-str, site-url, label-urls) = {
  if lbl-str in label-urls {
    label-urls.at(lbl-str)
  } else if site-url != none {
    str(site-url).trim("/", at: end) + "/" + lbl-str + "/"
  } else {
    "#"
  }
}

// Render a Typst `table` element into clean `<table><thead><tbody><tr><th><td>` feed HTML.
#let _table-to-feed-html(tbl, render-cell) = {
  let cols-spec = tbl.at("columns", default: ())
  let ncols = if type(cols-spec) == int {
    calc.max(1, cols-spec)
  } else if type(cols-spec) == array {
    calc.max(1, cols-spec.len())
  } else {
    1
  }

  let render-rows(cells, cell-tag) = {
    let rows = ()
    let cur = ()
    for c in cells {
      let fn = c.func()
      if fn == table.hline or fn == table.vline {
        continue
      }
      let body = if fn == table.cell { c.body } else { c }
      cur.push(
        "<" + cell-tag + ">" + render-cell(body).trim() + "</" + cell-tag + ">",
      )
      if cur.len() >= ncols {
        rows.push("<tr>" + cur.join() + "</tr>")
        cur = ()
      }
    }
    if cur.len() > 0 {
      rows.push("<tr>" + cur.join() + "</tr>")
    }
    rows.join(default: "")
  }

  let head-html = ""
  let body-cells = ()
  for ch in tbl.children {
    let fn = ch.func()
    if fn == table.header {
      head-html += render-rows(ch.children, "th")
    } else if fn == table.footer {
      body-cells += ch.children
    } else if fn != table.hline and fn != table.vline {
      body-cells.push(ch)
    }
  }
  let body-html = render-rows(body-cells, "td")
  (
    "<table>"
      + (if head-html != "" { "<thead>" + head-html + "</thead>" } else { "" })
      + (if body-html != "" { "<tbody>" + body-html + "</tbody>" } else { "" })
      + "</table>"
  )
}

/// Serialize a Typst `content` AST into clean, reader-friendly semantic HTML
/// for full-content Atom (`<content type="html">`) and RSS 2.0 (`<content:encoded>`) feeds.
/// -> str
#let content-to-feed-html(
  /// Typst `content` body to serialize.
  /// -> any
  node,
  /// Canonical site origin URL used to resolve relative links.
  /// -> str | none
  site-url: none,
  /// Document bundle path (e.g. `"posts/foo/index.html"`).
  /// -> str | none
  doc-path: none,
  /// Preferred language code when flattening `#tr(...)` nodes.
  /// -> str | none
  lang: none,
  /// Optional map of bundle `<label>` names (`"about"`, `"rss"`, `"fixed-points"`) to canonical URLs.
  /// -> dictionary
  label-urls: (:),
  /// `site(labels: ..)`, for the names of the environments.
  /// -> dictionary
  labels: (:),
) = {
  let recurse(sub) = content-to-feed-html(
    sub,
    site-url: site-url,
    doc-path: doc-path,
    lang: lang,
    label-urls: label-urls,
    labels: labels,
  )
  let go-inline(n) = {
    if n == none {
      ""
    } else if type(n) == str {
      _escape-html(n)
    } else if type(n) != content {
      _escape-html(str(n))
    } else {
      let fn = n.func()
      if n == [ ] or fn == [ ].func() {
        " "
      } else if fn == linebreak {
        "<br>"
      } else if fn == parbreak {
        "\n\n"
      } else if fn == smartquote {
        if n.at("double", default: true) { "&quot;" } else { "’" }
      } else if fn == metadata {
        if type(n.value) == dictionary {
          if n.value.at("thyme-tr", default: false) {
            let entries = n.value.at("entries", default: (:))
            let b = if lang != none and lang in entries {
              entries.at(lang)
            } else if entries.len() > 0 {
              entries.values().first()
            } else {
              none
            }
            if b != none { go-inline(b) } else { "" }
          } else if n.value.at("thyme-feed-node", default: false) {
            let kind = n.value.at("kind", default: "")
            if kind == "sidenote" {
              " <small>(" + go-inline(n.value.body) + ")</small>"
            } else if kind == "inline" {
              go-inline(n.value.body)
            } else {
              recurse(n.value.body)
            }
          } else {
            ""
          }
        } else {
          ""
        }
      } else if fn == strong {
        "<strong>" + go-inline(n.body) + "</strong>"
      } else if fn == emph {
        "<em>" + go-inline(n.body) + "</em>"
      } else if fn == super {
        "<sup>" + go-inline(n.body) + "</sup>"
      } else if fn == sub {
        "<sub>" + go-inline(n.body) + "</sub>"
      } else if fn == raw {
        if n.at("block", default: false) {
          let cls = if n.has("lang") and n.lang != none {
            " class=\"language-" + _escape-html(n.lang) + "\""
          } else { "" }
          "<pre><code" + cls + ">" + _escape-html(n.text) + "</code></pre>"
        } else {
          "<code>" + _escape-html(n.text) + "</code>"
        }
      } else if fn == link {
        let href = if type(n.dest) == str {
          _resolve-feed-url(n.dest, site-url, doc-path)
        } else if type(n.dest) == label {
          _resolve-label-feed-url(str(n.dest), site-url, label-urls)
        } else {
          "#"
        }
        "<a href=\"" + _escape-html(href) + "\">" + go-inline(n.body) + "</a>"
      } else if fn == ref {
        let tgt-str = str(n.target)
        let txt = if n.supplement != auto and n.supplement != none {
          go-inline(n.supplement)
        } else {
          _escape-html(tgt-str.replace("-", " "))
        }
        if site-url != none or tgt-str in label-urls {
          (
            "<a href=\""
              + _escape-html(_resolve-label-feed-url(
                tgt-str,
                site-url,
                label-urls,
              ))
              + "\">"
              + txt
              + "</a>"
          )
        } else {
          txt
        }
      } else if fn == cite {
        "[" + _escape-html(str(n.key)) + "]"
      } else if fn == footnote {
        " <small>(" + go-inline(n.body) + ")</small>"
      } else if fn == table {
        _table-to-feed-html(n, go-inline)
      } else if fn == math.equation {
        let mtxt = _escape-html(to-plain-text(n, lang: lang).trim())
        if n.at("block", default: false) {
          "<p><code>" + mtxt + "</code></p>"
        } else {
          "<code>" + mtxt + "</code>"
        }
      } else if n.has("text") and type(n.text) == str {
        _escape-html(n.text)
      } else if n.has("children") {
        n.children.map(go-inline).join(default: "")
      } else if n.has("body") {
        go-inline(n.body)
      } else if n.has("child") {
        go-inline(n.child)
      } else {
        _escape-html(to-plain-text(n, lang: lang))
      }
    }
  }

  if node == none {
    return ""
  }
  if type(node) != content {
    let s = _escape-html(str(node)).trim()
    return if s != "" { "<p>" + s + "</p>" } else { "" }
  }

  let flatten(el) = if el.func() == [].func() and el.has("children") {
    el.children.map(flatten).flatten()
  } else { (el,) }

  // One child as `(kind, html)`: `inline` goes into a paragraph, `ul` and `ol` into a list,
  // `block` stands alone, `break` ends a paragraph, `skip` is nothing.
  let part(ch) = {
    let fn = ch.func()
    let is-block = ch.at("block", default: false)
    let meta = if fn == metadata and type(ch.value) == dictionary { ch.value } else { (:) }
    if fn == parbreak {
      ("break", "")
    } else if fn == heading {
      let level = str(calc.min(6, ch.at("depth", default: 1) + 1))
      ("block", "<h" + level + ">" + go-inline(ch.body) + "</h" + level + ">")
    } else if fn == list.item or fn == enum.item {
      (if fn == list.item { "ul" } else { "ol" }, "<li>" + go-inline(ch.body).trim() + "</li>")
    } else if fn == table or (fn in (raw, math.equation) and is-block) {
      ("block", go-inline(ch))
    } else if fn == quote and is-block {
      let by = if ch.attribution != none { "<p><small>— " + go-inline(ch.attribution) + "</small></p>" } else { "" }
      ("block", "<blockquote>" + recurse(ch.body) + by + "</blockquote>")
    } else if meta.at("thyme-feed-node", default: false) {
      let kind = meta.at("kind", default: "")
      if kind in ("sidenote", "inline") {
        ("inline", go-inline(ch))
      } else if kind == "code" {
        ("block", go-inline(meta.body))
      } else if kind == "epigraph" {
        let by = if meta.at("title", default: none) != none {
          "<p><small>— " + go-inline(meta.title) + "</small></p>"
        } else { "" }
        ("block", "<blockquote>" + recurse(meta.body) + by + "</blockquote>")
      } else if kind in ("sbox", "proof", "callout") {
        let key = meta.at("key", default: none)
        let name = if key != none {
          to-plain-text(resolve-labels(if lang != none { lang } else { "en" }, overrides: labels).at(key))
        } else { meta.at("label", default: none) }
        let title = meta.at("title", default: none)
        let head = (
          if name != none { "<strong>" + _escape-html(str(name)) + ".</strong>" },
          if title != none { "<em>" + go-inline(title) + "</em>" },
        ).filter(x => x != none)
        let head = if head.len() > 0 { "<p>" + head.join(" ") + "</p>" } else { "" }
        let qed = if kind == "proof" { "<p>◻</p>" } else { "" }
        ("block", "<blockquote>" + head + recurse(meta.body) + qed + "</blockquote>")
      } else {
        ("block", recurse(meta.body))
      }
    } else if meta.at("thyme-tr", default: false) {
      ("inline", go-inline(ch))
    } else if fn == metadata or repr(fn) == "context" {
      ("skip", "")
    } else if fn == par or fn == block {
      ("block", recurse(ch.body))
    } else {
      ("inline", go-inline(ch))
    }
  }

  // Group the parts: a run of inline parts is a paragraph, a run of items is a list.
  let close(kind, run) = if kind == "inline" {
    let text = run.join().trim()
    if text != "" { "<p>" + text + "</p>" }
  } else if kind in ("ul", "ol") {
    "<" + kind + ">" + run.join() + "</" + kind + ">"
  }
  let out = ()
  let run = ()
  let open = none
  for (kind, html) in flatten(node).map(part) + (("break", ""),) {
    // The spaces between the items of a list do not end it.
    if kind == "skip" or (kind == "inline" and open in ("ul", "ol") and html.trim() == "") { continue }
    if kind != open and run.len() > 0 {
      out.push(close(open, run))
      run = ()
    }
    if kind in ("inline", "ul", "ol") {
      run.push(html)
      open = kind
    } else {
      if kind == "block" { out.push(html) }
      open = none
    }
  }
  out.filter(x => x != none).join("\n", default: "")
}

/// Absolute URL of an image: a URL as it is, `/x.png` from the site root, anything else next to
/// the page.
/// -> str | none
#let resolve-image-url(image, site-url, doc-path) = {
  let src = image.src
  if src.contains("://") {
    src
  } else if site-url == none {
    none
  } else if src.starts-with("/") {
    str(site-url).trim("/", at: end) + src
  } else {
    let dir = if doc-path == none { "" } else { str(doc-path).trim("/").split("/").slice(0, -1).join("/", default: "") }
    str(site-url).trim("/", at: end) + "/" + if dir != "" { dir + "/" } + src
  }
}

/// Structured data (schema.org) of a page: a `BlogPosting`, a `WebPage` or a `WebSite`.
/// `setting` is `false`, `true`, or a function `(page, default) => dictionary | none`.
/// -> dictionary | none
#let json-ld-data(page, setting) = {
  if setting == false or setting == none { return none }
  let base = (
    "@context": "https://schema.org",
    "@type": if page.kind == "home" { "WebSite" } else if page.kind == "post" { "BlogPosting" } else { "WebPage" },
  )
  let fields = (
    (if page.kind == "post" { "headline" } else { "name" }, page.title),
    ("url", page.url),
    ("description", page.description),
    ("inLanguage", page.lang),
    ("datePublished", format-date(page.created)),
    ("dateModified", format-date(page.modified)),
    ("image", page.image),
    ("keywords", if page.tags.len() > 0 { page.tags }),
    (
      "author",
      {
        let people = page.authors.map(name => ("@type": "Person", name: name))
        if people.len() == 1 { people.first() } else if people.len() > 1 { people }
      },
    ),
    (
      "isPartOf",
      if page.kind != "home" and page.site-title != none and page.site-url != none {
        ("@type": "WebSite", name: page.site-title, url: canonical-page-url(page.site-url, "index.html"))
      },
    ),
  )
  for (k, v) in fields {
    if v != none { base.insert(k, v) }
  }
  if type(setting) == function { setting(page, base) } else { base }
}

/// Emit opt-in OpenGraph (`og:*`, `article:*`) and Google Scholar Highwire Press
/// (`citation_*`) `<meta>` tags inside `<head>`.
/// -> content
#let render-seo-meta(
  title: none,
  site-title: none,
  description: none,
  authors: none,
  canonical-url: none,
  created: none,
  modified: none,
  monograph: none,
  tags: (),
  is-article: false,
  lang: "en",
  opengraph: false,
  scholar: false,
  image: none,
  image-alt: none,
  twitter: none,
) = {
  let title = _plain-or-none(title, lang: lang)
  let site = _plain-or-none(site-title, lang: lang)
  let description = _plain-or-none(description, lang: lang)
  let authors = people(authors).map(a => to-plain-text(a, lang: lang))
  let created = format-date(created)
  let modified = format-date(modified)
  let alt = if image-alt != "" { image-alt }
  let tags = tags.map(str)
  let slashes(date) = if date != none { date.replace("-", "/") }

  // `(attribute, name, value)` per tag: `none` is left out, an array is one tag per value.
  let meta(attribute, rows) = for (name, value) in rows {
    for v in if type(value) == array { value } else { (value,) } {
      if v != none { html.elem("meta", attrs: ((attribute): name, content: v)) }
    }
  }

  if opengraph {
    meta("property", (
      ("og:title", title),
      ("og:type", if is-article { "article" } else { "website" }),
      ("og:url", canonical-url),
      ("og:description", description),
      ("og:site_name", site),
      ("og:image", image),
      ("og:image:alt", if image != none { alt }),
    ))
    if is-article {
      meta("property", (
        ("article:published_time", created),
        ("article:modified_time", modified),
        ("article:author", authors),
        ("article:tag", tags),
      ))
    }
  }

  if twitter != none {
    meta("name", (
      ("twitter:card", twitter.at("card", default: if image != none { "summary_large_image" } else { "summary" })),
      ("twitter:site", twitter.at("site", default: none)),
      ("twitter:creator", twitter.at("creator", default: none)),
      ("twitter:title", title),
      ("twitter:description", description),
      ("twitter:image", image),
      ("twitter:image:alt", alt),
    ))
  }

  if scholar and is-article {
    meta("name", (
      ("citation_title", title),
      ("citation_author", authors),
      ("citation_publication_date", slashes(created)),
      ("citation_online_date", slashes(modified)),
      ("citation_technical_report_number", if monograph != none { to-plain-text(monograph, lang: lang) }),
      ("citation_keywords", if tags.len() > 0 { tags.join("; ") }),
      ("citation_public_url", canonical-url),
    ))
  }
}

/// Generate a spec-compliant `sitemap.xml` (`http://www.sitemaps.org/schemas/sitemap/0.9`)
/// via `@preview/syndicate` (`sitemap.urlset`) covering `index.html`, all public pages/posts,
/// and any `hreflang` alternate URLs.
/// -> str
#let sitemap-xml(
  /// Canonical site origin URL (`"https://example.com"`).
  /// -> str
  site-url: "https://example.com",
  /// Public page/post records (`(html-path: "...", created: ..., modified: ..., alternates?: ...)`).
  /// -> array
  entries: (),
  /// Include the site root URL (`/`) as the first `<url>` entry.
  /// -> bool
  include-root: true,
  /// Root-level `hreflang` alternates (`("de": "/de/")`).
  /// -> dictionary | array | none
  root-alternates: none,
) = {
  let latest = _latest-lastmod(entries)

  let root-urls = if include-root {
    (
      sitemap.url(
        canonical-page-url(site-url, "index.html"),
        lastmod: latest,
        alternates: _alternates-dict(normalize-alternates(
          root-alternates,
          site-url: site-url,
        )),
      ),
    )
  } else {
    ()
  }

  let page-urls = entries
    .filter(e => str(e.at("html-path", default: "")).trim("/") != "index.html")
    .map(e => sitemap.url(
      canonical-page-url(site-url, e.html-path),
      lastmod: _entry-lastmod(e),
      alternates: _alternates-dict(normalize-alternates(
        e.at("alternates", default: none),
        site-url: site-url,
      )),
    ))

  sitemap.urlset(..(root-urls + page-urls))
}

/// Generate a standard `robots.txt` pointing crawlers to `sitemap.xml`.
/// -> str
#let robots-txt(
  /// The site's URL (`"https://example.com"`).
  /// -> str
  url: "https://example.com",
  /// Path of the sitemap, or `none` for no `Sitemap:` line.
  /// -> str | none
  sitemap: "sitemap.xml",
) = {
  let rules = "User-agent: *\nAllow: /\n"
  if sitemap == none { return rules }
  rules + "\nSitemap: " + str(url).trim("/", at: end) + "/" + str(sitemap).trim("/") + "\n"
}

#let _infer-feed-epoch(posts, explicit-epoch) = {
  if type(explicit-epoch) == datetime {
    return explicit-epoch
  }
  let dated = posts.filter(p => (
    type(p.at("created", default: none)) == datetime or type(p.at("modified", default: none)) == datetime
  ))
  if dated.len() > 0 {
    let sorted = dated.sorted(key: p => date-sort-key(if p.at(
      "created",
      default: none,
    )
      != none { p.created } else { p.modified }))
    let earliest = sorted.first()
    if type(earliest.at("created", default: none)) == datetime {
      earliest.created
    } else {
      earliest.modified
    }
  } else {
    _default-epoch
  }
}

#let _build-post-label-urls(clean-url, posts, extra: (:)) = {
  let out = extra
  for p in posts {
    if (
      p.at("slug", default: none) != none and p.at("html-path", default: none) != none
    ) {
      out.insert(str(p.slug), canonical-page-url(clean-url, p.html-path))
    }
  }
  out
}

/// Generate an Atom 1.0 XML feed string via `@preview/syndicate` (`atom.feed`),
/// supporting both summary-only (`feed-content: "summary"`) and full semantic HTML
/// (`feed-content: "full"`) entries.
/// -> str
#let atom-xml(
  /// Feed title.
  /// -> content | str
  site-title: [Site],
  /// Optional Atom `<subtitle>`.
  /// -> content | str | none
  site-subtitle: none,
  /// Canonical site origin URL.
  /// -> str
  site-url: "https://example.com",
  /// The site's authors, for the feed.
  /// -> content | str | array | none
  authors: none,
  /// Relative path to the Atom feed (`atom.xml`).
  /// -> str
  atom-path: "atom.xml",
  /// Entry payload mode (`"summary"` or `"full"`).
  /// -> str
  feed-content: "summary",
  /// Optional RFC 4151 feed `<id>` minting date (`auto` derives from earliest post).
  /// -> auto | datetime
  epoch: auto,
  /// Optional map of bundle `<label>` names to canonical URLs for cross-bundle links.
  /// -> dictionary
  label-urls: (:),
  /// `site(labels: ..)`, for the names of the environments in full content.
  /// -> dictionary
  labels: (:),
  /// Page/post records returned by `query-pages()`.
  /// -> array
  posts: (),
  /// Last part of the feed's tag URI.
  /// -> str
  id: "feed",
) = {
  let clean-url = str(site-url).trim("/", at: end)
  let authority = url-authority(clean-url)
  let site-names = people(authors).map(to-plain-text)
  // RFC 4287 requires an author on the feed or on every entry, and `syndicate`
  // enforces that. Fall back to the site title so a site with no `authors` still builds.
  let feed-authors = if site-names.len() > 0 {
    site-names.map(name => atom.author(name, uri: clean-url + "/"))
  } else {
    (atom.author(to-plain-text(site-title), uri: clean-url + "/"),)
  }
  let epoch = _infer-feed-epoch(posts, epoch)
  let include-full = feed-content == "full"
  let merged-label-urls = _build-post-label-urls(
    clean-url,
    posts,
    extra: label-urls,
  )

  let entries = posts.map(p => {
    let pub-dt = p.at("created", default: none)
    let mod-dt = if p.at("modified", default: none) != none {
      p.modified
    } else if pub-dt != none {
      pub-dt
    } else {
      epoch
    }
    let id-dt = if pub-dt != none { pub-dt } else { mod-dt }
    let post-url = canonical-page-url(clean-url, p.html-path)
    let p-lang = p.at("primary-lang", default: none)
    // One `<author>` per person; none where they are the feed's.
    let names = people(p.at("authors", default: none)).map(a => to-plain-text(a, lang: p-lang))
    let entry-authors = if names.len() > 0 and names != site-names { names.map(atom.author) } else { () }
    let html-body = if (
      include-full and p.at("raw-body", default: none) != none
    ) {
      content-to-feed-html(
        p.raw-body,
        site-url: clean-url,
        doc-path: p.html-path,
        lang: p-lang,
        label-urls: merged-label-urls,
        labels: labels,
      )
    } else {
      none
    }
    atom.entry(
      to-plain-text(p.title, lang: p-lang),
      link: post-url,
      id: atom.tag-uri(authority, id-dt, p.slug),
      updated: mod-dt,
      published: pub-dt,
      summary: _entry-summary(p, lang: p-lang),
      content: if html-body != none and html-body != "" { html-body } else {
        none
      },
      authors: entry-authors,
      categories: p.at("tags", default: ()),
    )
  })

  atom.feed(
    title: to-plain-text(site-title),
    subtitle: _plain-or-none(site-subtitle),
    link: clean-url + "/",
    self-link: clean-url + "/" + str(atom-path).trim("/", at: start),
    id: atom.tag-uri(authority, epoch, id),
    updated: if entries.len() > 0 { auto } else { epoch },
    authors: feed-authors,
    entries: entries,
  )
}

/// Generate an RSS 2.0 XML feed string via `@preview/syndicate` (`rss.feed`),
/// supporting both `<description>` summaries (`feed-content: "summary"`) and full
/// `<content:encoded>` HTML (`feed-content: "full"`).
/// -> str
#let rss-xml(
  /// Channel `<title>`.
  /// -> content | str
  site-title: [Site],
  /// Channel `<description>` (falls back to `site-title` when `none`).
  /// -> content | str | none
  site-subtitle: none,
  /// Canonical site origin URL.
  /// -> str
  site-url: "https://example.com",
  /// Optional `<language>` tag (e.g. `"en"`).
  /// -> str | none
  language: none,
  /// Relative path to the RSS feed (`rss.xml`) for `atom:link rel="self"`.
  /// -> str
  rss-path: "rss.xml",
  /// Entry payload mode (`"summary"` or `"full"`).
  /// -> str
  feed-content: "summary",
  /// Optional map of bundle `<label>` names to canonical URLs for cross-bundle links.
  /// -> dictionary
  label-urls: (:),
  /// `site(labels: ..)`, for the names of the environments in full content.
  /// -> dictionary
  labels: (:),
  /// Page/post records returned by `query-pages()`.
  /// -> array
  posts: (),
) = {
  let clean-url = str(site-url).trim("/", at: end)
  let include-full = feed-content == "full"
  let merged-label-urls = _build-post-label-urls(
    clean-url,
    posts,
    extra: label-urls,
  )
  let latest = _latest-lastmod(posts)

  let items = posts.map(p => {
    let p-lang = p.at("primary-lang", default: none)
    let html-body = if (
      include-full and p.at("raw-body", default: none) != none
    ) {
      content-to-feed-html(
        p.raw-body,
        site-url: clean-url,
        doc-path: p.html-path,
        lang: p-lang,
        label-urls: merged-label-urls,
        labels: labels,
      )
    } else {
      none
    }
    rss.item(
      to-plain-text(p.title, lang: p-lang),
      link: canonical-page-url(clean-url, p.html-path),
      published: p.at("created", default: none),
      description: _entry-summary(p, lang: p-lang),
      content: if html-body != none and html-body != "" { html-body } else {
        none
      },
      author: {
        let names = people(p.at("authors", default: none)).map(a => to-plain-text(a, lang: p-lang))
        if names.len() > 0 { names.join(", ") }
      },
      categories: p.at("tags", default: ()),
    )
  })

  rss.feed(
    title: to-plain-text(site-title),
    description: if _plain-or-none(site-subtitle) == none {
      to-plain-text(site-title)
    } else {
      _plain-or-none(site-subtitle)
    },
    link: clean-url + "/",
    self-link: clean-url + "/" + str(rss-path).trim("/", at: start),
    updated: if type(latest) == datetime { latest } else { auto },
    language: language,
    items: items,
  )
}
