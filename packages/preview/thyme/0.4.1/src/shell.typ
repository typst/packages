// The HTML document every page goes through: `<head>`, top bar, `<main>`, footer.

#import "config.typ": site-config, use-slot
#import "css.typ": css-hex
#import "seo.typ": json-ld-data, resolve-image-url
#import "i18n.typ": i18n-css, lang-switcher, normalize-alternates, render-lang-inputs
#import "labels.typ": ui-string, ui-symbol
#import "paths.typ": canonical-page-url, rel-root, with-smart-refs
#import "seo.typ": render-seo-meta
#import "text.typ": to-plain-text

// Site navigation for the top bar: `nav` is an array of site-root paths
// (`("/", "/posts/", "/tags/")`), each shown as its own label, or
// `(href: "/posts/", label: [posts])` dictionaries. Hrefs resolve relative to
// `doc-path` (a bundle stays browsable from disk); with no `doc-path` (404) they
// stay absolute. The section that contains `doc-path` gets `aria-current="page"`:
// `/` only on the homepage, any other path on itself and everything under it.
#let render-site-nav(nav, doc-path: none) = {
  let here-path = if doc-path == none { none } else { str(doc-path).trim("/") }
  html.span(class: "site-nav", {
    for item in nav {
      let (href, label) = if type(item) == dictionary {
        (str(item.href), item.at("label", default: str(item.href)))
      } else {
        (str(item), str(item))
      }
      let is-external = href.starts-with("http://") or href.starts-with("https://")
      let target = href.trim("/", at: start)
      let section = target.trim("/", at: end)
      let current = if here-path == none or is-external {
        false
      } else if section == "" {
        here-path == "index.html"
      } else {
        here-path == section or here-path.starts-with(section + "/")
      }
      let resolved = if is-external or here-path == none {
        href
      } else if target == "" or target.ends-with("/") {
        rel-root(doc-path) + target + "index.html"
      } else {
        rel-root(doc-path) + target
      }
      html.a(
        href: resolved,
        ..if current { ("aria-current": "page") } else { (:) },
        label,
      )
    }
  })
}

// The default of the `top-bar` slot: back link or navigation on the left, languages and source
// link on the right.
#let _top-bar(data) = {
  let (back, langs, source-href, source-label, nav, ..) = data
  let back-content = back
  if nav != none and nav.len() > 0 {
    back-content = render-site-nav(nav, doc-path: data.path)
  }
  let has-lang = langs.len() >= 2
  let has-src = (
    source-href != none and source-label != none and source-label != false
  )
  let has-right = has-lang or has-src
  if back-content == none and not has-right {
    return []
  }

  let nav-cls = if back-content == none { "back-home only-end" } else {
    "back-home"
  }
  html.elem(
    "nav",
    attrs: (class: nav-cls, "aria-label": ui-string("aria-nav", lang: langs.first())),
    {
      if back-content != none {
        back-content
      }
      if has-right {
        html.span(class: "top-actions", {
          if has-lang {
            lang-switcher(langs)
          }
          if has-src {
            html.a(
              href: source-href,
              type: "text/plain",
              rel: "alternate",
              class: "source-link",
              source-label,
            )
          }
        })
      }
    },
  )
}


// Render the top utility bar (`backlink` on the left, `en · de` + `.typ` source link on the right).
// With `site(nav: ...)` the site navigation takes the place of the backlink.
#let render-top-bar(
  back-content: none,
  langs: ("en",),
  source-href: none,
  source-label: ".typ",
  nav: none,
  doc-path: none,
  kind: "page",
) = {
  let data = (
    back: back-content,
    langs: langs,
    source-href: source-href,
    source-label: source-label,
    nav: nav,
    path: doc-path,
    kind: kind,
  )
  use-slot("top-bar", data, _top-bar)
}

