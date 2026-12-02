// Scholarly blog post template (`#show: post.with(...)`), inline capability-path mounter
// (`#post(path("posts/foo.typ")) <foo>`), co-located assets, Tadi `.typ` top-bar link,
// zero-JS CSS i18n integration, backlinks, chronological navigation, and paged PDF preview styling.

#import "@preview/cheq:0.4.0": checklist
#import "@preview/zebraw:0.6.3": zebraw-init
#import "components.typ": mermaid-block
#import "../article.typ": article-header, article-props, default-props
#import "../config.typ": site-config
#import "../i18n.typ": assert-complete-translations, resolve-page-langs
#import "../labels.typ": ui-label, ui-symbol
#import "../pages.typ": (
  backlinks, extract-page-meta, lookup-source-href, mount, page-asset, page-meta-record, post-nav, query-doc-tr-codes,
)
#import "../paths.typ": find-doc-containing, with-html-headings, with-smart-refs
#import "../shell.typ": render-top-bar
#import "html.typ": render-html-shell
#import "notes.typ": is-sidenote-link, reset-sidenotes, sidenote, sidenote-bottom-guard
#import "theme.typ": active-theme, resolve-theme, theme-default, theme-override-css

#let _paged-sec-counter = counter("blog/paged-sec")

/// Declare a co-located file asset inline inside a post body
/// (`#post-asset("dfa.svg", path("dfa.svg")) <dfa>` or `read("dfa.svg", encoding: none)`).
/// -> content
#let post-asset = page-asset

// Apply theme-driven `oklch` monochrome typography to paged previews.
#let style-paged-article(
  theme-config,
  lang: "en",
  numbered-headings: true,
  body,
) = {
  set text(
    font: theme-config.serif-fonts,
    size: theme-config.font-size,
    fill: theme-config.text-light,
    lang: lang,
  )
  set par(
    leading: 0.68em,
    spacing: 1.12em,
    justify: false,
  )

  show math.equation: set text(font: theme-config.math-fonts)
  show raw: set text(font: theme-config.mono-fonts, size: 0.84em)
  show raw.where(block: false): box.with(
    fill: theme-config.surface-1-light,
    stroke: 0.45pt + theme-config.border-light,
    inset: (x: 0.3em, y: 0.12em),
    outset: (y: 0.12em),
    radius: 2pt,
  )
  show raw.where(block: true): block.with(
    width: 100%,
    fill: theme-config.surface-1-light,
    stroke: 0.55pt + theme-config.border-light,
    inset: (x: 0.9em, y: 0.75em),
    radius: 2.5pt,
  )

  show link: it => {
    if (
      type(it.dest) in (str, location, label) and not is-sidenote-link(it.body)
    ) {
      underline(stroke: 0.5pt + theme-config.muted-light, offset: 2pt, text(
        fill: theme-config.text-light,
        it,
      ))
    } else {
      it
    }
  }

  show heading: set text(
    font: theme-config.serif-fonts,
    fill: theme-config.text-light,
  )
  show heading.where(level: 1): it => {
    if numbered-headings {
      _paged-sec-counter.step()
    }
    block(
      width: 100%,
      above: 1.85em,
      below: 0.78em,
      inset: (bottom: 0.38em),
      stroke: (bottom: 0.55pt + theme-config.border-light),
      context {
        if numbered-headings {
          let n = _paged-sec-counter.get().first()
          let pad = numbering(theme-config.section-numbering, n)
          text(
            font: theme-config.mono-fonts,
            size: 0.78em,
            weight: "regular",
            fill: theme-config.muted-light,
            pad,
          )
          h(0.55em)
        }
        text(size: 1.38em, weight: "semibold", it.body)
      },
    )
  }
  show heading.where(level: 2): it => block(above: 1.35em, below: 0.55em, {
    text(size: 1.14em, weight: "semibold", it.body)
  })
  show heading.where(level: 3): it => block(above: 1.1em, below: 0.45em, {
    text(size: 1.02em, weight: "semibold", emph(it.body))
  })

  show quote.where(block: true): it => block(
    width: 100%,
    inset: (left: 1em, y: 0.2em),
    stroke: (left: 1.5pt + theme-config.text-light),
    above: 1.1em,
    below: 1.1em,
    context {
      emph(text(fill: theme-config.muted-light, it.body))
      if it.attribution != none {
        v(0.3em)
        align(right, text(
          font: theme-config.mono-fonts,
          size: 0.78em,
          fill: theme-config.muted-light,
          ui-symbol("attribution") + it.attribution,
        ))
      }
    },
  )

  set table(
    stroke: (_, y) => (
      top: if y == 0 { 1pt + theme-config.text-light } else if y == 1 {
        0.6pt + theme-config.text-light
      } else { none },
      bottom: 1pt + theme-config.text-light,
    ),
    inset: (x: 0.65em, y: 0.46em),
  )
  show table.cell.where(y: 0): set text(weight: "semibold")

  body
}

