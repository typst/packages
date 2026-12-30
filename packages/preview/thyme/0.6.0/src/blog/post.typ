// Scholarly blog post template (`#show: post.with(...)`), inline capability-path mounter
// (`#post(path("posts/foo.typ")) <foo>`), co-located assets, Tadi `.typ` top-bar link,
// zero-JS CSS i18n integration, backlinks, chronological navigation, and paged PDF preview styling.

#import "@preview/cheq:0.4.0": checklist
#import "@preview/zebraw:0.6.3": zebraw-init
#import "components.typ": mermaid-block
#import "../article.typ": article-header, article-props, default-props
#import "../config.typ": inherit, site-config
#import "../i18n.typ": assert-complete-translations, resolve-page-langs
#import "../labels.typ": ui-label, ui-symbol
#import "../pages.typ": (
  backlinks as render-backlinks, extract-page-meta, lookup-source-href, mount, page-asset, page-meta-record,
  pager as render-pager, query-doc-tr-codes,
)
#import "../paths.typ": find-doc-containing, with-html-headings, with-smart-refs
#import "../shell.typ": render-top-bar
#import "html.typ": render-html-shell
#import "notes.typ": is-sidenote-link, reset-sidenotes, sidenote, sidenote-bottom-guard
#import "theme.typ": active-theme, resolve-theme, theme-default, theme-override-css
#import "../fonts.typ": paged-fonts

#let _paged-sec-counter = counter("blog/paged-sec")

/// Declare a co-located file asset inline inside a post body
/// (`#post-asset("dfa.svg", path("dfa.svg")) <dfa>` or `read("dfa.svg", encoding: none)`).
/// -> content
#let post-asset = page-asset

// The look of a post in paged output (PDF, PNG, SVG), from its theme `t`.
#let _paged-style(t, lang: "en", numbered: true, body) = {
  let ink = t.text.light
  let muted = t.muted.light
  let rule = t.border.light
  let mono = paged-fonts(t.mono)
  // A task list ticks as a circle: hollow when open, filled when done.
  let marker(fill) = move(dy: -0.08em, box(baseline: bottom, circle(
    radius: 0.22em,
    stroke: 0.65pt + if fill == none { muted } else { ink },
    fill: fill,
  )))

  set text(font: paged-fonts(t.serif), size: t.size, fill: ink, lang: lang)
  set par(leading: 0.68em, spacing: 1.12em, justify: false)
  show: zebraw-init
  show raw.where(lang: "mermaid"): mermaid-block
  show: checklist.with(marker-map: (" ": marker(none), "x": marker(ink)))
  show: with-smart-refs.with(ink: ink, muted: muted)

  show math.equation: set text(font: paged-fonts(t.math))
  show raw: set text(font: mono, size: 0.84em)
  let code = (fill: t.surface-1.light, radius: 2pt)
  show raw.where(block: false): box.with(
    ..code,
    stroke: 0.45pt + rule,
    inset: (x: 0.3em, y: 0.12em),
    outset: (
      y: 0.12em,
    ),
  )
  show raw.where(block: true): block.with(
    ..code,
    width: 100%,
    stroke: 0.55pt + rule,
    inset: (x: 0.9em, y: 0.75em),
    radius: 2.5pt,
  )

  show link: it => if type(it.dest) in (str, location, label) and not is-sidenote-link(it.body) {
    underline(stroke: 0.5pt + muted, offset: 2pt, text(fill: ink, it))
  } else { it }

  show heading: set text(font: paged-fonts(t.serif), fill: ink)
  show heading.where(level: 1): it => {
    if numbered { _paged-sec-counter.step() }
    block(width: 100%, above: 1.85em, below: 0.78em, inset: (bottom: 0.38em), stroke: (bottom: 0.55pt + rule), context {
      if numbered {
        text(font: mono, size: 0.78em, weight: "regular", fill: muted, numbering(
          t.numbering,
          _paged-sec-counter.get().first(),
        ))
        h(0.55em)
      }
      text(size: 1.38em, weight: "semibold", it.body)
    })
  }
  show heading.where(level: 2): it => block(above: 1.35em, below: 0.55em, text(
    size: 1.14em,
    weight: "semibold",
    it.body,
  ))
  show heading.where(level: 3): it => block(above: 1.1em, below: 0.45em, text(size: 1.02em, weight: "semibold", emph(
    it.body,
  )))

  show quote.where(block: true): it => block(
    width: 100%,
    inset: (left: 1em, y: 0.2em),
    stroke: (left: 1.5pt + ink),
    above: 1.1em,
    below: 1.1em,
    context {
      emph(text(fill: muted, it.body))
      if it.attribution != none {
        v(0.3em)
        align(right, text(font: mono, size: 0.78em, fill: muted, ui-symbol("attribution") + it.attribution))
      }
    },
  )

  // Booktabs: a rule on top, under the header and at the bottom.
  set table(
    stroke: (_, y) => (
      top: if y == 0 { 1pt + ink } else if y == 1 { 0.6pt + ink },
      bottom: 1pt + ink,
    ),
    inset: (x: 0.65em, y: 0.46em),
  )
  show table.cell.where(y: 0): set text(weight: "semibold")

  body
}