// Minimal built-in layout CSS ONLY for the top utility bar on zero-stylesheet `thyme` core sites.
#let _core-topbar-css = "@layer thyme.topbar { nav.back-home { display: flex; align-items: baseline; justify-content: space-between; gap: 1rem; margin-bottom: 1.25rem; font-family: ui-monospace, monospace; font-size: 0.82rem; }
nav.back-home.only-end { justify-content: flex-end; }
nav.back-home .top-actions { display: inline-flex; align-items: baseline; gap: 0.85rem; }
a.heading-anchor { margin-left: 0.35em; opacity: 0; text-decoration: none; font-weight: 400; }
:is(h2, h3, h4, h5, h6):hover > a.heading-anchor, a.heading-anchor:focus { opacity: 0.65; }
@media print { nav.back-home, a.heading-anchor { display: none; } } }"

// Big operator glyphs whose presence inside `math.lr` requires vertical delimiter stretching.
#let _math-big-ops = (
  "∑",
  "∏",
  "∐",
  "∫",
  "∬",
  "∭",
  "∮",
  "∯",
  "∰",
  "⋀",
  "⋁",
  "⋂",
  "⋃",
  "⨀",
  "⨁",
  "⨂",
  "⨄",
  "⨅",
  "⨆",
)

// Pure syntactic AST predicate (zero `measure()`, zero `context`) checking whether a `math.lr`
// body contains multi-story / tall math constructs that warrant stretchy delimiters in MathML.
#let _math-needs-stretch(node, in-display: false) = {
  if node == none {
    return false
  }
  let f = node.func()
  if (
    f
      in (
        math.frac,
        math.binom,
        math.mat,
        math.vec,
        math.cases,
        math.root,
        math.overbrace,
        math.underbrace,
        math.overbracket,
        math.underbracket,
        math.mid,
      )
  ) {
    return true
  }
  if node.has("text") {
    return _math-big-ops.any(op => node.text.contains(op))
  }
  if node.has("children") {
    return node.children.any(c => _math-needs-stretch(
      c,
      in-display: in-display,
    ))
  }
  if node.has("body") {
    return _math-needs-stretch(node.body, in-display: in-display)
  }
  if node.has("child") {
    return _math-needs-stretch(node.child, in-display: in-display)
  }
  if node.has("radicand") {
    return true
  }
  if node.has("base") {
    let base = node.base
    if (
      in-display and base.func() == math.op and base.has("limits") and base.limits and (node.has("b") or node.has("t"))
    ) {
      return true
    }
    if _math-needs-stretch(base, in-display: in-display) {
      return true
    }
    for k in ("t", "b", "tl", "bl", "tr", "br") {
      if (
        node.has(k) and _math-needs-stretch(node.at(k), in-display: in-display)
      ) {
        return true
      }
    }
  }
  false
}

// Check whether an attachment script slot (`t`, `b`, etc.) is a single non-alphanumeric
// operator glyph (`∗`, `+`, `−`, `×`, `∘`, `⊥`, etc.) so Typst emits `<mi>` instead of
// an `<mo>` with W3C MathML Operator Dictionary `lspace`/`rspace` padding inside `<msup>`/`<msub>`.
#let _is-lone-script-op(node) = {
  if node == none or not node.has("text") {
    return false
  }
  let cps = node.text.codepoints()
  if cps.len() != 1 {
    return false
  }
  let cp = str.to-unicode(cps.at(0))
  if (
    (cp >= 0x30 and cp <= 0x39) or (cp >= 0x41 and cp <= 0x5A) or (cp >= 0x61 and cp <= 0x7A)
  ) {
    return false
  }
  if (
    (cp >= 0x0370 and cp <= 0x03FF) or (cp >= 0x2100 and cp <= 0x214F) or (cp >= 0x1D400 and cp <= 0x1D7FF)
  ) {
    return false
  }
  true
}