/// Dual-purpose scholarly post template and inline capability-path mounter:
/// - In a post file (`posts/foo.typ` or `posts/foo/site.typ`):
///   `#show: post.with(title: [...], author: "...", created: ..., modified: ...)`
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
  /// Alias for `created`.
  /// -> datetime | str | none
  date: none,
  /// Alias for `modified`.
  /// -> datetime | str | none
  updated: none,
  /// Post language (`auto` inherits from `site` and auto-detects the languages in its
  /// `#tr(...)` blocks; a code such as `"en"`, or an array such as `("en", "de", "fr")`).
  /// -> auto | str | array
  lang: auto,
  /// Optional `hreflang` alternate URLs (`(de: "de/posts/foo/index.html")`).
  /// -> dictionary | array | none
  alternates: none,
  /// Post author; falls back to `site.with(author: ...)` inside a bundle.
  /// -> content | str | none
  author: none,
  /// Optional EWD-style monograph code (e.g. `"EWD-02"`) rendered right beneath `author` in post frontmatter.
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
  /// Optional custom bundle output path when mounting in `site.typ` (defaults to `<posts-dir>/<slug>/index.html`).
  /// -> str | none
  path: none,
  /// Optional `.typ` source override when mounting via `include` instead of `path(...)`.
  /// -> path | str | none
  src: none,
  /// Backlink label at the top-left of HTML post pages (`auto`: the `home` label; omitted in PDF and print).
  /// -> auto | content | str | none
  home-text: auto,
  /// How dates read on this post's page (`auto`: `site(date-format: ..)`).
  /// -> auto | str | dictionary | function
  date-format: auto,
  /// Words-per-minute reading speed used to compute `reading` minutes (`auto`: `site(wpm: ..)`).
  /// -> auto | int
  wpm: auto,
  /// Rows of the head of the post, in order: names, `(key:, label:)` to rename one, or
  /// `(label:, value:)` to add one (`auto`: `site(props: ...)`).
  /// -> auto | array
  props: auto,
  /// `false` leaves out the `words` and `reading` rows.
  /// -> bool
  show-wordcount: true,
  /// Exclude post from homepage listings, `sitemap.xml`, and RSS / Atom feeds when `true`.
  /// -> bool
  draft: false,
  /// Emit the HTML page at its URL, but omit it from homepage listings, `sitemap.xml`, and feeds.
  /// -> bool
  unlisted: false,
  /// Prefix top-level `=` sections with `01`, `02`, ... in `Commit Mono`.
  /// -> bool
  numbered-headings: true,
  /// Append `§` hover permalinks on section headings (`auto` inherits from `site`).
  /// -> auto | bool
  heading-permalinks: auto,
  /// Automatically route standard `#footnote[...]` calls into the right margin.
  /// -> bool
  footnotes-as-sidenotes: true,
  /// Automatically route normal `@bib` bibliography citations into right-margin sidenotes.
  /// -> bool
  citations-as-sidenotes: false,
  /// Render compile-time backlinks footer at the bottom of the post (`auto` inherits from `site`).
  /// -> auto | bool
  show-backlinks: auto,
  /// Render chronological older / newer navigation at the bottom of the post (`auto` inherits from `site`).
  /// -> auto | bool
  show-post-nav: auto,
  /// Copy-button script (`auto`: `site(copy-button: ...)`; `str`: a script in its place).
  /// -> auto | bool | str
  copy-button: auto,
  /// Structured data: `auto` inherits from `site`, `true`, `false` or a function
  /// `(page, default) => dictionary`.
  /// -> auto | bool | function
  json-ld: auto,
  /// Emit OpenGraph `<meta property="og:*">` tags (`auto` inherits from `site`).
  /// -> auto | bool
  open-graph: auto,
  /// Emit Google Scholar Highwire `<meta name="citation_*">` tags (`auto` inherits from `site`).
  /// -> auto | bool
  scholar-meta: auto,
  /// Additional `<head>` elements injected into this post's HTML document.
  /// -> content | none
  head: none,
  /// Per-post theme overrides layered onto the active site theme.
  /// -> dictionary
  theme: (:),
  /// Paged preview width override (`auto` uses `theme.page-width`).
  /// -> auto | length
  page-width: auto,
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
      route: path,
      collection: mount-collection,
      assets: assets,
    )
  }
  let detected-meta = if title == auto { extract-page-meta(body) } else { none }
  if detected-meta != none {
    return mount(
      body,
      slug: slug,
      route: path,
      collection: mount-collection,
      assets: assets,
      src: src,
    )
  }

  let title = if title == auto { [Untitled] } else { title }
  let explicit-slug = if slug == auto { none } else { slug }
  let eff-created = if created != none { created } else { date }
  let eff-modified = if modified != none { modified } else { updated }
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
    created: eff-created,
    modified: eff-modified,
    author: author,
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

  set footnote.entry(separator: if footnotes-as-sidenotes { none } else {
    line(length: 30%, stroke: 0.5pt)
  })
  show footnote.entry: it => if footnotes-as-sidenotes { none } else { it }
  show footnote: fn => if footnotes-as-sidenotes { sidenote(fn.body) } else {
    fn
  }
  show cite.where(form: "normal"): it => if citations-as-sidenotes {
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
    let site-config = site-config()
    let base-theme = if site-config != none { site-config.theme } else {
      theme-default
    }
    let has-post-theme = theme != none and theme != (:)
    let merged-theme = resolve-theme(
      base-theme + (if has-post-theme { theme } else { (:) }),
    )
    let site-title = if site-config != none { site-config.title } else { none }
    let site-url = if site-config != none { site-config.url } else { none }
    let site-lang = if site-config != none { site-config.lang } else { "en" }
    let eff-langs = resolve-page-langs(
      lang,
      default-lang: site-lang,
      scan-nodes: (title, subtitle, summary, body),
      queried-codes: query-doc-tr-codes(enc-doc),
    )
    assert-complete-translations((title, subtitle, summary, body), eff-langs)
    let primary-lang = eff-langs.first()
    let eff-author = if author != none {
      author
    } else if site-config != none {
      site-config.at("author", default: none)
    } else {
      none
    }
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
    let eff-post-nav = if show-post-nav != auto {
      show-post-nav == true
    } else if site-config != none {
      site-config.at("post-nav", default: false)
    } else {
      false
    }
    let eff-copy = if copy-button != auto {
      copy-button
    } else if site-config != none {
      site-config.at("copy-button", default: auto)
    } else {
      auto
    }
    let eff-og = if open-graph != auto {
      open-graph == true
    } else if site-config != none {
      site-config.at("open-graph", default: false)
    } else {
      false
    }
    let eff-scholar = if scholar-meta != auto {
      scholar-meta == true
    } else if site-config != none {
      site-config.at("scholar-meta", default: false)
    } else {
      false
    }
    let cfg-of(key, default) = if site-config == none { default } else { site-config.at(key, default: default) }
    let rows = {
      let site-props = cfg-of("props", auto)
      let names = if props != auto { props } else if site-props != auto { site-props } else { default-props }
      let names = if show-wordcount { names } else { names.filter(p => p not in ("words", "reading")) }
      article-props(
        (
          meta: meta-payload,
          author: eff-author,
          monograph: monograph,
          langs: eff-langs,
          path: doc-path,
          doc: enc-doc,
          date-format: date-format,
        ),
        props: names,
      )
    }
    if target() == "html" {
      let home-docs = query(<site>)
      let home-text = if home-text == auto { ui-label("home", lang: primary-lang) } else { home-text }
      let back-node = if home-text != none {
        if home-docs.len() > 0 {
          link(home-docs.first().location(), home-text)
        } else {
          home-text
        }
      } else {
        none
      }
      let src-label = if site-config != none {
        site-config.at("source-label", default: none)
      } else { none }
      let src-href = if src-label != none {
        lookup-source-href(doc-path)
      } else { none }
      let sheet-paths = if site-config != none {
        site-config.at("stylesheet-paths", default: auto)
      } else {
        auto
      }
      let theme-override-css = if doc-path != none and has-post-theme {
        theme-override-css(theme, base: base-theme)
      } else {
        none
      }

      render-html-shell(
        title: title,
        site-title: site-title,
        description: if summary != none { summary } else { subtitle },
        author: eff-author,
        site-url: site-url,
        doc-path: doc-path,
        langs: eff-langs,
        alternates: alternates,
        stylesheet-paths: sheet-paths,
        theme-override-css: theme-override-css,
        favicon-href: if site-config != none {
          site-config.at("favicon-href", default: none)
        } else { none },
        favicon-type: if site-config != none {
          site-config.at("favicon-type", default: none)
        } else { none },
        source-href: src-href,
        source-label: src-label,
        theme-config: merged-theme,
        // The article has the top bar.
        render-topbar: false,
        copy-button: eff-copy,
        include-feeds: false,
        created: eff-created,
        modified: eff-modified,
        monograph: monograph,
        tags: tags,
        is-article: true,
        kind: "post",
        image: meta-payload.image,
        json-ld: json-ld,
        page-class: class,
        open-graph: eff-og,
        scholar-meta: eff-scholar,
        extra-head: head,
        {
          html.article(
            ..if numbered-headings { (class: "numbered-sections") } else {
              (:)
            },
            {
              render-top-bar(
                back-content: back-node,
                langs: eff-langs,
                source-href: src-href,
                source-label: src-label,
                nav: if site-config != none { site-config.at("nav", default: none) },
                doc-path: doc-path,
                kind: "post",
              )

              article-header((
                title: title,
                subtitle: subtitle,
                props: rows,
                meta: meta-payload,
                langs: eff-langs,
              ))

              show: with-html-headings.with(
                shift: 1,
                permalinks: eff-permalinks,
              )
              set text(lang: primary-lang)
              // Wrap each table in a scroll container. Wide tables scroll and do not squeeze.
              show table: it => html.div(class: "blog-table", it)
              [#metadata(if has-post-theme { theme } else { (:) })<blog-post-theme>]
              [#metadata(none)<thyme-body-start>]
              body
              [#metadata(none)<thyme-body-end>]

              if eff-backlinks {
                backlinks()
              }
              if eff-post-nav {
                post-nav()
              }
            },
          )
        },
      )
    } else {
      let eff-page-width = if page-width == auto {
        merged-theme.page-width
      } else { page-width }
      let eff-margin = if margin == auto { merged-theme.margin } else { margin }

      set page(
        width: eff-page-width,
        height: auto,
        margin: eff-margin,
        fill: merged-theme.paper-light,
      )
      show: zebraw-init
      show raw.where(lang: "mermaid"): mermaid-block
      show: checklist.with(
        marker-map: (
          " ": move(
            dy: -0.08em,
            box(
              baseline: bottom,
              circle(
                radius: 0.22em,
                stroke: 0.65pt + merged-theme.muted-light,
                fill: none,
              ),
            ),
          ),
          "x": move(
            dy: -0.08em,
            box(
              baseline: bottom,
              circle(
                radius: 0.22em,
                stroke: 0.65pt + merged-theme.text-light,
                fill: merged-theme.text-light,
              ),
            ),
          ),
        ),
      )
      show: with-smart-refs.with(
        ink: merged-theme.text-light,
        muted: merged-theme.muted-light,
      )
      show: style-paged-article.with(
        merged-theme,
        lang: primary-lang,
        numbered-headings: numbered-headings,
      )

      block(width: 100%, below: 1.65em, {
        text(
          size: 2.0em,
          weight: "semibold",
          fill: merged-theme.text-light,
          title,
        )
        if subtitle != none {
          v(0.36em)
          text(size: 1.12em, fill: merged-theme.muted-light, emph(subtitle))
        }

        if rows.len() > 0 {
          v(0.75em)
          let muted = text.with(fill: merged-theme.muted-light)
          let prop-cells = rows
            .map(row => (
              muted(row.label),
              text(fill: if row.key == "tags" { merged-theme.muted-light } else { merged-theme.text-light }, row.value),
            ))
            .flatten()

          block(
            width: 100%,
            stroke: (
              top: 0.55pt + merged-theme.border-light,
              bottom: 0.55pt + merged-theme.border-light,
            ),
            inset: (y: 0.5em),
            {
              set text(font: merged-theme.mono-fonts, size: 0.76em)
              grid(
                columns: (5.8em, 1fr),
                row-gutter: 0.38em,
                column-gutter: 0.9em,
                align: (left + horizon, left + horizon),
                ..prop-cells,
              )
            },
          )
        }
      })

      [#metadata(if has-post-theme { theme } else { (:) })<blog-post-theme>]
      [#metadata(none)<thyme-body-start>]
      body
      [#metadata(none)<thyme-body-end>]

      if eff-backlinks {
        backlinks()
      }
      if eff-post-nav {
        post-nav()
      }

      sidenote-bottom-guard()
    }
  }
}