// The head of a post in paged output: title, subtitle, and the rows of `article-props`.
#let _paged-head(t, title, subtitle, rows) = block(width: 100%, below: 1.65em, {
  text(size: 2.0em, weight: "semibold", fill: t.text.light, title)
  if subtitle != none {
    v(0.36em)
    text(size: 1.12em, fill: t.muted.light, emph(subtitle))
  }
  if rows.len() > 0 {
    v(0.75em)
    let rule = 0.55pt + t.border.light
    block(width: 100%, stroke: (top: rule, bottom: rule), inset: (y: 0.5em), {
      set text(font: paged-fonts(t.mono), size: 0.76em)
      grid(
        columns: (5.8em, 1fr),
        row-gutter: 0.38em,
        column-gutter: 0.9em,
        align: left + horizon,
        ..rows
          .map(row => (
            text(fill: t.muted.light, row.label),
            text(fill: if row.key == "tags" { t.muted.light } else { t.text.light }, row.value),
          ))
          .flatten(),
      )
    })
  }
})

/// Dual-purpose scholarly post template and inline capability-path mounter:
/// - In a post file (`posts/foo.typ` or `posts/foo/site.typ`):
///   `#show: post.with(title: [...], authors: "...", created: ..., modified: ...)`
/// - In `site.typ`:
///   `#post(path("posts/foo.typ")) <foo>` (evaluates the post AND exposes `/posts/foo.typ` as Tadi Web plaintext source; `include "posts/foo.typ"` is also accepted).
/// -> content
#let post(
  /// Post title (`<h1>` in HTML, semibold heading in paged mode); `auto` detects a mounted post in `site.typ`.
  /// -> auto | content | str
  title: auto,
  /// Optional italic subtitle beneath `title` (also used as fallback summary).
  /// -> content | str | none
  subtitle: none,
  /// Creation date (`YYYY-MM-DD`); drives feed publication timestamps and newest-first sort order.
  /// -> datetime | str | none
  created: none,
  /// Last-modified date (`YYYY-MM-DD`); drives `sitemap.xml` `<lastmod>` and Atom `<updated>`.
  /// -> datetime | str | none
  modified: none,
  /// Post language (`auto` inherits from `site` and auto-detects the languages in its
  /// `#tr(...)` blocks; a code such as `"en"`, or an array such as `("en", "de", "fr")`).
  /// -> auto | str | array
  lang: auto,
  /// Optional `hreflang` alternate URLs (`(de: "de/posts/foo/index.html")`).
  /// -> dictionary | array | none
  alternates: none,
  /// Who wrote it: `("Ada Lovelace", "Grace Hopper")`, or one name. Falls back to `site(authors: ...)`.
  /// -> array | content | str | none
  authors: none,
  /// Optional EWD-style monograph code (e.g. `"EWD-02"`) rendered right beneath `authors` in post frontmatter.
  /// -> content | str | none
  monograph: none,
  /// Plain `#tag` strings rendered in `Commit Mono` and exported as RSS / Atom `<category>`.
  /// -> array
  tags: (),
  /// Short abstract displayed on homepage entry cards and in RSS / Atom feeds.
  /// -> content | str | none
  summary: none,
  /// Image of the post, for `og:image` and entry cards: `path(...)`, a URL, or
  /// `(src:, alt:, width:, height:)`.
  /// -> path | str | dictionary | none
  image: none,
  /// Co-located files (`("dfa.svg": path("dfa.svg"))`) emitted into `posts/<slug>/`.
  /// -> dictionary | array
  assets: (),
  /// Collection of the post (`site(collections: ...)`).
  /// -> auto | str
  collection: auto,
  /// Class of `<body>` on this page.
  /// -> str | none
  class: none,
  /// Explicit slug override; defaults to `<label>` or `.typ` filename.
  /// -> auto | str
  slug: auto,
  /// Bundle path of the page, in place of `<posts-dir>/<slug>/index.html`.
  /// -> str | none
  route: none,
  /// Optional `.typ` source override when mounting via `include` instead of `path(...)`.
  /// -> path | str | none
  src: none,
  /// How dates read on this post's page (`auto`: `site(dates: ..)`).
  /// -> auto | str | dictionary | function
  dates: auto,
  /// Words-per-minute reading speed used to compute `reading` minutes (`auto`: `site(wpm: ..)`).
  /// -> auto | int
  wpm: auto,
  /// Rows of the head of the post, in order: names, `(key:, label:)` to rename one, or
  /// `(label:, value:)` to add one (`auto`: `site(props: ...)`).
  /// -> auto | array
  props: auto,
  /// Exclude post from homepage listings, `sitemap.xml`, and RSS / Atom feeds when `true`.
  /// -> bool
  draft: false,
  /// Emit the HTML page at its URL, but omit it from homepage listings, `sitemap.xml`, and feeds.
  /// -> bool
  unlisted: false,
  /// Prefix top-level `=` sections with `01`, `02`, ... in `Commit Mono`.
  /// -> bool
  numbered: true,
  /// Append `§` hover permalinks on section headings (`auto` inherits from `site`).
  /// -> auto | bool
  permalinks: auto,
  /// Automatically route standard `#footnote[...]` calls into the right margin.
  /// -> bool
  footnotes: true,
  /// Automatically route normal `@bib` bibliography citations into right-margin sidenotes.
  /// -> bool
  citations: false,
  /// The pages that link here, at the end of the post (`auto` inherits from `site`).
  /// -> auto | bool
  backlinks: auto,
  /// Links to the older and the newer post (`auto` inherits from `site`).
  /// -> auto | bool
  pager: auto,
  /// Copy-button script (`auto`: `site(copy: ...)`; `str`: a script in its place).
  /// -> auto | bool | str
  copy: auto,
  /// Structured data: `auto` inherits from `site`, `true`, `false` or a function
  /// `(page, default) => dictionary`.
  /// -> auto | bool | function
  schema: auto,
  /// Emit OpenGraph `<meta property="og:*">` tags (`auto` inherits from `site`).
  /// -> auto | bool
  opengraph: auto,
  /// Emit Google Scholar Highwire `<meta name="citation_*">` tags (`auto` inherits from `site`).
  /// -> auto | bool
  scholar: auto,
  /// Additional `<head>` elements injected into this post's HTML document.
  /// -> content | none
  head: none,
  /// Per-post theme overrides layered onto the active site theme.
  /// -> dictionary
  theme: (:),
  /// Page width in paged output (`auto`: `theme.width`).
  /// -> auto | length
  width: auto,
  /// Paged preview margin override (`auto` uses `theme.margin`).
  /// -> auto | dictionary
  margin: auto,
  /// Post body markup (when used via `#show: post.with(...)`) or `path("posts/...")` / `include "posts/..."` (when mounted in `site.typ`).
  /// -> path | content
  body,
) = {
  // A mounted file keeps the collection it names itself; a plain page or file is a post.
  let mount-collection = if collection != auto { collection } else {
    own => if own in (none, "pages") { "posts" } else { own }
  }
  if title == auto and type(body) == std.path {
    return mount(
      body,
      slug: slug,
      route: route,
      collection: mount-collection,
      assets: assets,
    )
  }
  let detected-meta = if title == auto { extract-page-meta(body) } else { none }
  if detected-meta != none {
    return mount(
      body,
      slug: slug,
      route: route,
      collection: mount-collection,
      assets: assets,
      src: src,
    )
  }

  let title = if title == auto { [Untitled] } else { title }
  let explicit-slug = if slug == auto { none } else { slug }
  let initial-langs = resolve-page-langs(lang, scan-nodes: (
    title,
    subtitle,
    summary,
    body,
  ))

  let meta-payload = page-meta-record(
    title: title,
    subtitle: subtitle,
    description: if summary != none { summary } else { subtitle },
    summary: summary,
    created: created,
    modified: modified,
    authors: authors,
    monograph: monograph,
    tags: tags,
    alternates: alternates,
    collection: if collection == auto { "posts" } else { collection },
    langs: initial-langs,
    image: image,
    assets: assets,
    slug: explicit-slug,
    wpm: wpm,
    draft: draft,
    unlisted: unlisted,
    kind: "post",
    body: body,
  )

  [#metadata(meta-payload)<thyme-page-meta>]
  reset-sidenotes()
  _paged-sec-counter.update(0)

  set footnote.entry(separator: if footnotes { none } else {
    line(length: 30%, stroke: 0.5pt)
  })
  show footnote.entry: it => if footnotes { none } else { it }
  show footnote: fn => if footnotes { sidenote(fn.body) } else {
    fn
  }
  show cite.where(form: "normal"): it => if citations {
    sidenote({
      cite(it.key, form: "full")
      if it.supplement != none { [, ] + it.supplement }
    })
  } else {
    it
  }

  context {
    let enc-doc = find-doc-containing(here())
    let doc-path = if enc-doc != none { enc-doc.path } else { none }
    // Merged preset + core site metadata (preset keys win).
    let cfg = site-config()
    let cfg = if cfg == none { (:) } else { cfg }
    let base-theme = cfg.at("theme", default: theme-default)
    let has-post-theme = theme != none and theme != (:)
    let merged-theme = resolve-theme(if has-post-theme { theme }, base: base-theme)
    let site-title = cfg.at("title", default: none)
    let site-url = cfg.at("url", default: none)
    let site-lang = cfg.at("lang", default: "en")
    let langs = resolve-page-langs(
      lang,
      default-lang: site-lang,
      scan-nodes: (title, subtitle, summary, body),
      queried-codes: query-doc-tr-codes(enc-doc),
    )
    assert-complete-translations((title, subtitle, summary, body), langs)
    let primary-lang = langs.first()
    let authors = if authors != none { authors } else { cfg.at("authors", default: none) }
    let permalinks = inherit(permalinks, "permalinks", default: false)
    let backlinks = inherit(backlinks, "backlinks", default: false)
    let pager = inherit(pager, "pager", default: false)
    let copy = inherit(copy, "copy", default: auto)
    let opengraph = inherit(opengraph, "opengraph", default: false)
    let scholar = inherit(scholar, "scholar", default: false)
    let rows = {
      let site-props = cfg.at("props", default: auto)
      let names = if props != auto { props } else if site-props != auto { site-props } else { default-props }
      article-props(
        (
          meta: meta-payload,
          authors: authors,
          monograph: monograph,
          langs: langs,
          path: doc-path,
          doc: enc-doc,
          dates: dates,
        ),
        props: names,
      )
    }
    if target() == "html" {
      let home-docs = query(<site>)
      let home = ui-label("home", lang: primary-lang)
      let back-node = if home-docs.len() > 0 { link(home-docs.first().location(), home) } else { home }
      let src-label = cfg.at("source-label", default: none)
      let src-href = if src-label != none {
        lookup-source-href(doc-path)
      } else { none }
      let sheet-paths = cfg.at("stylesheet-paths", default: auto)
      let theme-override-css = if doc-path != none and has-post-theme {
        theme-override-css(theme, base: base-theme)
      } else {
        none
      }

      render-html-shell(
        title: title,
        site-title: site-title,
        description: if summary != none { summary } else { subtitle },
        authors: authors,
        site-url: site-url,
        doc-path: doc-path,
        langs: langs,
        alternates: alternates,
        stylesheet-paths: sheet-paths,
        theme-override-css: theme-override-css,
        favicon-href: cfg.at("favicon-href", default: none),
        favicon-type: cfg.at("favicon-type", default: none),
        source-href: src-href,
        source-label: src-label,
        theme-config: merged-theme,
        // The article has the top bar.
        render-topbar: false,
        copy: copy,
        include-feeds: false,
        created: created,
        modified: modified,
        monograph: monograph,
        tags: tags,
        is-article: true,
        kind: "post",
        image: meta-payload.image,
        schema: schema,
        page-class: class,
        opengraph: opengraph,
        scholar: scholar,
        extra-head: head,
        {
          html.article(
            ..if numbered { (class: "numbered-sections") } else {
              (:)
            },
            {
              render-top-bar(
                back-content: back-node,
                langs: langs,
                source-href: src-href,
                source-label: src-label,
                nav: cfg.at("nav", default: none),
                doc-path: doc-path,
                kind: "post",
              )

              article-header((
                title: title,
                subtitle: subtitle,
                props: rows,
                meta: meta-payload,
                langs: langs,
              ))

              show: with-html-headings.with(
                shift: 1,
                permalinks: permalinks,
              )
              set text(lang: primary-lang)
              // Wrap each table in a scroll container. Wide tables scroll and do not squeeze.
              show table: it => html.div(class: "blog-table", it)
              [#metadata(if has-post-theme { theme } else { (:) })<blog-post-theme>]
              [#metadata(none)<thyme-body-start>]
              body
              [#metadata(none)<thyme-body-end>]

              if backlinks {
                render-backlinks()
              }
              if pager {
                render-pager()
              }
            },
          )
        },
      )
    } else {
      set page(
        width: if width == auto { merged-theme.width } else { width },
        height: auto,
        margin: if margin == auto { merged-theme.margin } else { margin },
        fill: merged-theme.paper.light,
      )
      show: _paged-style.with(merged-theme, lang: primary-lang, numbered: numbered)
      _paged-head(merged-theme, title, subtitle, rows)

      [#metadata(if has-post-theme { theme } else { (:) })<blog-post-theme>]
      [#metadata(none)<thyme-body-start>]
      body
      [#metadata(none)<thyme-body-end>]

      if backlinks {
        render-backlinks()
      }
      if pager {
        render-pager()
      }

      sidenote-bottom-guard()
    }
  }
}