/// Normalize Typst HTML/MathML output using pure syntactic AST `show` rules (zero `measure()`,
/// zero SVG, 100% native `<math>`):
/// 1. Suppresses auto-`math.lr` `stretchy="true"` on single-line expressions (`$F(e)$`, `$F(d^*)$`)
///    so Safari/WebKit keeps delimiters on the math axis/baseline while still stretching tall
///    fractions, matrices, roots, big operators (`$F(a/b)$`, `$F(union.sq.big_n d_n)$`), and explicit `lr(...)`.
/// 2. Coerces lone operator glyphs in script slots (`$d^*$`, `$ℝ^+$`, `$G^×$`) to `math.class("normal", ...)`
///    so MathML engines do not pad superscripts/subscripts with binary `lspace`/`rspace`.
/// -> content
#let with-html-math(
  /// Content subtree to normalize for HTML MathML output.
  /// -> content
  body,
) = {
  show math.equation: eq => {
    let is-disp = eq.block
    show math.lr: it => {
      if (
        it.size != 100% + 0pt or it.body.func() == math.lr or _math-needs-stretch(it.body, in-display: is-disp)
      ) {
        it
      } else {
        it.body
      }
    }
    show math.attach: it => {
      let fields = it.fields()
      let base = fields.remove("base")
      let changed = false
      for k in ("t", "b", "tl", "bl", "tr", "br") {
        if k in fields and _is-lone-script-op(fields.at(k)) {
          fields.insert(k, math.class("normal", fields.at(k)))
          changed = true
        }
      }
      if changed {
        math.attach(base, ..fields)
      } else {
        it
      }
    }
    eq
  }
  body
}

// Shared HTML5 document shell used by both `thyme` core (`site`, `webpage`) and presets (`blog`).
#let render-core-shell(
  title: [Site],
  site-title: none,
  description: none,
  author: none,
  site-url: none,
  doc-path: none,
  langs: ("en",),
  alternates: none,
  stylesheet-paths: (),
  inline-styles: (),
  include-core-topbar-css: true,
  favicon-href: none,
  favicon-type: none,
  source-href: none,
  source-label: ".typ",
  back-content: none,
  render-topbar: true,
  include-feeds: false,
  rss-path: none,
  atom-path: none,
  created: none,
  modified: none,
  monograph: none,
  tags: (),
  is-article: false,
  open-graph: false,
  scholar-meta: false,
  extra-head: none,
  body-wrapper: none,
  wrap-main: true,
  /// `<meta name="theme-color">`: a colour, `(light:, dark:)`, or `auto` for the site's.
  /// Browsers only honour sRGB there, so a colour is printed as hex.
  /// -> auto | color | str | dictionary | none
  theme-color: auto,
  /// Image of the page, as `page-meta-record` has it; `none` uses the site's.
  /// -> dictionary | none
  image: none,
  /// Structured data (`auto`: the site's setting).
  /// -> auto | bool | function
  json-ld: auto,
  /// Class of `<body>`, next to `site(class: ...)`.
  /// -> str | none
  page-class: none,
  /// Title of the feeds linked here (`auto`: the site's).
  /// -> auto | content | str
  feed-title: auto,
  /// Site navigation for the top bar (`blog.site(nav: ...)`); `none` keeps the backlink.
  /// -> array | none
  nav: none,
  /// What the page is: `"home"`, `"post"`, `"page"`, `"collection"`, `"tags"`, `"tag"` or
  /// `"not-found"`. The value of `<body data-page>`.
  /// -> str
  kind: "page",
  /// Class of `<main>` (`auto`: `home` on the homepage).
  /// -> auto | str | none
  main-class: auto,
  /// `<base href>`, for a page that is served at any URL (404).
  /// -> str | none
  base-href: none,
  /// Emit `<meta name="robots" content="noindex">`.
  /// -> bool
  noindex: false,
  body,
) = {
  let cfg = site-config()
  let cfg = if cfg == none { (:) } else { cfg }
  let in-bundle = doc-path != none
  let root-prefix = rel-root(doc-path)
  let primary-lang = if langs.len() > 0 { langs.first() } else { "en" }
  let title-str = to-plain-text(title, lang: primary-lang)
  let site-str = if site-title != none {
    to-plain-text(site-title, lang: primary-lang)
  } else { none }
  let page-title-str = if site-str != none and title-str != site-str {
    title-str + to-plain-text(ui-symbol("title-separator")) + site-str
  } else {
    title-str
  }
  let canon-url = if in-bundle and site-url != none and not noindex {
    canonical-page-url(site-url, doc-path)
  } else {
    none
  }
  let norm-alts = normalize-alternates(alternates, site-url: site-url)
  let i18n-rules = if cfg.at("i18n-css", default: true) { i18n-css(langs) } else { "" }
  let style-blocks = (
    ..if include-core-topbar-css and cfg.at("topbar-css", default: true) { (_core-topbar-css,) } else { () },
    ..inline-styles.filter(s => s != none and s != ""),
    ..if i18n-rules != "" { (i18n-rules,) } else { () },
  )

  // The page's own image sits next to it, the site's at the root.
  let site-image = cfg.at("image", default: none)
  let page-image = if image != none { resolve-image-url(image, site-url, doc-path) } else if (
    site-image != none
  ) { resolve-image-url(site-image, site-url, "index.html") }
  let page = (
    kind: kind,
    title: title-str,
    site-title: site-str,
    site-url: site-url,
    description: if description != none { to-plain-text(description, lang: primary-lang) },
    author: if author != none { to-plain-text(author, lang: primary-lang) },
    path: doc-path,
    url: canon-url,
    lang: primary-lang,
    created: created,
    modified: modified,
    tags: tags.map(str),
    image: page-image,
    image-alt: if image != none { image.alt } else if site-image != none { site-image.alt },
  )

  html.html(lang: primary-lang, {
    html.head({
      html.meta(charset: "utf-8")
      html.meta(
        name: "viewport",
        content: "width=device-width, initial-scale=1",
      )
      if base-href != none {
        html.base(href: base-href)
      }
      if noindex {
        html.meta(name: "robots", content: "noindex")
      }
      if description != none {
        html.meta(name: "description", content: to-plain-text(
          description,
          lang: primary-lang,
        ))
      }
      if author != none {
        html.meta(name: "author", content: to-plain-text(
          author,
          lang: primary-lang,
        ))
      }
      html.title(page-title-str)
      if canon-url != none {
        html.link(rel: "canonical", href: canon-url)
      }
      for alt in norm-alts {
        html.link(rel: "alternate", hreflang: alt.hreflang, href: alt.href)
      }
      render-seo-meta(
        title: title,
        site-title: site-title,
        description: description,
        author: author,
        canonical-url: canon-url,
        created: created,
        modified: modified,
        monograph: monograph,
        tags: tags,
        is-article: is-article,
        lang: primary-lang,
        open-graph: open-graph,
        scholar-meta: scholar-meta,
        image: page.image,
        image-alt: page.image-alt,
        twitter: if noindex { none } else { cfg.at("twitter", default: none) },
      )
      let ld = if noindex { none } else {
        json-ld-data(page, if json-ld == auto { cfg.at("json-ld", default: false) } else { json-ld })
      }
      if ld != none {
        // `</` would end the script element early.
        html.script(type: "application/ld+json", json.encode(ld, pretty: false).replace("</", "<\\/"))
      }
      if favicon-href != none {
        html.link(
          rel: "icon",
          href: root-prefix + str(favicon-href).trim("/"),
          ..if favicon-type != none { (type: favicon-type) } else { (:) },
        )
      }
      let hex(c) = if type(c) == color { css-hex(c) } else { str(c) }
      let tc = if theme-color == auto { cfg.at("theme-color", default: none) } else { theme-color }
      if type(tc) == dictionary {
        for (scheme, c) in tc {
          html.meta(name: "theme-color", content: hex(c), media: "(prefers-color-scheme: " + scheme + ")")
        }
      } else if tc != none {
        html.meta(name: "theme-color", content: hex(tc))
      }
      if in-bundle {
        for f in cfg.at("font-preloads", default: ()) {
          let external = f.href.starts-with("/") or f.href.contains("://")
          html.elem("link", attrs: (
            rel: "preload",
            "as": "font",
            ..if f.type != none { (type: f.type) } else { (:) },
            href: if external { f.href } else { root-prefix + f.href },
            // Fonts are always fetched in CORS mode; without this they load twice.
            crossorigin: "anonymous",
          ))
        }
      }
      for css-p in stylesheet-paths {
        let p-str = str(css-p)
        let href = if (
          p-str.starts-with("http://") or p-str.starts-with("https://") or p-str.starts-with("/")
        ) {
          p-str
        } else {
          root-prefix + p-str.trim("/")
        }
        html.link(rel: "stylesheet", href: href)
      }
      if source-href != none {
        html.link(
          rel: "alternate",
          type: "text/plain",
          title: ui-string("source-title", lang: primary-lang),
          href: source-href,
        )
      }
      if in-bundle and include-feeds {
        let label-base = if feed-title != auto {
          to-plain-text(feed-title, lang: primary-lang)
        } else if site-str != none { site-str } else { title-str }
        if rss-path != none {
          html.link(
            rel: "alternate",
            type: "application/rss+xml",
            title: label-base + " RSS",
            href: root-prefix + str(rss-path).trim("/"),
          )
        }
        if atom-path != none {
          html.link(
            rel: "alternate",
            type: "application/atom+xml",
            title: label-base + " Atom",
            href: root-prefix + str(atom-path).trim("/"),
          )
        }
      }
      if style-blocks.len() > 0 {
        html.style(style-blocks.join("\n"))
      }
      // `site(head: ..)` on every page, then the page's own.
      let site-head = cfg.at("head", default: none)
      if type(site-head) == function {
        site-head(page)
      } else if site-head != none {
        site-head
      }
      if extra-head != none {
        extra-head
      }
      for s in cfg.at("scripts", default: ()) {
        let external = s.src.contains("://") or s.src.starts-with("/")
        html.elem("script", attrs: (
          src: if external { s.src } else { root-prefix + s.src },
          ..if s.type != none { (type: s.type) } else { (:) },
          ..if s.defer { (defer: "") } else { (:) },
          ..if s.async { (async: "") } else { (:) },
        ))
      }
    })

    let site-class = cfg.at("class", default: none)
    let site-class = if type(site-class) == function { site-class(page) } else { site-class }
    let classes = (site-class, page-class).filter(c => c != none)
    html.elem(
      "body",
      attrs: (
        "data-page": kind,
        ..if classes.len() > 0 { (class: classes.join(" ")) } else { (:) },
      ),
      {
        let inner = {
          render-lang-inputs(langs)
          let top-bar = if render-topbar {
            context {
              render-top-bar(
                back-content: back-content,
                langs: langs,
                source-href: source-href,
                source-label: source-label,
                nav: if nav != none { nav } else { cfg.at("nav", default: none) },
                doc-path: doc-path,
                kind: kind,
              )
            }
          } else {
            []
          }
          // `blog.site(footer: ...)`: the same footer at the end of every page.
          let site-footer = if in-bundle {
            context {
              let f = cfg.at("footer", default: none)
              use-slot(
                "footer",
                (content: f, kind: kind, path: doc-path, lang: primary-lang),
                data => if data.content != none { html.footer(class: "site-footer", data.content) },
              )
            }
          } else {
            []
          }
          if wrap-main {
            // The homepage gets `main.home`, so a stylesheet can size its title.
            let cls = if main-class != auto { main-class } else if (
              doc-path != none and str(doc-path).trim("/") == "index.html"
            ) { "home" }
            html.main(
              ..if cls != none { (class: cls) } else { (:) },
              {
                top-bar
                body
                site-footer
              },
            )
          } else {
            top-bar
            body
            site-footer
          }
        }
        show: with-html-math
        if body-wrapper != none {
          body-wrapper(inner)
        } else {
          show: with-smart-refs
          inner
        }
      },
    )
  })
}

